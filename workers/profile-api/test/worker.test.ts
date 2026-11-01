import { beforeAll, describe, expect, it } from 'vitest';
import { generateKeyPair, SignJWT } from 'jose';
import { cloudinarySha1 } from '../src/cloudinary';
import { createFirebaseVerifierForKey } from '../src/firebase-auth';
import type { RateLimiter } from '../src/durable-adapters';
import { createApp, type Env } from '../src/index';
import { MemoryLifecycleStore, ProfileImageLifecycle } from '../src/lifecycle';

const env: Env = {
  FIREBASE_PROJECT_ID: 'greenplan-test-project',
  ALLOWED_ORIGINS: 'https://greenplan.example,https://app.greenplan.example',
  CLOUDINARY_CLOUD_NAME: 'test-cloud',
  CLOUDINARY_API_KEY: 'test-key',
  CLOUDINARY_API_SECRET: 'test-secret',
};

let privateKey: CryptoKey;
let publicKey: CryptoKey;
const clock = Math.floor(Date.now() / 1000);

class SharedTestLimiter implements RateLimiter {
  private readonly counters = new Map<
    string,
    { windowStart: number; count: number }
  >();

  async consume(
    operation: string,
    now: number,
    maximum: number,
  ): Promise<{ allowed: boolean; retryAfterSeconds: number }> {
    const counter = this.counters.get(operation);
    if (!counter || now - counter.windowStart >= 60_000) {
      this.counters.set(operation, { windowStart: now, count: 1 });
      return { allowed: true, retryAfterSeconds: 0 };
    }
    if (counter.count >= maximum) {
      return {
        allowed: false,
        retryAfterSeconds: Math.max(
          1,
          Math.ceil((counter.windowStart + 60_000 - now) / 1000),
        ),
      };
    }
    counter.count++;
    return { allowed: true, retryAfterSeconds: 0 };
  }
}

function limiterFactory() {
  const limiters = new Map<string, SharedTestLimiter>();
  return (scope: string): RateLimiter => {
    let limiter = limiters.get(scope);
    if (!limiter) {
      limiter = new SharedTestLimiter();
      limiters.set(scope, limiter);
    }
    return limiter;
  };
}

function application(
  rateLimiterForScope: (scope: string) => RateLimiter = limiterFactory(),
) {
  const store = new MemoryLifecycleStore();
  const cloud = { getAsset: async () => undefined, destroy: async () => {} };
  return createApp({
    verifyToken: createFirebaseVerifierForKey(publicKey),
    now: () => clock * 1000,
    lifecycle: new ProfileImageLifecycle(
      store,
      store,
      cloud,
      () => clock * 1000,
    ),
    rateLimiterForScope: (scope) => rateLimiterForScope(scope),
  });
}

async function token(
  uid = 'user-a',
  project = env.FIREBASE_PROJECT_ID,
): Promise<string> {
  return new SignJWT()
    .setProtectedHeader({ alg: 'RS256', kid: 'test-key' })
    .setSubject(uid)
    .setAudience(project)
    .setIssuer(`https://securetoken.google.com/${project}`)
    .setIssuedAt(clock - 60)
    .setExpirationTime(clock + 600)
    .sign(privateKey);
}

function request(path: string, init: RequestInit = {}): Request {
  const headers = new Headers(init.headers);
  if (!headers.has('cf-connecting-ip')) {
    headers.set('cf-connecting-ip', '192.0.2.10');
  }
  return new Request(`https://worker.test${path}`, { ...init, headers });
}

