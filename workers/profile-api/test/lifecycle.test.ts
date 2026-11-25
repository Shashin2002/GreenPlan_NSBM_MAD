import { describe, expect, it } from 'vitest';
import {
  MemoryLifecycleStore,
  ProfileImageLifecycle,
  type CloudinaryAsset,
  type CloudinaryGateway,
} from '../src/lifecycle';

const now = () => 1_700_000_000_000;

function asset(id: string, overrides: Partial<CloudinaryAsset> = {}): CloudinaryAsset {
  return {
    publicId: `profile/${id}`,
    assetId: `asset-${id}`,
    secureUrl: `https://res.cloudinary.com/test/${id}`,
    resourceType: 'image',
    format: 'jpg',
    bytes: 100,
    assetFolder: 'greenplan/profile_images',
    ...overrides,
  };
}

function setup() {
  const store = new MemoryLifecycleStore();
  const assets = new Map<string, CloudinaryAsset>();
  const cloud: CloudinaryGateway = {
    getAsset: async (id) => assets.get(id),
    destroy: async (image) => {
      const current = [...assets.values()].find(
        (candidate) => candidate.assetId === image.assetId,
      );
      if (!current) return;
      assets.delete(current.publicId);
    },
  };
  return {
    store,
    assets,
    cloud,
    life: new ProfileImageLifecycle(store, store, cloud, now),
  };
}

describe('profile image lifecycle', () => {
  it('commits verified metadata and is idempotent', async () => {
    const state = setup();
    const session = await state.life.authorize(
      'user-a',
      '11111111-1111-4111-8111-111111111111',
    );
    state.assets.set(session.publicId, asset(session.id));

    expect((await state.life.commit('user-a', session.id)).assetId).toBe(
      `asset-${session.id}`,
    );
    expect((await state.life.commit('user-a', session.id)).assetId).toBe(
      `asset-${session.id}`,
    );
  });

  it('prevents cross-user session access and rejects invalid assets', async () => {
    const state = setup();
    const session = await state.life.authorize(
      'user-a',
      '22222222-2222-4222-8222-222222222222',
    );

    await expect(state.life.commit('user-b', session.id)).rejects.toMatchObject({
      code: 'upload_not_found',
    });
    await expect(state.life.commit('user-a', session.id)).rejects.toMatchObject({
      code: 'asset_not_found',
    });

    state.assets.set(
      session.publicId,
      asset(session.id, { format: 'gif' }),
    );
    await expect(state.life.commit('user-a', session.id)).rejects.toMatchObject({
      code: 'asset_invalid',
    });
    state.assets.set(
      session.publicId,
      asset(session.id, { bytes: 6 * 1024 * 1024 }),
    );
    await expect(state.life.commit('user-a', session.id)).rejects.toMatchObject({
      code: 'asset_invalid',
    });
  });

  it('queues the previous image before replacing its Firestore reference', async () => {
    const state = setup();
    const first = await state.life.authorize(
      'user-a',
      '33333333-3333-4333-8333-333333333333',
    );
    state.assets.set(first.publicId, asset(first.id));
    await state.life.commit('user-a', first.id);

    const second = await state.life.authorize(
      'user-a',
      '44444444-4444-4444-8444-444444444444',
    );
    state.assets.set(second.publicId, asset(second.id));
    await state.life.commit('user-a', second.id);

    expect((await state.store.get('user-a'))?.assetId).toBe(
      `asset-${second.id}`,
    );
    expect(state.store.cleanup).toHaveLength(1);
    expect(state.store.cleanup[0].image.assetId).toBe(`asset-${first.id}`);
  });

  it('preserves active profile and protects queued assets during removal', async () => {
    const state = setup();
    const session = await state.life.authorize(
      'user-a',
      '55555555-5555-4555-8555-555555555555',
    );
    state.assets.set(session.publicId, asset(session.id));
    await state.life.commit('user-a', session.id);

    await state.life.remove('user-b');
    expect(await state.store.get('user-a')).toBeDefined();
    await state.life.remove('user-a');
    await state.life.remove('user-a');
    expect(await state.store.get('user-a')).toBeUndefined();
    expect(state.store.cleanup).toHaveLength(1);
  });

  it('keeps queued cleanup when Firestore rejects replacement', async () => {
    const state = setup();
    const first = await state.life.authorize(
      'user-a',
      '66666666-6666-4666-8666-666666666666',
    );
    state.assets.set(first.publicId, asset(first.id));
    await state.life.commit('user-a', first.id);

    const next = await state.life.authorize(
      'user-a',
      '77777777-7777-4777-8777-777777777777',
    );
    state.assets.set(next.publicId, asset(next.id));
    state.store.replace = async () => {
      throw new Error('firestore_conflict');
    };
    await expect(state.life.commit('user-a', next.id)).rejects.toMatchObject({
      code: 'profile_conflict',
    });
    expect((await state.store.get('user-a'))?.assetId).toBe(
      `asset-${first.id}`,
    );
    expect(state.store.cleanup).toHaveLength(1);
  });
});
