-- CookManager full SQL Server setup. Additive and rerunnable; does not drop the database.
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
GO
-- SQL Server 2016+. Run in SSMS or sqlcmd using an account allowed to create databases.
-- Re-running preserves existing tables and seed rows. No existing data is deleted.
USE master;
GO
IF DB_ID(N'Project_PRJ301_Topic4') IS NULL
    EXEC(N'CREATE DATABASE [Project_PRJ301_Topic4]');
GO
USE Project_PRJ301_Topic4;
GO
SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF OBJECT_ID(N'dbo.Roles', N'U') IS NULL
CREATE TABLE dbo.Roles (
    roleId int NOT NULL PRIMARY KEY,
    roleName nvarchar(50) NOT NULL UNIQUE
);
IF OBJECT_ID(N'dbo.Accounts', N'U') IS NULL
CREATE TABLE dbo.Accounts (
    accountId varchar(8) NOT NULL PRIMARY KEY,
    username nvarchar(100) NOT NULL,
    password nvarchar(255) NOT NULL,
    email nvarchar(254) NOT NULL UNIQUE,
    roleId int NOT NULL REFERENCES dbo.Roles(roleId),
    createdAt datetime2 NOT NULL DEFAULT SYSDATETIME()
);
IF OBJECT_ID(N'dbo.UserProfiles', N'U') IS NULL
CREATE TABLE dbo.UserProfiles (
    accountId varchar(8) NOT NULL PRIMARY KEY REFERENCES dbo.Accounts(accountId) ON DELETE CASCADE,
    displayName nvarchar(100) NULL,
    avatar nvarchar(2048) NULL,
    bio nvarchar(2000) NULL
);
IF OBJECT_ID(N'dbo.Categories', N'U') IS NULL
CREATE TABLE dbo.Categories (
    categoryId int IDENTITY(1,1) NOT NULL PRIMARY KEY,
    categoryName nvarchar(100) NOT NULL UNIQUE
);
IF OBJECT_ID(N'dbo.Recipes', N'U') IS NULL
CREATE TABLE dbo.Recipes (
    recipeId int IDENTITY(1,1) NOT NULL PRIMARY KEY,
    title nvarchar(200) NOT NULL,
    description nvarchar(2000) NULL,
    ingredients nvarchar(max) NOT NULL,
    steps nvarchar(max) NOT NULL,
    image nvarchar(2048) NULL,
    cookingTime int NOT NULL DEFAULT 0 CHECK (cookingTime >= 0),
    difficulty nvarchar(50) NOT NULL DEFAULT N'Dễ',
    createdAt datetime2 NOT NULL DEFAULT SYSDATETIME(),
    accountId varchar(8) NOT NULL REFERENCES dbo.Accounts(accountId),
    categoryId int NOT NULL REFERENCES dbo.Categories(categoryId),
    isActive bit NOT NULL DEFAULT 1,
    servings int NULL CHECK (servings > 0),
    videoUrl nvarchar(2048) NULL,
    viewCount int NOT NULL DEFAULT 0 CHECK (viewCount >= 0),
    likeCount int NOT NULL DEFAULT 0 CHECK (likeCount >= 0)
);
IF OBJECT_ID(N'dbo.Comments', N'U') IS NULL
CREATE TABLE dbo.Comments (
    commentId int IDENTITY(1,1) NOT NULL PRIMARY KEY,
    content nvarchar(4000) NOT NULL,
    rating int NULL CHECK (rating BETWEEN 1 AND 5),
    recipeId int NOT NULL REFERENCES dbo.Recipes(recipeId) ON DELETE CASCADE,
    accountId varchar(8) NOT NULL REFERENCES dbo.Accounts(accountId),
    parentCommentId int NULL REFERENCES dbo.Comments(commentId),
    createdAt datetime2 NOT NULL DEFAULT SYSDATETIME()
);
IF OBJECT_ID(N'dbo.Favorites', N'U') IS NULL
CREATE TABLE dbo.Favorites (
    accountId varchar(8) NOT NULL REFERENCES dbo.Accounts(accountId),
    recipeId int NOT NULL REFERENCES dbo.Recipes(recipeId) ON DELETE CASCADE,
    createdAt datetime2 NOT NULL DEFAULT SYSDATETIME(),
    PRIMARY KEY (accountId, recipeId)
);
IF OBJECT_ID(N'dbo.Likes', N'U') IS NULL
CREATE TABLE dbo.Likes (
    accountId varchar(8) NOT NULL REFERENCES dbo.Accounts(accountId),
    recipeId int NOT NULL REFERENCES dbo.Recipes(recipeId) ON DELETE CASCADE,
    createdAt datetime2 NOT NULL DEFAULT SYSDATETIME(),
    PRIMARY KEY (accountId, recipeId)
);
INSERT dbo.Roles(roleId, roleName)
SELECT v.id,v.name FROM (VALUES(1,N'Admin'),(2,N'User')) v(id,name)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE roleId=v.id);
-- Demo passwords match the existing application's plain-text comparison.
INSERT dbo.Accounts(accountId,username,password,email,roleId)
SELECT v.id,v.name,CASE v.id WHEN 'ADMIN001' THEN N'pbkdf2$210000$78x8Q4n8V9snrblS2mRfkg==$qytkiC0VGETlqRjE2IoL/oWQsQ2T1On4Q0IWX+KoOSQ=' WHEN 'USER0001' THEN N'pbkdf2$210000$lHA+PvqCHxx4zchzmoLbwQ==$nbAHa/wznZlLgcIFx7DMC1csoVCxXUIWr/CAX9x0zVY=' WHEN 'USER0002' THEN N'pbkdf2$210000$RIy4HqYgFc9X7jyZpPGoMg==$I7maHZ6OLRj7yw7A8L97cij9HqmJZOpW+fTpCKyYDyg=' END,v.email,v.roleId
FROM (VALUES('ADMIN001',N'admin',N'admin@example.com',1),
            ('USER0001',N'minh',N'minh@example.com',2),
            ('USER0002',N'lan',N'lan@example.com',2)) v(id,name,email,roleId)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Accounts WHERE accountId=v.id OR email=v.email);
