import { describe, expect, it } from 'vitest';
import { exportPKCS8, generateKeyPair } from 'jose';
import {
  FirestoreRestProfileStore,
  preconditionedProfileImageUrl,
} from '../src/firestore-store';

const updateTime = '2026-10-30T01:02:03.123456Z';

function documentFields() {
  return {
    profileImage: {
      mapValue: {
        fields: {
          provider: { stringValue: 'cloudinary' },
          secureUrl: {
            stringValue:
              'https://res.cloudinary.com/test/image/upload/profile/a.png',
          },
          publicId: { stringValue: 'profile/a' },
          assetId: { stringValue: 'asset-a' },
          updatedAt: { integerValue: '1793350000000' },
        },
      },
    },
    photoPath: { stringValue: 'users/user-a/profile/legacy.jpg' },
  };
}

async function setup(
  fetchFirestore: (
    url: URL,
    init?: RequestInit,
  ) => Promise<Response>,
) {
  const pair = await generateKeyPair('RS256', { extractable: true });
  const privateKey = await exportPKCS8(pair.privateKey);
  const calls: Array<{ url: URL; init?: RequestInit }> = [];
  const fetcher: typeof fetch = async (input, init) => {
    const url = new URL(input.toString());
    calls.push({ url, init });
    if (url.hostname === 'oauth2.googleapis.com') {
      return Response.json({ access_token: 'service-account-token' });
    }
    return fetchFirestore(url, init);
  };
  return {
    calls,
    store: new FirestoreRestProfileStore(
      {
        FIREBASE_PROJECT_ID: 'greenplan-test-project',
        FIREBASE_SERVICE_ACCOUNT_EMAIL: 'test@example.invalid',
        FIREBASE_SERVICE_ACCOUNT_PRIVATE_KEY: privateKey,
      },
      fetcher,
    ),
  };
}

describe('Firestore REST profile store', () => {
  it('uses the exact updateTime and a narrow profileImage update mask', () => {
    const url = preconditionedProfileImageUrl(
      'https://firestore.googleapis.com/v1/projects/p/databases/(default)/documents/user_data/u',
      updateTime,
    );
    const parsed = new URL(url);
    expect(parsed.searchParams.get('currentDocument.updateTime')).toBe(
      updateTime,
    );
    expect(parsed.searchParams.get('updateMask.fieldPaths')).toBe(
      'profileImage',
    );
  });

  it('reads active Cloudinary metadata from Firestore for cleanup checks', async () => {
    const state = await setup(async () =>
      Response.json({ fields: documentFields(), updateTime }),
    );

    await expect(state.store.get('user-a')).resolves.toEqual({
      provider: 'cloudinary',
      secureUrl:
        'https://res.cloudinary.com/test/image/upload/profile/a.png',
      publicId: 'profile/a',
      assetId: 'asset-a',
      updatedAt: 1793350000000,
    });
    const read = state.calls.find(
      (call) => call.url.hostname === 'firestore.googleapis.com',
    );
    expect(read?.init?.headers).toMatchObject({
      authorization: 'Bearer service-account-token',
    });
  });

  it('patches only the trusted profile image and preserves update-time preconditions',
      async () => {
    const state = await setup(async (url, init) => {
      if (init?.method === 'PATCH') return Response.json({});
      return Response.json({ fields: documentFields(), updateTime });
    });
    await state.store.replace('user-a', {
      provider: 'cloudinary',
      secureUrl:
        'https://res.cloudinary.com/test/image/upload/profile/b.png',
      publicId: 'profile/b',
      assetId: 'asset-b',
      updatedAt: 1793350000123,
    });

    const patch = state.calls.find((call) => call.init?.method === 'PATCH');
    expect(
      patch?.url.searchParams.get('currentDocument.updateTime'),
    ).toBe(updateTime);
    expect(patch?.url.searchParams.getAll('updateMask.fieldPaths')).toEqual([
      'profileImage',
    ]);
    expect(JSON.parse(patch?.init?.body as string)).toEqual({
      fields: {
        profileImage: {
          mapValue: {
            fields: {
              provider: { stringValue: 'cloudinary' },
              secureUrl: {
                stringValue:
                  'https://res.cloudinary.com/test/image/upload/profile/b.png',
              },
              publicId: { stringValue: 'profile/b' },
              assetId: { stringValue: 'asset-b' },
              updatedAt: { integerValue: '1793350000123' },
            },
          },
        },
      },
    });
  });

  it('fails closed on malformed active image metadata and Firestore conflicts',
      async () => {
    const invalid = await setup(async () =>
      Response.json({
        fields: {
          profileImage: { mapValue: { fields: { secureUrl: { stringValue: 'http://bad' } } } },
        },
        updateTime,
      }),
    );
    await expect(invalid.store.get('user-a')).rejects.toThrow(
      'firestore_profile_image_invalid',
    );

    const conflict = await setup(async (_url, init) =>
      init?.method === 'PATCH'
        ? new Response('', { status: 409 })
        : Response.json({ fields: documentFields(), updateTime }),
    );
    await expect(
      conflict.store.clear('user-a'),
    ).rejects.toThrow('firestore_conflict');
  });
});
