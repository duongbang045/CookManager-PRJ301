/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package controllers;

import jakarta.servlet.RequestDispatcher;
import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 *
 * @author Admin
 */
public class UserCommentController extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        // Lấy id (recipeId) ưu tiên: param "id" -> Referer
        Integer id = null;
        try {
            String idRaw = request.getParameter("id");
            if (idRaw != null && !idRaw.isBlank()) {
                id = Integer.parseInt(idRaw);
            }
        } catch (Exception ignored) {
        }

        if (id == null) {
            String ref = request.getHeader("Referer");
            if (ref != null) {
                // ưu tiên ?id=
                int q = ref.indexOf("id=");
                if (q >= 0) {
                    String num = ref.substring(q + 3).split("&|#|\\?")[0];
                    try {
                        id = Integer.parseInt(num);
                    } catch (Exception ignored) {
                    }
                }
                // nếu URL dạng .../123
                if (id == null) {
                    String path = ref.split("\\?")[0];
                    String[] parts = path.split("/");
                    if (parts.length > 0) {
                        try {
                            id = Integer.parseInt(parts[parts.length - 1]);
                        } catch (Exception ignored) {
                        }
                    }
                }
            }
        }

        if (id == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Missing recipe id");
            return;
        }

        // Điều hướng về controller chi tiết để tải đủ recipe/author/comments
        response.sendRedirect(request.getContextPath() + "/recipedetail?id=" + id);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        // Lấy account từ session (giống LoginController set)
        HttpSession session = request.getSession(false);
        models.Account acc = (session == null) ? null : (models.Account) session.getAttribute("account");

        // Lấy id (recipeId) theo param "id" hoặc từ Referer
        Integer id = null;
        try {
            String idRaw = request.getParameter("id");
            if (idRaw != null && !idRaw.isBlank()) {
                id = Integer.parseInt(idRaw);
            }
        } catch (Exception ignored) {
        }
        if (id == null) {
            String ref = request.getHeader("Referer");
            if (ref != null) {
                int q = ref.indexOf("id=");
                if (q >= 0) {
                    String num = ref.substring(q + 3).split("&|#|\\?")[0];
                    try {
                        id = Integer.parseInt(num);
                    } catch (Exception ignored) {
                    }
                }
                if (id == null) {
                    String path = ref.split("\\?")[0];
                    String[] parts = path.split("/");
                    if (parts.length > 0) {
                        try {
                            id = Integer.parseInt(parts[parts.length - 1]);
                        } catch (Exception ignored) {
                        }
                    }
                }
            }
        }

        // Chuẩn đối tượng DAO cần dùng sau
        dal.CommentDAO cdao = new dal.CommentDAO();

        // Nếu chưa đăng nhập
        if (acc == null) {
            request.setAttribute("commentMessage", "Vui lòng đăng nhập để bình luận.");
            // nạp lại dữ liệu trang chi tiết rồi forward giống LoginController khi có lỗi
            if (id != null && id > 0) {
                dal.RecipeDAO rdao = new dal.RecipeDAO();
                models.Recipe recipe = rdao.getRecipeDetail(id);
                if (recipe != null) {
                    java.util.List<models.Comment> comments = cdao.listByRecipe(recipe.getRecipeId());
                    models.UserProfile author = rdao.getAuthorProfile(recipe.getAccount().getAccountId());
                    request.setAttribute("recipe", recipe);
                    request.setAttribute("author", author);
                    request.setAttribute("comments", comments);
                }
            }
            request.getRequestDispatcher("/views/User/RecipeDetail.jsp").forward(request, response);
            return;
        }

        String action = request.getParameter("action");
        if (action == null) {
            action = "add";
        }

        if ("update".equalsIgnoreCase(action)) {
            // ===== UPDATE =====
            String commentIdStr = request.getParameter("commentId");
            String content = request.getParameter("content");
            String ratingStr = request.getParameter("rating");

            int commentId = -1, rating = 0;
            try {
                commentId = Integer.parseInt(commentIdStr);
            } catch (Exception ignored) {
            }
            try {
                rating = Integer.parseInt(ratingStr);
            } catch (Exception ignored) {
            }

            if (commentId <= 0 || id == null || id <= 0) {
                request.setAttribute("commentMessage", "Thiếu thông tin comment hoặc recipe.");
            } else if (content == null || content.trim().isEmpty()) {
                request.setAttribute("commentMessage", "Nội dung không được để trống.");
            } else if (rating != 0 && (rating < 1 || rating > 5)) {
                request.setAttribute("commentMessage", "Điểm đánh giá phải từ 1 đến 5.");
            } else {
                models.Comment c = new models.Comment();
                c.setCommentId(commentId);
                c.setContent(content.trim());
                c.setRating(rating);
                c.setAccount(acc); // ràng buộc quyền sửa theo accountId

                boolean ok = cdao.update(c);
                if (ok) {
                    // thành công -> redirect như LoginController
                    response.sendRedirect(request.getContextPath() + "/recipedetail?id=" + id);
                    return;
                } else {
                    request.setAttribute("commentMessage", "Cập nhật thất bại hoặc không có quyền.");
                }
            }

        } else {
            // ===== ADD =====
            String content = request.getParameter("content");
            String ratingStr = request.getParameter("rating");
            String parentIdStr = request.getParameter("parentId");

            int rating = 0;
            Integer parentId = null;
            try {
                rating = Integer.parseInt(ratingStr);
            } catch (Exception ignored) {
            }
            try {
                if (parentIdStr != null && !parentIdStr.isBlank()) {
                    int tmp = Integer.parseInt(parentIdStr);
                    if (tmp > 0) {
                        parentId = tmp;
                    }
                }
            } catch (Exception ignored) {
            }

            if (id == null || id <= 0) {
                request.setAttribute("commentMessage", "Không xác định được món/recipe để bình luận.");
            } else if (content == null || content.trim().isEmpty()) {
                request.setAttribute("commentMessage", "Nội dung bình luận không được để trống.");
            } else if (rating != 0 && (rating < 1 || rating > 5)) {
                request.setAttribute("commentMessage", "Điểm đánh giá phải từ 1 đến 5.");
            } else {
                models.Comment c = new models.Comment();
                c.setContent(content.trim());
                c.setRating(rating);

                models.Recipe r = new models.Recipe();
                r.setRecipeId(id);
                c.setRecipe(r);

                c.setAccount(acc);
                if (parentId != null) {
                    models.Comment p = new models.Comment();
                    p.setCommentId(parentId);
                    c.setParentComment(p);
                }

                boolean ok = cdao.create(c);
                if (ok) {
                    // thành công -> redirect như LoginController
                    response.sendRedirect(request.getContextPath() + "/recipedetail?id=" + id);
                    return;
                } else {
                    request.setAttribute("commentMessage", "Không thể gửi. Mỗi tài khoản chỉ chấm sao một lần cho mỗi món; hãy sửa đánh giá cũ hoặc chọn 0 sao.");
                }
            }
        }

        // Đến đây là có lỗi/validate fail -> nạp lại dữ liệu trang và forward như LoginController
        if (id != null && id > 0) {
            dal.RecipeDAO rdao = new dal.RecipeDAO();
            models.Recipe recipe = rdao.getRecipeDetail(id);
            if (recipe != null) {
                java.util.List<models.Comment> comments = cdao.listByRecipe(recipe.getRecipeId());
                models.UserProfile author = rdao.getAuthorProfile(recipe.getAccount().getAccountId());
                request.setAttribute("recipe", recipe);
                request.setAttribute("author", author);
                request.setAttribute("comments", comments);
            }
        }
        request.getRequestDispatcher("/views/User/RecipeDetail.jsp").forward(request, response);
    }

    /**
     * Returns a short description of the servlet.
     *
     * @return a String containing servlet description
     */
    @Override
    public String getServletInfo() {
        return "Short description";
    }// </editor-fold>

}

