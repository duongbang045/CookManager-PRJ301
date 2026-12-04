# Kiến trúc và phân tích CookManager

## Đề tài và mục tiêu

Website quản lý và chia sẻ công thức nấu ăn giúp tập trung nội dung ẩm thực, tìm món theo nhu cầu, lưu công thức và trao đổi kinh nghiệm. Admin quản lý cộng đồng thông qua kiểm duyệt và báo cáo; dữ liệu kiểm thử minh họa đầy đủ trạng thái nghiệp vụ.

## Kiến trúc

```mermaid
flowchart LR
 Browser[Trình duyệt] --> Guard[RequestGuard: phiên, quyền, CSRF]
 Guard --> Servlet[Servlet Controller]
 Servlet --> DAO[DAO: truy vấn có tham số]
 DAO --> SQL[(SQL Server)]
 Servlet --> JSP[JSP và JSTL]
 JSP --> Browser
 Servlet --> Uploads[Ảnh lưu ngoài WAR]
```

Controller xử lý yêu cầu, Model biểu diễn dữ liệu, JSP hiển thị và DAO truy cập SQL Server. RequestGuard đóng các kết nối tạo trong request ở khối finally. ManagementController dùng giao dịch cho thay đổi quản trị cùng bản ghi audit để tránh lưu thao tác dở dang.

## Quan hệ dữ liệu

```mermaid
erDiagram
 Roles ||--o{ Accounts : grants
 Accounts ||--o| UserProfiles : has
 Accounts ||--o{ Recipes : authors
 Categories ||--o{ Recipes : contains
 Recipes ||--o{ Comments : receives
 Accounts ||--o{ Comments : writes
 Comments o|--o{ Comments : replies
 Accounts ||--o{ Likes : gives
 Recipes ||--o{ Likes : receives
 Accounts ||--o{ Favorites : saves
 Recipes ||--o{ Favorites : saved
 Accounts ||--o{ Reports : submits
 Recipes o|--o{ Reports : flagged
 Comments o|--o{ Reports : flagged
```

`AuditLogs` lưu mã tác nhân, thao tác, đối tượng, ghi chú và thời điểm. Mã tác nhân không có khóa ngoại để giữ lịch sử khi xử lý dữ liệu tài khoản. Reports chỉ trỏ tới một công thức hoặc một bình luận. Khóa kép Likes/Favorites ngăn thao tác trùng; unique filtered index giới hạn một đánh giá sao trên mỗi tài khoản/công thức.

## Ma trận phân quyền

| Thao tác | Khách | User | Admin |
|---|---|---|---|
| Xem bài công khai, tìm kiếm | Có | Có | Có |
| Tạo công thức | Không | Có | Có |
| Sửa công thức | Không | Chỉ bài của mình | Chỉ bài của mình qua form tác giả |
| Duyệt/từ chối/ẩn bài của cộng đồng | Không | Không | Có |
| Thích, lưu, bình luận, báo cáo | Không | Có | Có |
| Chỉnh sửa hồ sơ | Không | Hồ sơ của mình | Hồ sơ của mình |
| Quản lý tài khoản/danh mục/báo cáo | Không | Không | Có |

## Luồng xuất bản

```mermaid
stateDiagram-v2
 [*] --> PENDING: Tạo bài
 PENDING --> APPROVED: Admin duyệt
 PENDING --> REJECTED: Admin từ chối và ghi lý do
 REJECTED --> PENDING: Tác giả sửa và gửi lại
 APPROVED --> PENDING: Tác giả sửa nội dung
 APPROVED --> HIDDEN: Admin tạm ẩn
 HIDDEN --> APPROVED: Admin duyệt lại
```

`isActive` điều khiển việc tác giả tự ẩn bài, còn `moderationStatus` quyết định đã được Admin duyệt hay chưa. Cả hai điều kiện phải thỏa trước khi bài xuất hiện công khai.

## Giới hạn có chủ đích

Gợi ý món dùng truy vấn theo nguyên liệu/danh mục, không khẳng định phù hợp y tế hoặc dinh dưỡng. Upload được lưu trên máy chủ đơn, phù hợp môi trường học tập. Khi triển khai nhiều máy chủ cần kho ảnh chung, HTTPS, quản lý bí mật và cơ chế giới hạn truy cập tập trung. Sao lưu database và thư mục ảnh phải được thực hiện cùng nhau.
