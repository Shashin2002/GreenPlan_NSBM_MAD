import type { CleanupRepository, ProfileImage, ProfileStore } from './lifecycle';

export class CleanupProfileStore implements ProfileStore {
  constructor(
    private readonly profiles: ProfileStore,
    private readonly queue: CleanupRepository,
  ) {}

  get(uid: string): Promise<ProfileImage | undefined> {
    return this.profiles.get(uid);
  }

  replace(uid: string, image: ProfileImage): Promise<ProfileImage | undefined> {
    return this.profiles.replace(uid, image);
  }

  clear(uid: string): Promise<ProfileImage | undefined> {
    return this.profiles.clear(uid);
  }

  enqueueCleanup(uid: string, image: ProfileImage): Promise<void> {
    return this.queue.enqueueCleanup(uid, image);
  }
}
