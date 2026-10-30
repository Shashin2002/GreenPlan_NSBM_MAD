import { allowedFormats, maxImageBytes, profileAssetFolder } from './cloudinary';

export type UploadState = 'pending' | 'committed';
export interface UploadSession {
  id: string;
  uid: string;
  publicId: string;
  expiresAt: number;
  state: UploadState;
  idempotencyKey: string;
  assetId?: string;
}

export interface ProfileImage {
  provider: 'cloudinary';
  secureUrl: string;
  publicId: string;
  assetId: string;
  updatedAt: number;
}

export interface CloudinaryAsset {
  publicId: string;
  assetId: string;
  secureUrl: string;
  resourceType: string;
  format: string;
  bytes: number;
  assetFolder: string;
}

export interface CleanupJob {
  id: string;
  uid: string;
  image: ProfileImage;
}

export interface UploadStore {
  create(session: UploadSession): Promise<void>;
  getUpload(id: string): Promise<UploadSession | undefined>;
  commit(id: string, assetId: string): Promise<void>;
  removeUpload(id: string): Promise<void>;
}

export interface ProfileStore {
  replace(uid: string, image: ProfileImage): Promise<ProfileImage | undefined>;
  clear(uid: string): Promise<ProfileImage | undefined>;
  get(uid: string): Promise<ProfileImage | undefined>;
  enqueueCleanup(uid: string, image: ProfileImage): Promise<void>;
}

export interface CloudinaryGateway {
  getAsset(publicId: string): Promise<CloudinaryAsset | undefined>;
  destroy(asset: Pick<CloudinaryAsset, 'assetId' | 'publicId'>): Promise<void>;
}

export interface CleanupRepository {
  enqueueCleanup(uid: string, image: ProfileImage): Promise<void>;
  claimDueCleanup(now: number, limit: number): Promise<CleanupJob[]>;
  completeCleanup(id: string): Promise<void>;
  protectCleanup(id: string): Promise<void>;
  retryCleanup(id: string, now: number, category: string): Promise<void>;
  claimExpiredUploads(now: number, limit: number): Promise<UploadSession[]>;
  completeExpiredUpload(id: string, assetId?: string): Promise<void>;
  retryExpiredUpload(id: string, now: number, category: string): Promise<void>;
  nextCleanupAt(): Promise<number | undefined>;
}

export interface ProfileImageService {
  authorize(uid: string, id: string): Promise<UploadSession>;
  commit(uid: string, uploadId: string): Promise<ProfileImage>;
  remove(uid: string): Promise<void>;
}

export class LifecycleError extends Error {
  constructor(readonly code: string) {
    super(code);
  }
}

export function isValidAsset(asset: CloudinaryAsset): boolean {
  let url: URL;
  try {
    url = new URL(asset.secureUrl);
  } catch {
    return false;
  }
  return (
    asset.resourceType === 'image' &&
    allowedFormats.includes(asset.format as (typeof allowedFormats)[number]) &&
    Number.isSafeInteger(asset.bytes) &&
    asset.bytes > 0 &&
    asset.bytes <= maxImageBytes &&
    asset.assetFolder === profileAssetFolder &&
    asset.publicId.startsWith('profile/') &&
    asset.assetId.length > 0 &&
    url.protocol === 'https:' &&
    url.hostname === 'res.cloudinary.com' &&
    !url.username &&
    !url.password
  );
}

export function isActiveImage(
  current: ProfileImage | undefined,
  candidate: ProfileImage,
): boolean {
  return current?.assetId === candidate.assetId ||
    current?.publicId === candidate.publicId;
}

export class ProfileImageLifecycle implements ProfileImageService {
  constructor(
    private readonly uploads: UploadStore,
    private readonly profiles: ProfileStore,
    private readonly cloudinary: CloudinaryGateway,
    private readonly now: () => number,
  ) {}

