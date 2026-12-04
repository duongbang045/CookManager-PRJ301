"""Prepare ten complete demo recipes, local photos and rerunnable SQL Server seed."""
from pathlib import Path
import json
import urllib.request
from concurrent.futures import ThreadPoolExecutor

ROOT = Path(__file__).resolve().parents[1]
# Images are retrieved from the matching recipe on TheMealDB.
# Instructions below are concise Vietnamese versions for this demonstration.
DATA = [
('52795','Cà ri gà Handi','Cơm chiên trứng','Món chính',40,4,'Trung bình',
'Cà ri gà kiểu Ấn với sốt cà chua, sữa chua và gia vị thơm, dùng cùng cơm nóng',
'600 g thịt gà$2 quả cà chua$1 củ hành tây$100 g sữa chua không đường$15 g gừng$3 tép tỏi$2 thìa cà phê bột cà ri$1 thìa canh dầu ăn$1 thìa cà phê muối',
'Cắt gà thành miếng vừa ăn, băm gừng và tỏi$Ướp gà với sữa chua, bột cà ri và muối trong 15 phút$Phi hành tây với dầu, thêm gừng, tỏi và cà chua băm$Cho gà vào đảo săn, thêm 150 ml nước$Đậy nắp, nấu lửa nhỏ khoảng 25 phút đến khi gà chín hoàn toàn, nêm lại và dùng nóng'),
('53238','Phở bò','Gà kho gừng','Món nước',120,4,'Trung bình',
'Phở bò nước dùng thơm quế hồi, ăn cùng bánh phở và rau thơm',
'1 kg xương bò$400 g thịt bò thái mỏng$600 g bánh phở$1 củ hành tây$50 g gừng$2 hoa hồi$1 thanh quế$2 thìa canh nước mắm$Hành lá, rau mùi và chanh',
'Chần xương 5 phút, rửa sạch rồi cho vào nồi với 3 lít nước$Nướng thơm hành và gừng, cho vào nồi cùng quế và hồi$Hầm nhỏ lửa 90 phút, hớt bọt và nêm nước mắm$Trụng bánh phở, chia vào bát$Nhúng thịt bò trong nước dùng đang sôi đến khi chín, xếp lên bánh phở$Chan nước dùng nóng và thêm rau thơm'),
('52770','Mì Ý sốt bò bằm','Đậu hũ sốt cà chua','Món chính',45,4,'Dễ',
'Mì spaghetti phủ sốt cà chua và thịt bò bằm, phù hợp bữa tối gia đình',
'400 g mì spaghetti$400 g thịt bò bằm$400 g cà chua nghiền$1 củ hành tây$1 củ cà rốt$2 tép tỏi$2 thìa canh dầu ô liu$Muối, tiêu và phô mai tùy khẩu vị',
'Băm nhỏ hành, tỏi và cà rốt$Phi hành và tỏi trong dầu, thêm cà rốt và đảo 3 phút$Cho thịt bò vào xào đến chín, thêm cà chua và 100 ml nước$Nấu sốt lửa nhỏ 20 phút, nêm muối và tiêu$Luộc mì theo hướng dẫn trên bao bì rồi để ráo$Trộn mì với sốt nóng, rắc phô mai nếu thích'),
('53491','Salad Shopska','Salad rau củ','Món chay',15,2,'Dễ',
'Salad rau củ kiểu Bulgaria với dưa chuột, cà chua và phô mai trắng',
'2 quả cà chua$1 quả dưa chuột$1 quả ớt chuông$Nửa củ hành tím$80 g phô mai feta$1 thìa canh dầu ô liu$1 thìa canh nước chanh$Một ít rau mùi tây',
'Rửa sạch rau, để ráo nước$Cắt cà chua, dưa chuột và ớt chuông thành miếng vừa ăn$Thái mỏng hành, trộn với rau trong tô$Hòa dầu ô liu với nước chanh rồi rưới lên salad$Rắc phô mai vụn và rau mùi tây, dùng ngay'),
('52854','Bánh pancake','Chè đậu xanh','Món tráng miệng',25,3,'Dễ',
'Bánh pancake mềm xốp dùng cho bữa sáng hoặc món tráng miệng',
'150 g bột mì$200 ml sữa tươi$1 quả trứng$20 g đường$5 g bột nở$20 g bơ đun chảy$Một nhúm muối$Mật ong và trái cây để ăn kèm',
'Trộn bột mì, bột nở, đường và muối trong tô$Đánh trứng với sữa và bơ, đổ vào hỗn hợp bột$Khuấy vừa hòa quyện rồi để bột nghỉ 5 phút$Làm nóng chảo chống dính ở lửa nhỏ, múc từng phần bột$Khi mặt bánh nổi bọt thì lật, nấu thêm 1 đến 2 phút cho chín$Dùng bánh với trái cây và một ít mật ong'),
('52973','Súp đậu gà Leblebi','Sữa chua trái cây','Món nước',35,4,'Dễ',
'Súp đậu gà kiểu Tunisia với cà chua, thì là và nước dùng rau củ',
'500 g đậu gà đã nấu chín$2 quả cà chua$1 củ hành tây$3 tép tỏi$1 lít nước dùng rau củ$1 thìa cà phê bột thì là$2 thìa canh dầu ô liu$Muối, tiêu và chanh',
'Băm hành, tỏi và cà chua$Phi hành và tỏi trong dầu cho thơm$Thêm cà chua và bột thì là, đảo 3 phút$Cho đậu gà và nước dùng vào, đun sôi rồi hạ lửa$Nấu 20 phút, nghiền nhẹ một phần đậu để súp sánh$Nêm muối và tiêu, thêm nước chanh trước khi dùng'),
('53234','Bún cá hồi','Sinh tố xoài','Món nước',35,3,'Trung bình',
'Bún cá hồi với nước dùng cà chua, rau thơm và vị chua nhẹ',
'450 g phi lê cá hồi$450 g bún$3 quả cà chua$1 củ hành tím$1 lít nước dùng$1 thìa canh nước mắm$1 thìa canh nước cốt chanh$Hành lá và thì là',
'Kiểm tra và gỡ hết xương cá, cắt cá thành miếng$Thái cà chua múi cau, băm hành tím$Phi hành, xào cà chua rồi thêm nước dùng$Đun sôi, cho cá vào và nấu lửa vừa khoảng 8 đến 10 phút đến khi chín$Nêm nước mắm và nước chanh, thêm rau thơm$Trụng bún, chia bát rồi chan nước dùng và cá'),
('52867','Đậu hầm rau củ chay','Nước chanh','Món chay',40,4,'Dễ',
'Món đậu hầm cà chua và rau củ giàu hương vị, dùng kèm cơm hoặc bánh mì',
'400 g đậu đỏ đã nấu chín$200 g ngô hạt$1 quả ớt chuông$1 củ hành tây$400 g cà chua nghiền$2 tép tỏi$1 thìa cà phê bột paprika$1 thìa canh dầu ăn$300 ml nước dùng rau củ',
'Cắt nhỏ hành và ớt chuông, băm tỏi$Phi hành và tỏi trong dầu, thêm ớt chuông$Cho cà chua, paprika và nước dùng vào nồi$Thêm đậu và ngô, đun sôi rồi hạ lửa$Hầm 25 phút, khuấy thỉnh thoảng để không bén đáy$Nêm vừa ăn rồi dùng nóng với cơm'),
('53575','Bánh táo nướng',None,'Món tráng miệng',70,6,'Trung bình',
'Bánh táo nướng vỏ giòn, nhân táo thơm quế cho buổi trà chiều',
'2 tấm bột bánh pie làm sẵn$4 quả táo$60 g đường$1 thìa cà phê bột quế$1 thìa canh nước chanh$1 thìa canh bột bắp$1 quả trứng để quét mặt bánh',
'Làm nóng lò ở 180 độ C$Gọt táo, bỏ lõi và cắt lát$Trộn táo với đường, quế, nước chanh và bột bắp$Lót một tấm bột vào khuôn, cho nhân táo vào$Phủ tấm bột còn lại, ép mép và rạch vài đường thoát hơi$Quét trứng, nướng 40 đến 45 phút đến khi vỏ vàng và nhân chín$Để bánh nguội 15 phút trước khi cắt'),
('53167','Cơm hải sản',None,'Món chính',45,4,'Trung bình',
'Cơm nấu cùng tôm, mực và rau củ, thích hợp cho bữa ăn cuối tuần',
'300 g gạo$200 g tôm đã bóc vỏ$200 g mực làm sạch$1 quả ớt chuông$1 củ hành tây$2 quả cà chua$700 ml nước dùng$2 thìa canh dầu ô liu$2 tép tỏi$Muối và tiêu',
'Vo gạo, để ráo và cắt nhỏ rau củ$Phi hành và tỏi trong dầu, thêm cà chua và ớt chuông$Cho gạo vào đảo 2 phút rồi thêm nước dùng nóng$Nấu lửa nhỏ có đậy nắp khoảng 15 phút$Xếp tôm và mực lên trên, nấu thêm 8 đến 10 phút đến khi hải sản chín$Tắt bếp, để nghỉ 5 phút rồi xới nhẹ và dùng nóng')
]

