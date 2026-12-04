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