describe('profile worker', () => {
  beforeAll(async () => {
    const pair = await generateKeyPair('RS256');
    privateKey = pair.privateKey;
    publicKey = pair.publicKey;
  });

  it('serves public health without configuration disclosure', async () => {
    const response = await application().fetch(request('/health'), env);
    expect(response.status).toBe(200);
    expect(await response.json()).toEqual({
      service: 'greenplan-profile-api',
      status: 'ok',
      version: '1.0.0',
    });
  });

  it('rejects missing, malformed, expired, and wrong-project tokens', async () => {
    const app = application();
    expect(
      (
        await app.fetch(
          request('/v1/profile-image/upload-signature', { method: 'POST' }),
          env,
        )
      ).status,
    ).toBe(401);
    expect(
      (
        await app.fetch(
          request('/v1/profile-image/upload-signature', {
            method: 'POST',
            headers: { authorization: 'Bearer malformed' },
          }),
          env,
        )
      ).status,
    ).toBe(401);

    const expired = await new SignJWT()
      .setProtectedHeader({ alg: 'RS256' })
      .setSubject('user-a')
      .setAudience(env.FIREBASE_PROJECT_ID)
      .setIssuer(`https://securetoken.google.com/${env.FIREBASE_PROJECT_ID}`)
      .setIssuedAt(clock - 2000)
      .setExpirationTime(clock - 1000)
      .sign(privateKey);
    const wrongProject = await token('user-a', 'other-project');
    for (const value of [expired, wrongProject]) {
      const response = await app.fetch(
        request('/v1/profile-image/upload-signature', {
          method: 'POST',
          headers: { authorization: `Bearer ${value}` },
        }),
        env,
      );
      expect(response.status).toBe(401);
    }
  });

  it('signs only server-controlled upload parameters', async () => {
    const response = await application().fetch(
      request('/v1/profile-image/upload-signature', {
        method: 'POST',
        headers: {
          authorization: `Bearer ${await token()}`,
          'content-type': 'application/json',
        },
        body: JSON.stringify({
          public_id: 'attacker-value',
          folder: 'elsewhere',
        }),
      }),
      env,
    );
    expect(response.status).toBe(200);
    const body = (await response.json()) as Record<string, unknown>;
    expect(body.publicId).toMatch(/^profile\//);
    expect(body.assetFolder).toBe('greenplan/profile_images');
    expect(body.allowedFormats).toEqual(['jpg', 'png', 'webp']);
    const canonical =
      `asset_folder=greenplan/profile_images&public_id=${body.publicId}` +
      `&timestamp=${clock}&upload_preset=greenplan_profile`;
    expect(body.signature).toBe(
      await cloudinarySha1(canonical + env.CLOUDINARY_API_SECRET),
    );
  });

  it('assigns independent upload sessions to authenticated users', async () => {
    const app = application();
    const userA = await app.fetch(
      request('/v1/profile-image/upload-signature', {
        method: 'POST',
        headers: { authorization: `Bearer ${await token('user-a')}` },
      }),
      env,
    );
    const userB = await app.fetch(
      request('/v1/profile-image/upload-signature', {
        method: 'POST',
        headers: { authorization: `Bearer ${await token('user-b')}` },
      }),
      env,
    );
    expect(userA.status).toBe(200);
    expect(userB.status).toBe(200);
    expect(
      (await userA.json() as { publicId: string }).publicId,
    ).not.toBe((await userB.json() as { publicId: string }).publicId);
  });

  it('rejects invalid requests, origins, and missing rate-limit bindings', async () => {
    const app = application();
    const auth = { authorization: `Bearer ${await token()}` };
    expect(
      (
        await app.fetch(
          request('/v1/profile-image/upload-signature', {
            method: 'POST',
            headers: { ...auth, 'content-type': 'text/plain' },
          }),
          env,
        )
      ).status,
    ).toBe(400);
    expect(
      (
        await app.fetch(
          request('/health', { headers: { origin: 'https://evil.example' } }),
          env,
        )
      ).status,
    ).toBe(403);
    const preflight = await app.fetch(
      request('/v1/profile-image/upload-signature', {
        method: 'OPTIONS',
        headers: { origin: 'https://greenplan.example' },
      }),
      env,
    );
    expect(preflight.status).toBe(204);
    const response = await createApp({
      verifyToken: async () => ({ uid: 'user-a', claims: {} }),
      rateLimiterForScope: () => ({
        consume: async () => ({ allowed: true, retryAfterSeconds: 0 }),
      }),
      lifecycle: {
        authorize: async () => {
          throw new Error('unused');
        },
        commit: async () => {
          throw new Error('unused');
        },
        remove: async () => {},
      },
    }).fetch(
      request('/v1/profile-image/commit', {
        method: 'POST',
        headers: {
          'content-type': 'application/json',
          ...auth,
        },
        body: JSON.stringify({ uploadId: 'x'.repeat(5000) }),
      }),
      env,
    );
    expect(response.status).toBe(400);
    expect(await response.json()).toEqual({ error: 'invalid_request' });
    expect(preflight.headers.get('access-control-allow-origin')).toBe(
      'https://greenplan.example',
    );

    const unconfigured = createApp({
      verifyToken: createFirebaseVerifierForKey(publicKey),
    });
    const unavailable = await unconfigured.fetch(
      request('/v1/profile-image/upload-signature', {
        method: 'POST',
        headers: auth,
      }),
      env,
    );
    expect(unavailable.status).toBe(503);
  });

  it('returns HTTP 429 with Retry-After for shared per-user limits', async () => {
    const app = application((scope) => ({
      consume: async () =>
        scope === 'user:user-a'
          ? { allowed: false, retryAfterSeconds: 37 }
          : { allowed: true, retryAfterSeconds: 0 },
    }));
    const response = await app.fetch(
      request('/v1/profile-image/upload-signature', {
        method: 'POST',
        headers: { authorization: `Bearer ${await token()}` },
      }),
      env,
    );
    expect(response.status).toBe(429);
    expect(response.headers.get('retry-after')).toBe('37');
    expect(await response.json()).toEqual({ error: 'rate_limited' });
  });

  it('shares per-user rate limits across separate Worker app instances', async () => {
    const getLimiter = limiterFactory();
    const first = application(getLimiter);
    const second = application(getLimiter);
    const auth = { authorization: `Bearer ${await token()}` };
    const responses = [];
    for (let index = 0; index < 11; index++) {
      const app = index % 2 === 0 ? first : second;
      responses.push(
        await app.fetch(
          request('/v1/profile-image/upload-signature', {
            method: 'POST',
            headers: auth,
          }),
          env,
        ),
      );
    }
    expect(responses.slice(0, 10).every((response) => response.status === 200))
      .toBe(true);
    expect(responses[10].status).toBe(429);
  });

  it('keeps auth and per-user limits when Wrangler loopback omits the edge address', async () => {
    const limiterScopes: string[] = [];
    const app = application((scope) => {
      limiterScopes.push(scope);
      return {
        consume: async () => ({ allowed: true, retryAfterSeconds: 0 }),
      };
    });
    const url = 'http://127.0.0.1:8787/v1/profile-image/upload-signature';
    const unauthenticated = await app.fetch(
      new Request(url, { method: 'POST' }),
      env,
    );
    expect(unauthenticated.status).toBe(401);
    expect(limiterScopes).toEqual([]);

    const response = await app.fetch(
      new Request(url, {
        method: 'POST',
        headers: { authorization: `Bearer ${await token()}` },
      }),
      env,
    );
    expect(response.status).toBe(200);
    expect(limiterScopes).toEqual(['user:user-a']);
  });

  it('fails closed at the Cloudflare edge without its trusted client address', async () => {
    const limiterScopes: string[] = [];
    const app = application((scope) => {
      limiterScopes.push(scope);
      return {
        consume: async () => ({ allowed: true, retryAfterSeconds: 0 }),
      };
    });
    const edgeRequest = new Request(
      'https://worker.test/v1/profile-image/upload-signature',
      {
        method: 'POST',
        headers: { authorization: `Bearer ${await token()}` },
      },
    );
    Object.defineProperty(edgeRequest, 'cf', { value: {} });

    const response = await app.fetch(edgeRequest, env);

    expect(response.status).toBe(503);
    expect(await response.json()).toEqual({ error: 'service_unavailable' });
    expect(limiterScopes).toEqual([]);
  });

  it('applies edge and per-user limits to Cloudflare requests', async () => {
    const limiterScopes: string[] = [];
    const app = application((scope) => {
      limiterScopes.push(scope);
      return {
        consume: async () => ({ allowed: true, retryAfterSeconds: 0 }),
      };
    });
    const edgeRequest = new Request(
      'https://worker.test/v1/profile-image/upload-signature',
      {
        method: 'POST',
        headers: {
          authorization: `Bearer ${await token()}`,
          'cf-connecting-ip': '192.0.2.10',
        },
      },
    );
    Object.defineProperty(edgeRequest, 'cf', { value: {} });

    const response = await app.fetch(edgeRequest, env);

    expect(response.status).toBe(200);
    expect(limiterScopes).toEqual(['ip:192.0.2.10', 'user:user-a']);
  });
});
