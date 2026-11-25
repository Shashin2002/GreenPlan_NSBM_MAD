import { CloudinaryAdminGateway } from './cloudinary-gateway';
import { ProfileImageCleanupExecutor } from './cleanup-executor';
import { CleanupProfileStore } from './cleanup-profile-store';
import { FirestoreRestProfileStore } from './firestore-store';
import {
  ProfileImageLifecycle,
  type CleanupJob,
  type CleanupRepository,
  type CloudinaryGateway,
  type ProfileImage,
  type ProfileStore,
  type UploadSession,
  type UploadStore,
} from './lifecycle';

const cleanupLeaseMs = 2 * 60_000;
const reconcileLeaseMs = 2 * 60_000;
const committedRetentionMs = 30 * 24 * 60 * 60_000;
const maxRateWindowMs = 60_000;

export interface DurableProfileEnv {
  FIREBASE_PROJECT_ID: string;
  FIREBASE_SERVICE_ACCOUNT_EMAIL?: string;
  FIREBASE_SERVICE_ACCOUNT_PRIVATE_KEY?: string;
  CLOUDINARY_CLOUD_NAME: string;
  CLOUDINARY_API_KEY: string;
  CLOUDINARY_API_SECRET: string;
}

export interface RateLimitDecision {
  allowed: boolean;
  retryAfterSeconds: number;
}

export interface ProfileUploadDependencies {
  profiles: ProfileStore;
  cloudinary: CloudinaryGateway;
  now?: () => number;
}

type SqlRow = Record<string, SqlStorageValue>;

