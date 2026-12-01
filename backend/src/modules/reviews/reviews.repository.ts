import { getPool, sql } from "../../config/db";
import type { ReviewImageUpload } from "./reviews.upload";

export interface ReviewRow {
  review_id: number;
  reviewer_name: string;
  partner_reply?: string | null;
  rating: number;
  comment: string;
  created_at: Date;
  images: { image_id: number; image_url: string }[];
}

export interface ReviewImageRow {
  image_id: number;
  mime_type: "image/jpeg" | "image/png" | "image/webp";
  image_data: Buffer;
}

export interface PlaceReviewSummary {
  place_id: number;
  avg_rating: number;
  review_count: number;
}

export interface AdminReviewRow {
  review_id: number;
  place_id: number;
  place_name: string;
  user_name: string;
  partner_reply?: string | null;
  rating: number;
  comment: string | null;
  status: "PENDING" | "APPROVED" | "HIDDEN";
  created_at: Date;
  images: { image_id: number; image_url: string }[];
}

async function attachReviewImages<T extends { review_id: number }>(
  rows: T[],
  pathFor: (reviewId: number, imageId: number) => string,
): Promise<(T & { images: { image_id: number; image_url: string }[] })[]> {
  if (!rows.length) return [];
  const request = getPool().request();
  const ids = rows.map((row, index) => {
    request.input(`review_id_${index}`, sql.Int, row.review_id);
    return `@review_id_${index}`;
  });
  const result = await request.query(
    `SELECT image_id, review_id FROM review_images WHERE review_id IN (${ids.join(",")}) ORDER BY review_id, image_order`,
  );
  const imagesByReview = new Map<
    number,
    { image_id: number; image_url: string }[]
  >();
  for (const image of result.recordset as {
    image_id: number;
    review_id: number;
  }[]) {
    const images = imagesByReview.get(image.review_id) ?? [];
    images.push({
      image_id: image.image_id,
      image_url: pathFor(image.review_id, image.image_id),
    });
    imagesByReview.set(image.review_id, images);
  }
  return rows.map((row) => ({
    ...row,
    images: imagesByReview.get(row.review_id) ?? [],
  }));
}

export async function findPlaceSummary(
  placeId: number,
): Promise<PlaceReviewSummary | null> {
  const result = await getPool().request().input("place_id", sql.Int, placeId)
    .query(`
      SELECT
        p.place_id,
        COALESCE(s.avg_rating, 0) AS avg_rating,
        COALESCE(s.review_count, 0) AS review_count
      FROM places p
      OUTER APPLY (
        SELECT
          CAST(ROUND(AVG(CAST(r.rating AS decimal(4, 2))), 1) AS decimal(2, 1)) AS avg_rating,
          COUNT(*) AS review_count
        FROM reviews r
        WHERE r.place_id = p.place_id AND r.status = 'APPROVED'
      ) s
      WHERE p.place_id = @place_id
    `);
  return (result.recordset[0] as PlaceReviewSummary | undefined) ?? null;
}

/**
 * Đảm bảo các bảng/ràng buộc phục vụ module đánh giá đã tồn tại (migration 007, 008, 011).
 * Tránh lỗi 500 trên các máy chưa chạy thủ công file SQL migration `review_cooldowns`.
 */
