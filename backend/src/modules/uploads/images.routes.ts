import { Router } from 'express';
import { findUploadedImage } from './images.repository';

export const storedImagesRouter = Router();
storedImagesRouter.get('/:kind/:filename', async (req, res) => {
  const { kind, filename } = req.params;
  if (kind !== 'avatars' && kind !== 'media') {
    res.sendStatus(404);
    return;
  }
  const image = await findUploadedImage(kind, filename);
  if (!image) {
    res.sendStatus(404);
    return;
  }
  res.set({
    'Content-Type': image.mime_type,
    'X-Content-Type-Options': 'nosniff',
    'Cache-Control': 'public, max-age=31536000, immutable',
  });
  res.send(image.image_data);
});