  async authorize(uid: string, id: string): Promise<UploadSession> {
    const session: UploadSession = {
      id,
      uid,
      publicId: `profile/${id}`,
      expiresAt: this.now() + 10 * 60_000,
      state: 'pending',
      idempotencyKey: crypto.randomUUID(),
    };
    await this.uploads.create(session);
    return session;
  }

  async commit(uid: string, uploadId: string): Promise<ProfileImage> {
    const session = await this.uploads.getUpload(uploadId);
    if (!session || session.uid !== uid) {
      throw new LifecycleError('upload_not_found');
    }
    if (session.expiresAt < this.now()) {
      throw new LifecycleError('upload_expired');
    }

    if (session.state === 'committed' && session.assetId) {
      const current = await this.profiles.get(uid);
      if (current?.assetId === session.assetId) return current;
      throw new LifecycleError('upload_replayed');
    }

    let asset: CloudinaryAsset | undefined;
    try {
      asset = await this.cloudinary.getAsset(session.publicId);
    } catch (error) {
      if (error instanceof Error && error.message === 'asset_metadata_invalid') {
        throw new LifecycleError('asset_invalid');
      }
      throw error;
    }
    if (!asset) throw new LifecycleError('asset_not_found');
    if (!isValidAsset(asset) || asset.publicId !== session.publicId) {
      throw new LifecycleError('asset_invalid');
    }

    const image: ProfileImage = {
      provider: 'cloudinary',
      secureUrl: asset.secureUrl,
      publicId: asset.publicId,
      assetId: asset.assetId,
      updatedAt: this.now(),
    };
    const current = await this.profiles.get(uid);
    if (isActiveImage(current, image)) {
      await this.uploads.commit(uploadId, asset.assetId);
      return current!;
    }

    if (current) {
      await this.profiles.enqueueCleanup(uid, current);
    }
    try {
      await this.profiles.replace(uid, image);
    } catch (error) {
      if (error instanceof Error && error.message === 'firestore_conflict') {
        throw new LifecycleError('profile_conflict');
      }
      throw error;
    }
    await this.uploads.commit(uploadId, asset.assetId);
    return image;
  }

  async remove(uid: string): Promise<void> {
    const current = await this.profiles.get(uid);
    if (!current) return;

    await this.profiles.enqueueCleanup(uid, current);
    try {
      await this.profiles.clear(uid);
    } catch (error) {
      if (error instanceof Error && error.message === 'firestore_conflict') {
        throw new LifecycleError('profile_conflict');
      }
      throw error;
    }
  }
}

export class MemoryLifecycleStore implements UploadStore, ProfileStore {
  readonly uploads = new Map<string, UploadSession>();
  readonly profiles = new Map<string, ProfileImage>();
  readonly cleanup: CleanupJob[] = [];

  async create(session: UploadSession): Promise<void> {
    this.uploads.set(session.id, session);
  }

  async getUpload(id: string): Promise<UploadSession | undefined> {
    return this.uploads.get(id);
  }

  async commit(id: string, assetId: string): Promise<void> {
    const session = this.uploads.get(id);
    if (session) {
      this.uploads.set(id, { ...session, state: 'committed', assetId });
    }
  }

  async removeUpload(id: string): Promise<void> {
    this.uploads.delete(id);
  }

  async replace(uid: string, image: ProfileImage): Promise<ProfileImage | undefined> {
    const previous = this.profiles.get(uid);
    this.profiles.set(uid, image);
    return previous;
  }

  async clear(uid: string): Promise<ProfileImage | undefined> {
    const previous = this.profiles.get(uid);
    this.profiles.delete(uid);
    return previous;
  }

  async get(uid: string): Promise<ProfileImage | undefined> {
    return this.profiles.get(uid);
  }

  async enqueueCleanup(uid: string, image: ProfileImage): Promise<void> {
    this.cleanup.push({ id: image.assetId, uid, image });
  }
}