export async function ensureReviewsSchema(): Promise<void> {
  await getPool().request().query(`
    IF EXISTS (
      SELECT 1
      FROM sys.key_constraints
      WHERE name = 'uq_review_user_place'
        AND parent_object_id = OBJECT_ID('dbo.reviews')
    )
    BEGIN
      ALTER TABLE dbo.reviews DROP CONSTRAINT uq_review_user_place;
    END;

    IF OBJECT_ID(N'dbo.review_images', N'U') IS NULL
    BEGIN
      CREATE TABLE dbo.review_images (
        image_id INT IDENTITY(1,1) NOT NULL CONSTRAINT pk_review_images PRIMARY KEY,
        review_id INT NOT NULL,
        image_order TINYINT NOT NULL,
        mime_type VARCHAR(20) NOT NULL,
        image_data VARBINARY(MAX) NOT NULL,
        CONSTRAINT uq_review_images_order UNIQUE (review_id, image_order),
        CONSTRAINT ck_review_images_order CHECK (image_order BETWEEN 0 AND 4),
        CONSTRAINT ck_review_images_mime CHECK (mime_type IN ('image/jpeg', 'image/png', 'image/webp')),
        CONSTRAINT fk_review_images_review FOREIGN KEY (review_id)
          REFERENCES dbo.reviews(review_id) ON DELETE CASCADE
      );
    END;

    IF OBJECT_ID(N'dbo.review_cooldowns', N'U') IS NULL
    BEGIN
      CREATE TABLE dbo.review_cooldowns (
        user_id INT NOT NULL,
        place_id INT NOT NULL,
        last_reviewed_at DATETIME2(7) NOT NULL,
        CONSTRAINT pk_review_cooldowns PRIMARY KEY (user_id, place_id),
        CONSTRAINT fk_review_cooldowns_user FOREIGN KEY (user_id)
          REFERENCES dbo.users(user_id) ON DELETE CASCADE,
        CONSTRAINT fk_review_cooldowns_place FOREIGN KEY (place_id)
          REFERENCES dbo.places(place_id) ON DELETE CASCADE
      );

      MERGE dbo.review_cooldowns AS target
      USING (
        SELECT user_id, place_id, MAX(created_at) AS last_reviewed_at
        FROM dbo.reviews
        GROUP BY user_id, place_id
      ) AS source
      ON target.user_id = source.user_id AND target.place_id = source.place_id
      WHEN MATCHED AND target.last_reviewed_at < source.last_reviewed_at
        THEN UPDATE SET last_reviewed_at = source.last_reviewed_at
      WHEN NOT MATCHED THEN
        INSERT (user_id, place_id, last_reviewed_at)
        VALUES (source.user_id, source.place_id, source.last_reviewed_at);
    END;
  `);
}

/**
 * Đồng bộ avg_rating và review_count cho toàn bộ bảng places từ dữ liệu reviews APPROVED thực tế.
 * Chỉ cập nhật các bản ghi bị lệch để đảm bảo không còn điểm/số lượng đánh giá ảo.
 */
export async function syncAllPlaceReviewSummaries(): Promise<number> {
  const result = await getPool().request().query(`
    UPDATE p
    SET p.avg_rating = COALESCE(s.avg_rating, 0),
        p.review_count = COALESCE(s.review_count, 0),
        p.updated_at = SYSDATETIME()
    FROM dbo.places p
    OUTER APPLY (
      SELECT
        CAST(ROUND(AVG(CAST(r.rating AS decimal(4, 2))), 1) AS decimal(2, 1)) AS avg_rating,
        COUNT(*) AS review_count
      FROM dbo.reviews r
      WHERE r.place_id = p.place_id AND r.status = 'APPROVED'
    ) s
    WHERE ISNULL(p.avg_rating, 0) <> COALESCE(s.avg_rating, 0)
       OR ISNULL(p.review_count, 0) <> COALESCE(s.review_count, 0)
  `);
  return result.rowsAffected[0] ?? 0;
}

