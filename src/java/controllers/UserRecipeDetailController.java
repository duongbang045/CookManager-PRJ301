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
import models.Recipe;
import models.UserProfile;
import dal.CommentDAO;
import dal.FavoriteDAO;
import dal.LikeDAO;
import jakarta.servlet.http.HttpSession;
import models.Comment;
import java.util.List;
import models.Account;

/**
 *
 * @author Admin
 */
public class UserRecipeDetailController extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String idRaw = request.getParameter("id");
            Integer id = null;
            try {
                id = Integer.parseInt(idRaw);
            } catch (Exception ignored) {
            }

            if (id == null) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Missing recipe id");
                return;
            }

            RecipeDAO dao = new RecipeDAO();
            Recipe recipe = dao.getRecipeDetail(id);
            if (recipe == null) {
                Recipe privateRecipe = dao.getRecipeById(id);
                HttpSession currentSession=request.getSession(false);
                String actor=currentSession==null?null:(String)currentSession.getAttribute("accountId");
                if(privateRecipe!=null && (privateRecipe.getAccount().getAccountId().equals(actor)
                        || (currentSession!=null && Integer.valueOf(1).equals(currentSession.getAttribute("roleId"))))) recipe=privateRecipe;
            }
            if (recipe == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Recipe not found");
                return;
            }

            CommentDAO cdao = new CommentDAO();
            List<Comment> comments = cdao.listByRecipe(recipe.getRecipeId());

            UserProfile author = dao.getAuthorProfile(recipe.getAccount().getAccountId());

            // tăng view
            dao.incrementView(id);
            recipe.setViewCount((recipe.getViewCount() == null ? 0 : recipe.getViewCount()) + 1);

            // trạng thái đăng nhập + đã like chưa
            HttpSession session = request.getSession(false);
            Account acc = (session == null) ? null : (Account) session.getAttribute("account");
            boolean liked = false;
            boolean favorited = false;
            if (acc != null) {
                LikeDAO ldao = new LikeDAO();
                liked = ldao.hasLiked(acc.getAccountId(), recipe.getRecipeId());
                FavoriteDAO fdao = new FavoriteDAO();
                favorited = fdao.hasFavorited(acc.getAccountId(), recipe.getRecipeId());
            }
            request.setAttribute("liked", liked);
            request.setAttribute("favorited", favorited);
            request.setAttribute("loggedIn", acc != null);

            request.setAttribute("recipe", recipe);
            request.setAttribute("author", author);
            request.setAttribute("comments", comments);
            request.setAttribute("ratingStats", new dal.AppDAO().query("SELECT AVG(CAST(rating AS float)) avgRating,COUNT(rating) ratingCount FROM Comments WHERE recipeId=?",id).get(0));

            RequestDispatcher rd = request.getRequestDispatcher("/views/User/RecipeDetail.jsp");
            rd.forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }

    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException { // 1) Lấy id
        String idRaw = request.getParameter("id");
        Integer recipeId = null;
        try {
            recipeId = Integer.parseInt(idRaw);
        } catch (Exception ignored) {
        }
        if (recipeId == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Missing recipe id");
            return;
        }

        // 2) Check login
        HttpSession session = request.getSession(false);
        Account acc = (session == null) ? null : (Account) session.getAttribute("account");
        String back = request.getContextPath() + "/recipedetail?id=" + recipeId;
        if (acc == null) {
            response.sendRedirect(request.getContextPath() + "/login?redirect=" + back);
            return;
        }

        String op = request.getParameter("op");
        try {
            if ("favorite".equalsIgnoreCase(op)) {
                FavoriteDAO fdao = new FavoriteDAO();
                if (!fdao.hasFavorited(acc.getAccountId(), recipeId)) {
                    fdao.addFavorite(acc.getAccountId(), recipeId);
                }
            } else if ("unfavorite".equalsIgnoreCase(op)) {
                FavoriteDAO fdao = new FavoriteDAO();
                fdao.removeFavorite(acc.getAccountId(), recipeId);
            } else {
                
                LikeDAO ldao = new LikeDAO();
                if (!ldao.hasLiked(acc.getAccountId(), recipeId)) {
                    ldao.addLike(acc.getAccountId(), recipeId);
                }
                int total = ldao.countLikesByRecipe(recipeId);
                RecipeDAO rdao = new RecipeDAO();
                rdao.updateLikeCount(recipeId, total);
            }

        } catch (Exception e) {
            e.printStackTrace();
            // để tránh 500 lặp lại, vẫn redirect về trang chi tiết
        }

        // 4) PRG
        response.sendRedirect(back);
    }

    @Override
    public String getServletInfo() {
        return "Short description";
    }// </editor-fold>

}
