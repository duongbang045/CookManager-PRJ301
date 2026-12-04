/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */

package controllers;

import dal.FavoriteDAO;
import jakarta.servlet.RequestDispatcher;
import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.util.List;
import models.Account;
import models.RecipeCard;

/**
 *
 * @author Admin
 */
public class UserFavoritController extends HttpServlet {
   
   

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
    throws ServletException, IOException {
       HttpSession session = request.getSession(false);
        Account acc = (session == null) ? null : (Account) session.getAttribute("account");

        if (acc == null) {
            // chuyển login rồi quay lại trang này
            String back = request.getContextPath() + "/favorite-recipes";
            response.sendRedirect(request.getContextPath() + "/login?redirect=" + back);
            return;
        }

        String search = request.getParameter("search");
        String sort = request.getParameter("sort");
        if (sort == null || sort.isBlank()) sort = "new";

        int page = 1, pageSize = 12;
        try {
            String p = request.getParameter("page");
            if (p != null) page = Integer.parseInt(p);
            if (page < 1) page = 1;
        } catch (Exception ignored) {}

        FavoriteDAO fdao = new FavoriteDAO();

        int total = fdao.countFavorites(acc.getAccountId(), search);
        int totalPages = (int) Math.ceil((double) total / pageSize);
        if (totalPages == 0) totalPages = 1;
        if (page > totalPages) page = totalPages;

        List<RecipeCard> recipes = fdao.listFavoriteCards(acc.getAccountId(), search, page, pageSize, sort);

        // attributes cho JSP
        request.setAttribute("recipes", recipes);
        request.setAttribute("totalRecipes", total);
        request.setAttribute("page", page);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("sort", sort);
        request.setAttribute("search", search);

        // nếu bạn muốn reuse breadcrumbs giống listRecipe:
        request.setAttribute("currentCategory", null);
        request.setAttribute("categories", null); // không dùng lọc theo danh mục ở trang yêu thích

        RequestDispatcher rd = request.getRequestDispatcher("/views/User/ListFavorites.jsp");
        rd.forward(request, response);
    } 

    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
    throws ServletException, IOException {
        
    }

    @Override
    public String getServletInfo() {
        return "Short description";
    }// </editor-fold>

}
