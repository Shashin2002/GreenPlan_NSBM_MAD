import { describe, expect, it } from 'vitest';
import { CloudinaryAdminGateway } from '../src/cloudinary-gateway';
import { isValidAsset } from '../src/lifecycle';

const secrets = {
  CLOUDINARY_CLOUD_NAME: 'cloud',
  CLOUDINARY_API_KEY: 'key',
  CLOUDINARY_API_SECRET: 'secret',
};

describe('Cloudinary admin gateway', () => {
  it('accepts authoritative compatible metadata', async () => {
    const gateway = new CloudinaryAdminGateway(
      secrets,
      async () =>
        new Response(
          JSON.stringify({
            resources: [
              {
                public_id: 'profile/a',
                asset_id: 'id',
                secure_url: 'https://res.cloudinary.com/cloud/image/upload/a',
                resource_type: 'image',
                format: 'png',
                bytes: 42,
                asset_folder: 'greenplan/profile_images',
              },
            ],
          }),
        ),
    );
    expect(await gateway.getAsset('profile/a')).toMatchObject({
      assetId: 'id',
      format: 'png',
    });
  });

  it('rejects resources that do not match the requested public ID', async () => {
    const gateway = new CloudinaryAdminGateway(
      secrets,
      async () =>
        new Response(
          JSON.stringify({
            resources: [
              {
                public_id: 'other',
                asset_id: 'id',
                secure_url: 'https://res.cloudinary.com/cloud/image/upload/a',
                resource_type: 'image',
                format: 'png',
                bytes: 42,
                asset_folder: 'greenplan/profile_images',
              },
            ],
          }),
        ),
    );
    await expect(gateway.getAsset('profile/a')).rejects.toThrow(
      'asset_metadata_invalid',
    );
  });

  it('retains identifiers for invalid assets so expired uploads can be deleted', async () => {
    const gateway = new CloudinaryAdminGateway(
      secrets,
      async () =>
        Response.json({
          resources: [
            {
              public_id: 'profile/a',
              asset_id: 'id',
              secure_url: 'https://res.cloudinary.com/cloud/image/upload/a',
              resource_type: 'image',
              format: 'gif',
              bytes: 42,
              asset_folder: 'wrong-folder',
            },
          ],
        }),
    );
    const asset = await gateway.getAsset('profile/a');

    expect(asset).toMatchObject({
      publicId: 'profile/a',
      assetId: 'id',
      format: 'gif',
      assetFolder: 'wrong-folder',
    });
    if (!asset) throw new Error('Expected Cloudinary asset metadata.');
    expect(isValidAsset(asset)).toBe(false);
  });

  it('treats a successful Cloudinary destroy response as idempotent', async () => {
    let requestBody: URLSearchParams | undefined;
    const gateway = new CloudinaryAdminGateway(secrets, async (_input, init) => {
      requestBody = init?.body as URLSearchParams;
      return new Response(JSON.stringify({ result: 'not found' }));
    });
    await expect(
      gateway.destroy({ assetId: 'asset-id', publicId: 'profile/old' }),
    ).resolves.toBeUndefined();
    expect(requestBody?.get('asset_id')).toBe('asset-id');
    expect(requestBody?.get('api_key')).toBe('key');
    expect(requestBody?.get('signature')).toBeTruthy();
  });
});
