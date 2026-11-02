import { createRemoteJWKSet, jwtVerify, type JWTPayload } from 'jose';

export interface VerifiedFirebaseUser {
  uid: string;
  claims: JWTPayload;
}

export type FirebaseVerifier = (token: string, projectId: string) => Promise<VerifiedFirebaseUser>;

// This is Google's JWK representation of Firebase Secure Token signing keys.
const firebaseKeys = createRemoteJWKSet(
  new URL('https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com'),
);

export const verifyFirebaseToken: FirebaseVerifier = async (token, projectId) => {
  const { payload } = await jwtVerify(token, firebaseKeys, {
    algorithms: ['RS256'],
    audience: projectId,
    issuer: `https://securetoken.google.com/${projectId}`,
  });
  const now = Math.floor(Date.now() / 1000);
  if (!payload.sub || typeof payload.sub !== 'string' || payload.sub.length > 128) {
    throw new Error('Token subject is invalid.');
  }
  if (!payload.iat || typeof payload.iat !== 'number' || payload.iat > now + 30) {
    throw new Error('Token issued-at time is invalid.');
  }
  return { uid: payload.sub, claims: payload };
};

/** Test-only helper: verify against an injected local JWK set, never production keys. */
export function createFirebaseVerifierForKey(key: CryptoKey | Uint8Array): FirebaseVerifier {
  return async (token, projectId) => {
    const { payload } = await jwtVerify(token, key, {
      algorithms: ['RS256'],
      audience: projectId,
      issuer: `https://securetoken.google.com/${projectId}`,
    });
    if (!payload.sub || typeof payload.sub !== 'string') throw new Error('Token subject is invalid.');
    return { uid: payload.sub, claims: payload };
  };
}