export async function findApprovedReviews(
  placeId: number,
  offset: number,
  limit: number,
): Promise<{ rows: ReviewRow[]; total: number }> {
  const pool = getPool();
  const countResult = await pool
    .request()
    .input("place_id", sql.Int, placeId)
    .query(
      `SELECT COUNT(*) AS total FROM reviews WHERE place_id = @place_id AND status = 'APPROVED'`,
    );
  const dataResult = await pool
    .request()
    .input("place_id", sql.Int, placeId)
    .input("offset", sql.Int, offset)
    .input("limit", sql.Int, limit).query(`
      SELECT r.review_id, u.full_name AS reviewer_name, r.rating, r.comment, r.created_at, rr.reply_text AS partner_reply
      FROM reviews r
      INNER JOIN users u ON u.user_id = r.user_id
      INNER JOIN places p ON p.place_id = r.place_id
      LEFT JOIN dbo.partner_review_replies rr ON rr.review_id=r.review_id AND rr.partner_id=p.partner_id
      WHERE p.status='ACTIVE' AND r.place_id = @place_id AND r.status = 'APPROVED'
      ORDER BY r.created_at DESC, r.review_id DESC
      OFFSET @offset ROWS FETCH NEXT @limit ROWS ONLY
    `);
  const rows = dataResult.recordset as Omit<ReviewRow, "images">[];
  const imageRequest = pool.request();
  imageRequest.input("place_id", sql.Int, placeId);
  const reviewIds = rows.map((row, index) => {
    imageRequest.input(`review_id_${index}`, sql.Int, row.review_id);
    return `@review_id_${index}`;
  });
  const imageResult = reviewIds.length
    ? await imageRequest.query(`
    SELECT i.image_id, i.review_id FROM review_images i
    INNER JOIN reviews r ON r.review_id = i.review_id
    INNER JOIN places p ON p.place_id = r.place_id
    WHERE i.review_id IN (${reviewIds.join(",")}) AND r.place_id = @place_id
      AND r.status = 'APPROVED' AND p.status = 'ACTIVE'
    ORDER BY i.review_id, i.image_order
  `)
    : { recordset: [] };
  const imagesByReview = new Map<
    number,
    { image_id: number; image_url: string }[]
  >();
  for (const image of imageResult.recordset as {
    image_id: number;
    review_id: number;
  }[]) {
    const images = imagesByReview.get(image.review_id) ?? [];
    images.push({
      image_id: image.image_id,
      image_url: `/api/places/${placeId}/reviews/${image.review_id}/images/${image.image_id}`,
    });
    imagesByReview.set(image.review_id, images);
  }
  return {
    rows: rows.map((row) => ({
      ...row,
      images: imagesByReview.get(row.review_id) ?? [],
    })),
    total: (countResult.recordset[0] as { total: number }).total,
  };
}

export async function insertApprovedReview(
  placeId: number,
  userId: number,
  rating: number,
  comment: string,
  images: ReviewImageUpload[] = [],
): Promise<{ reviewId: number } | { retryAfterMs: number }> {
  const transaction = getPool().transaction();
  await transaction.begin();
  try {
    // Khóa theo tài khoản để hai request đồng thời không cùng vượt qua cooldown của một địa điểm.
    await transaction
      .request()
      .input("user_id", sql.Int, userId)
      .query(
        "SELECT user_id FROM users WITH (UPDLOCK, HOLDLOCK) WHERE user_id = @user_id",
      );
    const cooldown = await transaction
      .request()
      .input("user_id", sql.Int, userId)
      .input("place_id", sql.Int, placeId).query(`
        SELECT CASE WHEN last_reviewed_at > DATEADD(HOUR, -24, SYSDATETIME())
          THEN CASE WHEN DATEDIFF_BIG(MILLISECOND, SYSDATETIME(), DATEADD(HOUR, 24, last_reviewed_at)) > 0
            THEN DATEDIFF_BIG(MILLISECOND, SYSDATETIME(), DATEADD(HOUR, 24, last_reviewed_at)) ELSE 1 END
          ELSE 0 END AS retry_after_ms
        FROM review_cooldowns WHERE user_id = @user_id AND place_id = @place_id
      `);
    const retryAfterMs = (
      cooldown.recordset[0] as { retry_after_ms: number } | undefined
    )?.retry_after_ms ?? 0;
    if (retryAfterMs > 0) {
      await transaction.rollback();
      return { retryAfterMs };
    }

    const result = await transaction
      .request()
      .input("place_id", sql.Int, placeId)
      .input("user_id", sql.Int, userId)
      .input("rating", sql.TinyInt, rating)
      .input("comment", sql.NVarChar(1000), comment).query(`
        INSERT INTO reviews (user_id, place_id, rating, comment, status)
        OUTPUT INSERTED.review_id
        VALUES (@user_id, @place_id, @rating, @comment, 'APPROVED')
      `);
    const reviewId = (result.recordset[0] as { review_id: number }).review_id;
    await transaction.request()
      .input("user_id", sql.Int, userId)
      .input("place_id", sql.Int, placeId)
      .input("review_id", sql.Int, reviewId).query(`
        UPDATE review_cooldowns SET last_reviewed_at = (SELECT created_at FROM reviews WHERE review_id = @review_id)
        WHERE user_id = @user_id AND place_id = @place_id;
        IF @@ROWCOUNT = 0
          INSERT INTO review_cooldowns (user_id, place_id, last_reviewed_at)
          SELECT @user_id, @place_id, created_at FROM reviews WHERE review_id = @review_id;
      `);
    for (const [index, image] of images.entries()) {
      await transaction
        .request()
        .input("review_id", sql.Int, reviewId)
        .input("image_order", sql.TinyInt, index)
        .input("mime_type", sql.VarChar(20), image.mimeType)
        .input("image_data", sql.VarBinary(sql.MAX), image.data)
        .query(`INSERT INTO review_images (review_id, image_order, mime_type, image_data)
          VALUES (@review_id, @image_order, @mime_type, @image_data)`);
    }
    await recalculatePlaceReviewSummary(transaction, placeId);
    await transaction.commit();
    return { reviewId };
  } catch (error) {
    await transaction.rollback();
    throw error;
  }
}

