import type { RateLimitDecision } from './durable-upload-store';
import type {
  ProfileImage,
  ProfileImageService,
  UploadSession,
} from './lifecycle';

export interface RateLimiter {
  consume(
    operation: string,
    now: number,
    maximum: number,
  ): Promise<RateLimitDecision>;
}

interface RateLimitStub {
  allow(
    operation: string,
    now: number,
    maximum: number,
  ): Promise<RateLimitDecision>;
}

export class DurableRateLimiterAdapter implements RateLimiter {
  private readonly stub: RateLimitStub;

  constructor(namespace: DurableObjectNamespace, key: string) {
    const id = namespace.idFromName(`rate:${key}`);
    this.stub = namespace.get(id) as unknown as RateLimitStub;
  }

  consume(
    operation: string,
    now: number,
    maximum: number,
  ): Promise<RateLimitDecision> {
    return this.stub.allow(operation, now, maximum);
  }
}

interface ProfileImageStub {
  authorizeUser(uid: string, id: string): Promise<UploadSession>;
  commitUser(uid: string, uploadId: string): Promise<ProfileImage>;
  removeUser(uid: string): Promise<void>;
}

export class DurableProfileImageService implements ProfileImageService {
  private readonly stub: ProfileImageStub;

  constructor(
    namespace: DurableObjectNamespace,
    private readonly uid: string,
  ) {
    const id = namespace.idFromName(`profile:${uid}`);
    this.stub = namespace.get(id) as unknown as ProfileImageStub;
  }

  authorize(_uid: string, id: string): Promise<UploadSession> {
    return this.stub.authorizeUser(this.uid, id);
  }

  commit(_uid: string, uploadId: string): Promise<ProfileImage> {
    return this.stub.commitUser(this.uid, uploadId);
  }

  remove(_uid: string): Promise<void> {
    return this.stub.removeUser(this.uid);
  }
}
