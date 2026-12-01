USE DaNangGo;
GO

-- Đồng bộ lại avg_rating và review_count trên bảng places dựa hoàn toàn vào
-- các đánh giá APPROVED có thật trong bảng reviews (0 nếu chưa có đánh giá).
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;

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
       OR ISNULL(p.review_count, 0) <> COALESCE(s.review_count, 0);

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
