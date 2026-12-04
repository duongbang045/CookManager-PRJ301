<%-- 
    Document   : RecipeDetail
    Created on : Nov 7, 2025, 1:42:30 PM
    Author     : Admin
--%>


<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>


<c:set var="authorDisplayName" value="${author != null ? author.displayName : 'Người dùng'}" />
<c:set var="authorAvatarUrl" value="https://i.pravatar.cc/150?u=default" />

<c:if test="${not empty author and not empty author.avatar and (fn:startsWith(author.avatar,'http') or fn:startsWith(author.avatar,'/'))}">
    <c:set var="authorAvatarUrl" value="${author.avatar}" />
</c:if>
<c:if test="${not empty author and not empty author.avatar and not (fn:startsWith(author.avatar,'http') or fn:startsWith(author.avatar,'/'))}">
    <c:set var="authorAvatarUrl" value="${pageContext.request.contextPath}/images/${author.avatar}" />
</c:if>



<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Chi Tiết Công Thức</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
        <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
        <style>
            .author-mini{
                display:flex;
                align-items:center;
                gap:10px;
                margin-top:6px;
            }
            .author-mini-avatar{
                width:36px;
                height:36px;
                border-radius:50%;
                object-fit:cover;
            }
            .author-mini .byline {
                font-size:.9rem;
                color:#666;
            }
            .recipe-badges .badge-difficulty {
                text-transform:capitalize;
            }

            :root {
                --primary: #ff6b6b;
                --secondary: #feca57;
                --dark: #2d3436;
                --light: #f8f9fa;
            }

            * {
                margin: 0;
                padding: 0;
                box-sizing: border-box;
            }

            body {
                background: #f5f5f5;
                font-family: 'Segoe UI', system-ui, -apple-system, sans-serif;
                color: var(--dark);
            }

            /* Breadcrumb */
            .breadcrumb-section {
                background: white;
                padding: 15px 0;
                border-bottom: 1px solid #ddd;
                margin-bottom: 30px;
            }

            .breadcrumb {
                background: transparent;
                padding: 0;
                margin: 0;
            }

            .breadcrumb-item {
                font-size: 0.9rem;
                color: #666;
            }

            .breadcrumb-item.active {
                color: var(--primary);
                font-weight: 600;
            }

            .breadcrumb-item a {
                color: var(--primary);
                text-decoration: none;
            }

            .breadcrumb-item a:hover {
                text-decoration: underline;
            }

            /* Main Content */
            .recipe-header{
                display: grid;
                grid-template-columns: minmax(260px,340px) 1fr; /* trái: ảnh, phải: info */
                gap: 20px;
                align-items: start;
                padding: 16px;
                background: #fff;
                border: 1px solid #eee;
                border-radius: 12px;
                box-shadow: 0 2px 10px rgba(0,0,0,.04);
            }

            .recipe-header-image{
                width: 100%;
                height: auto;           /* ← quan trọng: bỏ fix height */
                aspect-ratio: 4/3;      /* giữ tỉ lệ đẹp */
                object-fit: cover;
                border-radius: 10px;
                display: block;
            }

            .recipe-header-info {
                padding: 30px;
            }

            .recipe-title {
                font-size: 2rem;
                font-weight: 700;
                color: var(--dark);
                margin-bottom: 15px;
            }

            .recipe-meta-info{
                display: grid;
                grid-template-columns: repeat(4, max-content);
                gap: 10px 12px;
                margin-top: 12px !important; /* giữ margin cũ nếu inline style */
            }
            .meta-block{
                display: inline-flex;
                align-items: center;
                gap: 8px;
                padding: 6px 10px;
                border: 1px solid #eee;
                border-radius: 8px;
                font-size: 13px;
                color: #444;
            }
            .meta-icon{
                color:#888;
            }

            .meta-content h6 {
                font-weight: 600;
                margin: 0;
                font-size: 0.85rem;
                color: #666;
            }

            .meta-content p {
                font-size: 1rem;
                font-weight: 700;
                margin: 0;
                color: var(--dark);
            }

            .recipe-badges{
                display:flex;
                gap:8px;
                flex-wrap:wrap;
                margin:6px 0 8px;
            }

            .badge-category {
                background: var(--secondary);
                color: var(--dark);
                padding: 8px 14px;
                border-radius: 20px;
                font-size: 0.85rem;
                font-weight: 600;
            }

            .badge-difficulty {
                padding: 8px 14px;
                border-radius: 20px;
                font-size: 0.85rem;
                font-weight: 600;
                color: white;
            }

            .badge-difficulty.easy {
                background: #00d2d3;
            }

            .badge-difficulty.medium {
                background: var(--secondary);
                color: var(--dark);
            }

            .badge-difficulty.hard {
                background: var(--primary);
            }

            /* Author Section */
            .author-section {
                display: flex;
                align-items: center;
                gap: 15px;
                padding: 20px;
                background: #f9f9f9;
                border-radius: 8px;
                margin-bottom: 30px;
                border: 1px solid #ddd;
            }

            .author-avatar {
                width: 60px;
                height: 60px;
                border-radius: 50%;
                background: var(--primary);
                display: flex;
                align-items: center;
                justify-content: center;
                color: white;
                font-weight: 700;
                font-size: 1.2rem;
                overflow: hidden;
                flex-shrink: 0;
            }

            .author-avatar img {
                width: 100%;
                height: 100%;
                object-fit: cover;
            }

            .author-info h5 {
                font-weight: 700;
                margin: 0 0 5px;
                color: var(--dark);
            }

            .author-info p {
                margin: 0;
                font-size: 0.85rem;
                color: #666;
            }

            /* Action Buttons */
            .action-buttons {
                display: flex;
                gap: 10px;
                margin-left: auto;
            }

            .btn-action {
                padding: 8px 16px;
                border-radius: 5px;
                border: 1px solid #ddd;
                background: white;
                color: var(--dark);
                cursor: pointer;
                font-weight: 600;
                display: flex;
                align-items: center;
                gap: 6px;
                font-size: 0.9rem;
            }

            .btn-action:hover {
                background: var(--primary);
                color: white;
                border-color: var(--primary);
            }

            /* Two Column Layout */
            .recipe-content {
                display: grid;
                grid-template-columns: 1fr 1fr;
                gap: 30px;
            }

            /* Ingredients Section */
            .ingredients-section {
                background: white;
                border-radius: 8px;
                padding: 25px;
                border: 1px solid #ddd;
            }

            .section-title {
                font-size: 1.3rem;
                font-weight: 700;
                color: var(--dark);
                margin-bottom: 20px;
                padding-bottom: 10px;
                border-bottom: 2px solid var(--primary);
            }

            .ingredients-list {
                list-style: none;
                padding: 0;
            }

            .ingredient-item {
                display: flex;
                align-items: flex-start;
                gap: 10px;
                padding: 8px 0;
                border-bottom: 1px solid #f0f0f0;
            }

            .ingredient-bullet {

                font-weight: bold;
                font-size: 18px;
                line-height: 1;
                margin-top: 2px;
            }

            .ingredient-text {
                font-size: 0.95rem;
                color: #555;
            }

            .ingredient-checkbox {
                width: 20px;
                height: 20px;
                margin-top: 2px;
                cursor: pointer;
                accent-color: var(--primary);
                flex-shrink: 0;
            }

            .ingredient-text {
                font-size: 0.95rem;
                color: #666;
            }

            /* Steps Section */
            .steps-section {
                background: white;
                border-radius: 8px;
                padding: 25px;
                border: 1px solid #ddd;
            }

            .steps-list {
                list-style: none;
                padding: 0;
            }

            .step-item {
                display: flex;
                gap: 15px;
                margin-bottom: 20px;
            }

            .step-number {
                min-width: 40px;
                width: 40px;
                height: 40px;
                background: var(--primary);
                color: white;
                border-radius: 50%;
                display: flex;
                align-items: center;
                justify-content: center;
                font-weight: 700;
                flex-shrink: 0;
            }

            .step-content {
                font-size: 0.95rem;
                color: #666;
                line-height: 1.6;
                padding-top: 5px;
            }

            /* Video Section */
            .video-section {
                background: white;
                border-radius: 8px;
                padding: 25px;
                border: 1px solid #ddd;
                margin-bottom: 30px;
            }

            .video-container {
                position: relative;
                width: 100%;
                padding-bottom: 56.25%;
                height: 0;
                overflow: hidden;
                border-radius: 8px;
                background: #000;
            }

            .video-container iframe {
                position: absolute;
                top: 0;
                left: 0;
                width: 100%;
                height: 100%;
                border: none;
            }



            /* Comments Section */
            .comments-section {
                background: white;
                border-radius: 8px;
                padding: 25px;
                border: 1px solid #ddd;
                margin-top: 30px;
            }

            .comment-form {
                margin-bottom: 25px;
                padding-bottom: 25px;
                border-bottom: 1px solid #ddd;
            }

            .comment-form textarea {
                border: 1px solid #ddd;
                border-radius: 5px;
                padding: 12px;
                font-family: inherit;
                resize: vertical;
                min-height: 100px;
            }

            .comment-form textarea:focus {
                border-color: var(--primary);
                outline: none;
                box-shadow: 0 0 0 2px rgba(255, 107, 107, 0.1);
            }

            .rating-input {
                display: flex;
                gap: 8px;
                margin-bottom: 15px;
            }

            .star {
                font-size: 1.5rem;
                color: #ddd;
                cursor: pointer;
            }

            .star:hover,
            .star.active {
                color: var(--secondary);
            }

            .btn-comment {
                background: var(--primary);
                color: white;
                border: none;
                padding: 10px 20px;
                border-radius: 5px;
                font-weight: 600;
                cursor: pointer;
                margin-top: 10px;
            }

            .btn-comment:hover {
                background: #ff5252;
            }

            .comment-item {
                margin-bottom: 20px;
                padding-bottom: 20px;
                border-bottom: 1px solid #f0f0f0;
            }

            .comment-item:last-child {
                border-bottom: none;
            }

            .comment-header {
                display: flex;
                align-items: center;
                gap: 10px;
                margin-bottom: 10px;
            }

            .comment-avatar {
                width: 40px;
                height: 40px;
                border-radius: 50%;
                background: var(--primary);
                color: white;
                display: flex;
                align-items: center;
                justify-content: center;
                font-weight: 700;
                flex-shrink: 0;
            }

            .comment-user {
                flex: 1;
            }

            .comment-name {
                font-weight: 700;
                color: var(--dark);
                font-size: 0.9rem;
            }

            .comment-date {
                font-size: 0.8rem;
                color: #999;
            }

            .comment-rating {
                color: var(--secondary);
                font-size: 0.85rem;
            }

            .comment-text {
                color: #666;
                font-size: 0.95rem;
                line-height: 1.6;
            }

            /* Responsive */
            @media (max-width: 992px) {
                .recipe-content {
                    grid-template-columns: 1fr;
                }

                .recipe-title {
                    font-size: 1.5rem;
                }



                .author-section {
                    flex-direction: column;
                    text-align: center;
                }

                .action-buttons {
                    margin-left: 0;
                    justify-content: center;
                }
            }

            @media (max-width: 768px) {
                .recipe-meta-info {
                    gap: 15px;
                }

                .recipe-header-info {
                    padding: 20px;
                }
            }
        </style>
    </head>
    <body>


        <%@ include file="../includes/navbar.jsp" %>

        <!-- Breadcrumb -->
        <div class="breadcrumb-section">
            <div class="container">
                <nav aria-label="breadcrumb">
                    <ol class="breadcrumb">
                        <li class="breadcrumb-item"><a href="homepage"><i class="fas fa-home"></i> Trang chủ</a></li>
                        <li class="breadcrumb-item"><a href="listRecipe">Công thức</a></li>
                        <li class="breadcrumb-item active"><c:out value="${recipe.title}" /></li>
                    </ol>
                </nav>
            </div>
        </div>

        <!-- Main Content -->
        <div class="container">
            <!-- Recipe Header -->
            <div class="recipe-header">
                <img
                    src="${(fn:startsWith(recipe.image,'http') or fn:startsWith(recipe.image,'/')) ? recipe.image : pageContext.request.contextPath.concat('/images/').concat(recipe.image)}"
                    alt="${recipe.title}"
                    class="recipe-header-image"
                    loading="lazy">

                <div class="recipe-header-info">
                    <!-- Tiêu đề + badges + author-mini -->
                    <h1 class="recipe-title">${recipe.title}</h1>

                    <div class="recipe-badges">
                        <span class="badge-category">${recipe.category.categoryName}</span>
                        <c:if test="${not empty recipe.difficulty}">
                            <span class="badge-difficulty ${fn:toLowerCase(recipe.difficulty)}">
                                ${recipe.difficulty}
                            </span>
                        </c:if>
                    </div>

                    <!-- Tác giả gọn trong header -->
                    <div class="author-mini">
                        <img src="${authorAvatarUrl}" alt="Ảnh tác giả ${authorDisplayName}" class="author-mini-avatar">
                        <div class="byline">
                            <strong>${authorDisplayName}</strong>
                            •
                            <time datetime="${fn:substringBefore(recipe.createdAt, 'T')}">
                                ${fn:substringBefore(recipe.createdAt, 'T')}
                            </time>


                        </div>
                    </div>

                    <!-- Meta info -->
                    <div class="recipe-meta-info" style="margin-top:18px;">
                        <div class="meta-block">
                            <div class="meta-icon"><i class="fas fa-clock"></i></div>
                            <div class="meta-content">
                                <h6>Thời gian nấu</h6>
                                <p>${recipe.cookingTime} phút</p>
                            </div>
                        </div>
                        <div class="meta-block">
                            <div class="meta-icon"><i class="fas fa-users"></i></div>
                            <div class="meta-content">
                                <h6>Khẩu phần</h6>
                                <p>${recipe.servings} người</p>
                            </div>
                        </div>
                        <div class="meta-block">
                            <div class="meta-icon"><i class="fas fa-eye"></i></div>
                            <div class="meta-content">
                                <h6>Lượt xem</h6>
                                <p>${recipe.viewCount}</p>
                            </div>
                        </div>
                        <div class="meta-block">
                            <div class="meta-icon"><i class="fas fa-heart"></i></div>
                            <div class="meta-content">
                                <h6>Yêu thích</h6>
                                <p>${recipe.likeCount}</p>
                            </div>
                        </div>
                    </div>
                </div>
            </div>


            <!-- Author Section -->
            <div class="author-section">
                <div class="author-avatar">
                    <img src="${authorAvatarUrl}" alt="Ảnh tác giả ${authorDisplayName}">
                </div>
                <div class="author-info">
                    <h5>${authorDisplayName}</h5>
                    <p>Đăng vào
                        <time datetime="${fn:substringBefore(recipe.createdAt, 'T')}">
                            ${fn:substringBefore(recipe.createdAt, 'T')}
                        </time>
                    </p>

                </div>
                <div class="action-buttons">
                    <c:choose>
                        <c:when test="${!loggedIn}">
                            <form action="${pageContext.request.contextPath}/login" method="get" style="display:inline;">
                                <input type="hidden" name="redirect" value="${pageContext.request.contextPath}/recipedetail?id=${recipe.recipeId}" />
                                <button class="btn-action" type="submit" title="Đăng nhập để yêu thích">
                                    <i class="fas fa-heart"></i> Yêu thích
                                </button>
                            </form>
                        </c:when>
                        <c:when test="${liked}">
                            <button class="btn-action" type="button" disabled
                                    style="background: #ff4d6d; color: #fff; border-color: #ff4d6d;">
                                <i class="fas fa-heart" style="color:#fff;"></i> Đã yêu thích
                            </button>
                        </c:when>
                        <c:otherwise>
                            <form action="${pageContext.request.contextPath}/recipedetail" method="post" style="display:inline;">
