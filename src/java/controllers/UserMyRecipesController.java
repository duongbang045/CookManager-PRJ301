/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package controllers;

import dal.RecipeDAO;
import jakarta.servlet.RequestDispatcher;
import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.util.List;
import models.Account;
import models.Recipe;

/**
 *
 * @author Admin
 */
public class UserMyRecipesController extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String accountId = (String) request.getSession().getAttribute("accountId");
        if (accountId == null) {
            // Không có accountId -> coi như chưa đăng nhập
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        RecipeDAO dao = new RecipeDAO();
        List<Recipe> myRecipes = dao.getRecipesByAccount(accountId);

        request.setAttribute("recipes", myRecipes);
        RequestDispatcher rd = request.getRequestDispatcher("/views/User/MyRecipes.jsp");
        rd.forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String accountId = (String) request.getSession().getAttribute("accountId");
        if (accountId == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String action = request.getParameter("action");
        String idRaw = request.getParameter("id");
        Integer id = null;
        try {
            id = Integer.parseInt(idRaw);
        } catch (Exception ignored) {
        }

        if (id != null) {
            RecipeDAO dao = new RecipeDAO();
            Recipe owned = dao.getRecipeById(id);
            if (owned == null || !accountId.equals(owned.getAccount().getAccountId())) {
                response.sendError(403, "Bạn không có quyền thay đổi công thức này."); return;
            }
            switch (action) {
                case "delete" ->
                    dao.hideRecipe(id, false);
                case "hide" ->
                    dao.hideRecipe(id, false);
                case "show" ->
                    dao.hideRecipe(id, true);
                default -> {
                }
            }
        }

        response.sendRedirect(request.getContextPath() + "/my-recipes");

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
