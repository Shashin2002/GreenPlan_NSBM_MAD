import { describe, expect, it } from 'vitest';
import {
  ProfileUploadDurableObject,
  SqliteProfileUploadStore,
  type DurableProfileEnv,
} from '../src/durable-upload-store';
import {
  MemoryLifecycleStore,
  type CloudinaryAsset,
  type CloudinaryGateway,
  type ProfileImage,
} from '../src/lifecycle';

interface SqliteStatement {
  all(...values: unknown[]): Record<string, unknown>[];
  run(...values: unknown[]): unknown;
}

interface SqliteDatabase {
  exec(query: string): void;
  prepare(query: string): SqliteStatement;
}

interface NodeRuntime {
  process: {
    getBuiltinModule(name: string): unknown;
  };
}

const runtime = globalThis as unknown as NodeRuntime;
const sqlite = runtime.process.getBuiltinModule('node:sqlite') as {
  DatabaseSync: new (path: string) => SqliteDatabase;
};

function durableState(): {
  state: DurableObjectState;
  query: <T extends Record<string, unknown>>(
    sql: string,
    ...params: unknown[]
  ) => T[];
} {
  const database = new sqlite.DatabaseSync(':memory:');
  let alarm: number | undefined;
  const state = {
    storage: {
      sql: {
        exec<T extends Record<string, SqlStorageValue>>(
          query: string,
          ...params: unknown[]
        ): Iterable<T> {
          const statement = database.prepare(query);
          if (/^\s*(SELECT|PRAGMA)\b/i.test(query)) {
            return statement.all(...params) as T[];
          }
          statement.run(...params);
          return [];
        },
      },
      async setAlarm(time: number) {
        alarm = time;
      },
      async getAlarm() {
        return alarm ?? null;
      },
      async deleteAlarm() {
        alarm = undefined;
      },
    },
    async blockConcurrencyWhile<T>(callback: () => Promise<T>): Promise<T> {
      return callback();
    },
  };
  return {
    state: state as unknown as DurableObjectState,
    query: <T extends Record<string, unknown>>(
      sql: string,
      ...params: unknown[]
    ): T[] => {
      const statement = database.prepare(sql);
      if (/^\s*(SELECT|PRAGMA)\b/i.test(sql)) {
        return statement.all(...params) as T[];
      }
      statement.run(...params);
      return [];
    },
  };
}

function setup() {
  const durable = durableState();
  const profiles = new MemoryLifecycleStore();
  const assets = new Map<string, CloudinaryAsset>();
  let clock = Date.now();
  let failures = 0;
  const cloud: CloudinaryGateway = {
    getAsset: async (publicId) => assets.get(publicId),
    destroy: async ({ assetId }) => {
      if (failures > 0) {
        failures--;
        throw new Error('cloudinary_delete_failed');
      }
      const target = [...assets.values()].find(
        (asset) => asset.assetId === assetId,
      );
      if (target) assets.delete(target.publicId);
    },
  };
  const env: DurableProfileEnv = {
    FIREBASE_PROJECT_ID: 'test-project',
    CLOUDINARY_CLOUD_NAME: 'test-cloud',
    CLOUDINARY_API_KEY: 'test-key',
    CLOUDINARY_API_SECRET: 'test-secret',
  };
  const createObject = () =>
    new ProfileUploadDurableObject(durable.state, env, {
      profiles,
      cloudinary: cloud,
      now: () => clock,
    });
  return {
    ...durable,
    profiles,
    assets,
    cloud,
    createObject,
    get now() {
      return clock;
    },
    advance(milliseconds: number) {
      clock += milliseconds;
    },
    failNextDelete() {
      failures++;
    },
  };
}

function asset(id: string): CloudinaryAsset {
  return {
    publicId: `profile/${id}`,
    assetId: `asset-${id}`,
    secureUrl: `https://res.cloudinary.com/test/${id}`,
    resourceType: 'image',
    format: 'png',
    bytes: 42,
    assetFolder: 'greenplan/profile_images',
  };
}

async function savePhoto(
  object: ProfileUploadDurableObject,
  assets: Map<string, CloudinaryAsset>,
  id: string,
): Promise<ProfileImage> {
  const session = await object.authorizeUser(
    'user-a',
    `${id.slice(0, 8)}-${id.slice(8, 12)}-4${id.slice(13, 16)}-8${id.slice(17, 20)}-${id.slice(20, 32)}`,
  );
  const image = asset(session.id);
  assets.set(session.publicId, image);
  return object.commitUser('user-a', session.id);
}