def quote(value):
    return "N'" + str(value).replace("'", "''") + "'"

def fetch(row):
    meal_id = row[0]
    with urllib.request.urlopen('https://www.themealdb.com/api/json/v1/1/lookup.php?i=' + meal_id, timeout=40) as response:
        meal = json.load(response)['meals'][0]
    filename = 'recipes/' + meal_id + '.jpg'
    target = ROOT / 'web/images' / filename
    target.parent.mkdir(parents=True, exist_ok=True)
    with urllib.request.urlopen(meal['strMealThumb'], timeout=40) as response:
        target.write_bytes(response.read())
    return filename, meal

photos = list(ThreadPoolExecutor(max_workers=5).map(fetch, DATA))
sql = ['USE Project_PRJ301_Topic4;', 'GO', 'SET XACT_ABORT ON;', 'BEGIN TRANSACTION;']
sources = []
for index, (row, (image, meal)) in enumerate(zip(DATA, photos)):
    meal_id, title, old_title, category, minutes, servings, difficulty, description, ingredients, steps = row
    author = 'USER0001' if index % 2 == 0 else 'USER0002'
    # Existing original seed ownership alternates differently; preserve the original author.
    old_authors = ['USER0001','USER0001','USER0002','USER0002','USER0001','USER0002','USER0002','USER0001']
    if index < 8:
        author = old_authors[index]
    sql.append(f"IF NOT EXISTS (SELECT 1 FROM Categories WHERE categoryName={quote(category)}) INSERT Categories(categoryName) VALUES ({quote(category)});")
    if old_title:
        sql.append(f"UPDATE Recipes SET title={quote(title)} WHERE title={quote(old_title)} AND accountId='{author}' AND NOT EXISTS (SELECT 1 FROM Recipes WHERE title={quote(title)} AND accountId='{author}');")
    sql.append(f"IF NOT EXISTS (SELECT 1 FROM Recipes WHERE title={quote(title)} AND accountId='{author}') INSERT Recipes(title,ingredients,steps,accountId,categoryId) SELECT {quote(title)},N'',N'','{author}',categoryId FROM Categories WHERE categoryName={quote(category)};")
    sql.append(f"UPDATE Recipes SET categoryId=(SELECT categoryId FROM Categories WHERE categoryName={quote(category)}),description={quote(description)},ingredients={quote(ingredients)},steps={quote(steps)},image={quote(image)},cookingTime={minutes},difficulty={quote(difficulty)},servings={servings},videoUrl=NULL,isActive=1 WHERE title={quote(title)} AND accountId='{author}';")
    sql.append(f"INSERT Comments(content,rating,recipeId,accountId) SELECT N'Hướng dẫn rõ ràng, món ăn ngon và dễ thực hiện!',5,recipeId,'ADMIN001' FROM Recipes r WHERE title={quote(title)} AND accountId='{author}' AND NOT EXISTS (SELECT 1 FROM Comments c WHERE c.recipeId=r.recipeId AND c.accountId='ADMIN001');")
    sources.append({'title': title, 'sourceTitle': meal['strMeal'], 'source': 'https://www.themealdb.com/meal/' + meal_id, 'imageSource': meal['strMealThumb'], 'localImage': 'web/images/' + image})
