import express, { type RequestHandler } from 'express';
import { saveUploadedImage } from '../uploads/images.repository';

const maxAvatarBytes = 5 * 1024 * 1024;

const parseRawAvatar = express.raw({
  type: ['image/jpeg', 'image/png', 'image/webp'],
  limit: maxAvatarBytes,
});

export const parseAvatarUpload: RequestHandler = (req, res, next) => {
  parseRawAvatar(req, res, (error?: unknown) => {
    if (error) {
      const uploadError = error as { status?: number; type?: string };
      if (uploadError.status === 413 || uploadError.type === 'entity.too.large') {
        res.status(413).json({ success: false, message: 'Ảnh không được vượt quá 5 MB.' });
        return;
      }
      next(error);
      return;
    }
    next();
  });
};

export { deleteStoredAvatar as removeStoredAvatar } from '../uploads/images.repository';

export async function saveAvatar(data: Buffer): Promise<string> {
  return saveUploadedImage('avatars', data);
}