export async function findApprovedReviewImage(
  placeId: number,
  reviewId: number,
  imageId: number,
): Promise<ReviewImageRow | null> {
  const result = await getPool()
    .request()
    .input("place_id", sql.Int, placeId)
    .input("review_id", sql.Int, reviewId)
    .input("image_id", sql.Int, imageId).query(`
      SELECT i.image_id, i.mime_type, i.image_data
      FROM review_images i
      INNER JOIN reviews r ON r.review_id = i.review_id
      INNER JOIN places p ON p.place_id = r.place_id
      WHERE i.image_id = @image_id AND r.review_id = @review_id
        AND r.place_id = @place_id AND r.status = 'APPROVED' AND p.status = 'ACTIVE'
    `);
  return (result.recordset[0] as ReviewImageRow | undefined) ?? null;
}

export async function findUserReviews(
  userId: number,
): Promise<AdminReviewRow[]> {
  const result = await getPool().request().input("user_id", sql.Int, userId)
    .query(`
      SELECT r.review_id, r.place_id, p.name AS place_name,
        u.full_name AS user_name, r.rating, r.comment, r.status, r.created_at, rr.reply_text AS partner_reply
      FROM reviews r
      INNER JOIN places p ON p.place_id = r.place_id
      INNER JOIN users u ON u.user_id = r.user_id
      LEFT JOIN dbo.partner_review_replies rr ON rr.review_id=r.review_id AND rr.partner_id=p.partner_id
      WHERE r.user_id = @user_id
      ORDER BY r.created_at DESC, r.review_id DESC
    `);
  return attachReviewImages(
    result.recordset as Omit<AdminReviewRow, "images">[],
    (reviewId, imageId) => `/api/reviews/${reviewId}/images/${imageId}`,
  );
}

export async function findReviewRetryAfterMs(userId: number, placeId: number): Promise<number> {
  // Nếu user chưa từng review địa điểm này, bảng review_cooldowns sẽ không có row
  // → recordset rỗng → trả về 0 (không bị block), đây là hành vi đúng.
  const result = await getPool().request()
    .input("user_id", sql.Int, userId)
    .input("place_id", sql.Int, placeId).query(`
      SELECT CASE WHEN last_reviewed_at > DATEADD(HOUR, -24, SYSDATETIME())
        THEN CASE WHEN DATEDIFF_BIG(MILLISECOND, SYSDATETIME(), DATEADD(HOUR, 24, last_reviewed_at)) > 0
          THEN DATEDIFF_BIG(MILLISECOND, SYSDATETIME(), DATEADD(HOUR, 24, last_reviewed_at)) ELSE 1 END
        ELSE 0 END AS retry_after_ms
      FROM review_cooldowns WHERE user_id = @user_id AND place_id = @place_id
    `);
  return Math.max(0, (result.recordset[0] as { retry_after_ms: number } | undefined)?.retry_after_ms ?? 0);
}

