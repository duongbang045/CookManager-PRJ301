# Kịch bản kiểm thử CookManager

Mật khẩu mẫu: `Demo@12345`. Sau khi deploy, tải lại trang và đăng nhập lại để lấy session/CSRF mới.

| Trường hợp | Các bước | Kết quả mong đợi |
|---|---|---|
| Khách truy cập | Mở trang chủ, danh sách, chi tiết | Chỉ thấy 10 bài mẫu được duyệt |
| Admin | Đăng nhập admin@example.com → Quản lý Admin | Số liệu lấy từ database; có bài, tài khoản, danh mục, báo cáo, nhật ký |
| User truy cập Admin | Đăng nhập minh@example.com → mở `/manage` | 403, không lộ dữ liệu quản trị |
| Tài khoản khóa | Đăng nhập locked@example.com | Không đăng nhập được |
| Đăng ký | Tạo email mới; sau đó dùng lại email | Lần đầu thành công; lần sau báo trùng |
| Dữ liệu sai | Tên trống, email sai, thời gian âm, khẩu phần 0 | Không tạo dữ liệu không hợp lệ |
| Tạo bài | Đăng nhập User → Tạo công thức → nhập đủ dữ liệu | Bài ở trạng thái PENDING, khách chưa xem được |
| Tải ảnh | Chọn JPEG/PNG/GIF hợp lệ dưới 4 MB | Ảnh xuất hiện sau lưu và tồn tại sau deploy |
| File giả ảnh | Đổi đuôi file văn bản thành jpg rồi tải | Server từ chối |
| Quyền sở hữu | User sửa mã id trong link hoặc POST sang bài người khác | 403; dữ liệu bài gốc giữ nguyên |
| Duyệt bài | Admin duyệt bài mới | Bài hiện công khai; có nhật ký |
| Từ chối | Admin chọn REJECTED và nhập lý do | Bài không công khai; tác giả thấy lý do |
| Ẩn/hiện | Admin ẩn bài rồi duyệt lại | Bài biến mất rồi xuất hiện ở danh sách/chi tiết công khai |
| Sửa bài đã duyệt | Tác giả cập nhật nội dung | Chuyển về PENDING để duyệt lại |
| Danh mục | Admin thêm, đổi tên, thử xóa danh mục có bài | Thêm/đổi tên được; xóa danh mục có bài bị chặn |
| Lọc món | Chọn độ khó, thời gian; nhập `gà,cà chua` | Kết quả chứa các nguyên liệu và phù hợp bộ lọc |
| Lượt lưu/thích | Lưu hoặc thích một bài nhiều lần | Không tạo bản ghi trùng; số lượt thích khớp bảng Likes |
| Đánh giá | Cùng tài khoản gửi 2 đánh giá sao cho một món | Chỉ có một đánh giá sao; vẫn cho bình luận 0 sao |
| Sửa bình luận | Sửa/gỡ bình luận của mình | Cập nhật đúng; không sửa được bình luận người khác |
| Báo cáo | User báo cáo bài/bình luận → Admin xử lý | Báo cáo có trạng thái, kết quả và nhật ký |
| Hồ sơ | Đổi tên, giới thiệu, ảnh đại diện | Lưu và hiển thị lại đúng, không hiện mật khẩu |
| Đổi mật khẩu | Nhập sai rồi đúng mật khẩu hiện tại | Sai bị chặn; đúng đổi được, mật khẩu cũ không đăng nhập được |
| CSRF | Gửi POST không có token | 403 |
| Database không sẵn sàng | Trong môi trường test riêng, cấu hình cổng SQL không đúng rồi chạy bản test | Trang báo lỗi thân thiện, không in stack trace hoặc mật khẩu |
| Giao diện nhỏ | Mở ở độ rộng 375 px và 768 px | Form không tràn; bảng quản trị cuộn ngang khi cần |
| Seed chạy lại | Execute SQL đầy đủ hai lần trên database thử nghiệm | Không trùng mẫu; khóa ngoại hợp lệ |

Không dừng dịch vụ SQL dùng chung chỉ để thử mất kết nối. Dùng bản cấu hình/database test riêng. Các bài fixture có tên “Cơm rau củ chờ duyệt”, “Cơm rau củ cần bổ sung”, “Cơm rau củ tạm ẩn” phục vụ thao tác thủ công; sau khi tự đổi trạng thái, số lượng công khai có thể thay đổi tương ứng.
