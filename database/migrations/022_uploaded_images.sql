IF OBJECT_ID(N'dbo.uploaded_images', N'U') IS NULL
    CREATE TABLE dbo.uploaded_images (
      filename VARCHAR(50) NOT NULL PRIMARY KEY,
      kind VARCHAR(10) NOT NULL CHECK (kind IN ('avatars', 'media')),
      mime_type VARCHAR(20) NOT NULL CHECK (mime_type IN ('image/jpeg', 'image/png', 'image/webp')),
      image_data VARBINARY(MAX) NOT NULL CHECK (DATALENGTH(image_data) BETWEEN 1 AND 5242880),
      created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
    );