sql += ["UPDATE UserProfiles SET displayName=CASE accountId WHEN 'ADMIN001' THEN N'Quản trị viên' WHEN 'USER0001' THEN N'Minh Nguyễn' ELSE N'Lan Trần' END,avatar=N'avatar.svg',bio=CASE accountId WHEN 'ADMIN001' THEN N'Quản lý cộng đồng chia sẻ công thức nấu ăn' WHEN 'USER0001' THEN N'Yêu thích món Việt và bữa cơm gia đình' ELSE N'Chia sẻ món chay và món tráng miệng dễ làm' END WHERE accountId IN ('ADMIN001','USER0001','USER0002');", 'COMMIT;', 'GO']
seed = 'SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON; SET ANSI_PADDING ON; SET ANSI_WARNINGS ON; SET ARITHABORT ON; SET CONCAT_NULL_YIELDS_NULL ON; SET NUMERIC_ROUNDABORT OFF;\nGO\n' + '\n'.join(sql) + '\n'
category_migration = ROOT / 'database/Rename_Category_MonNuoc.sql'
if category_migration.exists():
    seed += category_migration.read_text(encoding='utf-8-sig') + '\n'
(ROOT / 'database/Seed_10_Recipes.sql').write_text(seed, encoding='utf-8-sig')
(ROOT / 'database/image-sources.json').write_text(json.dumps(sources, ensure_ascii=False, indent=2), encoding='utf-8')
base_path = ROOT / 'database/Project_PRJ301_Topic4.sql'
base = base_path.read_text(encoding='utf-8-sig')
marker = 'INSERT dbo.Recipes('
if marker in base:
    base = base[:base.index(marker)] + 'COMMIT;\nGO\n-- Recipe seed\n' + seed
elif '-- Recipe seed' in base:
    base = base.split('-- Recipe seed', 1)[0] + '-- Recipe seed\n' + seed
else:
    # Existing generated scripts have the second USE statement after base setup.
    base = base[:base.index('USE Project_PRJ301_Topic4;', base.index('COMMIT;'))] + '-- Recipe seed\n' + seed
base_path.write_text(base, encoding='utf-8-sig')
images = ROOT / 'web/images'
images.mkdir(exist_ok=True)
(images / 'avatar.svg').write_bytes((ROOT / 'web/assets/avatar.svg').read_bytes())
print('Prepared 10 recipes, 10 local photos and SQL scripts')
