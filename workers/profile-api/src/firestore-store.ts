import { SignJWT, importPKCS8 } from 'jose';
import type { ProfileImage, ProfileStore } from './lifecycle';

export interface FirestoreServiceAccount {
  FIREBASE_SERVICE_ACCOUNT_EMAIL: string;
  FIREBASE_SERVICE_ACCOUNT_PRIVATE_KEY: string;
  FIREBASE_PROJECT_ID: string;
}

type FirestoreValue = {
  stringValue?: string;
  integerValue?: string;
  mapValue?: { fields?: Record<string, FirestoreValue> };
};

type FirestoreDocument = {
  fields?: Record<string, FirestoreValue>;
  updateTime?: string;
};

interface ProfileDocument {
  image?: ProfileImage;
  updateTime: string;
}

const stringField = (value: string) => ({ stringValue: value });

export function preconditionedProfileImageUrl(
  base: string,
  updateTime: string,
): string {
  const url = new URL(base);
  url.searchParams.append('updateMask.fieldPaths', 'profileImage');
  url.searchParams.append('currentDocument.updateTime', updateTime);
  return url.toString();
}

function parseProfileImage(
  fields: Record<string, FirestoreValue>,
): ProfileImage | undefined {
  const value = fields.profileImage;
  if (!value) return undefined;
  const image = value.mapValue?.fields;
  const provider = image?.provider?.stringValue;
  const publicId = image?.publicId?.stringValue;
  const assetId = image?.assetId?.stringValue;
  const secureUrl = image?.secureUrl?.stringValue;
  const updatedAt = Number(image?.updatedAt?.integerValue);
  if (
    provider !== 'cloudinary' ||
    !publicId ||
    !assetId ||
    !secureUrl ||
    !Number.isSafeInteger(updatedAt) ||
    updatedAt < 0
  ) {
    throw new Error('firestore_profile_image_invalid');
  }
  let url: URL;
  try {
    url = new URL(secureUrl);
  } catch {
    throw new Error('firestore_profile_image_invalid');
  }
  if (
    url.protocol !== 'https:' ||
    url.hostname !== 'res.cloudinary.com' ||
    url.username ||
    url.password
  ) {
    throw new Error('firestore_profile_image_invalid');
  }
  return { provider, publicId, assetId, secureUrl, updatedAt };
}

export class FirestoreRestProfileStore implements ProfileStore {
  constructor(
    private readonly env: FirestoreServiceAccount,
    private readonly fetcher: typeof fetch = fetch,
  ) {}

  private async accessToken(): Promise<string> {
    const privateKey = this.env.FIREBASE_SERVICE_ACCOUNT_PRIVATE_KEY.replace(
      /\\n/g,
      '\n',
    );
    const key = await importPKCS8(privateKey, 'RS256');
    const now = Math.floor(Date.now() / 1000);
    const assertion = await new SignJWT({
      scope: 'https://www.googleapis.com/auth/datastore',
    })
      .setProtectedHeader({ alg: 'RS256', typ: 'JWT' })
      .setIssuer(this.env.FIREBASE_SERVICE_ACCOUNT_EMAIL)
      .setAudience('https://oauth2.googleapis.com/token')
      .setIssuedAt(now)
      .setExpirationTime(now + 3600)
      .sign(key);
    const response = await this.fetcher('https://oauth2.googleapis.com/token', {
      method: 'POST',
      headers: { 'content-type': 'application/x-www-form-urlencoded' },
      body: new URLSearchParams({
        grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
        assertion,
      }),
    });
    if (!response.ok) throw new Error('firestore_auth_failed');
    const result = (await response.json()) as { access_token?: unknown };
    if (typeof result.access_token !== 'string' || !result.access_token) {
      throw new Error('firestore_auth_failed');
    }
    return result.access_token;
  }

  private documentUrl(uid: string): string {
    return `https://firestore.googleapis.com/v1/projects/${encodeURIComponent(
      this.env.FIREBASE_PROJECT_ID,
    )}/databases/(default)/documents/user_data/${encodeURIComponent(uid)}`;
  }

  private async read(uid: string): Promise<ProfileDocument | undefined> {
    const token = await this.accessToken();
    const response = await this.fetcher(this.documentUrl(uid), {
      headers: { authorization: `Bearer ${token}` },
    });
    if (response.status === 404) return undefined;
    if (!response.ok) throw new Error('firestore_read_failed');
    const document = (await response.json()) as FirestoreDocument;
    if (!document.updateTime) throw new Error('firestore_missing_update_time');
    return {
      image: parseProfileImage(document.fields ?? {}),
      updateTime: document.updateTime,
    };
  }

  async get(uid: string): Promise<ProfileImage | undefined> {
    return (await this.read(uid))?.image;
  }

  async replace(
    uid: string,
    image: ProfileImage,
  ): Promise<ProfileImage | undefined> {
    const previous = await this.read(uid);
    if (!previous) throw new Error('firestore_profile_missing');
    const token = await this.accessToken();
    const url = preconditionedProfileImageUrl(
      this.documentUrl(uid),
      previous.updateTime,
    );
    const response = await this.fetcher(url, {
      method: 'PATCH',
      headers: {
        authorization: `Bearer ${token}`,
        'content-type': 'application/json',
      },
      body: JSON.stringify({
        fields: {
          profileImage: {
            mapValue: {
              fields: {
                provider: stringField('cloudinary'),
                secureUrl: stringField(image.secureUrl),
                publicId: stringField(image.publicId),
                assetId: stringField(image.assetId),
                updatedAt: { integerValue: String(image.updatedAt) },
              },
            },
          },
        },
      }),
    });
    if (response.status === 409 || response.status === 412) {
      throw new Error('firestore_conflict');
    }
    if (!response.ok) throw new Error('firestore_write_failed');
    return previous.image;
  }

  async clear(uid: string): Promise<ProfileImage | undefined> {
    const previous = await this.read(uid);
    if (!previous?.image) return undefined;
    const token = await this.accessToken();
    const response = await this.fetcher(
      preconditionedProfileImageUrl(this.documentUrl(uid), previous.updateTime),
      {
        method: 'PATCH',
        headers: {
          authorization: `Bearer ${token}`,
          'content-type': 'application/json',
        },
        body: JSON.stringify({ fields: {} }),
      },
    );
    if (response.status === 409 || response.status === 412) {
      throw new Error('firestore_conflict');
    }
    if (!response.ok) throw new Error('firestore_write_failed');
    return previous.image;
  }

  async enqueueCleanup(_uid: string, _image: ProfileImage): Promise<void> {
    throw new Error('cleanup_queue_unavailable');
  }
}
