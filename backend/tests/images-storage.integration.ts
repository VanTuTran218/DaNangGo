import assert from 'node:assert/strict';
import express from 'express';
import { connectDB, closeDB, getPool, sql } from '../src/config/db';
import { ensureUploadedImagesSchema, saveUploadedImage, deleteStoredAvatar } from '../src/modules/uploads/images.repository';
import { storedImagesRouter } from '../src/modules/uploads/images.routes';

async function main() {
  const paths: string[] = [];
  const app = express();
  app.use('/uploads', storedImagesRouter);
  const server = app.listen(0, '127.0.0.1');
  await new Promise<void>(resolve => server.once('listening', resolve));
  const address = server.address() as { port: number };
  const base = `http://127.0.0.1:${address.port}`;
  try {
    await connectDB();
    await ensureUploadedImagesSchema();
    const bytes = Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=', 'base64');
    for (const kind of ['avatars', 'media'] as const) {
      const path = await saveUploadedImage(kind, bytes);
      paths.push(path);
      const response = await fetch(base + path);
      assert.equal(response.status, 200);
      assert.equal(response.headers.get('content-type'), 'image/png');
      assert.deepEqual(Buffer.from(await response.arrayBuffer()), bytes);
    }
    await assert.rejects(saveUploadedImage('media', Buffer.from('not an image')));
    await assert.rejects(saveUploadedImage('avatars', Buffer.alloc(5242881)));
    await deleteStoredAvatar(paths[0]);
    assert.equal((await fetch(base + paths[0])).status, 404);
    assert.equal((await fetch(base + '/uploads/media/invalid.png')).status, 404);
    console.log('PASS: SQL image round-trip, HTTP serving, invalid uploads and avatar deletion');
  } finally {
    for (const path of paths) {
      await getPool().request().input('filename', sql.VarChar(50), path.split('/').pop())
        .query('DELETE FROM dbo.uploaded_images WHERE filename = @filename');
    }
    server.close();
    await closeDB();
  }
}
main().catch(error => { console.error(error.message); process.exitCode = 1; });
