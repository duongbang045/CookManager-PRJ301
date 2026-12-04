<%-- 
    Document   : ListRecipe
    Created on : Oct 24, 2025, 11:18:57 AM
    Author     : Admin
--%>

<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>



<!DOCTYPE html>
<html lang="vi">    
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Danh Sách Công Thức</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
        <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
        <style>
            .filter-pills {
                display: flex;
                flex-wrap: wrap;
                gap: 8px;
                margin-bottom: 16px;
            }

            .filter-pills .pill {
                display: inline-block;
                padding: 6px 14px;
                border: 1px solid #ddd;
                border-radius: 20px;
                background-color: #f8f8f8;
                color: #333;
                text-decoration: none;
                font-size: 14px;
                transition: all 0.2s ease;
            }

            .filter-pills .pill:hover {
                background-color: #e6e6e6;
            }

            .filter-pills .pill.active {
                background-color: #4CAF50; /* xanh nhẹ */
                color: #fff;
                border-color: #4CAF50;
                font-weight: 500;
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

            /* Hero Section */
            .hero-section {
                background: linear-gradient(135deg, var(--primary) 0%, var(--secondary) 100%);
                padding: 50px 0 30px;
                text-align: center;
                color: white;
            }

            .hero-title {
                font-size: 2.5rem;
                font-weight: 700;
                margin-bottom: 10px;
            }

            .hero-subtitle {
                font-size: 1rem;
                font-weight: 400;
                opacity: 0.9;
            }

            /* Search Container */
            .search-container {
                max-width: 100%;
                margin: -25px auto 30px;
                position: relative;
                z-index: 10;
            }

            .search-card {
                background: white;
                border-radius: 8px;
                padding: 20px;
                border: 1px solid #ddd;
            }

            .search-input {
                border: 1px solid #ddd;
                border-radius: 5px;
                padding: 10px 15px;
                font-size: 0.95rem;
                width: 100%;
            }

            .search-input:focus {
                border-color: var(--primary);
                box-shadow: 0 0 0 2px rgba(255, 107, 107, 0.1);
                outline: none;
            }

            .btn-modern {
                border-radius: 5px;
                padding: 10px 20px;
                font-weight: 600;
                border: none;
                cursor: pointer;
                background: var(--primary);
                color: white;
            }

            .btn-modern:hover {
                background: #ff5252;
            }

            .filter-pills {
                display: flex;
                gap: 10px;
                flex-wrap: wrap;
                margin-top: 12px;
            }

            .pill {
                background: #f0f0f0;
                border: 1px solid #ddd;
                border-radius: 20px;
                padding: 8px 16px;
                cursor: pointer;
                font-size: 0.9rem;
                font-weight: 500;
            }

            .pill:hover {
                background: #e0e0e0;
            }

            .pill.active {
                background: var(--secondary);
                border-color: var(--secondary);
                color: var(--dark);
            }

            /* Stats Bar */
            .stats-bar {
                display: flex;
                justify-content: space-between;
                align-items: center;
                padding: 15px 0 10px;
                border-bottom: 1px solid #ddd;
                margin-bottom: 20px;
            }

            .results-count {
                font-size: 0.95rem;
                color: #666;
            }

            .results-count strong {
                color: var(--primary);
                font-weight: 700;
                font-size: 1.1rem;
            }

            .sort-dropdown {
                border: 1px solid #ddd;
                border-radius: 5px;
                padding: 8px 12px;
                background: white;
                font-weight: 500;
                font-size: 0.9rem;
                cursor: pointer;
            }

            .sort-dropdown:hover {
                border-color: var(--primary);
            }

            /* Recipe Grid */
            .recipe-grid {
                display: grid;
                grid-template-columns: repeat(4, 1fr);
                gap: 20px;
                padding: 20px 0 40px;
            }

            /* Recipe Card */
            .recipe-card-modern {
                background: white;
                border-radius: 8px;
                overflow: hidden;
                border: 1px solid #ddd;
                display: flex;
                flex-direction: column;
            }

            .recipe-card-modern:hover {
                border-color: var(--primary);
                box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
            }

            .recipe-image-container {
                position: relative;
                height: 180px;
                overflow: hidden;
            }

            .recipe-image-container img {
                width: 100%;
                height: 100%;
                object-fit: cover;
            }

            .recipe-card-modern:hover .recipe-image-container img {
                transform: scale(1.03);
            }

            .image-overlay {
                position: absolute;
                top: 0;
                left: 0;
                right: 0;
                bottom: 0;
                background: linear-gradient(to bottom, transparent 0%, rgba(0,0,0,0.2) 100%);
            }

            .recipe-badges {
                position: absolute;
                top: 10px;
                left: 10px;
                right: 10px;
                display: flex;
                justify-content: space-between;
                gap: 8px;
            }

            .badge-modern {
                background: rgba(255, 255, 255, 0.9);
                color: var(--dark);
                padding: 5px 10px;
                border-radius: 4px;
                font-size: 0.75rem;
                font-weight: 600;
                border: 1px solid #ddd;
            }

            .difficulty-badge {
                padding: 5px 10px;
                border-radius: 4px;
                font-size: 0.75rem;
                font-weight: 600;
                border: none;
            }

            .difficulty-easy {
                background: #00d2d3;
                color: white;
            }

            .difficulty-medium {
                background: var(--secondary);
                color: var(--dark);
            }

            .difficulty-hard {
                background: var(--primary);
                color: white;
            }

            /* Recipe Content */
            .recipe-content {
                padding: 15px;
                display: flex;
                flex-direction: column;
                flex-grow: 1;
            }

            .recipe-title-modern {
                font-size: 1.05rem;
                font-weight: 700;
                color: var(--dark);
                margin-bottom: 10px;
                line-height: 1.3;
                display: -webkit-box;
                -webkit-line-clamp: 2;
                -webkit-box-orient: vertical;
                overflow: hidden;
                min-height: 40px;
            }

            .recipe-author {
                display: flex;
                align-items: center;
                gap: 10px;
                margin-bottom: 10px;
                padding-bottom: 10px;
                border-bottom: 1px solid #f0f0f0;
            }

            .author-avatar {
                width: 32px;
                height: 32px;
                border-radius: 50%;
                background: var(--primary);
                color: white;
                display: flex;
                align-items: center;
                justify-content: center;
                font-weight: 700;
                font-size: 0.75rem;
                flex-shrink: 0;
                overflow: hidden;
            }

            .author-avatar img {
                width: 100%;
                height: 100%;
                object-fit: cover;
            }

            .author-info {
                flex: 1;
                min-width: 0;
            }

            .author-name {
                font-weight: 600;
                color: var(--dark);
                font-size: 0.8rem;
                overflow: hidden;
                text-overflow: ellipsis;
                white-space: nowrap;
            }

            .author-date {
                font-size: 0.7rem;
                color: #999;
            }

            /* Recipe Meta Grid */
            .recipe-meta-grid {
                display: grid;
                grid-template-columns: repeat(2, 1fr);
                gap: 8px;
                margin-bottom: 10px;
            }

            .meta-item {
                display: flex;
                align-items: center;
                gap: 5px;
                color: #666;
                font-size: 0.75rem;
            }

            .meta-item i {
                color: var(--primary);
                width: 12px;
            }

            /* View Button */
            .btn-view-modern {
                width: 100%;
                padding: 10px;
                background: var(--primary);
                color: white;
                border: none;
                border-radius: 5px;
                font-weight: 600;
                font-size: 0.85rem;
                margin-top: auto;
                cursor: pointer;
                text-decoration: none;
                display: block;
                text-align: center;
            }

            .btn-view-modern:hover {
                background: #ff5252;
                color: white;
            }

            /* Pagination */
            .pagination-modern {
                display: flex;
                justify-content: center;
                gap: 8px;
                padding: 30px 0;
            }

            .page-btn {
                width: 38px;
                height: 38px;
                border-radius: 5px;
                border: 1px solid #ddd;
                background: white;
                color: var(--dark);
                display: flex;
                align-items: center;
                justify-content: center;
                font-weight: 600;
                cursor: pointer;
                font-size: 0.9rem;
            }

            .page-btn:hover {
                border-color: var(--primary);
                color: var(--primary);
            }

            .page-btn.active {
                background: var(--primary);
                border-color: var(--primary);
                color: white;
            }

            /* Responsive Design */
            @media (max-width: 1400px) {
                .recipe-grid {
                    grid-template-columns: repeat(3, 1fr);
                }
            }

            @media (max-width: 992px) {
                .hero-title {
                    font-size: 2rem;
                }

                .recipe-grid {
                    grid-template-columns: repeat(2, 1fr);
                }
            }

            @media (max-width: 768px) {
                .hero-title {
                    font-size: 1.6rem;
                }

                .stats-bar {
                    flex-direction: column;
                    gap: 10px;
                    align-items: flex-start;
                }

                .recipe-grid {
                    grid-template-columns: 1fr;
                }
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
        </style>
    </head>
    <body>


        <%@ include file="../includes/navbar.jsp" %>
        <div class="breadcrumb-section">
            <div class="container">
                <nav aria-label="breadcrumb">
                    <ol class="breadcrumb">
                        <li class="breadcrumb-item"><a href="homepage"><i class="fas fa-home"></i> Trang chủ</a></li>
                        <li class="breadcrumb-item"><a href="listRecipe">Công thức</a></li>
                    </ol>
                </nav>
            </div>
        </div>

        <!-- Hero Section hiển thị Category khi lọc: -->
        <section class="hero-section">
            <div class="hero-content">
                <h1 class="hero-title">
                    <c:choose>
                        <c:when test="${not empty currentCategory}">${currentCategory.categoryName}</c:when>
                        <c:otherwise>Khám Phá Ẩm Thực</c:otherwise>
                    </c:choose>
                </h1>
                <p class="hero-subtitle">
                    <c:choose>
                        <c:when test="${not empty currentCategory}">
                            Công thức thuộc danh mục: ${currentCategory.categoryName}
                        </c:when>
                        <c:otherwise>Hàng ngàn công thức nấu ăn từ khắp nơi trên thế giới</c:otherwise>
                    </c:choose>
                </p>
            </div>
        </section>


        <!-- Main Content -->
        <div class="container">
            <!-- Search Container -->
            <div class="search-container">
                <div class="search-card">
                    <form method="get" action="listRecipe">
                        <div class="row g-3">
                            <div class="col-md-9">
                                <input type="text" class="form-control search-input" name="search"
                                       value="${fn:escapeXml(search)}"
                                       placeholder="Tìm kiếm công thức, nguyên liệu, món ăn...">
                            </div>
                            <div class="col-md-3">
                                <button type="submit" class="btn btn-modern w-100">
                                    <i class="fas fa-search me-2"></i>Tìm Kiếm
                                </button>
                            </div>
                        </div>


                        <!-- Pills động -->
                        <div class="filter-pills" style="margin-top:12px">
                            <!-- Tất cả -->
                            <c:url var="allUrl" value="listRecipe">
                                <c:if test="${not empty search}">
                                    <c:param name="search" value="${search}" />
                                </c:if>
                            </c:url>
                            <a class="pill ${empty categoryId ? 'active' : ''}" href="${allUrl}">Tất cả</a>



                            <!-- Theo danh mục -->
                            <c:forEach var="cat" items="${categories}">
                                <c:url var="catUrl" value="listRecipe">
                                    <c:param name="categoryId" value="${cat.categoryId}" />
                                    <c:if test="${not empty search}">
                                        <c:param name="search" value="${search}" />
                                    </c:if>
                                </c:url>
                                <a class="pill ${categoryId == cat.categoryId ? 'active' : ''}" href="${catUrl}">
                                    <c:out value="${cat.categoryName}" />
                                </a>
                            </c:forEach>
                        </div>

                    </form>

                </div>
            </div>

            <!-- Stats Bar -->
            <div class="stats-bar">
                <div class="results-count">
                    Hiển thị <strong><c:out value="${totalRecipes}" /></strong> công thức
                </div>

                <form method="get" action="listRecipe" id="sortForm">
                    <input type="hidden" name="search" value="${fn:escapeXml(search)}"/>
                    <c:if test="${not empty categoryId}">
                        <input type="hidden" name="categoryId" value="${categoryId}"/>
                    </c:if>
                    <!-- khi đổi sort thì về trang 1 -->
                    <input type="hidden" name="page" value="1"/>

                    <select class="sort-dropdown" name="sort" onchange="document.getElementById('sortForm').submit()">
                        <option value="new"     ${sort eq 'new' ? 'selected' : ''}>Mới nhất</option>
                        <option value="popular" ${sort eq 'popular' ? 'selected' : ''}>Phổ biến nhất</option>
                        <option value="rating"  ${sort eq 'rating' ? 'selected' : ''}>Đánh giá cao</option>
                        <option value="time"    ${sort eq 'time' ? 'selected' : ''}>Thời gian nấu</option>
                    </select>
                </form>
            </div>


            <!-- Recipe Grid -->
            <div class="recipe-grid">
                <c:if test="${empty recipes}">
                    <div class="alert alert-info col-12">Không có công thức nào.</div>
                </c:if>

                <c:forEach var="recipe" items="${recipes}">
                    <c:set var="difficultyClass" value="" />
                    <c:choose>
                        <c:when test="${recipe.difficulty == 'Dễ'}">
                            <c:set var="difficultyClass" value="difficulty-easy" />
                        </c:when>
                        <c:when test="${recipe.difficulty == 'Trung bình'}">
                            <c:set var="difficultyClass" value="difficulty-medium" />
                        </c:when>
                        <c:otherwise>
                            <c:set var="difficultyClass" value="difficulty-hard" />
                        </c:otherwise>
                    </c:choose>

                    <div class="recipe-card-modern">
                        <div class="recipe-image-container">
                            <c:choose>
                                <c:when test="${not empty recipe.image && fn:startsWith(recipe.image, '/')}">
                                    <img src="${pageContext.request.contextPath}${recipe.image}"
                                         alt="<c:out value='${recipe.title}' />">
                                </c:when>


                                <c:otherwise>
                                    <img src="${pageContext.request.contextPath}/images/<c:out value='${recipe.image}' />"
                                         alt="<c:out value='${recipe.title}' />">
                                </c:otherwise>
                            </c:choose>

                            <div class="image-overlay"></div>
                            <div class="recipe-badges">
                                <span class="badge-modern"><c:out value="${recipe.categoryName}" /></span>
                                <span class="difficulty-badge ${difficultyClass}"><c:out value="${recipe.difficulty}" /></span>
                            </div>
                        </div>


                        <div class="recipe-content">
                            <h3 class="recipe-title-modern"><c:out value="${recipe.title}" /></h3>

                            <div class="recipe-author">
                                <div class="author-avatar">
                                    <img src="${pageContext.request.contextPath}/images/<c:out value='${recipe.avatar}' />"
                                         alt="<c:out value='${recipe.displayName}' />">

                                </div>
                                <div class="author-info">
                                    <div class="author-name"><c:out value="${recipe.displayName}" /></div>
                                    <div class="author-date">
                                        ${fn:substringBefore(recipe.createdAt, 'T')}
                                    </div>


                                </div>
                            </div>

                            <div class="recipe-meta-grid">
                                <div class="meta-item">
                                    <i class="fas fa-clock"></i>
                                    <span><c:out value="${recipe.cookingTime}" /> phút</span>
                                </div>
                                <div class="meta-item">
                                    <i class="fas fa-users"></i>
                                    <span><c:out value="${recipe.servings == null ? 0 : recipe.servings}" /> người</span>
                                </div>
                                <div class="meta-item">
                                    <i class="fas fa-eye"></i>
                                    <span><c:out value="${recipe.viewCount == null ? 0 : recipe.viewCount}" /></span>
                                </div>
                                <div class="meta-item">
                                    <i class="fas fa-heart"></i>
                                    <span><c:out value="${recipe.likeCount == null ? 0 : recipe.likeCount}" /></span>
                                </div>
                            </div>

                            <a href="recipedetail?id=<c:out value='${recipe.recipeId}' />" class="btn-view-modern">
                                Xem Công Thức
                            </a>
                        </div>
                    </div>
                </c:forEach>
            </div>

            <!-- Pagination -->
            <div class="pagination-modern">
                <c:if test="${page > 1}">
                    <c:url var="prevUrl" value="listRecipe">
                        <c:param name="page" value="${page - 1}" />
                        <c:if test="${not empty categoryId}">
                            <c:param name="categoryId" value="${categoryId}" />
                        </c:if>
                        <c:if test="${not empty search}">
                            <c:param name="search" value="${search}" />
                        </c:if>
                    </c:url>
                    <a class="page-btn" href="${prevUrl}"><i class="fas fa-chevron-left"></i></a>
                    </c:if>

                <c:forEach var="i" begin="1" end="${totalPages}">
                    <c:url var="pageUrl" value="listRecipe">
                        <c:param name="page" value="${i}" />
                        <c:if test="${not empty categoryId}">
                            <c:param name="categoryId" value="${categoryId}" />
                        </c:if>
                        <c:if test="${not empty search}">
                            <c:param name="search" value="${search}" />
                        </c:if>
                    </c:url>
                    <a class="page-btn ${i == page ? 'active' : ''}" href="${pageUrl}">${i}</a>
                </c:forEach>

                <c:if test="${page < totalPages}">
                    <c:url var="nextUrl" value="listRecipe">
                        <c:param name="page" value="${page + 1}" />
                        <c:if test="${not empty categoryId}">
                            <c:param name="categoryId" value="${categoryId}" />
                        </c:if>
                        <c:if test="${not empty search}">
                            <c:param name="search" value="${search}" />
                        </c:if>
                    </c:url>
                    <a class="page-btn" href="${nextUrl}"><i class="fas fa-chevron-right"></i></a>
                    </c:if>
            </div>

        </div>

        <%@ include file="../includes/footer.jsp" %>

        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    </body>
</html>