export class SqliteProfileUploadStore
  implements UploadStore, CleanupRepository
{
  constructor(private readonly state: DurableObjectState) {
    const sql = this.state.storage.sql;
    sql.exec(
      `CREATE TABLE IF NOT EXISTS uploads (
        id TEXT PRIMARY KEY,
        uid TEXT NOT NULL,
        public_id TEXT NOT NULL,
        expires_at INTEGER NOT NULL,
        state TEXT NOT NULL,
        idempotency_key TEXT NOT NULL,
        asset_id TEXT,
        reconcile_after INTEGER NOT NULL DEFAULT 0,
        reconcile_attempts INTEGER NOT NULL DEFAULT 0,
        reconcile_lease_until INTEGER NOT NULL DEFAULT 0,
        reconcile_last_error TEXT,
        committed_at INTEGER NOT NULL DEFAULT 0
      )`,
    );
    sql.exec(
      `CREATE TABLE IF NOT EXISTS cleanup_jobs (
        job_id TEXT PRIMARY KEY,
        uid TEXT NOT NULL,
        asset_id TEXT NOT NULL,
        public_id TEXT NOT NULL,
        secure_url TEXT NOT NULL,
        updated_at INTEGER NOT NULL,
        status TEXT NOT NULL,
        attempts INTEGER NOT NULL,
        next_retry_at INTEGER NOT NULL,
        lease_until INTEGER NOT NULL,
        claim_token TEXT,
        last_error TEXT
      )`,
    );
    sql.exec(
      'CREATE TABLE IF NOT EXISTS limits (operation TEXT PRIMARY KEY, window_start INTEGER NOT NULL, count INTEGER NOT NULL)',
    );
    sql.exec(
      'CREATE TABLE IF NOT EXISTS profile_owner (uid TEXT PRIMARY KEY)',
    );
    this.ensureUploadColumn('reconcile_after', 'INTEGER NOT NULL DEFAULT 0');
    this.ensureUploadColumn('reconcile_attempts', 'INTEGER NOT NULL DEFAULT 0');
    this.ensureUploadColumn('reconcile_lease_until', 'INTEGER NOT NULL DEFAULT 0');
    this.ensureUploadColumn('reconcile_last_error', 'TEXT');
    this.ensureUploadColumn('committed_at', 'INTEGER NOT NULL DEFAULT 0');
  }

  private get sql() {
    return this.state.storage.sql;
  }

  private ensureUploadColumn(name: string, definition: string): void {
    const columns = [...this.sql.exec<SqlRow>('PRAGMA table_info(uploads)')];
    if (!columns.some((column) => column.name === name)) {
      this.sql.exec(`ALTER TABLE uploads ADD COLUMN ${name} ${definition}`);
    }
  }

  private first<T extends SqlRow>(query: string, ...values: unknown[]): T | undefined {
    return [...this.sql.exec<T>(query, ...values)][0];
  }

  async assertOwner(uid: string): Promise<void> {
    const owner = this.first('SELECT uid FROM profile_owner LIMIT 1');
    if (!owner) {
      this.sql.exec('INSERT INTO profile_owner (uid) VALUES (?)', uid);
    } else if (owner.uid !== uid) {
      throw new Error('profile_owner_mismatch');
    }
  }

  async create(session: UploadSession): Promise<void> {
    this.sql.exec(
      `INSERT INTO uploads
        (id, uid, public_id, expires_at, state, idempotency_key, asset_id, reconcile_after)
       VALUES (?, ?, ?, ?, ?, ?, NULL, ?)`,
      session.id,
      session.uid,
      session.publicId,
      session.expiresAt,
      session.state,
      session.idempotencyKey,
      session.expiresAt,
    );
    await this.scheduleNext();
  }

  async getUpload(id: string): Promise<UploadSession | undefined> {
    const row = this.first(
      `SELECT id, uid, public_id AS publicId, expires_at AS expiresAt,
        state, idempotency_key AS idempotencyKey, asset_id AS assetId
       FROM uploads WHERE id = ?`,
      id,
    );
    if (!row) return undefined;
    return {
      id: String(row.id),
      uid: String(row.uid),
      publicId: String(row.publicId),
      expiresAt: Number(row.expiresAt),
      state: String(row.state) as UploadSession['state'],
      idempotencyKey: String(row.idempotencyKey),
      ...(typeof row.assetId === 'string' ? { assetId: row.assetId } : {}),
    };
  }

  async commit(id: string, assetId: string): Promise<void> {
    this.sql.exec(
      `UPDATE uploads
       SET state = 'committed', asset_id = ?, committed_at = ?, reconcile_lease_until = 0
       WHERE id = ? AND state = 'pending'`,
      assetId,
      Date.now(),
      id,
    );
    await this.scheduleNext();
  }

  async removeUpload(id: string): Promise<void> {
    this.sql.exec(
      `DELETE FROM uploads WHERE id = ? AND state = 'pending'`,
      id,
    );
    await this.scheduleNext();
  }

  async enqueueCleanup(uid: string, image: ProfileImage): Promise<void> {
    const now = Date.now();
    this.sql.exec(
      `INSERT INTO cleanup_jobs
        (job_id, uid, asset_id, public_id, secure_url, updated_at, status,
         attempts, next_retry_at, lease_until, claim_token, last_error)
       VALUES (?, ?, ?, ?, ?, ?, 'pending', 0, ?, 0, NULL, NULL)
       ON CONFLICT(job_id) DO UPDATE SET
         uid = excluded.uid,
         public_id = excluded.public_id,
         secure_url = excluded.secure_url,
         updated_at = excluded.updated_at,
         status = 'pending',
         attempts = 0,
         next_retry_at = excluded.next_retry_at,
         lease_until = 0,
         claim_token = NULL,
         last_error = NULL`,
      image.assetId,
      uid,
      image.assetId,
      image.publicId,
      image.secureUrl,
      image.updatedAt,
      now,
    );
    await this.scheduleNext();
  }

  async claimDueCleanup(now: number, limit: number): Promise<CleanupJob[]> {
    const due = [
      ...this.sql.exec<SqlRow>(
        `SELECT job_id AS id, uid, asset_id AS assetId, public_id AS publicId,
          secure_url AS secureUrl, updated_at AS updatedAt
         FROM cleanup_jobs
         WHERE (status = 'pending' AND next_retry_at <= ?)
           OR (status = 'claimed' AND lease_until <= ?)
         ORDER BY next_retry_at
         LIMIT ?`,
        now,
        now,
        limit,
      ),
    ];
    const jobs: CleanupJob[] = [];
    for (const row of due) {
      const claimToken = crypto.randomUUID();
      this.sql.exec(
        `UPDATE cleanup_jobs
         SET status = 'claimed', lease_until = ?, claim_token = ?
         WHERE job_id = ?`,
        now + cleanupLeaseMs,
        claimToken,
        row.id,
      );
      jobs.push({
        id: String(row.id),
        uid: String(row.uid),
        image: {
          provider: 'cloudinary',
          assetId: String(row.assetId),
          publicId: String(row.publicId),
          secureUrl: String(row.secureUrl),
          updatedAt: Number(row.updatedAt),
        },
      });
    }
    await this.scheduleNext();
    return jobs;
  }

  async completeCleanup(id: string): Promise<void> {
    this.sql.exec('DELETE FROM cleanup_jobs WHERE job_id = ?', id);
    await this.scheduleNext();
  }

  async protectCleanup(id: string): Promise<void> {
    this.sql.exec(
      `UPDATE cleanup_jobs
       SET status = 'protected', lease_until = 0, claim_token = NULL,
           last_error = 'active_profile_asset'
       WHERE job_id = ?`,
      id,
    );
    await this.scheduleNext();
  }

  async retryCleanup(id: string, now: number, category: string): Promise<void> {
    const row = this.first(
      'SELECT attempts FROM cleanup_jobs WHERE job_id = ?',
      id,
    );
    if (!row) return;
    const attempts = Number(row.attempts) + 1;
    const delay = Math.min(3_600_000, 30_000 * 2 ** Math.min(attempts, 7));
    this.sql.exec(
      `UPDATE cleanup_jobs
       SET status = 'pending', attempts = ?, next_retry_at = ?, lease_until = 0,
           claim_token = NULL, last_error = ?
       WHERE job_id = ?`,
      attempts,
      now + delay,
      category,
      id,
    );
    await this.scheduleNext();
  }

  async claimExpiredUploads(now: number, limit: number): Promise<UploadSession[]> {
    const due = [
      ...this.sql.exec<SqlRow>(
        `SELECT id, uid, public_id AS publicId, expires_at AS expiresAt,
          state, idempotency_key AS idempotencyKey, asset_id AS assetId
         FROM uploads
         WHERE state = 'pending' AND expires_at <= ? AND reconcile_after <= ?
           AND reconcile_lease_until <= ?
         ORDER BY expires_at
         LIMIT ?`,
        now,
        now,
        now,
        limit,
      ),
    ];
    for (const row of due) {
      this.sql.exec(
        'UPDATE uploads SET reconcile_lease_until = ? WHERE id = ? AND state = ?',
        now + reconcileLeaseMs,
        row.id,
        'pending',
      );
    }
    await this.scheduleNext();
    return due.map((row) => ({
      id: String(row.id),
      uid: String(row.uid),
      publicId: String(row.publicId),
      expiresAt: Number(row.expiresAt),
      state: 'pending',
      idempotencyKey: String(row.idempotencyKey),
      ...(typeof row.assetId === 'string' ? { assetId: row.assetId } : {}),
    }));
  }

  async completeExpiredUpload(id: string, assetId?: string): Promise<void> {
    if (assetId) {
      this.sql.exec(
        `UPDATE uploads
         SET state = 'committed', asset_id = ?, committed_at = ?,
             reconcile_lease_until = 0
         WHERE id = ? AND state = 'pending'`,
        assetId,
        Date.now(),
        id,
      );
    } else {
      await this.removeUpload(id);
      return;
    }
    await this.scheduleNext();
  }

  async retryExpiredUpload(
    id: string,
    now: number,
    category: string,
  ): Promise<void> {
    const row = this.first(
      'SELECT reconcile_attempts AS attempts FROM uploads WHERE id = ?',
      id,
    );
    if (!row) return;
    const attempts = Number(row.attempts) + 1;
    const delay = Math.min(3_600_000, 30_000 * 2 ** Math.min(attempts, 7));
    this.sql.exec(
      `UPDATE uploads
       SET reconcile_attempts = ?, reconcile_after = ?,
           reconcile_lease_until = 0, reconcile_last_error = ?
       WHERE id = ? AND state = 'pending'`,
      attempts,
      now + delay,
      category,
      id,
    );
    await this.scheduleNext();
  }

  async prune(now: number): Promise<void> {
    this.sql.exec(
      `DELETE FROM uploads
       WHERE state = 'committed' AND committed_at > 0 AND committed_at <= ?`,
      now - committedRetentionMs,
    );
    await this.scheduleNext();
  }

  async allow(
    operation: string,
    now: number,
    maximum: number,
  ): Promise<RateLimitDecision> {
    const row = this.first(
      'SELECT window_start AS windowStart, count FROM limits WHERE operation = ?',
      operation,
    );
    const start = Number(row?.windowStart ?? now);
    const count = Number(row?.count ?? 0);
    if (!row || now - start >= maxRateWindowMs) {
      this.sql.exec(
        `INSERT INTO limits (operation, window_start, count) VALUES (?, ?, 1)
         ON CONFLICT(operation) DO UPDATE SET
           window_start = excluded.window_start, count = 1`,
        operation,
        now,
      );
      return { allowed: true, retryAfterSeconds: 0 };
    }
    if (count >= maximum) {
      return {
        allowed: false,
        retryAfterSeconds: Math.max(
          1,
          Math.ceil((start + maxRateWindowMs - now) / 1000),
        ),
      };
    }
    this.sql.exec(
      'UPDATE limits SET count = count + 1 WHERE operation = ?',
      operation,
    );
    return { allowed: true, retryAfterSeconds: 0 };
  }

  async nextCleanupAt(): Promise<number | undefined> {
    const row = this.first(
      `SELECT MIN(due_at) AS dueAt FROM (
         SELECT CASE WHEN status = 'claimed' THEN lease_until ELSE next_retry_at END AS due_at
         FROM cleanup_jobs WHERE status IN ('pending', 'claimed')
         UNION ALL
         SELECT CASE
           WHEN reconcile_lease_until > 0 THEN reconcile_lease_until
           WHEN reconcile_after > expires_at THEN reconcile_after
           ELSE expires_at
         END AS due_at
         FROM uploads WHERE state = 'pending'
         UNION ALL
         SELECT committed_at + ${committedRetentionMs} AS due_at
         FROM uploads WHERE state = 'committed' AND committed_at > 0
       )`,
    );
    const dueAt = row?.dueAt;
    return dueAt === null || dueAt === undefined
      ? undefined
      : Number(dueAt);
  }

  async scheduleNext(): Promise<void> {
    const dueAt = await this.nextCleanupAt();
    if (dueAt === undefined) {
      await this.state.storage.deleteAlarm();
      return;
    }
    await this.state.storage.setAlarm(Math.max(Date.now() + 1000, dueAt));
  }
}

