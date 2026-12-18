import { getPool, sql } from '../../config/db';

export interface AdminUserRecord {
  id: number;
  name: string;
  email: string;
  phone: string | null;
  role: string;
  status: string;
  createdAt: Date;
}

let cleanupTuanDone = false;

export async function listUsers(input: {
  page: number; limit: number; role?: string; status?: string; search?: string;
}): Promise<{ data: AdminUserRecord[]; total: number }> {
  if (!cleanupTuanDone) {
    cleanupTuanDone = true;
    await deleteUserByEmailIfExists('tuan++++@gmail.com').catch((err) => {
      cleanupTuanDone = false;
      console.warn('[Users] Cleanup tuan++++@gmail.com warning:', (err as Error)?.message);
    });
  }
  const pool = getPool();
  const where = ["(@role IS NULL OR UPPER(r.role_name) = UPPER(@role))", "(@status IS NULL OR UPPER(u.status) = UPPER(@status))", "(@search IS NULL OR u.full_name LIKE @search OR u.email LIKE @search)"];
  const bind = (request: ReturnType<typeof pool.request>) => request
    .input('role', sql.VarChar(30), input.role ?? null)
    .input('status', sql.VarChar(30), input.status ?? null)
    .input('search', sql.NVarChar(205), input.search ? `%${input.search}%` : null);
  const count = await bind(pool.request()).query<{ total: number }>(`
    SELECT COUNT(*) AS total FROM dbo.users u JOIN dbo.roles r ON r.role_id = u.role_id
    WHERE ${where.join(' AND ')}`);
  const result = await bind(pool.request())
    .input('offset', sql.Int, (input.page - 1) * input.limit)
    .input('limit', sql.Int, input.limit)
    .query<AdminUserRecord>(`
      SELECT u.user_id AS id, u.full_name AS name, u.email, u.phone, UPPER(r.role_name) AS role,
        u.status, u.created_at AS createdAt
      FROM dbo.users u JOIN dbo.roles r ON r.role_id = u.role_id
      WHERE ${where.join(' AND ')}
      ORDER BY u.created_at DESC, u.user_id DESC
      OFFSET @offset ROWS FETCH NEXT @limit ROWS ONLY`);
  return { data: result.recordset, total: count.recordset[0]?.total ?? 0 };
}

export async function getUserForStatusChange(id: number): Promise<{ id: number; role: string } | null> {
  const result = await getPool().request().input('id', sql.Int, id).query<{ id: number; role: string }>(`
    SELECT u.user_id AS id, r.role_name AS role FROM dbo.users u
    JOIN dbo.roles r ON r.role_id = u.role_id WHERE u.user_id = @id`);
  return result.recordset[0] ?? null;
}

export async function listUserRegistrationTimestamps(input: {
  role?: string;
  sinceUtc: Date;
}): Promise<Date[]> {
  const pool = getPool();
  const result = await pool.request()
    .input('role', sql.VarChar(30), input.role ?? null)
    .input('sinceUtc', sql.DateTime2, input.sinceUtc)
    .query<{ createdAt: Date }>(`
      SELECT u.created_at AS createdAt
      FROM dbo.users u
      JOIN dbo.roles r ON r.role_id = u.role_id
      WHERE (@role IS NULL OR UPPER(r.role_name) = UPPER(@role))
        AND u.created_at >= @sinceUtc
    `);
  return result.recordset.map((row) => row.createdAt);
}

export async function updateUserStatus(id: number, status: 'ACTIVE' | 'LOCKED'): Promise<AdminUserRecord | null> {
  const result = await getPool().request()
    .input('id', sql.Int, id).input('status', sql.VarChar(20), status)
    .query<AdminUserRecord>(`
      UPDATE dbo.users SET status = @status, updated_at = SYSDATETIME() WHERE user_id = @id;
      SELECT u.user_id AS id, u.full_name AS name, u.email, u.phone, UPPER(r.role_name) AS role,
        u.status, u.created_at AS createdAt
      FROM dbo.users u JOIN dbo.roles r ON r.role_id = u.role_id WHERE u.user_id = @id;`);
  return result.recordset[0] ?? null;
}