<input type="hidden" name="csrf" value="${sessionScope.csrf}"/>
                                <input type="hidden" name="id" value="${recipe.recipeId}" />
                                <button class="btn-action" type="submit">
                                    <i class="fas fa-heart"></i> Yêu thích
                                </button>
                            </form>
                        </c:otherwise>
                    </c:choose>
                    <c:choose>

                        <c:when test="${!loggedIn}">
                            <form action="${pageContext.request.contextPath}/login" method="get" style="display:inline;">
                                <input type="hidden" name="redirect" value="${pageContext.request.contextPath}/recipedetail?id=${recipe.recipeId}" />
                                <button class="btn-action" type="submit" title="Đăng nhập để lưu công thức">
                                    <i class="fas fa-bookmark"></i> Lưu công thức
                                </button>
                            </form>
                        </c:when>


                        <c:when test="${favorited}">
                            <form action="${pageContext.request.contextPath}/recipedetail" method="post" style="display:inline;">
<input type="hidden" name="csrf" value="${sessionScope.csrf}"/>
                                <input type="hidden" name="id" value="${recipe.recipeId}" />
                                <input type="hidden" name="op" value="unfavorite" />
                                <button class="btn-action" type="submit"
                                        style="background:#d8f3dc; color:#1b4332; border-color:#b7e4c7;">
                                    <i class="fas fa-bookmark" style="color:#fff;"></i> Đã lưu
                                </button>
                            </form>
                        </c:when>


                        <c:otherwise>
                            <form action="${pageContext.request.contextPath}/recipedetail" method="post" style="display:inline;">
