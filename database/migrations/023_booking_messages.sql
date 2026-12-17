-- 023_booking_messages.sql
-- Bảng lưu tin nhắn trao đổi 2 chiều giữa Khách hàng và Đối tác theo từng đơn đặt chỗ

IF OBJECT_ID(N'dbo.booking_messages', N'U') IS NULL
BEGIN
  CREATE TABLE dbo.booking_messages (
    message_id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    booking_id INT NOT NULL,
    sender_user_id INT NOT NULL,
    sender_role VARCHAR(20) NOT NULL CHECK (sender_role IN ('USER', 'PARTNER', 'SYSTEM')),
    content NVARCHAR(1000) NOT NULL,
    is_read BIT NOT NULL DEFAULT 0,
    created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_booking_messages_booking FOREIGN KEY (booking_id)
      REFERENCES dbo.bookings(booking_id) ON DELETE CASCADE,
    CONSTRAINT FK_booking_messages_sender FOREIGN KEY (sender_user_id)
      REFERENCES dbo.users(user_id)
  );

  CREATE INDEX IX_booking_messages_booking_created
    ON dbo.booking_messages (booking_id, created_at ASC, message_id ASC);

  CREATE INDEX IX_booking_messages_unread
    ON dbo.booking_messages (booking_id, sender_role, is_read);
END;