INSERT dbo.UserProfiles(accountId,displayName,avatar,bio)
SELECT accountId,username,N'assets/avatar.svg',N'Yêu thích nấu ăn và chia sẻ công thức.'
FROM dbo.Accounts a WHERE NOT EXISTS(SELECT 1 FROM dbo.UserProfiles p WHERE p.accountId=a.accountId);
INSERT dbo.Categories(categoryName)
SELECT v.name FROM (VALUES(N'Món chính'),(N'Món chay'),(N'Món tráng miệng'),(N'Món nước')) v(name)
WHERE NOT EXISTS(SELECT 1 FROM dbo.Categories WHERE categoryName=v.name);
COMMIT;
GO
USE Project_PRJ301_Topic4;
GO
SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF NOT EXISTS (SELECT 1 FROM Categories WHERE categoryName=N'Món chính') INSERT Categories(categoryName) VALUES (N'Món chính');
UPDATE Recipes SET title=N'Cà ri gà Handi' WHERE title=N'Cơm chiên trứng' AND accountId='USER0001' AND NOT EXISTS (SELECT 1 FROM Recipes WHERE title=N'Cà ri gà Handi' AND accountId='USER0001');
IF NOT EXISTS (SELECT 1 FROM Recipes WHERE title=N'Cà ri gà Handi' AND accountId='USER0001') INSERT Recipes(title,ingredients,steps,accountId,categoryId) SELECT N'Cà ri gà Handi',N'',N'','USER0001',categoryId FROM Categories WHERE categoryName=N'Món chính';
UPDATE Recipes SET description=N'Cà ri gà kiểu Ấn với sốt cà chua, sữa chua và gia vị thơm, dùng cùng cơm nóng',ingredients=N'600 g thịt gà$2 quả cà chua$1 củ hành tây$100 g sữa chua không đường$15 g gừng$3 tép tỏi$2 thìa cà phê bột cà ri$1 thìa canh dầu ăn$1 thìa cà phê muối',steps=N'Cắt gà thành miếng vừa ăn, băm gừng và tỏi$Ướp gà với sữa chua, bột cà ri và muối trong 15 phút$Phi hành tây với dầu, thêm gừng, tỏi và cà chua băm$Cho gà vào đảo săn, thêm 150 ml nước$Đậy nắp, nấu lửa nhỏ khoảng 25 phút đến khi gà chín hoàn toàn, nêm lại và dùng nóng',image=N'recipes/52795.jpg',cookingTime=40,difficulty=N'Trung bình',servings=4,videoUrl=NULL,isActive=1 WHERE title=N'Cà ri gà Handi' AND accountId='USER0001';
INSERT Comments(content,rating,recipeId,accountId) SELECT N'Hướng dẫn rõ ràng, món ăn ngon và dễ thực hiện!',5,recipeId,'ADMIN001' FROM Recipes r WHERE title=N'Cà ri gà Handi' AND accountId='USER0001' AND NOT EXISTS (SELECT 1 FROM Comments c WHERE c.recipeId=r.recipeId AND c.accountId='ADMIN001');
IF NOT EXISTS (SELECT 1 FROM Categories WHERE categoryName=N'Món chính') INSERT Categories(categoryName) VALUES (N'Món chính');
UPDATE Recipes SET title=N'Phở bò' WHERE title=N'Gà kho gừng' AND accountId='USER0001' AND NOT EXISTS (SELECT 1 FROM Recipes WHERE title=N'Phở bò' AND accountId='USER0001');
IF NOT EXISTS (SELECT 1 FROM Recipes WHERE title=N'Phở bò' AND accountId='USER0001') INSERT Recipes(title,ingredients,steps,accountId,categoryId) SELECT N'Phở bò',N'',N'','USER0001',categoryId FROM Categories WHERE categoryName=N'Món chính';
UPDATE Recipes SET description=N'Phở bò nước dùng thơm quế hồi, ăn cùng bánh phở và rau thơm',ingredients=N'1 kg xương bò$400 g thịt bò thái mỏng$600 g bánh phở$1 củ hành tây$50 g gừng$2 hoa hồi$1 thanh quế$2 thìa canh nước mắm$Hành lá, rau mùi và chanh',steps=N'Chần xương 5 phút, rửa sạch rồi cho vào nồi với 3 lít nước$Nướng thơm hành và gừng, cho vào nồi cùng quế và hồi$Hầm nhỏ lửa 90 phút, hớt bọt và nêm nước mắm$Trụng bánh phở, chia vào bát$Nhúng thịt bò trong nước dùng đang sôi đến khi chín, xếp lên bánh phở$Chan nước dùng nóng và thêm rau thơm',image=N'recipes/53238.jpg',cookingTime=120,difficulty=N'Trung bình',servings=4,videoUrl=NULL,isActive=1 WHERE title=N'Phở bò' AND accountId='USER0001';
INSERT Comments(content,rating,recipeId,accountId) SELECT N'Hướng dẫn rõ ràng, món ăn ngon và dễ thực hiện!',5,recipeId,'ADMIN001' FROM Recipes r WHERE title=N'Phở bò' AND accountId='USER0001' AND NOT EXISTS (SELECT 1 FROM Comments c WHERE c.recipeId=r.recipeId AND c.accountId='ADMIN001');
IF NOT EXISTS (SELECT 1 FROM Categories WHERE categoryName=N'Món chính') INSERT Categories(categoryName) VALUES (N'Món chính');
UPDATE Recipes SET title=N'Mì Ý sốt bò bằm' WHERE title=N'Đậu hũ sốt cà chua' AND accountId='USER0002' AND NOT EXISTS (SELECT 1 FROM Recipes WHERE title=N'Mì Ý sốt bò bằm' AND accountId='USER0002');
IF NOT EXISTS (SELECT 1 FROM Recipes WHERE title=N'Mì Ý sốt bò bằm' AND accountId='USER0002') INSERT Recipes(title,ingredients,steps,accountId,categoryId) SELECT N'Mì Ý sốt bò bằm',N'',N'','USER0002',categoryId FROM Categories WHERE categoryName=N'Món chính';
UPDATE Recipes SET description=N'Mì spaghetti phủ sốt cà chua và thịt bò bằm, phù hợp bữa tối gia đình',ingredients=N'400 g mì spaghetti$400 g thịt bò bằm$400 g cà chua nghiền$1 củ hành tây$1 củ cà rốt$2 tép tỏi$2 thìa canh dầu ô liu$Muối, tiêu và phô mai tùy khẩu vị',steps=N'Băm nhỏ hành, tỏi và cà rốt$Phi hành và tỏi trong dầu, thêm cà rốt và đảo 3 phút$Cho thịt bò vào xào đến chín, thêm cà chua và 100 ml nước$Nấu sốt lửa nhỏ 20 phút, nêm muối và tiêu$Luộc mì theo hướng dẫn trên bao bì rồi để ráo$Trộn mì với sốt nóng, rắc phô mai nếu thích',image=N'recipes/52770.jpg',cookingTime=45,difficulty=N'Dễ',servings=4,videoUrl=NULL,isActive=1 WHERE title=N'Mì Ý sốt bò bằm' AND accountId='USER0002';
INSERT Comments(content,rating,recipeId,accountId) SELECT N'Hướng dẫn rõ ràng, món ăn ngon và dễ thực hiện!',5,recipeId,'ADMIN001' FROM Recipes r WHERE title=N'Mì Ý sốt bò bằm' AND accountId='USER0002' AND NOT EXISTS (SELECT 1 FROM Comments c WHERE c.recipeId=r.recipeId AND c.accountId='ADMIN001');
IF NOT EXISTS (SELECT 1 FROM Categories WHERE categoryName=N'Món chay') INSERT Categories(categoryName) VALUES (N'Món chay');
UPDATE Recipes SET title=N'Salad Shopska' WHERE title=N'Salad rau củ' AND accountId='USER0002' AND NOT EXISTS (SELECT 1 FROM Recipes WHERE title=N'Salad Shopska' AND accountId='USER0002');
IF NOT EXISTS (SELECT 1 FROM Recipes WHERE title=N'Salad Shopska' AND accountId='USER0002') INSERT Recipes(title,ingredients,steps,accountId,categoryId) SELECT N'Salad Shopska',N'',N'','USER0002',categoryId FROM Categories WHERE categoryName=N'Món chay';
UPDATE Recipes SET description=N'Salad rau củ kiểu Bulgaria với dưa chuột, cà chua và phô mai trắng',ingredients=N'2 quả cà chua$1 quả dưa chuột$1 quả ớt chuông$Nửa củ hành tím$80 g phô mai feta$1 thìa canh dầu ô liu$1 thìa canh nước chanh$Một ít rau mùi tây',steps=N'Rửa sạch rau, để ráo nước$Cắt cà chua, dưa chuột và ớt chuông thành miếng vừa ăn$Thái mỏng hành, trộn với rau trong tô$Hòa dầu ô liu với nước chanh rồi rưới lên salad$Rắc phô mai vụn và rau mùi tây, dùng ngay',image=N'recipes/53491.jpg',cookingTime=15,difficulty=N'Dễ',servings=2,videoUrl=NULL,isActive=1 WHERE title=N'Salad Shopska' AND accountId='USER0002';
INSERT Comments(content,rating,recipeId,accountId) SELECT N'Hướng dẫn rõ ràng, món ăn ngon và dễ thực hiện!',5,recipeId,'ADMIN001' FROM Recipes r WHERE title=N'Salad Shopska' AND accountId='USER0002' AND NOT EXISTS (SELECT 1 FROM Comments c WHERE c.recipeId=r.recipeId AND c.accountId='ADMIN001');
IF NOT EXISTS (SELECT 1 FROM Categories WHERE categoryName=N'Món tráng miệng') INSERT Categories(categoryName) VALUES (N'Món tráng miệng');
UPDATE Recipes SET title=N'Bánh pancake' WHERE title=N'Chè đậu xanh' AND accountId='USER0001' AND NOT EXISTS (SELECT 1 FROM Recipes WHERE title=N'Bánh pancake' AND accountId='USER0001');
IF NOT EXISTS (SELECT 1 FROM Recipes WHERE title=N'Bánh pancake' AND accountId='USER0001') INSERT Recipes(title,ingredients,steps,accountId,categoryId) SELECT N'Bánh pancake',N'',N'','USER0001',categoryId FROM Categories WHERE categoryName=N'Món tráng miệng';
UPDATE Recipes SET description=N'Bánh pancake mềm xốp dùng cho bữa sáng hoặc món tráng miệng',ingredients=N'150 g bột mì$200 ml sữa tươi$1 quả trứng$20 g đường$5 g bột nở$20 g bơ đun chảy$Một nhúm muối$Mật ong và trái cây để ăn kèm',steps=N'Trộn bột mì, bột nở, đường và muối trong tô$Đánh trứng với sữa và bơ, đổ vào hỗn hợp bột$Khuấy vừa hòa quyện rồi để bột nghỉ 5 phút$Làm nóng chảo chống dính ở lửa nhỏ, múc từng phần bột$Khi mặt bánh nổi bọt thì lật, nấu thêm 1 đến 2 phút cho chín$Dùng bánh với trái cây và một ít mật ong',image=N'recipes/52854.jpg',cookingTime=25,difficulty=N'Dễ',servings=3,videoUrl=NULL,isActive=1 WHERE title=N'Bánh pancake' AND accountId='USER0001';
INSERT Comments(content,rating,recipeId,accountId) SELECT N'Hướng dẫn rõ ràng, món ăn ngon và dễ thực hiện!',5,recipeId,'ADMIN001' FROM Recipes r WHERE title=N'Bánh pancake' AND accountId='USER0001' AND NOT EXISTS (SELECT 1 FROM Comments c WHERE c.recipeId=r.recipeId AND c.accountId='ADMIN001');
IF NOT EXISTS (SELECT 1 FROM Categories WHERE categoryName=N'Món chay') INSERT Categories(categoryName) VALUES (N'Món chay');
UPDATE Recipes SET title=N'Súp đậu gà Leblebi' WHERE title=N'Sữa chua trái cây' AND accountId='USER0002' AND NOT EXISTS (SELECT 1 FROM Recipes WHERE title=N'Súp đậu gà Leblebi' AND accountId='USER0002');
IF NOT EXISTS (SELECT 1 FROM Recipes WHERE title=N'Súp đậu gà Leblebi' AND accountId='USER0002') INSERT Recipes(title,ingredients,steps,accountId,categoryId) SELECT N'Súp đậu gà Leblebi',N'',N'','USER0002',categoryId FROM Categories WHERE categoryName=N'Món chay';
UPDATE Recipes SET description=N'Súp đậu gà kiểu Tunisia với cà chua, thì là và nước dùng rau củ',ingredients=N'500 g đậu gà đã nấu chín$2 quả cà chua$1 củ hành tây$3 tép tỏi$1 lít nước dùng rau củ$1 thìa cà phê bột thì là$2 thìa canh dầu ô liu$Muối, tiêu và chanh',steps=N'Băm hành, tỏi và cà chua$Phi hành và tỏi trong dầu cho thơm$Thêm cà chua và bột thì là, đảo 3 phút$Cho đậu gà và nước dùng vào, đun sôi rồi hạ lửa$Nấu 20 phút, nghiền nhẹ một phần đậu để súp sánh$Nêm muối và tiêu, thêm nước chanh trước khi dùng',image=N'recipes/52973.jpg',cookingTime=35,difficulty=N'Dễ',servings=4,videoUrl=NULL,isActive=1 WHERE title=N'Súp đậu gà Leblebi' AND accountId='USER0002';
INSERT Comments(content,rating,recipeId,accountId) SELECT N'Hướng dẫn rõ ràng, món ăn ngon và dễ thực hiện!',5,recipeId,'ADMIN001' FROM Recipes r WHERE title=N'Súp đậu gà Leblebi' AND accountId='USER0002' AND NOT EXISTS (SELECT 1 FROM Comments c WHERE c.recipeId=r.recipeId AND c.accountId='ADMIN001');
IF NOT EXISTS (SELECT 1 FROM Categories WHERE categoryName=N'Món chính') INSERT Categories(categoryName) VALUES (N'Món chính');
UPDATE Recipes SET title=N'Bún cá hồi' WHERE title=N'Sinh tố xoài' AND accountId='USER0002' AND NOT EXISTS (SELECT 1 FROM Recipes WHERE title=N'Bún cá hồi' AND accountId='USER0002');
IF NOT EXISTS (SELECT 1 FROM Recipes WHERE title=N'Bún cá hồi' AND accountId='USER0002') INSERT Recipes(title,ingredients,steps,accountId,categoryId) SELECT N'Bún cá hồi',N'',N'','USER0002',categoryId FROM Categories WHERE categoryName=N'Món chính';
UPDATE Recipes SET description=N'Bún cá hồi với nước dùng cà chua, rau thơm và vị chua nhẹ',ingredients=N'450 g phi lê cá hồi$450 g bún$3 quả cà chua$1 củ hành tím$1 lít nước dùng$1 thìa canh nước mắm$1 thìa canh nước cốt chanh$Hành lá và thì là',steps=N'Kiểm tra và gỡ hết xương cá, cắt cá thành miếng$Thái cà chua múi cau, băm hành tím$Phi hành, xào cà chua rồi thêm nước dùng$Đun sôi, cho cá vào và nấu lửa vừa khoảng 8 đến 10 phút đến khi chín$Nêm nước mắm và nước chanh, thêm rau thơm$Trụng bún, chia bát rồi chan nước dùng và cá',image=N'recipes/53234.jpg',cookingTime=35,difficulty=N'Trung bình',servings=3,videoUrl=NULL,isActive=1 WHERE title=N'Bún cá hồi' AND accountId='USER0002';
INSERT Comments(content,rating,recipeId,accountId) SELECT N'Hướng dẫn rõ ràng, món ăn ngon và dễ thực hiện!',5,recipeId,'ADMIN001' FROM Recipes r WHERE title=N'Bún cá hồi' AND accountId='USER0002' AND NOT EXISTS (SELECT 1 FROM Comments c WHERE c.recipeId=r.recipeId AND c.accountId='ADMIN001');
IF NOT EXISTS (SELECT 1 FROM Categories WHERE categoryName=N'Món chay') INSERT Categories(categoryName) VALUES (N'Món chay');
UPDATE Recipes SET title=N'Đậu hầm rau củ chay' WHERE title=N'Nước chanh' AND accountId='USER0001' AND NOT EXISTS (SELECT 1 FROM Recipes WHERE title=N'Đậu hầm rau củ chay' AND accountId='USER0001');
IF NOT EXISTS (SELECT 1 FROM Recipes WHERE title=N'Đậu hầm rau củ chay' AND accountId='USER0001') INSERT Recipes(title,ingredients,steps,accountId,categoryId) SELECT N'Đậu hầm rau củ chay',N'',N'','USER0001',categoryId FROM Categories WHERE categoryName=N'Món chay';
UPDATE Recipes SET description=N'Món đậu hầm cà chua và rau củ giàu hương vị, dùng kèm cơm hoặc bánh mì',ingredients=N'400 g đậu đỏ đã nấu chín$200 g ngô hạt$1 quả ớt chuông$1 củ hành tây$400 g cà chua nghiền$2 tép tỏi$1 thìa cà phê bột paprika$1 thìa canh dầu ăn$300 ml nước dùng rau củ',steps=N'Cắt nhỏ hành và ớt chuông, băm tỏi$Phi hành và tỏi trong dầu, thêm ớt chuông$Cho cà chua, paprika và nước dùng vào nồi$Thêm đậu và ngô, đun sôi rồi hạ lửa$Hầm 25 phút, khuấy thỉnh thoảng để không bén đáy$Nêm vừa ăn rồi dùng nóng với cơm',image=N'recipes/52867.jpg',cookingTime=40,difficulty=N'Dễ',servings=4,videoUrl=NULL,isActive=1 WHERE title=N'Đậu hầm rau củ chay' AND accountId='USER0001';
INSERT Comments(content,rating,recipeId,accountId) SELECT N'Hướng dẫn rõ ràng, món ăn ngon và dễ thực hiện!',5,recipeId,'ADMIN001' FROM Recipes r WHERE title=N'Đậu hầm rau củ chay' AND accountId='USER0001' AND NOT EXISTS (SELECT 1 FROM Comments c WHERE c.recipeId=r.recipeId AND c.accountId='ADMIN001');
IF NOT EXISTS (SELECT 1 FROM Categories WHERE categoryName=N'Món tráng miệng') INSERT Categories(categoryName) VALUES (N'Món tráng miệng');
IF NOT EXISTS (SELECT 1 FROM Recipes WHERE title=N'Bánh táo nướng' AND accountId='USER0001') INSERT Recipes(title,ingredients,steps,accountId,categoryId) SELECT N'Bánh táo nướng',N'',N'','USER0001',categoryId FROM Categories WHERE categoryName=N'Món tráng miệng';
UPDATE Recipes SET description=N'Bánh táo nướng vỏ giòn, nhân táo thơm quế cho buổi trà chiều',ingredients=N'2 tấm bột bánh pie làm sẵn$4 quả táo$60 g đường$1 thìa cà phê bột quế$1 thìa canh nước chanh$1 thìa canh bột bắp$1 quả trứng để quét mặt bánh',steps=N'Làm nóng lò ở 180 độ C$Gọt táo, bỏ lõi và cắt lát$Trộn táo với đường, quế, nước chanh và bột bắp$Lót một tấm bột vào khuôn, cho nhân táo vào$Phủ tấm bột còn lại, ép mép và rạch vài đường thoát hơi$Quét trứng, nướng 40 đến 45 phút đến khi vỏ vàng và nhân chín$Để bánh nguội 15 phút trước khi cắt',image=N'recipes/53575.jpg',cookingTime=70,difficulty=N'Trung bình',servings=6,videoUrl=NULL,isActive=1 WHERE title=N'Bánh táo nướng' AND accountId='USER0001';
INSERT Comments(content,rating,recipeId,accountId) SELECT N'Hướng dẫn rõ ràng, món ăn ngon và dễ thực hiện!',5,recipeId,'ADMIN001' FROM Recipes r WHERE title=N'Bánh táo nướng' AND accountId='USER0001' AND NOT EXISTS (SELECT 1 FROM Comments c WHERE c.recipeId=r.recipeId AND c.accountId='ADMIN001');
IF NOT EXISTS (SELECT 1 FROM Categories WHERE categoryName=N'Món chính') INSERT Categories(categoryName) VALUES (N'Món chính');
IF NOT EXISTS (SELECT 1 FROM Recipes WHERE title=N'Cơm hải sản' AND accountId='USER0002') INSERT Recipes(title,ingredients,steps,accountId,categoryId) SELECT N'Cơm hải sản',N'',N'','USER0002',categoryId FROM Categories WHERE categoryName=N'Món chính';
UPDATE Recipes SET description=N'Cơm nấu cùng tôm, mực và rau củ, thích hợp cho bữa ăn cuối tuần',ingredients=N'300 g gạo$200 g tôm đã bóc vỏ$200 g mực làm sạch$1 quả ớt chuông$1 củ hành tây$2 quả cà chua$700 ml nước dùng$2 thìa canh dầu ô liu$2 tép tỏi$Muối và tiêu',steps=N'Vo gạo, để ráo và cắt nhỏ rau củ$Phi hành và tỏi trong dầu, thêm cà chua và ớt chuông$Cho gạo vào đảo 2 phút rồi thêm nước dùng nóng$Nấu lửa nhỏ có đậy nắp khoảng 15 phút$Xếp tôm và mực lên trên, nấu thêm 8 đến 10 phút đến khi hải sản chín$Tắt bếp, để nghỉ 5 phút rồi xới nhẹ và dùng nóng',image=N'recipes/53167.jpg',cookingTime=45,difficulty=N'Trung bình',servings=4,videoUrl=NULL,isActive=1 WHERE title=N'Cơm hải sản' AND accountId='USER0002';
INSERT Comments(content,rating,recipeId,accountId) SELECT N'Hướng dẫn rõ ràng, món ăn ngon và dễ thực hiện!',5,recipeId,'ADMIN001' FROM Recipes r WHERE title=N'Cơm hải sản' AND accountId='USER0002' AND NOT EXISTS (SELECT 1 FROM Comments c WHERE c.recipeId=r.recipeId AND c.accountId='ADMIN001');
UPDATE UserProfiles SET displayName=CASE accountId WHEN 'ADMIN001' THEN N'Quản trị viên' WHEN 'USER0001' THEN N'Minh Nguyễn' ELSE N'Lan Trần' END,avatar=N'avatar.svg',bio=CASE accountId WHEN 'ADMIN001' THEN N'Quản lý cộng đồng chia sẻ công thức nấu ăn' WHEN 'USER0001' THEN N'Yêu thích món Việt và bữa cơm gia đình' ELSE N'Chia sẻ món chay và món tráng miệng dễ làm' END WHERE accountId IN ('ADMIN001','USER0001','USER0002');
COMMIT;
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
-- Additive fixtures: preserves user-created accounts and recipes.
IF NOT EXISTS(SELECT 1 FROM Accounts WHERE accountId='USER0003' OR email=N'huy@example.com') INSERT Accounts(accountId,username,email,password,roleId,isEnabled) VALUES('USER0003',N'Huy Phạm',N'huy@example.com',N'pbkdf2$210000$h+sXePLHyAyq3U997vaBlg==$ChdFBY80i72lWHoLpKPrulILdHaiSE22gRLAWTvCQHg=',2,1);
IF NOT EXISTS(SELECT 1 FROM Accounts WHERE accountId='LOCK0001' OR email=N'locked@example.com') INSERT Accounts(accountId,username,email,password,roleId,isEnabled) VALUES('LOCK0001',N'Tài khoản bị khóa',N'locked@example.com',N'pbkdf2$210000$p+uqI+mE44AU3I6NO3zPJw==$w6IAd2fTDcd7IRkAZ9fe2JMZeo/8iasp5ogTMrNhaoE=',2,0);
IF NOT EXISTS(SELECT 1 FROM Accounts WHERE accountId='USER0004' OR email=N'mai@example.com') INSERT Accounts(accountId,username,email,password,roleId,isEnabled) VALUES('USER0004',N'Mai Lê',N'mai@example.com',N'pbkdf2$210000$zhhrTzcWlsNCXcxzg57lIQ==$0OFu77Qb/qL38HoC+qSF/a78JSoHmERPaVRm2GT6Y04=',2,1);
INSERT UserProfiles(accountId,displayName,avatar,bio) SELECT accountId,username,N'avatar.svg',N'Tài khoản mẫu để kiểm thử chức năng cộng đồng' FROM Accounts a WHERE a.accountId IN ('USER0003','USER0004','LOCK0001') AND NOT EXISTS(SELECT 1 FROM UserProfiles p WHERE p.accountId=a.accountId);
-- Correct categories, including legacy samples that originally retained their old category IDs.
UPDATE Categories SET categoryName=N'Món nước' WHERE categoryName=N'Đồ uống' AND NOT EXISTS(SELECT 1 FROM Categories WHERE categoryName=N'Món nước');
UPDATE r SET categoryId=c.categoryId FROM Recipes r JOIN (VALUES
(N'Cà ri gà Handi',N'Món chính'),(N'Phở bò',N'Món nước'),(N'Mì Ý sốt bò bằm',N'Món chính'),(N'Salad Shopska',N'Món chay'),(N'Bánh pancake',N'Món tráng miệng'),(N'Súp đậu gà Leblebi',N'Món nước'),(N'Bún cá hồi',N'Món nước'),(N'Đậu hầm rau củ chay',N'Món chay'),(N'Bánh táo nướng',N'Món tráng miệng'),(N'Cơm hải sản',N'Món chính'))v(title,categoryName) ON v.title=r.title JOIN Categories c ON c.categoryName=v.categoryName WHERE r.accountId IN ('USER0001','USER0002');
INSERT Recipes(title,description,ingredients,steps,image,cookingTime,difficulty,accountId,categoryId,isActive,servings,moderationStatus,moderationNote)
SELECT v.title,v.description,N'200 g gạo$300 ml nước dùng$100 g rau củ$Gia vị',N'Rửa sạch nguyên liệu$Nấu gạo với nước dùng$Thêm rau củ, nấu chín rồi nêm vừa ăn',N'recipes/53167.jpg',30,N'Dễ','USER0003',c.categoryId,v.active,2,v.status,v.note
FROM (VALUES
(N'Cơm rau củ chờ duyệt',N'Bài mẫu kiểm thử quy trình duyệt trước khi xuất bản','PENDING',1,NULL),
(N'Cơm rau củ cần bổ sung',N'Bài mẫu bị từ chối và có lý do để tác giả chỉnh sửa','REJECTED',0,N'Cần bổ sung định lượng gia vị và ảnh thành phẩm riêng'),
(N'Cơm rau củ tạm ẩn',N'Bài mẫu kiểm thử ẩn bài và khôi phục hiển thị','HIDDEN',0,N'Tạm ẩn để kiểm tra nội dung'))v(title,description,status,active,note)
CROSS JOIN Categories c WHERE c.categoryName=N'Món chính' AND NOT EXISTS(SELECT 1 FROM Recipes r WHERE r.title=v.title AND r.accountId='USER0003');
INSERT Comments(content,rating,recipeId,accountId)
SELECT v.content,v.rating,r.recipeId,v.actor FROM Recipes r JOIN (VALUES
(N'Phở bò','USER0003',5,N'Nước dùng thơm, hướng dẫn dễ theo dõi'),
(N'Phở bò','USER0004',4,N'Món ngon, có thể thêm ít hành tùy khẩu vị'),
(N'Bún cá hồi','USER0003',4,N'Cá mềm và nước dùng thanh'),
(N'Bánh pancake','USER0004',5,N'Bánh mềm xốp, nên để lửa nhỏ khi nướng'))v(title,actor,rating,content) ON r.title=v.title WHERE NOT EXISTS(SELECT 1 FROM Comments c WHERE c.recipeId=r.recipeId AND c.accountId=v.actor AND c.rating IS NOT NULL);
INSERT Likes(accountId,recipeId) SELECT v.actor,r.recipeId FROM Recipes r JOIN (VALUES(N'Phở bò','USER0003'),(N'Bún cá hồi','USER0003'),(N'Bánh pancake','USER0004'),(N'Cơm hải sản','USER0004'))v(title,actor) ON r.title=v.title WHERE NOT EXISTS(SELECT 1 FROM Likes l WHERE l.accountId=v.actor AND l.recipeId=r.recipeId);
INSERT Favorites(accountId,recipeId) SELECT v.actor,r.recipeId FROM Recipes r JOIN (VALUES(N'Phở bò','USER0003'),(N'Bún cá hồi','USER0003'),(N'Bánh pancake','USER0004'))v(title,actor) ON r.title=v.title WHERE NOT EXISTS(SELECT 1 FROM Favorites f WHERE f.accountId=v.actor AND f.recipeId=r.recipeId);
INSERT Reports(recipeId,accountId,reason) SELECT recipeId,'USER0004',N'Báo cáo mẫu: kiểm tra nguồn ảnh và hướng dẫn của bài đăng' FROM Recipes r WHERE title=N'Phở bò' AND NOT EXISTS(SELECT 1 FROM Reports p WHERE p.recipeId=r.recipeId AND p.accountId='USER0004');
INSERT Reports(commentId,accountId,reason) SELECT TOP 1 commentId,'USER0003',N'Báo cáo mẫu bình luận để thử quy trình tiếp nhận' FROM Comments c WHERE c.accountId='USER0004' AND EXISTS(SELECT 1 FROM Recipes r WHERE r.recipeId=c.recipeId AND r.title=N'Phở bò') AND NOT EXISTS(SELECT 1 FROM Reports p WHERE p.commentId=c.commentId AND p.accountId='USER0003') ORDER BY c.commentId;
UPDATE r SET likeCount=(SELECT COUNT(*) FROM Likes l WHERE l.recipeId=r.recipeId) FROM Recipes r;
-- One non-null star rating per account and recipe, while allowing additional text comments.
;WITH ratings AS (SELECT commentId,ROW_NUMBER() OVER(PARTITION BY accountId,recipeId ORDER BY createdAt DESC,commentId DESC) rn FROM Comments WHERE rating IS NOT NULL)
UPDATE c SET rating=NULL FROM Comments c JOIN ratings r ON r.commentId=c.commentId WHERE r.rn>1;
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID('Comments') AND name='UX_Comments_Rating') CREATE UNIQUE INDEX UX_Comments_Rating ON Comments(accountId,recipeId) WHERE rating IS NOT NULL;
IF NOT EXISTS(SELECT 1 FROM AuditLogs WHERE action='demoSeed') INSERT AuditLogs(actorId,action,target,detail) VALUES('ADMIN001','demoSeed',N'database',N'Chuẩn bị 10 món công khai, 3 bài kiểm duyệt và dữ liệu tương tác mẫu');
COMMIT;
GO
SELECT moderationStatus,COUNT(*) recipeCount FROM Recipes GROUP BY moderationStatus;
DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;
GO