export async function findUserReviewImage(
  reviewId: number,
  imageId: number,
  userId: number,
): Promise<ReviewImageRow | null> {
  const result = await getPool()
    .request()
    .input("review_id", sql.Int, reviewId)
    .input("image_id", sql.Int, imageId)
    .input("user_id", sql.Int, userId)
    .query(
      `SELECT i.image_id, i.mime_type, i.image_data FROM review_images i INNER JOIN reviews r ON r.review_id = i.review_id WHERE r.review_id = @review_id AND i.image_id = @image_id AND r.user_id = @user_id`,
    );
  return (result.recordset[0] as ReviewImageRow | undefined) ?? null;
}

export async function findAdminReviewImage(
  reviewId: number,
  imageId: number,
): Promise<ReviewImageRow | null> {
  const result = await getPool()
    .request()
    .input("review_id", sql.Int, reviewId)
    .input("image_id", sql.Int, imageId)
    .query(
      `SELECT i.image_id, i.mime_type, i.image_data FROM review_images i INNER JOIN reviews r ON r.review_id = i.review_id WHERE r.review_id = @review_id AND i.image_id = @image_id`,
    );
  return (result.recordset[0] as ReviewImageRow | undefined) ?? null;
}

export async function isActivePlace(placeId: number): Promise<boolean> {
  const result = await getPool()
    .request()
    .input("place_id", sql.Int, placeId)
    .query(
      "SELECT 1 AS found FROM places WHERE place_id = @place_id AND status = 'ACTIVE'",
    );
  return result.recordset.length > 0;
}

export async function findAdminReviews(
  rating?: number,
  status?: string,
): Promise<AdminReviewRow[]> {
  const request = getPool().request();
  const filters: string[] = [];
  if (rating !== undefined) {
    request.input("rating", sql.TinyInt, rating);
    filters.push("r.rating = @rating");
  }
  if (status) {
    request.input("status", sql.VarChar(20), status);
    filters.push("r.status = @status");
  }
  const where = filters.length ? `WHERE ${filters.join(" AND ")}` : "";
  const result = await request.query(`
    SELECT r.review_id, r.place_id, p.name AS place_name,
      u.full_name AS user_name, r.rating, r.comment, r.status, r.created_at
    FROM reviews r
    INNER JOIN places p ON p.place_id = r.place_id
    INNER JOIN users u ON u.user_id = r.user_id
    ${where}
    ORDER BY r.created_at DESC, r.review_id DESC
  `);
  return attachReviewImages(
    result.recordset as Omit<AdminReviewRow, "images">[],
    (reviewId, imageId) => `/api/admin/reviews/${reviewId}/images/${imageId}`,
  );
}

export async function updateReviewStatusTx(
  reviewId: number,
  status: "APPROVED" | "HIDDEN",
  moderatorId: number,
): Promise<boolean> {
  const transaction = getPool().transaction();
  await transaction.begin();
  try {
    const placeId = await lockReviewPlace(transaction, reviewId);
    if (!placeId) {
      await transaction.rollback();
      return false;
    }
    const result = await transaction
      .request()
      .input("review_id", sql.Int, reviewId)
      .input("status", sql.VarChar(20), status)
      .input("moderator_id", sql.Int, moderatorId).query(`
        UPDATE reviews
        SET status = @status, moderated_by = @moderator_id,
            moderated_at = SYSDATETIME(), updated_at = SYSDATETIME()
        WHERE review_id = @review_id
      `);
    if (!result.rowsAffected[0]) {
      await transaction.rollback();
      return false;
    }
    await recalculatePlaceReviewSummary(transaction, placeId);
    await transaction.commit();
    return true;
  } catch (error) {
    await transaction.rollback();
    throw error;
  }
}

