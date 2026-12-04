# CookManager — quản lý và chia sẻ công thức nấu ăn

Ứng dụng Java 17, Servlet/JSP Jakarta, Tomcat 10.1 và SQL Server. Bản này bổ sung quản trị, kiểm duyệt, hồ sơ, ảnh, báo cáo và bộ dữ liệu kiểm thử. Database dùng Unicode `nvarchar`; ảnh món mẫu được lưu trong dự án.

## Chạy trên máy hiện tại

1. SQL Server phải chạy, bật TCP/IP ở cổng 1433 và cho phép SQL Authentication.
2. Mở `database/CookManager_Full.sql` bằng SQL Server Management Studio và Execute, hoặc:

```powershell
& 'C:\Program Files\Microsoft SQL Server\Client SDK\ODBC\180\Tools\Binn\SQLCMD.EXE' -S localhost -E -C -b -f 65001 -i .\database\CookManager_Full.sql
```

3. Cấu hình tài khoản SQL riêng trong `web/WEB-INF/ConnectDB.properties`. Tài khoản chỉ cần `db_datareader` và `db_datawriter` trên database `Project_PRJ301_Topic4`.
4. Build và chạy:

```powershell
.\build-run.ps1 -Run
```

Mở <http://localhost:8080/ProjectPRJTopic4/homepage>. Chờ Tomcat cập nhật WAR sau mỗi lần build; đăng nhập lại nếu phiên bị hủy do deploy.

Nếu máy chưa cấu hình SQL Server, chạy `database/Configure-SqlServer.ps1` **trong PowerShell có quyền Administrator**. Script bật TCP/IP, bật SQL Authentication, khởi động lại dịch vụ SQL Server, chạy SQL đầy đủ, tạo tài khoản database riêng và deploy. Không cần chạy script này khi SQL đã cấu hình đúng.

Các đường dẫn NetBeans/Tomcat trong script tương ứng máy hiện tại. Trên máy khác, cập nhật `nbproject/private/private.properties` và các đường dẫn công cụ. `lib/` chứa JSTL và JDBC, không còn tham chiếu thư viện từ máy tác giả cũ.

## Tài khoản và dữ liệu mẫu

Mật khẩu của các tài khoản mẫu: **`Demo@12345`**. Đây là dữ liệu demo, cần thay mật khẩu khi dùng ngoài môi trường học tập.

| Email | Quyền / trường hợp |
|---|---|
| admin@example.com | Admin: quản trị toàn bộ hệ thống |
| minh@example.com | User: tác giả các món mẫu |
| lan@example.com | User: tác giả và tương tác mẫu |
| huy@example.com | User: có bài chờ duyệt, bị từ chối và tạm ẩn |
| mai@example.com | User: có đánh giá, món đã lưu và báo cáo |
| locked@example.com | Tài khoản bị khóa: không đăng nhập được |

Dataset gồm **10 món công khai có ảnh riêng** và **3 bài phục vụ kiểm thử kiểm duyệt**, 4 danh mục, bình luận/đánh giá, lượt thích, lượt lưu và báo cáo mẫu. Món nước gồm phở bò, bún cá hồi và súp đậu gà. Tên món, ảnh và nguồn ảnh được ghi ở `database/image-sources.json`.

SQL chạy lại không xóa database và không tạo lại cùng bản ghi mẫu. Các món mẫu được chuẩn hóa nội dung/ảnh và danh mục khi chạy seed; không dùng seed để bảo toàn các chỉnh sửa riêng trên chính các món demo này. Bài do người dùng tạo khác được giữ lại. SQL đầy đủ không chứa mật khẩu tài khoản ứng dụng ở dạng văn bản; mật khẩu database nằm trong file cấu hình riêng.

## Chức năng và đường dẫn

| Đường dẫn | Chức năng |
|---|---|
| `/guide` | Hướng dẫn sử dụng và quy trình đăng bài |
| `/homepage` | Trang chủ, món nổi bật, món mới, tác giả |
| `/listRecipe` | Danh sách, phân trang và danh mục |
| `/discover` | Lọc tên/nguyên liệu, nhiều nguyên liệu cách nhau bằng dấu phẩy, danh mục, độ khó, thời gian, sắp xếp; gợi ý theo danh mục đã lưu |
| `/recipedetail?id=...` | Chi tiết, điểm trung bình, thích/lưu, bình luận và báo cáo |
| `/recipe-form` | Tạo công thức, tải ảnh hoặc dùng URL HTTPS |
| `/my-recipes` | Quản lý công thức của chính mình, trạng thái và lý do kiểm duyệt |
| `/favorite-recipes` | Món đã lưu |
| `/profile` | Hồ sơ, ảnh đại diện, email và đổi mật khẩu |
| `/admin` → `/manage` | Dashboard thực tế, bài đăng, tài khoản, danh mục, báo cáo, nhật ký |