<input type="hidden" name="csrf" value="${sessionScope.csrf}"/>
                                <input type="hidden" name="id" value="${recipe.recipeId}" />
                                <input type="hidden" name="op" value="favorite" />
                                <button class="btn-action" type="submit">
                                    <i class="fas fa-bookmark"></i> Lưu công thức
                                </button>
                            </form>
                        </c:otherwise>
                    </c:choose>
                    <button class="btn-action" type="button">
                        <i class="fas fa-share"></i> Chia sẻ
                    </button>

                </div>
            </div>



            <!-- Video Section -->
            <c:if test="${not empty recipe.videoUrl}">
                <div class="video-section">
                    <h3 class="section-title">Video Hướng Dẫn</h3>
                    <div class="video-container">
                        <c:set var="embedUrl" value="${recipe.videoUrl}" />
                        <c:if test="${fn:contains(recipe.videoUrl, 'watch?v=')}">
                            <c:set var="embedUrl" value="${fn:replace(recipe.videoUrl, 'watch?v=', 'embed/')}" />
                        </c:if>

                        <iframe 
                            src="${embedUrl}" 
                            title="Video hướng dẫn" 
                            frameborder="0"
                            allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
                            allowfullscreen
                            loading="lazy">
                        </iframe>


                    </div>
                </div>
            </c:if>

            <!-- Two Column Content -->
            <div class="recipe-content">
                <!-- Ingredients -->
                <div class="ingredients-section">
                    <h3 class="section-title">Nguyên Liệu</h3>
                    <ul class="ingredients-list">
                        <c:forTokens items="${recipe.ingredients}" delims="$" var="ingredient">
                            <li class="ingredient-item">
                                <span class="ingredient-bullet">•</span>
                                <span class="ingredient-text"><c:out value="${fn:trim(ingredient)}" /></span>
                            </li>
                        </c:forTokens>
                    </ul>
                </div>

                <!-- Steps -->
                <div class="steps-section">
                    <h3 class="section-title">Các Bước Nấu</h3>
                    <ol class="steps-list">
                        <c:forTokens items="${recipe.steps}" delims="$" var="step" varStatus="status">
                            <li class="step-item">
                                <div class="step-number"><c:out value="${status.count}" /></div>
                                <div class="step-content"><c:out value="${fn:trim(step)}" /></div>
                            </li>
                        </c:forTokens>
                    </ol>
                </div>
            </div>

            <!-- Comments Section -->

            <div class="comments-section">
                <h3 class="section-title">Bình luận và đánh giá</h3>
                <p><c:choose><c:when test="${ratingStats.ratingCount>0}">★ <fmt:formatNumber value="${ratingStats.avgRating}" maxFractionDigits="1"/>/5 · ${ratingStats.ratingCount} đánh giá</c:when><c:otherwise>Chưa có đánh giá</c:otherwise></c:choose></p>
                <p class="text-muted">Mỗi tài khoản có một đánh giá cho mỗi món. Bạn có thể sửa đánh giá cũ hoặc bình luận thêm mà không chấm sao.</p>
                <c:if test="${not empty sessionScope.notice}"><div class="alert alert-info"><c:out value="${sessionScope.notice}"/></div><c:remove var="notice" scope="session"/></c:if>
                <c:if test="${not empty sessionScope.account}"><details class="mb-3"><summary>Báo cáo công thức vi phạm</summary><form method="post" action="${pageContext.request.contextPath}/report"><input type="hidden" name="csrf" value="${sessionScope.csrf}"><input type="hidden" name="recipeId" value="${recipe.recipeId}"><textarea class="form-control" name="reason" required maxlength="1000" placeholder="Lý do báo cáo"></textarea><button class="btn btn-outline-danger mt-2">Gửi báo cáo</button></form></details></c:if>


                <c:if test="${not empty sessionScope.account}">
                    <form class="comment-form" method="post" action="${pageContext.request.contextPath}/comments">
