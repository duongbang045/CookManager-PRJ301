SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
GO
USE Project_PRJ301_Topic4;
GO
SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF EXISTS (SELECT 1 FROM Categories WHERE categoryName=N'Đồ uống')
BEGIN
    IF EXISTS (SELECT 1 FROM Categories WHERE categoryName=N'Món nước')
    BEGIN
        UPDATE Recipes SET categoryId=(SELECT categoryId FROM Categories WHERE categoryName=N'Món nước') WHERE categoryId IN (SELECT categoryId FROM Categories WHERE categoryName=N'Đồ uống');
        DELETE FROM Categories WHERE categoryName=N'Đồ uống';
    END
    ELSE UPDATE Categories SET categoryName=N'Món nước' WHERE categoryName=N'Đồ uống';
END;
COMMIT;
GO