export async function editReviewComment(
  reviewId: number,
  comment: string,
  moderatorId: number,
): Promise<boolean> {
  const result = await getPool()
    .request()
    .input("review_id", sql.Int, reviewId)
    .input("comment", sql.NVarChar(1000), comment)
    .input("moderator_id", sql.Int, moderatorId).query(`
    UPDATE reviews SET comment = @comment,
        moderated_by = @moderator_id,
        moderated_at = SYSDATETIME(),
        updated_at = SYSDATETIME()
    WHERE review_id = @review_id
  `);
  return result.rowsAffected[0] > 0;
}

export async function deleteReviewTx(
  reviewId: number,
): Promise<boolean> {
  const transaction = getPool().transaction();
  await transaction.begin();
  try {
    const meta = await transaction
      .request()
      .input("review_id", sql.Int, reviewId)
      .query(
        "SELECT place_id FROM reviews WITH (UPDLOCK, HOLDLOCK) WHERE review_id = @review_id",
      );
    const row = meta.recordset[0] as
      | { place_id: number }
      | undefined;
    if (!row) {
      await transaction.rollback();
      return false;
    }
    const { place_id: placeId } = row;

    // Khóa place để cập nhật summary nhất quán với các luồng khác.
    await transaction
      .request()
      .input("place_id", sql.Int, placeId)
      .query(
        "SELECT place_id FROM places WITH (UPDLOCK, HOLDLOCK) WHERE place_id = @place_id",
      );

    await transaction.request().input("review_id", sql.Int, reviewId).query(`
      IF OBJECT_ID('dbo.partner_review_replies','U') IS NOT NULL
        DELETE FROM dbo.partner_review_replies WHERE review_id=@review_id;
    `);
    const result = await transaction
      .request()
      .input("review_id", sql.Int, reviewId).query(`
        DELETE FROM reviews WHERE review_id = @review_id
      `);
    if (!result.rowsAffected[0]) {
      await transaction.rollback();
      return false;
    }

    await recalculatePlaceReviewSummary(transaction, placeId);
    await transaction.commit();
    return true;
  } catch (error) {
    await transaction.rollback();
    throw error;
  }
}

async function lockReviewPlace(
  transaction: sql.Transaction,
  reviewId: number,
): Promise<number | null> {
  const review = await transaction
    .request()
    .input("review_id", sql.Int, reviewId)
    .query(
      "SELECT place_id FROM reviews WITH (UPDLOCK, HOLDLOCK) WHERE review_id = @review_id",
    );
  const placeId = (review.recordset[0] as { place_id: number } | undefined)
    ?.place_id;
  if (!placeId) return null;

  await transaction
    .request()
    .input("place_id", sql.Int, placeId)
    .query(
      "SELECT place_id FROM places WITH (UPDLOCK, HOLDLOCK) WHERE place_id = @place_id",
    );
  return placeId;
}

/**
 * Tính avg_rating (làm tròn 1 chữ số thập phân) và review_count, chỉ từ review APPROVED;
 * nếu không có review APPROVED thì cả hai bằng 0. Hàm nhận transaction đang mở từ caller,
 * không tự mở/commit/rollback transaction; lỗi truy vấn được truyền lên caller.
 *
 * Gọi sau khi tạo, đổi trạng thái hoặc xóa review và trước commit để summary nhất quán.
 */
export async function recalculatePlaceReviewSummary(
  transaction: sql.Transaction,
  placeId: number,
): Promise<void> {
  await transaction.request().input("place_id", sql.Int, placeId).query(`
      UPDATE places
      SET avg_rating = COALESCE((
            SELECT CAST(ROUND(AVG(CAST(rating AS decimal(4, 2))), 1) AS decimal(2, 1))
            FROM reviews WHERE place_id = @place_id AND status = 'APPROVED'
          ), 0),
          review_count = (
            SELECT COUNT(*) FROM reviews WHERE place_id = @place_id AND status = 'APPROVED'
          ),
          updated_at = SYSDATETIME()
      WHERE place_id = @place_id
    `);
}
