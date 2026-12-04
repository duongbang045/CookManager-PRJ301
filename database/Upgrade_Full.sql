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
IF COL_LENGTH('Accounts','isEnabled') IS NULL ALTER TABLE Accounts ADD isEnabled bit NOT NULL DEFAULT 1;
IF COL_LENGTH('Recipes','moderationStatus') IS NULL ALTER TABLE Recipes ADD moderationStatus varchar(16) NOT NULL DEFAULT 'APPROVED';
IF COL_LENGTH('Recipes','moderationNote') IS NULL ALTER TABLE Recipes ADD moderationNote nvarchar(1000) NULL;
IF COL_LENGTH('Recipes','updatedAt') IS NULL ALTER TABLE Recipes ADD updatedAt datetime2 NOT NULL DEFAULT SYSDATETIME();
IF OBJECT_ID('Reports','U') IS NULL CREATE TABLE Reports (
 reportId int IDENTITY PRIMARY KEY,
 recipeId int NULL REFERENCES Recipes(recipeId),
 commentId int NULL REFERENCES Comments(commentId),
 accountId varchar(8) NOT NULL REFERENCES Accounts(accountId),
 reason nvarchar(1000) NOT NULL,
 status varchar(16) NOT NULL DEFAULT 'OPEN' CHECK(status IN ('OPEN','RESOLVED','DISMISSED')),
 resolution nvarchar(1000) NULL,
 createdAt datetime2 NOT NULL DEFAULT SYSDATETIME(),
 resolvedAt datetime2 NULL,
 CHECK ((recipeId IS NOT NULL AND commentId IS NULL) OR (recipeId IS NULL AND commentId IS NOT NULL))
);
IF OBJECT_ID('AuditLogs','U') IS NULL CREATE TABLE AuditLogs (
 logId int IDENTITY PRIMARY KEY,
 actorId varchar(8) NULL,
 action varchar(50) NOT NULL,
 target nvarchar(100) NOT NULL,
 detail nvarchar(2000) NULL,
 createdAt datetime2 NOT NULL DEFAULT SYSDATETIME()
);
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='IX_Recipes_Public' AND object_id=OBJECT_ID('Recipes'))
 EXEC('CREATE INDEX IX_Recipes_Public ON Recipes(isActive,moderationStatus,categoryId,createdAt DESC)');
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='IX_Comments_Recipe' AND object_id=OBJECT_ID('Comments'))
 CREATE INDEX IX_Comments_Recipe ON Comments(recipeId,createdAt DESC);
COMMIT;
GO
