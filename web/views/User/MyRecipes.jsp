<%-- 
    Document   : MyRecipes
    Created on : Nov 2, 2025, 3:06:50 PM
    Author     : Admin
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<!DOCTYPE html>
<html lang="vi">
    <head>
<meta name="viewport" content="width=device-width, initial-scale=1">
        <meta charset="UTF-8">
        <title>Công Thức Của Tôi</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    </head>
    <body>
        <%@ include file="../includes/navbar.jsp" %>

        <div class="container py-4">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <h3>Công Thức Của Tôi</h3>
                <c:if test="${not empty sessionScope.notice}"><p class="alert alert-info"><c:out value="${sessionScope.notice}"/></p><c:remove var="notice" scope="session"/></c:if>
                <p class="text-muted">Bài mới hoặc đã sửa cần Admin duyệt trước khi hiển thị công khai.</p>
                <a class="btn btn-primary" href="${pageContext.request.contextPath}/recipe-form">+ Tạo công thức</a>
            </div>

            <c:if test="${empty recipes}">
                <div class="alert alert-info">Bạn chưa có công thức nào.</div>
            </c:if>

            <div class="row g-3">
                <c:forEach var="r" items="${recipes}">
                    <div class="col-md-6 col-lg-4">
                        <div class="card h-100">
                            <img class="card-img-top"
                                 src="${(fn:startsWith(r.image,'http') or fn:startsWith(r.image,'/')) ? r.image : pageContext.request.contextPath.concat('/images/').concat(r.image)}"
                                 alt="${r.title}">
                            <div class="card-body d-flex flex-column">
                                <h5 class="card-title"><c:out value="${r.title}"/></h5>
                                <div class="small text-muted mb-2">
                                    Danh mục: <c:out value="${r.category.categoryName}"/> •
                                    Thời gian: <c:out value="${r.cookingTime}"/>'
                                </div>
                                <div class="mt-auto d-flex gap-2">
                                    <a class="btn btn-sm btn-outline-secondary"
                                       href="${pageContext.request.contextPath}/recipe-form?id=${r.recipeId}">
                                        Sửa
                                    </a>

                                    <form method="post" action="${pageContext.request.contextPath}/my-recipes" onsubmit="return confirm('Ẩn công thức này khỏi danh sách công khai?');">
<input type="hidden" name="csrf" value="${sessionScope.csrf}"/>
                                        <input type="hidden" name="id" value="${r.recipeId}">
                                        <input type="hidden" name="action" value="delete">
                                        <button class="btn btn-sm btn-outline-danger" type="submit">Xóa</button>
                                    </form>

                                    <form method="post" action="${pageContext.request.contextPath}/my-recipes">
<input type="hidden" name="csrf" value="${sessionScope.csrf}"/>
                                        <input type="hidden" name="id" value="${r.recipeId}">
                                        <input type="hidden" name="action" value="${r.active ? 'hide' : 'show'}">
                                        <button class="btn btn-sm ${r.active ? 'btn-warning' : 'btn-success'}" type="submit">
                                            ${r.active ? 'Ẩn' : 'Hiện'}
                                        </button>
                                    </form>

                                    <a class="btn btn-sm btn-primary ms-auto"
                                       href="${pageContext.request.contextPath}/recipedetail?id=${r.recipeId}">
                                        Xem
                                    </a>
                                </div>
                            </div>
                            <div class="card-footer small text-muted">
                                Lượt xem: <c:out value="${r.viewCount == null ? 0 : r.viewCount}"/> •
                                Yêu thích: <c:out value="${r.likeCount == null ? 0 : r.likeCount}"/> •
                                Kiểm duyệt: <c:out value="${r.moderationStatus}"/> · <c:out value="${r.moderationNote}"/> · Trạng thái: <span class="badge ${r.active ? 'bg-success' : 'bg-secondary'}">${r.active ? 'Hiển thị' : 'Ẩn'}</span>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </div>

        <%@ include file="../includes/footer.jsp" %>
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    </body>
</html>

