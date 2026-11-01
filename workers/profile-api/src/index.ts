import { createUploadSignature, type CloudinarySecrets } from './cloudinary';
import {
  DurableProfileImageService,
  DurableRateLimiterAdapter,
  type RateLimiter,
} from './durable-adapters';
import { verifyFirebaseToken, type FirebaseVerifier } from './firebase-auth';
import { LifecycleError, type ProfileImageService } from './lifecycle';
import { ProfileUploadDurableObject } from './durable-upload-store';

export interface Env extends CloudinarySecrets {
  FIREBASE_PROJECT_ID: string;
  ALLOWED_ORIGINS: string;
  FIREBASE_SERVICE_ACCOUNT_EMAIL?: string;
  FIREBASE_SERVICE_ACCOUNT_PRIVATE_KEY?: string;
  PROFILE_UPLOADS?: DurableObjectNamespace;
}

interface AppOptions {
  verifyToken?: FirebaseVerifier;
  now?: () => number;
  lifecycle?: ProfileImageService;
  profileServiceForUser?: (
    uid: string,
    env: Env,
  ) => ProfileImageService | undefined;
  rateLimiterForScope?: (scope: string, env: Env) => RateLimiter | undefined;
}

const json = (
  body: unknown,
  status = 200,
  headers: HeadersInit = {},
): Response =>
  new Response(JSON.stringify(body), {
    status,
    headers: {
      'content-type': 'application/json; charset=utf-8',
      'cache-control': 'no-store',
      ...headers,
    },
  });

function allowedOrigin(request: Request, env: Env): string | undefined {
  const requestOrigin = request.headers.get('origin');
  if (!requestOrigin) return undefined;
  const allowed = env.ALLOWED_ORIGINS.split(',').map((value) => value.trim());
  return allowed.includes(requestOrigin) ? requestOrigin : undefined;
}

function corsHeaders(origin?: string): HeadersInit {
  return origin
    ? {
        'access-control-allow-origin': origin,
        vary: 'Origin',
        'access-control-allow-headers': 'Authorization, Content-Type',
        'access-control-allow-methods': 'POST, DELETE, OPTIONS',
      }
    : {};
}

function bearerToken(request: Request): string | undefined {
  const header = request.headers.get('authorization');
  const match = header?.match(/^Bearer ([A-Za-z0-9._~-]+)$/);
  return match?.[1];
}

function makeRateLimiter(
  options: AppOptions,
  scope: string,
  env: Env,
): RateLimiter | undefined {
  return (
    options.rateLimiterForScope?.(scope, env) ??
    (env.PROFILE_UPLOADS
      ? new DurableRateLimiterAdapter(env.PROFILE_UPLOADS, scope)
      : undefined)
  );
}

function serviceForUser(
  options: AppOptions,
  uid: string,
  env: Env,
): ProfileImageService | undefined {
  return (
    options.profileServiceForUser?.(uid, env) ??
    options.lifecycle ??
    (env.PROFILE_UPLOADS
      ? new DurableProfileImageService(env.PROFILE_UPLOADS, uid)
      : undefined)
  );
}

function isSupported(method: string, path: string): boolean {
  return (
    (method === 'POST' &&
      ['/v1/profile-image/upload-signature', '/v1/profile-image/commit'].includes(
        path,
      )) ||
    (method === 'DELETE' && path === '/v1/profile-image')
  );
}

function rateLimited(retryAfterSeconds: number, headers: HeadersInit): Response {
  return json(
    { error: 'rate_limited' },
    429,
    { ...headers, 'retry-after': String(retryAfterSeconds) },
  );
}

function lifecycleResponse(error: LifecycleError, headers: HeadersInit): Response {
  const status =
    error.code === 'upload_expired'
      ? 410
      : error.code === 'asset_not_found' || error.code === 'asset_invalid'
        ? 422
        : error.code === 'upload_replayed' || error.code === 'profile_conflict'
          ? 409
          : error.code === 'upload_not_found'
            ? 404
            : 503;
  return json({ error: error.code }, status, headers);
}

async function parseCommitBody(request: Request): Promise<string | undefined> {
  const maximumBytes = 4096;
  const contentLength = request.headers.get('content-length');
  if (
    contentLength !== null &&
    (!/^\d+$/.test(contentLength) || Number(contentLength) > maximumBytes)
  ) {
    return undefined;
  }
  const reader = request.body?.getReader();
  if (!reader) return undefined;
  const chunks: Uint8Array[] = [];
  let length = 0;
  while (true) {
    const result = await reader.read();
    if (result.done) break;
    length += result.value.byteLength;
    if (length > maximumBytes) {
      await reader.cancel();
      return undefined;
    }
    chunks.push(result.value);
  }
  const body = new Uint8Array(length);
  let offset = 0;
  for (const chunk of chunks) {
    body.set(chunk, offset);
    offset += chunk.byteLength;
  }
  let value: unknown;
  try {
    value = JSON.parse(new TextDecoder('utf-8', { fatal: true }).decode(body));
  } catch {
    return undefined;
  }
  if (!value || typeof value !== 'object' || Array.isArray(value)) {
    return undefined;
  }
  const uploadId = (value as Record<string, unknown>).uploadId;
  return typeof uploadId === 'string' && /^[0-9a-f-]{36}$/i.test(uploadId)
    ? uploadId
    : undefined;
}