<input type="hidden" name="csrf" value="${sessionScope.csrf}"/>
                        <!-- thêm: báo action cho controller -->
                        <input type="hidden" name="action" value="add"/>
                        <!-- thêm: id cho controller (khớp UserRecipeDetailController dùng param id) -->
                        <input type="hidden" name="id" value="${currentRecipeId}"/>
                        <!-- (tuỳ chọn) nếu có reply thì set parentId động -->
                        <input type="hidden" name="parentId" value=""/>

                        <label class="form-label" for="ratingInput">Đánh giá của bạn</label>
                        <div id="ratingInput" class="rating-input">
                            <i class="star far fa-star" data-value="1" aria-label="1 sao"></i>
                            <i class="star far fa-star" data-value="2" aria-label="2 sao"></i>
                            <i class="star far fa-star" data-value="3" aria-label="3 sao"></i>
                            <i class="star far fa-star" data-value="4" aria-label="4 sao"></i>
                            <i class="star far fa-star" data-value="5" aria-label="5 sao"></i>
                        </div>
                        <input type="hidden" name="rating" id="ratingValue" value="0"/>

                        <label class="form-label" for="commentContent">Nội dung bình luận</label>
                        <textarea id="commentContent" name="content" class="form-control"
                                  placeholder="Chia sẻ cảm nhận của bạn..." required></textarea>

                        <button type="submit" class="btn-comment">Gửi bình luận</button>

                        <c:if test="${not empty requestScope.commentMessage}">
                            <div class="alert alert-info mt-3">
                                <c:out value="${requestScope.commentMessage}"/>
                            </div>
                        </c:if>
                    </form>
                </c:if>


                <c:if test="${empty sessionScope.account}">
                    <div class="alert alert-light" role="alert">
                        Bạn cần <a href="${pageContext.request.contextPath}/login">đăng nhập</a> để bình luận.
                    </div>
                </c:if>




                <!-- DANH SÁCH BÌNH LUẬN (bên dưới form) -->
                <h5 style="margin: 5px 0 20px; font-weight: 700;">Bình luận gần đây</h5>

                <c:if test="${empty comments}">
                    <div class="alert alert-light">Chưa có bình luận nào. Hãy là người đầu tiên!</div>
                </c:if>

                <c:forEach var="cmt" items="${comments}">

                    <c:choose>
                        <c:when test="${not empty cmt.account and not empty cmt.account.username}">
                            <c:set var="safeUsername" value="${cmt.account.username}" />
                        </c:when>
                        <c:otherwise>
                            <c:set var="safeUsername" value="User" />
                        </c:otherwise>
                    </c:choose>

                    <c:choose>
                        <c:when test="${not empty cmt.rating}">
                            <c:set var="safeRating" value="${cmt.rating}" />
                        </c:when>
                        <c:otherwise>
                            <c:set var="safeRating" value="0" />
                        </c:otherwise>
                    </c:choose>


                    <c:set var="initialLetter" value="${fn:toUpperCase(fn:substring(safeUsername,0,1))}" />

                    <div class="comment-item">
                        <div class="comment-header">
                            <!-- Avatar chữ cái đầu -->
                            <div class="comment-avatar">
                                <c:out value="${initialLetter}" />
                            </div>

                            <div class="comment-user">
                                <div class="comment-name"><c:out value="${safeUsername}" /></div>
                                <c:set var="datePart" value="${fn:substringBefore(cmt.createdAt, 'T')}" />
                                <c:set var="timePart" value="${fn:substringAfter(cmt.createdAt, 'T')}" />
                                <div class="comment-date">
                                    <time datetime="${cmt.createdAt}">
                                        ${datePart} ${fn:substring(timePart, 0, 5)}
                                    </time>
                                </div>


                            </div>

                            <!-- Rating (không dùng toán tử 3 ngôi trong EL) -->
                            <div class="comment-rating">
                                <c:forEach var="i" begin="1" end="5">
                                    <c:choose>
                                        <c:when test="${i le safeRating}">
                                            <i class="fas fa-star"></i>
                                        </c:when>
                                        <c:otherwise>
                                            <i class="far fa-star"></i>
                                        </c:otherwise>
                                    </c:choose>
                                </c:forEach>
                            </div>
                        </div>

                        <div class="comment-text">
                            <c:out value="${cmt.content}" />
                            <c:if test="${sessionScope.accountId==cmt.account.accountId}"><details><summary>Sửa / gỡ bình luận của tôi</summary><form method="post" action="${pageContext.request.contextPath}/my-comment"><input type="hidden" name="csrf" value="${sessionScope.csrf}"><input type="hidden" name="commentId" value="${cmt.commentId}"><textarea class="form-control" name="content" maxlength="4000" required><c:out value="${cmt.content}"/></textarea><label>Điểm (0 = không đánh giá)</label><input type="number" name="rating" min="0" max="5" value="${cmt.rating}"><button class="btn btn-primary" name="action" value="update">Lưu</button><button class="btn btn-outline-danger" name="action" value="delete" formnovalidate>Gỡ</button></form></details></c:if>
                            <c:if test="${not empty sessionScope.accountId}"><details><summary>Báo cáo bình luận</summary><form method="post" action="${pageContext.request.contextPath}/report"><input type="hidden" name="csrf" value="${sessionScope.csrf}"><input type="hidden" name="recipeId" value="${recipe.recipeId}"><input type="hidden" name="commentId" value="${cmt.commentId}"><input class="form-control" name="reason" maxlength="1000" required placeholder="Lý do"><button class="btn btn-outline-danger mt-2">Gửi báo cáo</button></form></details></c:if>
                        </div>
                    </div>
                </c:forEach>

            </div>


        </div>

        <div style="margin-bottom: 60px;"></div>
        <%@ include file="../includes/footer.jsp" %>

        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
        <script>
            // Rating stars cho form
            (function () {
                const container = document.getElementById('ratingInput');
                if (!container)
                    return;

                const stars = container.querySelectorAll('.star');
                const ratingValue = document.getElementById('ratingValue');

                stars.forEach(star => {
                    star.addEventListener('click', function () {
                        const value = parseInt(this.dataset.value, 10) || 0;
                        ratingValue.value = value;

                        stars.forEach(s => s.classList.remove('active'));
                        // đổi icon far -> fas cho các sao được chọn
                        stars.forEach((s, idx) => {
                            if (idx < value) {
                                s.classList.add('active');
                                s.classList.remove('fa-star-half-alt', 'far');
                                s.classList.add('fas');
                            } else {
                                s.classList.remove('active', 'fas');
                                s.classList.add('far');
                            }
                        });
                    });
                });
            })();
        </script>

    </body>
</html> 