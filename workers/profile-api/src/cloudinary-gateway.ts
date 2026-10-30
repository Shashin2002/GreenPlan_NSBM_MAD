import type { CloudinarySecrets } from './cloudinary';
import type { CloudinaryAsset, CloudinaryGateway } from './lifecycle';

type CloudinaryResource = Record<string, unknown>;

export class CloudinaryAdminGateway implements CloudinaryGateway {
  constructor(
    private readonly secrets: CloudinarySecrets,
    private readonly fetcher: typeof fetch = fetch,
  ) {}

  private get base(): string {
    if (!this.secrets.CLOUDINARY_CLOUD_NAME) {
      throw new Error('cloudinary_not_configured');
    }
    return `https://api.cloudinary.com/v1_1/${encodeURIComponent(
      this.secrets.CLOUDINARY_CLOUD_NAME,
    )}`;
  }

  private authorization(): string {
    const { CLOUDINARY_API_KEY, CLOUDINARY_API_SECRET } = this.secrets;
    if (!CLOUDINARY_API_KEY || !CLOUDINARY_API_SECRET) {
      throw new Error('cloudinary_not_configured');
    }
    return `Basic ${btoa(`${CLOUDINARY_API_KEY}:${CLOUDINARY_API_SECRET}`)}`;
  }

  async getAsset(publicId: string): Promise<CloudinaryAsset | undefined> {
    const response = await this.fetcher(
      `${this.base}/resources/image/upload?public_ids=${encodeURIComponent(publicId)}`,
      { headers: { authorization: this.authorization() } },
    );
    if (response.status === 404) return undefined;
    if (!response.ok) throw new Error('cloudinary_lookup_failed');
    const result = (await response.json()) as {
      resources?: CloudinaryResource[];
    };
    const resource = result.resources?.[0];
    if (!resource) return undefined;
    const asset = {
      publicId: resource.public_id,
      assetId: resource.asset_id,
      secureUrl: resource.secure_url,
      resourceType: resource.resource_type,
      format: resource.format,
      bytes: resource.bytes,
      assetFolder: resource.asset_folder,
    };
    if (
      asset.publicId !== publicId ||
      typeof asset.assetId !== 'string' ||
      !asset.assetId ||
      asset.resourceType !== 'image'
    ) {
      throw new Error('asset_metadata_invalid');
    }
    return {
      publicId,
      assetId: asset.assetId,
      secureUrl: typeof asset.secureUrl === 'string' ? asset.secureUrl : '',
      resourceType: asset.resourceType,
      format: typeof asset.format === 'string' ? asset.format : '',
      bytes:
        typeof asset.bytes === 'number' && Number.isSafeInteger(asset.bytes)
          ? asset.bytes
          : 0,
      assetFolder:
        typeof asset.assetFolder === 'string' ? asset.assetFolder : '',
    };
  }

  async destroy(
    asset: Pick<CloudinaryAsset, 'assetId' | 'publicId'>,
  ): Promise<void> {
    const timestamp = Math.floor(Date.now() / 1000);
    const parameters = `asset_id=${asset.assetId}&timestamp=${timestamp}`;
    const digest = await crypto.subtle.digest(
      'SHA-1',
      new TextEncoder().encode(
        `${parameters}${this.secrets.CLOUDINARY_API_SECRET}`,
      ),
    );
    const signature = [...new Uint8Array(digest)]
      .map((byte) => byte.toString(16).padStart(2, '0'))
      .join('');
    const response = await this.fetcher(`${this.base}/image/destroy`, {
      method: 'POST',
      headers: { 'content-type': 'application/x-www-form-urlencoded' },
      body: new URLSearchParams({
        asset_id: asset.assetId,
        timestamp: String(timestamp),
        api_key: this.secrets.CLOUDINARY_API_KEY,
        signature,
      }),
    });
    if (!response.ok) throw new Error('cloudinary_delete_failed');
    const result = (await response.json()) as { result?: unknown };
    if (result.result !== 'ok' && result.result !== 'not found') {
      throw new Error('cloudinary_delete_failed');
    }
  }
}
