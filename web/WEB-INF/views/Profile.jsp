<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>Hồ sơ cá nhân - CookManager</title>
        <style>
            body { background: #fff8f1; color: #343434; }
            .profile-card { max-width: 720px; margin: 48px auto; padding: 32px;
                background: white; border-radius: 20px; box-shadow: 0 8px 32px #0000000d; }
            .profile-card h1 { font-size: 1.8rem; margin-bottom: 24px; }
            .profile-card dt { color: #666; margin-top: 16px; }
            .profile-card dd { overflow-wrap: anywhere; white-space: pre-wrap; }
            .profile-card .links { display: flex; flex-wrap: wrap; gap: 12px; margin-top: 28px; }
        </style>
    </head>
    <body>
        <jsp:include page="/views/includes/navbar.jsp" />
        <main class="container">
            <section class="profile-card" aria-labelledby="profile-title">
                <h1 id="profile-title">Hồ sơ cá nhân</h1>
                <c:choose><c:when test="${empty profile.avatar}"><c:set var="profileAvatarUrl" value="${pageContext.request.contextPath}/images/avatar.svg"/></c:when><c:when test="${profile.avatar.startsWith('/') or profile.avatar.startsWith('https://')}"><c:set var="profileAvatarUrl" value="${profile.avatar}"/></c:when><c:otherwise><c:set var="profileAvatarUrl" value="${pageContext.request.contextPath}/images/${profile.avatar}"/></c:otherwise></c:choose>
                <img src="<c:out value='${profileAvatarUrl}'/>" alt="Ảnh đại diện" width="96" height="96" style="border-radius:50%;object-fit:cover;margin-bottom:20px">
                <c:if test="${not empty sessionScope.notice}"><div class="alert alert-info"><c:out value="${sessionScope.notice}"/></div><c:remove var="notice" scope="session"/></c:if>
                <dl>
                    <dt>Tên hiển thị</dt>
                    <dd><c:out value="${empty profile.displayName ? profileAccount.username : profile.displayName}" /></dd>
                    <dt>Tên tài khoản</dt>
                    <dd><c:out value="${profileAccount.username}" /></dd>
                    <dt>Email</dt>
                    <dd><c:out value="${profileAccount.email}" /></dd>
                    <dt>Vai trò</dt>
                    <dd><c:out value="${profileAccount.role.roleName}" /></dd>
                    <dt>Ngày tham gia</dt>
                    <dd><c:out value="${profileAccount.createdAt.toLocalDate()}" /></dd>
                    <dt>Giới thiệu</dt>
                    <dd><c:out value="${empty profile.bio ? 'Chưa có giới thiệu.' : profile.bio}" /></dd>
                </dl>
                <details><summary>Chỉnh sửa hồ sơ và mật khẩu</summary>
                    <form method="post" enctype="multipart/form-data">
                        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                        <label class="form-label mt-3">Tên tài khoản</label><input class="form-control" name="username" required maxlength="100" value="<c:out value='${profileAccount.username}'/>">
                        <label class="form-label mt-3">Email</label><input class="form-control" type="email" name="email" required maxlength="254" value="<c:out value='${profileAccount.email}'/>">
                        <label class="form-label mt-3">Tên hiển thị</label><input class="form-control" name="displayName" required maxlength="100" value="<c:out value='${empty profile.displayName ? profileAccount.username : profile.displayName}'/>">
                        <label class="form-label mt-3">Giới thiệu</label><textarea class="form-control" name="bio" maxlength="2000"><c:out value="${profile.bio}"/></textarea>
                        <label class="form-label mt-3">Ảnh đại diện (JPEG, PNG, GIF; tối đa 4 MB)</label><input class="form-control" name="photo" type="file" accept="image/jpeg,image/png,image/gif">
                        <label class="form-label mt-3">Mật khẩu hiện tại (bắt buộc khi đổi email hoặc mật khẩu)</label><input class="form-control" name="currentPassword" type="password" autocomplete="current-password" maxlength="128">
                        <label class="form-label mt-3">Mật khẩu mới (tùy chọn)</label><input class="form-control" name="newPassword" type="password" autocomplete="new-password" minlength="8" maxlength="128">
                        <button class="btn btn-login mt-3">Lưu hồ sơ</button>
                    </form>
                </details>
                <div class="links">
                    <a class="btn btn-login" href="${pageContext.request.contextPath}/my-recipes">Công thức của tôi</a>
                    <a class="btn btn-register" href="${pageContext.request.contextPath}/favorite-recipes">Món ăn yêu thích</a>
                    <a class="btn btn-light" href="${pageContext.request.contextPath}/homepage">Trang chủ</a>
                </div>
            </section>
        </main>
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    </body>
</html>