describe('Durable Object profile lifecycle and alarms', () => {
  it('shares per-operation rate limits across Durable Object service instances', async () => {
    const state = setup();
    const first = new SqliteProfileUploadStore(state.state);
    const second = new SqliteProfileUploadStore(state.state);

    expect(await first.allow('upload-signature', state.now, 1)).toEqual({
      allowed: true,
      retryAfterSeconds: 0,
    });
    expect(await second.allow('upload-signature', state.now + 1, 1)).toEqual({
      allowed: false,
      retryAfterSeconds: 60,
    });
    expect(
      await second.allow('commit', state.now + 1, 1),
    ).toMatchObject({ allowed: true });
  });

  it('binds profile operations to the first authenticated account owner', async () => {
    const state = setup();
    const object = state.createObject();
    await object.authorizeUser(
      'user-a',
      '88888888-8888-4888-8888-888888888888',
    );
    await expect(
      object.authorizeUser('user-b', '99999999-9999-4999-8999-999999999999'),
    ).rejects.toThrow('profile_owner_mismatch');
  });

  it('executes cleanup through the real alarm handler after profile removal', async () => {
    const state = setup();
    const object = state.createObject();
    const saved = await savePhoto(object, state.assets, '11111111111141118111111111111111');

    await object.removeUser('user-a');
    state.advance(2_000);
    await object.alarm();

    expect(await state.profiles.get('user-a')).toBeUndefined();
    expect(state.assets.size).toBe(0);
    expect(
      state.query('SELECT job_id FROM cleanup_jobs'),
    ).toHaveLength(0);
    expect(saved.assetId).toBe('asset-11111111-1111-4111-8111-111111111111');
  });

  it('protects an asset while it remains active in Firestore state', async () => {
    const state = setup();
    const object = state.createObject();
    const saved = await savePhoto(object, state.assets, '22222222222242228222222222222222');
    await new SqliteProfileUploadStore(state.state).enqueueCleanup(
      'user-a',
      saved,
    );
    state.advance(2_000);

    await object.alarm();

    expect(state.assets.has(saved.publicId)).toBe(true);
    expect(
      state.query<{ status: string }>(
        'SELECT status FROM cleanup_jobs WHERE job_id = ?',
        saved.assetId,
      )[0].status,
    ).toBe('protected');
  });

  it('persists deletion retries and recovers claimed jobs after restart', async () => {
    const state = setup();
    let object = state.createObject();
    const saved = await savePhoto(object, state.assets, '33333333333343338333333333333333');
    await object.removeUser('user-a');
    state.advance(2_000);
    state.failNextDelete();

    await object.alarm();

    expect(
      state.query<{ status: string; attempts: number }>(
        'SELECT status, attempts FROM cleanup_jobs WHERE job_id = ?',
        saved.assetId,
      )[0],
    ).toMatchObject({ status: 'pending', attempts: 1 });
    state.query(
      'UPDATE cleanup_jobs SET next_retry_at = ? WHERE job_id = ?',
      state.now - 1,
      saved.assetId,
    );

    object = state.createObject();
    const queue = new SqliteProfileUploadStore(state.state);
    await queue.claimDueCleanup(state.now, 1);
    state.advance(2 * 60_000 + 1);
    object = state.createObject();
    await object.alarm();

    expect(state.assets.size).toBe(0);
    expect(
      state.query('SELECT job_id FROM cleanup_jobs'),
    ).toHaveLength(0);
  });

  it('reconciles an expired upload that never reached commit', async () => {
    const state = setup();
    const object = state.createObject();
    const session = await object.authorizeUser(
      'user-a',
      '44444444-4444-4444-8444-444444444444',
    );
    state.assets.set(session.publicId, asset(session.id));
    state.advance(10 * 60_000 + 1);

    await object.alarm();
    await object.alarm();

    expect(state.assets.size).toBe(0);
    expect(
      state.query('SELECT id FROM uploads WHERE state = ?', 'pending'),
    ).toHaveLength(0);
  });

  it('deletes invalid expired uploads and retries after a failed delete', async () => {
    const state = setup();
    let object = state.createObject();
    const session = await object.authorizeUser(
      'user-a',
      '55555555-5555-4555-8555-555555555555',
    );
    state.assets.set(session.publicId, {
      ...asset(session.id),
      format: 'gif',
      bytes: 6 * 1024 * 1024,
    });
    state.advance(10 * 60_000 + 1);
    state.failNextDelete();

    await object.alarm();

    expect(
      state.query<{ reconcile_attempts: number }>(
        'SELECT reconcile_attempts FROM uploads WHERE id = ?',
        session.id,
      )[0].reconcile_attempts,
    ).toBe(1);
    state.query(
      'UPDATE uploads SET reconcile_after = ? WHERE id = ?',
      state.now - 1,
      session.id,
    );
    object = state.createObject();
    await object.alarm();

    expect(state.assets.size).toBe(0);
    expect(
      state.query('SELECT id FROM uploads WHERE id = ?', session.id),
    ).toHaveLength(0);
  });

  it('does not delete an expired upload that the authoritative profile uses', async () => {
    const state = setup();
    const object = state.createObject();
    const session = await object.authorizeUser(
      'user-a',
      '66666666-6666-4666-8666-666666666666',
    );
    const active = {
      ...asset(session.id),
      format: 'gif',
      bytes: 6 * 1024 * 1024,
    };
    state.assets.set(session.publicId, active);
    state.profiles.profiles.set('user-a', {
      provider: 'cloudinary',
      secureUrl: active.secureUrl,
      publicId: active.publicId,
      assetId: active.assetId,
      updatedAt: state.now,
    });
    state.advance(10 * 60_000 + 1);

    await object.alarm();

    expect(state.assets.has(session.publicId)).toBe(true);
    expect(
      state.query<{ state: string; asset_id: string }>(
        'SELECT state, asset_id FROM uploads WHERE id = ?',
        session.id,
      )[0],
    ).toMatchObject({ state: 'committed', asset_id: active.assetId });
  });
});
