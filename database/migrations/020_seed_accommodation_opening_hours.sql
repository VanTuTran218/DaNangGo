USE DaNangGo;
GO

SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.opening_hours (place_id, day_of_week, open_time, close_time)
    SELECT p.place_id, days.day_of_week, '08:00:00', '22:00:00'
    FROM dbo.places p
    CROSS JOIN (VALUES (CONVERT(tinyint, 1)), (2), (3), (4), (5), (6), (7)) days(day_of_week)
    WHERE p.place_type = 'ACCOMMODATION'
      AND NOT EXISTS (
        SELECT 1
        FROM dbo.opening_hours oh
        WHERE oh.place_id = p.place_id
          AND oh.day_of_week = days.day_of_week
    );

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