export class ProfileUploadDurableObject {
  private readonly uploads: SqliteProfileUploadStore;
  private readonly lifecycle: ProfileImageLifecycle;
  private readonly cleanup: ProfileImageCleanupExecutor;

  constructor(
    private readonly state: DurableObjectState,
    private readonly env: DurableProfileEnv,
    dependencies?: ProfileUploadDependencies,
  ) {
    this.uploads = new SqliteProfileUploadStore(state);
    const profiles = new CleanupProfileStore(
      dependencies?.profiles ??
        new FirestoreRestProfileStore({
          FIREBASE_PROJECT_ID: env.FIREBASE_PROJECT_ID,
          FIREBASE_SERVICE_ACCOUNT_EMAIL:
            env.FIREBASE_SERVICE_ACCOUNT_EMAIL ?? '',
          FIREBASE_SERVICE_ACCOUNT_PRIVATE_KEY:
            env.FIREBASE_SERVICE_ACCOUNT_PRIVATE_KEY ?? '',
        }),
      this.uploads,
    );
    const cloudinary =
      dependencies?.cloudinary ?? new CloudinaryAdminGateway(env);
    const currentTime = dependencies?.now ?? Date.now;
    this.lifecycle = new ProfileImageLifecycle(
      this.uploads,
      profiles,
      cloudinary,
      currentTime,
    );
    this.cleanup = new ProfileImageCleanupExecutor(
      this.uploads,
      profiles,
      cloudinary,
      currentTime,
    );
  }

  async authorizeUser(uid: string, id: string): Promise<UploadSession> {
    return this.state.blockConcurrencyWhile(async () => {
      await this.uploads.assertOwner(uid);
      return this.lifecycle.authorize(uid, id);
    });
  }

  async commitUser(uid: string, uploadId: string): Promise<ProfileImage> {
    return this.state.blockConcurrencyWhile(async () => {
      await this.uploads.assertOwner(uid);
      return this.lifecycle.commit(uid, uploadId);
    });
  }

  async removeUser(uid: string): Promise<void> {
    return this.state.blockConcurrencyWhile(async () => {
      await this.uploads.assertOwner(uid);
      await this.lifecycle.remove(uid);
    });
  }

  async allow(
    operation: string,
    now: number,
    maximum: number,
  ): Promise<RateLimitDecision> {
    return this.state.blockConcurrencyWhile(() =>
      this.uploads.allow(operation, now, maximum),
    );
  }

  async alarm(): Promise<void> {
    return this.state.blockConcurrencyWhile(async () => {
      try {
        await this.cleanup.run();
        await this.uploads.prune(Date.now());
      } finally {
        await this.uploads.scheduleNext();
      }
    });
  }
}