Admin có thể duyệt, từ chối có lý do, ẩn và hiện lại bài; chỉnh sửa thông tin/quyền, đặt lại mật khẩu hoặc khóa tài khoản; quản lý danh mục; xử lý báo cáo và gỡ nội dung bình luận vi phạm. Khóa tài khoản thay vì xóa tài khoản có lịch sử giúp giữ liên kết dữ liệu. Tác giả không được sửa/xóa bài của người khác. Admin không tự khóa hoặc hạ quyền tài khoản đang dùng.

Bài mới hoặc chỉnh sửa chuyển về `PENDING`. Danh sách công khai chỉ lấy bài `APPROVED` và `isActive=1`. Tác giả và Admin được xem trước bài riêng; các tài khoản khác nhận 404. Tác giả ẩn/hiện bài không vượt qua quy trình duyệt. Xóa bài trên giao diện tác giả được thực hiện bằng ẩn bài để giữ lịch sử.

Mỗi tài khoản chỉ có một đánh giá sao cho mỗi món; có thể bình luận thêm với 0 sao. Có thể sửa hoặc gỡ bình luận của mình. Ảnh tải lên nhận JPEG/PNG/GIF tối đa 4 MB, kích thước không quá 5000 × 5000; server giải mã và ghi lại thành PNG với tên ngẫu nhiên. Ảnh tải lên được lưu tại `%LOCALAPPDATA%\CookManager\uploads`, không mất khi build WAR.

## Bảo mật và vận hành

- Mật khẩu: PBKDF2-HMAC-SHA256, 210.000 vòng, salt ngẫu nhiên; tự chuyển mật khẩu cũ sang hash khi khởi động.
- Kiểm tra quyền Admin và trạng thái khóa từ database trên mỗi request có đăng nhập; đổi session ID khi đăng nhập.
- Token CSRF cho các thao tác POST; cookie session HttpOnly, timeout 30 phút.
- Truy vấn có tham số, kiểm tra dữ liệu nhập, hiển thị thông báo lỗi thay cho stack trace.
- Đóng kết nối JDBC sau mỗi request; không để DAO giữ kết nối vô thời hạn.
- Ghi nhật ký quản trị, không ghi mật khẩu vào nhật ký.
- Thử đăng nhập sai tối đa 10 lần trong 5 phút trên mỗi phiên. Khi triển khai Internet cần thêm HTTPS, rate limit theo IP/tài khoản và quản lý bí mật cấu hình.

Trang Admin phân trang bài đăng 12 bài/trang; tài khoản, báo cáo và nhật ký hiển thị 100 bản ghi mới nhất. Gợi ý món dựa trên bộ lọc và danh mục đã lưu, không phải hệ thống tư vấn dinh dưỡng hay mô hình AI.

## Kiểm thử

Chạy khi Tomcat đang phục vụ bản WAR mới:

```powershell
python .\tests\test_app.py
```

Bộ kiểm thử HTTP và SQL tạo tài khoản/công thức tạm, kiểm tra phân quyền, mật khẩu hash, CSRF, dữ liệu sai, ảnh tải lên, duyệt/từ chối/ẩn bài, đánh giá, lượt thích/lưu, báo cáo, danh mục và hồ sơ. Dữ liệu tạm được xóa sau kiểm thử; nên dùng database học tập, không chạy trên production. Chi tiết kiểm thử thủ công: `TESTING.md`.

## Sao lưu và khôi phục

```powershell
.\database\Backup-Database.ps1
```

Script lưu `.bak` vào thư mục backup mặc định của SQL Server, dùng COPY_ONLY/CHECKSUM và chạy RESTORE VERIFYONLY. Đồng thời sao lưu `%LOCALAPPDATA%\CookManager\uploads` cùng file cấu hình kết nối; `.bak` không bao gồm ảnh ngoài database.

Khôi phục bằng SSMS: Databases → Restore Database → Device → chọn `.bak`. Chọn database đích mới để kiểm tra trước; chỉ ghi đè database đang dùng sau khi đã sao lưu và dừng ứng dụng. Kiểm tra logical file names và đường dẫn MDF/LDF nếu khôi phục sang máy khác.

## Tài liệu kỹ thuật

`ARCHITECTURE.md` mô tả mô hình dữ liệu, phân quyền và luồng nghiệp vụ. `database/CookManager_Full.sql` là file SQL đầu vào đầy đủ; `Upgrade_Full.sql` và `Test_Data.sql` là các phần riêng cho nâng cấp và dữ liệu kiểm thử.

