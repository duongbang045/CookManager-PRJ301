/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package controllers;

import dal.CategoryDAO;
import dal.RecipeDAO;
import jakarta.servlet.RequestDispatcher;
import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.util.List;
import models.Category;
import models.RecipeCard;

/**
 *
 * @author Admin
 */
public class UserListRecipeController extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String search = request.getParameter("search");
        String cidRaw = request.getParameter("categoryId");
        Integer categoryId = null;
        try {
            if (cidRaw != null && !cidRaw.isBlank()) {
                int c = Integer.parseInt(cidRaw);
                if (c > 0) {
                    categoryId = c;
                }
            }
        } catch (NumberFormatException ignore) {
        }

        // ---- NEW: đọc page & set pageSize=8 ----
        int pageSize = 8;
        int page = 1;
        try {
            String pageRaw = request.getParameter("page");
            if (pageRaw != null && !pageRaw.isBlank()) {
                page = Integer.parseInt(pageRaw);
                if (page < 1) {
                    page = 1;
                }
            }
        } catch (NumberFormatException ignore) {
        }

        String sort = request.getParameter("sort");
// whitelist giá trị hợp lệ
        if (sort == null || sort.isBlank()) {
            sort = "new";  // mặc định: mới nhất
        }
        switch (sort) {
            case "new":
            case "popular":
            case "rating":
            case "time":
                break;
            default:
                sort = "new";
        }

        // DAO
        CategoryDAO cdao = new CategoryDAO();
        RecipeDAO recipeDAO = new RecipeDAO();

        // nạp danh mục + category đang chọn
        List<Category> categories = cdao.getAllCategories();
        request.setAttribute("categories", categories);

        Category currentCategory = (categoryId != null) ? cdao.getCategoryById(categoryId) : null;
        request.setAttribute("currentCategory", currentCategory);
        request.setAttribute("categoryId", categoryId);

        // ---- NEW: tổng bản ghi & tổng trang ----
        int totalRecipes = recipeDAO.countPublicRecipes(search, categoryId);
        int totalPages = (int) Math.ceil((double) totalRecipes / pageSize);
        if (totalPages == 0) {
            totalPages = 1;          // tránh chia 0
        }
        if (page > totalPages) {
            page = totalPages;     // nếu page vượt, kéo về cuối
        }
        // ---- NEW: lấy 8 recipe theo trang hiện tại ----
        List<RecipeCard> recipes = recipeDAO.listPublicCards(search, categoryId, page, pageSize, sort);

        // set dữ liệu cho JSP
        request.setAttribute("recipes", recipes);
        request.setAttribute("totalRecipes", totalRecipes);
        request.setAttribute("page", page);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("pageSize", pageSize);
        request.setAttribute("search", search == null ? "" : search);
        request.setAttribute("categoryId", categoryId);
        request.setAttribute("currentCategory", currentCategory);
        request.setAttribute("sort", sort);

        RequestDispatcher rd = request.getRequestDispatcher("/views/User/ListRecipe.jsp");
        rd.forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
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