export function createApp(options: AppOptions = {}) {
  const verify = options.verifyToken ?? verifyFirebaseToken;
  const now = options.now ?? Date.now;
  return {
    async fetch(request: Request, env: Env): Promise<Response> {
      const path = new URL(request.url).pathname;
      const requestOrigin = allowedOrigin(request, env);
      if (request.headers.has('origin') && !requestOrigin) {
        return json({ error: 'origin_not_allowed' }, 403);
      }
      const headers = corsHeaders(requestOrigin);
      if (request.method === 'OPTIONS') {
        return new Response(null, { status: 204, headers });
      }
      if (request.method === 'GET' && path === '/health') {
        return json(
          {
            service: 'greenplan-profile-api',
            status: 'ok',
            version: '1.0.0',
          },
          200,
          headers,
        );
      }
      if (!isSupported(request.method, path)) {
        return json({ error: 'not_found' }, 404, headers);
      }
      if (!/^[a-z0-9-]{6,30}$/.test(env.FIREBASE_PROJECT_ID)) {
        return json({ error: 'service_unavailable' }, 503, headers);
      }

      // Cloudflare supplies this header at the edge; never trust a substitute
      // client header. Local Wrangler requests omit it and still run auth/user limits.
      const requestHost = new URL(request.url).hostname;
      const isLocalLoopback = requestHost === '127.0.0.1' || requestHost === 'localhost';
      const clientIp = request.headers.get('cf-connecting-ip');
      const isCloudflareEdge = Boolean(
        (request as Request & { cf?: unknown }).cf,
      );
      if (isCloudflareEdge && !isLocalLoopback) {
        if (!clientIp) {
          return json({ error: 'service_unavailable' }, 503, headers);
        }
        if (clientIp.length > 64) {
          return json({ error: 'invalid_request' }, 400, headers);
        }
        const edgeLimiter = makeRateLimiter(options, `ip:${clientIp}`, env);
        if (!edgeLimiter) {
          return json({ error: 'service_unavailable' }, 503, headers);
        }
        try {
          const edgeDecision = await edgeLimiter.consume('unauthenticated', now(), 120);
          if (!edgeDecision.allowed) {
            return rateLimited(edgeDecision.retryAfterSeconds, headers);
          }
        } catch {
          return json({ error: 'service_unavailable' }, 503, headers);
        }
      }

      const rawToken = bearerToken(request);
      if (!rawToken) return json({ error: 'unauthenticated' }, 401, headers);
      let user;
      try {
        user = await verify(rawToken, env.FIREBASE_PROJECT_ID);
      } catch {
        return json({ error: 'unauthenticated' }, 401, headers);
      }

      const operation = path.endsWith('upload-signature')
        ? 'upload-signature'
        : path.endsWith('commit')
          ? 'commit'
          : 'remove';
      const maximum =
        operation === 'commit' ? 20 : operation === 'remove' ? 10 : 10;
      const userLimiter = makeRateLimiter(
        options,
        `user:${user.uid}`,
        env,
      );
      if (!userLimiter) {
        return json({ error: 'service_unavailable' }, 503, headers);
      }
      let userDecision;
      try {
        userDecision = await userLimiter.consume(operation, now(), maximum);
      } catch {
        return json({ error: 'service_unavailable' }, 503, headers);
      }
      if (!userDecision.allowed) {
        return rateLimited(userDecision.retryAfterSeconds, headers);
      }

      if (
        request.method === 'POST' &&
        request.headers.has('content-type') &&
        !request.headers
          .get('content-type')!
          .toLowerCase()
          .startsWith('application/json')
      ) {
        return json({ error: 'invalid_request' }, 400, headers);
      }

      const service = serviceForUser(options, user.uid, env);
      if (!service) return json({ error: 'service_unavailable' }, 503, headers);

      if (operation === 'upload-signature') {
        if (
          !env.CLOUDINARY_CLOUD_NAME ||
          !env.CLOUDINARY_API_KEY ||
          !env.CLOUDINARY_API_SECRET
        ) {
          return json({ error: 'service_unavailable' }, 503, headers);
        }
        try {
          const uploadId = crypto.randomUUID();
          const session = await service.authorize(user.uid, uploadId);
          const signature = await createUploadSignature(
            env,
            user.uid,
            Math.floor(now() / 1000),
            uploadId,
          );
          return json(
            {
              ...signature,
              uploadId: session.id,
              expiresAt: session.expiresAt,
            },
            200,
            headers,
          );
        } catch {
          return json({ error: 'service_unavailable' }, 503, headers);
        }
      }

      if (operation === 'commit') {
        if (!request.headers.get('content-type')?.toLowerCase().startsWith('application/json')) {
          return json({ error: 'invalid_request' }, 400, headers);
        }
        const uploadId = await parseCommitBody(request);
        if (!uploadId) return json({ error: 'invalid_request' }, 400, headers);
        try {
          const profileImage = await service.commit(user.uid, uploadId);
          return json({ profileImage }, 200, headers);
        } catch (error) {
          if (error instanceof LifecycleError) {
            return lifecycleResponse(error, headers);
          }
          return json({ error: 'service_unavailable' }, 503, headers);
        }
      }

      try {
        await service.remove(user.uid);
        return new Response(null, { status: 204, headers });
      } catch (error) {
        if (error instanceof LifecycleError) {
          return lifecycleResponse(error, headers);
        }
        return json({ error: 'service_unavailable' }, 503, headers);
      }
    },
  };
}

export default createApp();
export { ProfileUploadDurableObject } from './durable-upload-store';
