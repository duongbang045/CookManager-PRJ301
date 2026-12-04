<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<%-- 
    Document   : RecipeForm
    Created on : Nov 2, 2025, 3:20:01 PM
    Author     : Admin
--%>

<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <title>${mode == 'edit' ? 'Sửa' : 'Tạo'} Công Thức</title>
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
        <style>
            .img-preview {
                width: 100%;
                max-height: 220px;
                object-fit: cover;
                border: 1px solid #eee;
                border-radius: .5rem;
            }
        </style>
    </head>
    <body>
        <%@ include file="../includes/navbar.jsp" %>

        <div class="container py-4">
            <h3 class="mb-3">${mode == 'edit' ? 'Sửa' : 'Tạo'} Công Thức</h3>

            <form method="post" enctype="multipart/form-data" action="${pageContext.request.contextPath}/recipe-form">
<input type="hidden" name="csrf" value="${sessionScope.csrf}"/>
                <c:if test="${mode == 'edit'}">
                    <input type="hidden" name="recipeId" value="${recipe.recipeId}">
                </c:if>

                <div class="mb-3"><label class="form-label">Mô tả món ăn</label><textarea name="description" class="form-control" maxlength="2000" required><c:out value="${recipe.description}"/></textarea></div>
                <div class="row g-4">
                    <div class="col-lg-8">
                        <div class="mb-3">
                            <label class="form-label">Tiêu đề <span class="text-danger">*</span></label>
                            <input class="form-control" name="title" required value="${fn:escapeXml(recipe.title)}">
                        </div>

                        <div class="mb-3">
                            <label class="form-label">Ảnh từ máy (JPEG, PNG, GIF; tối đa 4 MB)</label>
                            <input type="file" class="form-control mb-2" name="photo" accept="image/jpeg,image/png,image/gif">
                            <label class="form-label">URL Ảnh (nếu không tải ảnh)</label>
                            <input class="form-control" id="imageInput" name="image" value="${fn:escapeXml(recipe.image)}"
                                   placeholder="https://... hoặc tên file trong /images">
                            <div class="form-text">Dán URL ảnh online, hoặc tên file đã đặt trong thư mục /images</div>
                        </div>

                        <div class="mb-3">
                            <img id="imgPreview"
                                 class="img-preview"
                                 src="${empty recipe.image ? 'https://via.placeholder.com/800x400?text=Preview' : (recipe.image.startsWith('http') ? recipe.image : pageContext.request.contextPath.concat('/images/').concat(recipe.image))}"
                                 alt="Preview">
                        </div>

                        <div class="mb-3">
                            <label class="form-label">Video URL (YouTube embed)</label>
                            <input class="form-control" name="videoUrl" value="${fn:escapeXml(recipe.videoUrl)}" placeholder="https://www.youtube.com/embed/...">
                        </div>

                        <div class="mb-3">
                            <label class="form-label">Nguyên liệu (mỗi dòng một nguyên liệu)</label>
                            <textarea class="form-control" rows="7" name="ingredients">${fn:escapeXml(recipe.ingredients)}</textarea>
                        </div>

                        <div class="mb-3">
                            <label class="form-label">Các bước (mỗi dòng một bước)</label>
                            <textarea class="form-control" rows="9" name="steps">${fn:escapeXml(recipe.steps)}</textarea>
                        </div>
                    </div>

                    <div class="col-lg-4">
                        <div class="mb-3">
                            <label class="form-label">Danh mục <span class="text-danger">*</span></label>
                            <select class="form-select" name="categoryId" required>
                                <option value="">-- Chọn danh mục --</option>
                                <c:forEach var="c" items="${categories}">
                                    <option value="${c.categoryId}"
                                            ${recipe != null && recipe.category != null && recipe.category.categoryId == c.categoryId ? 'selected' : ''}>
                                        ${c.categoryName}
                                    </option>
                                </c:forEach>
                            </select>
                        </div>

                        <div class="mb-3">
                            <label class="form-label">Mức độ</label>
                            <select class="form-select" name="difficulty">
                                <option ${recipe.difficulty == 'Dễ' ? 'selected' : ''}>Dễ</option>
                                <option ${recipe.difficulty == 'Trung bình' ? 'selected' : ''}>Trung bình</option>
                                <option ${recipe.difficulty == 'Khó' ? 'selected' : ''}>Khó</option>
                            </select>
                        </div>

                        <div class="mb-3">
                            <label class="form-label">Thời gian nấu (phút)</label>
                            <input type="number" min="0" class="form-control" name="cookingTime" value="${recipe.cookingTime}">
                        </div>

                        <div class="mb-4">
                            <label class="form-label">Khẩu phần</label>
                            <input type="number" min="1" class="form-control" name="servings" value="${recipe.servings}">
                        </div>

                        <div class="d-grid gap-2">
                            <button class="btn btn-primary" type="submit">
                                ${mode == 'edit' ? 'Cập nhật' : 'Tạo mới'}
                            </button>
                            <a class="btn btn-outline-secondary" href="${pageContext.request.contextPath}/my-recipes">Hủy</a>
                        </div>
                    </div>
                </div>
            </form>
        </div>

        <%@ include file="../includes/footer.jsp" %>
        <script>
            const imgInput = document.getElementById('imageInput');
            const imgPreview = document.getElementById('imgPreview');
            if (imgInput && imgPreview) {
                imgInput.addEventListener('input', function () {
                    const v = this.value || '';
                    if (!v) {
                        imgPreview.src = 'https://via.placeholder.com/800x400?text=Preview';
                    } else if (v.startsWith('http') || v.startsWith('/')) {
                        imgPreview.src = v;
                    } else {
                        imgPreview.src = '${pageContext.request.contextPath}/images/' + v;
                    }
                });
            }
        </script>
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    </body>
</html>