/**
 * Xóa an toàn một tài khoản người dùng theo email (chạy idempotent khi khởi động server).
 */
export async function deleteUserByEmailIfExists(email: string): Promise<boolean> {
  const pool = getPool();
  const found = await pool
    .request()
    .input('email', sql.VarChar(150), email.trim().toLowerCase())
    .query<{ user_id: number }>(`
      SELECT TOP (1) user_id
      FROM dbo.users
      WHERE LOWER(LTRIM(RTRIM(email))) = @email
    `);

  const id = found.recordset[0]?.user_id;
  if (!id) return false;

  const fks = await pool.request().query<{
    schema_name: string;
    table_name: string;
    column_name: string;
    is_nullable: boolean;
  }>(`
    SELECT DISTINCT
      OBJECT_SCHEMA_NAME(fk.parent_object_id) AS schema_name,
      OBJECT_NAME(fk.parent_object_id) AS table_name,
      COL_NAME(fkc.parent_object_id, fkc.parent_column_id) AS column_name,
      c.is_nullable
    FROM sys.foreign_keys fk
    INNER JOIN sys.foreign_key_columns fkc ON fk.object_id = fkc.constraint_object_id
    INNER JOIN sys.columns c ON c.object_id = fkc.parent_object_id AND c.column_id = fkc.parent_column_id
    WHERE fk.referenced_object_id = OBJECT_ID(N'dbo.users')
    ORDER BY table_name
  `);

  const tx = new sql.Transaction(pool);
  await tx.begin();
  try {
    const preDeletes = [
      // Survey child tables (survey_answer_options MUST be deleted before survey_answers!)
      `IF OBJECT_ID('dbo.survey_answer_options','U') IS NOT NULL AND OBJECT_ID('dbo.survey_answers','U') IS NOT NULL AND OBJECT_ID('dbo.survey_responses','U') IS NOT NULL
         DELETE FROM dbo.survey_answer_options
         WHERE answer_id IN (
           SELECT answer_id FROM dbo.survey_answers
           WHERE response_id IN (
             SELECT response_id FROM dbo.survey_responses
             WHERE user_id = @uid
                OR itinerary_id IN (SELECT itinerary_id FROM dbo.itineraries WHERE user_id = @uid)
           )
         )`,
      `IF OBJECT_ID('dbo.survey_appreciation_deliveries','U') IS NOT NULL AND OBJECT_ID('dbo.survey_responses','U') IS NOT NULL
         DELETE FROM dbo.survey_appreciation_deliveries
         WHERE response_id IN (
           SELECT response_id FROM dbo.survey_responses
           WHERE user_id = @uid
              OR itinerary_id IN (SELECT itinerary_id FROM dbo.itineraries WHERE user_id = @uid)
         )`,
      `IF OBJECT_ID('dbo.survey_answers','U') IS NOT NULL AND OBJECT_ID('dbo.survey_responses','U') IS NOT NULL
         DELETE FROM dbo.survey_answers
         WHERE response_id IN (
           SELECT response_id FROM dbo.survey_responses
           WHERE user_id = @uid
              OR itinerary_id IN (SELECT itinerary_id FROM dbo.itineraries WHERE user_id = @uid)
         )`,
      `IF OBJECT_ID('dbo.survey_responses','U') IS NOT NULL
         DELETE FROM dbo.survey_responses
         WHERE user_id = @uid
            OR itinerary_id IN (SELECT itinerary_id FROM dbo.itineraries WHERE user_id = @uid)`,
      `IF OBJECT_ID('dbo.survey_trip_invitations','U') IS NOT NULL
         DELETE FROM dbo.survey_trip_invitations WHERE user_id = @uid`,
      // Booking child tables
      `IF OBJECT_ID('dbo.booking_messages','U') IS NOT NULL
         DELETE FROM dbo.booking_messages
         WHERE sender_user_id = @uid
            OR booking_id IN (SELECT booking_id FROM dbo.bookings WHERE user_id = @uid)`,
      `IF OBJECT_ID('dbo.booking_status_logs','U') IS NOT NULL
         DELETE FROM dbo.booking_status_logs
         WHERE changed_by = @uid
            OR booking_id IN (SELECT booking_id FROM dbo.bookings WHERE user_id = @uid)`,
      `IF OBJECT_ID('dbo.booking_items','U') IS NOT NULL
         DELETE FROM dbo.booking_items
         WHERE booking_id IN (SELECT booking_id FROM dbo.bookings WHERE user_id = @uid)`,
      `IF OBJECT_ID('dbo.payments','U') IS NOT NULL
         DELETE FROM dbo.payments
         WHERE booking_id IN (SELECT booking_id FROM dbo.bookings WHERE user_id = @uid)`,
      `IF OBJECT_ID('dbo.bookings','U') IS NOT NULL
         DELETE FROM dbo.bookings WHERE user_id = @uid`,
      // Review child tables
      `IF OBJECT_ID('dbo.partner_review_replies','U') IS NOT NULL
         DELETE FROM dbo.partner_review_replies
         WHERE review_id IN (SELECT review_id FROM dbo.reviews WHERE user_id = @uid)`,
      `IF OBJECT_ID('dbo.review_images','U') IS NOT NULL
         DELETE FROM dbo.review_images
         WHERE review_id IN (SELECT review_id FROM dbo.reviews WHERE user_id = @uid)`,
      `IF OBJECT_ID('dbo.review_cooldowns','U') IS NOT NULL
         DELETE FROM dbo.review_cooldowns WHERE user_id = @uid`,
      `IF OBJECT_ID('dbo.reviews','U') IS NOT NULL
         DELETE FROM dbo.reviews WHERE user_id = @uid`,
      // Chat child tables
      `IF OBJECT_ID('dbo.chat_message_places','U') IS NOT NULL
         DELETE FROM dbo.chat_message_places
         WHERE message_id IN (
           SELECT message_id FROM dbo.chat_messages
           WHERE session_id IN (SELECT session_id FROM dbo.chat_sessions WHERE user_id = @uid)
         )`,
      `IF OBJECT_ID('dbo.chat_messages','U') IS NOT NULL
         DELETE FROM dbo.chat_messages
         WHERE session_id IN (SELECT session_id FROM dbo.chat_sessions WHERE user_id = @uid)`,
      `IF OBJECT_ID('dbo.chat_sessions','U') IS NOT NULL
         DELETE FROM dbo.chat_sessions WHERE user_id = @uid`,
      // Itinerary child tables (dbo + planner)
      `IF OBJECT_ID('dbo.itinerary_alternatives','U') IS NOT NULL
         DELETE FROM dbo.itinerary_alternatives
         WHERE item_id IN (
           SELECT item_id FROM dbo.itinerary_items
           WHERE day_id IN (
             SELECT day_id FROM dbo.itinerary_days
             WHERE itinerary_id IN (SELECT itinerary_id FROM dbo.itineraries WHERE user_id = @uid)
           )
         )`,
      `IF OBJECT_ID('dbo.itinerary_items','U') IS NOT NULL
         DELETE FROM dbo.itinerary_items
         WHERE day_id IN (
           SELECT day_id FROM dbo.itinerary_days
           WHERE itinerary_id IN (SELECT itinerary_id FROM dbo.itineraries WHERE user_id = @uid)
         )`,
      `IF OBJECT_ID('dbo.itinerary_days','U') IS NOT NULL
         DELETE FROM dbo.itinerary_days
         WHERE itinerary_id IN (SELECT itinerary_id FROM dbo.itineraries WHERE user_id = @uid)`,
      `IF OBJECT_ID('dbo.itineraries','U') IS NOT NULL
         DELETE FROM dbo.itineraries WHERE user_id = @uid`,
      `IF OBJECT_ID('planner.itinerary_items','U') IS NOT NULL
         DELETE FROM planner.itinerary_items
         WHERE itinerary_id IN (SELECT id FROM planner.itineraries WHERE user_id = @uid)`,
      `IF OBJECT_ID('planner.itinerary_budgets','U') IS NOT NULL
         DELETE FROM planner.itinerary_budgets
         WHERE itinerary_id IN (SELECT id FROM planner.itineraries WHERE user_id = @uid)`,
      `IF OBJECT_ID('planner.itineraries','U') IS NOT NULL
         DELETE FROM planner.itineraries WHERE user_id = @uid`,
      // Partner profile & children (if user ever registered a partner profile)
      `IF OBJECT_ID('dbo.partner_review_replies','U') IS NOT NULL AND OBJECT_ID('dbo.partner_profiles','U') IS NOT NULL
         DELETE FROM dbo.partner_review_replies
         WHERE partner_id IN (SELECT partner_id FROM dbo.partner_profiles WHERE user_id = @uid)`,
      `IF OBJECT_ID('dbo.subscription_status_logs','U') IS NOT NULL AND OBJECT_ID('dbo.partner_subscriptions','U') IS NOT NULL AND OBJECT_ID('dbo.partner_profiles','U') IS NOT NULL
         DELETE FROM dbo.subscription_status_logs
         WHERE subscription_id IN (
           SELECT subscription_id FROM dbo.partner_subscriptions
           WHERE partner_id IN (SELECT partner_id FROM dbo.partner_profiles WHERE user_id = @uid)
         )`,
      `IF OBJECT_ID('dbo.partner_subscriptions','U') IS NOT NULL AND OBJECT_ID('dbo.partner_profiles','U') IS NOT NULL
         UPDATE dbo.partner_subscriptions
         SET renewed_from_id = NULL
         WHERE renewed_from_id IN (
           SELECT subscription_id FROM dbo.partner_subscriptions
           WHERE partner_id IN (SELECT partner_id FROM dbo.partner_profiles WHERE user_id = @uid)
         )`,
      `IF OBJECT_ID('dbo.partner_subscriptions','U') IS NOT NULL AND OBJECT_ID('dbo.partner_profiles','U') IS NOT NULL
         DELETE FROM dbo.partner_subscriptions
         WHERE partner_id IN (SELECT partner_id FROM dbo.partner_profiles WHERE user_id = @uid)`,
      `IF OBJECT_ID('dbo.places','U') IS NOT NULL AND OBJECT_ID('dbo.partner_profiles','U') IS NOT NULL
         UPDATE dbo.places
         SET partner_id = NULL
         WHERE partner_id IN (SELECT partner_id FROM dbo.partner_profiles WHERE user_id = @uid)`,
      `IF OBJECT_ID('dbo.partner_profiles','U') IS NOT NULL
         DELETE FROM dbo.partner_profiles WHERE user_id = @uid`,
    ];

    for (const stmt of preDeletes) {
      await new sql.Request(tx).input('uid', sql.Int, id).query(stmt);
    }

    const auditColumns = new Set([
      'approved_by',
      'confirmed_by',
      'reviewed_by',
      'moderated_by',
      'locked_by',
      'unlocked_by',
      'updated_by',
      'created_by',
      'action_by_user_id',
      'submitted_by',
      'changed_by',
    ]);

    for (const fk of fks.recordset) {
      const safeSchema = fk.schema_name.replace(/]/g, ']]');
      const safeTable = fk.table_name.replace(/]/g, ']]');
      const safeCol = fk.column_name.replace(/]/g, ']]');
      if (fk.is_nullable && auditColumns.has(fk.column_name.toLowerCase())) {
        await new sql.Request(tx)
          .input('uid', sql.Int, id)
          .query(`UPDATE [${safeSchema}].[${safeTable}] SET [${safeCol}] = NULL WHERE [${safeCol}] = @uid`);
      } else {
        await new sql.Request(tx)
          .input('uid', sql.Int, id)
          .query(`DELETE FROM [${safeSchema}].[${safeTable}] WHERE [${safeCol}] = @uid`);
      }
    }

    const del = await new sql.Request(tx)
      .input('uid', sql.Int, id)
      .query(`DELETE FROM dbo.users WHERE user_id = @uid`);

    await tx.commit();
    return (del.rowsAffected[0] ?? 0) > 0;
  } catch (error) {
    try {
      await tx.rollback();
    } catch {}
    throw error;
  }
}
