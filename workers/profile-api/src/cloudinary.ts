export const profileAssetFolder = 'greenplan/profile_images';
export const signedUploadPreset = 'greenplan_profile';
export const allowedFormats = ['jpg', 'png', 'webp'] as const;
export const maxImageBytes = 5 * 1024 * 1024;

export interface CloudinarySecrets {
  CLOUDINARY_CLOUD_NAME: string;
  CLOUDINARY_API_KEY: string;
  CLOUDINARY_API_SECRET: string;
}

export interface UploadSignature {
  cloudName: string;
  apiKey: string;
  timestamp: number;
  signature: string;
  uploadPreset: string;
  assetFolder: string;
  publicId: string;
  resourceType: 'image';
  allowedFormats: readonly string[];
  maxFileSize: number;
}

const encode = new TextEncoder();

function hex(bytes: ArrayBuffer): string {
  return [...new Uint8Array(bytes)].map((byte) => byte.toString(16).padStart(2, '0')).join('');
}

export async function cloudinarySha1(value: string): Promise<string> {
  return hex(await crypto.subtle.digest('SHA-1', encode.encode(value)));
}

/** Creates a signature over parameters controlled exclusively by this service. */
export async function createUploadSignature(
  secrets: CloudinarySecrets,
  uid: string,
  now: number = Math.floor(Date.now() / 1000),
  randomId: string = crypto.randomUUID(),
): Promise<UploadSignature> {
  if (!secrets.CLOUDINARY_CLOUD_NAME || !secrets.CLOUDINARY_API_KEY || !secrets.CLOUDINARY_API_SECRET) {
    throw new Error('Cloudinary Worker secrets are not configured.');
  }
  // The UID is deliberately not part of the public ID. Ownership is held in trusted metadata.
  void uid;
  const publicId = `profile/${randomId}`;
  const params: Record<string, string | number> = {
    asset_folder: profileAssetFolder,
    public_id: publicId,
    timestamp: now,
    upload_preset: signedUploadPreset,
  };
  const canonical = Object.entries(params)
    .sort(([a], [b]) => a.localeCompare(b))
    .map(([key, value]) => `${key}=${value}`)
    .join('&');
  const signature = await cloudinarySha1(`${canonical}${secrets.CLOUDINARY_API_SECRET}`);
  return {
    cloudName: secrets.CLOUDINARY_CLOUD_NAME,
    apiKey: secrets.CLOUDINARY_API_KEY,
    timestamp: now,
    signature,
    uploadPreset: signedUploadPreset,
    assetFolder: profileAssetFolder,
    publicId,
    resourceType: 'image',
    allowedFormats,
    maxFileSize: maxImageBytes,
  };
}
