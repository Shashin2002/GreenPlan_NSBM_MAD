import {
  isActiveImage,
  isValidAsset,
  type CleanupRepository,
  type CloudinaryGateway,
  type ProfileImage,
  type ProfileStore,
} from './lifecycle';

function failureCategory(error: unknown): string {
  const message = error instanceof Error ? error.message : '';
  return /^[a-z0-9_]{1,60}$/.test(message) ? message : 'cleanup_failed';
}

export class ProfileImageCleanupExecutor {
  constructor(
    private readonly queue: CleanupRepository,
    private readonly profiles: ProfileStore,
    private readonly cloudinary: CloudinaryGateway,
    private readonly now: () => number,
  ) {}

  async run(limit = 20): Promise<void> {
    const now = this.now();
    const jobs = await this.queue.claimDueCleanup(now, limit);
    for (const job of jobs) {
      try {
        const current = await this.profiles.get(job.uid);
        if (isActiveImage(current, job.image)) {
          await this.queue.protectCleanup(job.id);
          continue;
        }
        await this.cloudinary.destroy({
          assetId: job.image.assetId,
          publicId: job.image.publicId,
        });
        await this.queue.completeCleanup(job.id);
      } catch (error) {
        await this.queue.retryCleanup(job.id, this.now(), failureCategory(error));
      }
    }

    const expired = await this.queue.claimExpiredUploads(this.now(), limit);
    for (const session of expired) {
      try {
        const asset = await this.cloudinary.getAsset(session.publicId);
        if (!asset) {
          await this.queue.completeExpiredUpload(session.id);
          continue;
        }
        if (asset.publicId !== session.publicId) {
          throw new Error('asset_metadata_invalid');
        }
        const image: ProfileImage = {
          provider: 'cloudinary',
          secureUrl: asset.secureUrl,
          publicId: asset.publicId,
          assetId: asset.assetId,
          updatedAt: this.now(),
        };
        const current = await this.profiles.get(session.uid);
        if (isActiveImage(current, image)) {
          await this.queue.completeExpiredUpload(session.id, asset.assetId);
          continue;
        }
        if (!isValidAsset(asset)) {
          await this.cloudinary.destroy({
            assetId: asset.assetId,
            publicId: asset.publicId,
          });
          await this.queue.completeExpiredUpload(session.id);
          continue;
        }
        await this.queue.enqueueCleanup(session.uid, image);
        await this.queue.completeExpiredUpload(session.id);
      } catch (error) {
        await this.queue.retryExpiredUpload(
          session.id,
          this.now(),
          failureCategory(error),
        );
      }
    }
  }

  async nextAlarmAt(): Promise<number | undefined> {
    return this.queue.nextCleanupAt();
  }
}
