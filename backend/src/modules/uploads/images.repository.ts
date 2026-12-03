import { randomUUID } from 'node:crypto';
import { getPool, sql } from '../../config/db';
import { detectReviewImageMime } from '../reviews/reviews.upload';

export type ImageKind = 'avatars' | 'media';

export async function ensureUploadedImagesSchema(): Promise<void> {
  await getPool().request().query(`
    IF OBJECT_ID(N'dbo.uploaded_images', N'U') IS NULL
    CREATE TABLE dbo.uploaded_images (
      filename VARCHAR(50) NOT NULL PRIMARY KEY,
      kind VARCHAR(10) NOT NULL CHECK (kind IN ('avatars', 'media')),
      mime_type VARCHAR(20) NOT NULL CHECK (mime_type IN ('image/jpeg', 'image/png', 'image/webp')),
      image_data VARBINARY(MAX) NOT NULL CHECK (DATALENGTH(image_data) BETWEEN 1 AND 5242880),
      created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
    );
  `);
}

export async function saveUploadedImage(kind: ImageKind, data: Buffer): Promise<string> {
  if (data.length === 0 || data.length > 5 * 1024 * 1024) {
    throw new Error('Ảnh phải có dung lượng từ 1 byte đến 5 MB.');
  }
  const mime = detectReviewImageMime(data);
  if (!mime) throw new Error('Ảnh phải là JPG, PNG hoặc WEBP hợp lệ.');
  const extension = mime === 'image/jpeg' ? 'jpg' : mime === 'image/png' ? 'png' : 'webp';
  const filename = `${randomUUID()}.${extension}`;
  await getPool().request()
    .input('filename', sql.VarChar(50), filename)
    .input('kind', sql.VarChar(10), kind)
    .input('mime', sql.VarChar(20), mime)
    .input('data', sql.VarBinary(sql.MAX), data)
    .query('INSERT INTO dbo.uploaded_images (filename, kind, mime_type, image_data) VALUES (@filename, @kind, @mime, @data)');
  return `/uploads/${kind}/${filename}`;
}

export async function findUploadedImage(kind: ImageKind, filename: string) {
  if (!/^[0-9a-f-]{36}\.(jpg|png|webp)$/.test(filename)) return null;
  const result = await getPool().request()
    .input('kind', sql.VarChar(10), kind)
    .input('filename', sql.VarChar(50), filename)
    .query<{ mime_type: string; image_data: Buffer }>('SELECT mime_type, image_data FROM dbo.uploaded_images WHERE kind = @kind AND filename = @filename');
  return result.recordset[0] ?? null;
}

export async function deleteStoredAvatar(url: string | null | undefined): Promise<void> {
  const filename = /^\/uploads\/avatars\/([0-9a-f-]{36}\.(?:jpg|png|webp))$/.exec(url ?? '')?.[1];
  if (!filename) return;
  await getPool().request().input('filename', sql.VarChar(50), filename)
    .query("DELETE FROM dbo.uploaded_images WHERE kind = 'avatars' AND filename = @filename");
}
