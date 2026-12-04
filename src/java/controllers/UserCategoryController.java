///*
// * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
// * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
// */
//package controllers;
//
//import dal.CategoryDAO;
//import dal.RecipeDAO;
//import jakarta.servlet.RequestDispatcher;
//import java.io.IOException;
//import java.io.PrintWriter;
//import jakarta.servlet.ServletException;
//import jakarta.servlet.http.HttpServlet;
//import jakarta.servlet.http.HttpServletRequest;
//import jakarta.servlet.http.HttpServletResponse;
//import java.util.List;
//import models.Category;
//import models.Recipe;
//
///**
// *
// * @author Admin
// */
//public class UserCategoryController extends HttpServlet {
//
//    @Override
//    protected void doGet(HttpServletRequest request, HttpServletResponse response)
//            throws ServletException, IOException {
//        String search = request.getParameter("search");
//        String cidRaw = request.getParameter("categoryId");
//        Integer categoryId = null;
//        try {
//            if (cidRaw != null && !cidRaw.isBlank()) {
//                int c = Integer.parseInt(cidRaw);
//                if (c > 0) {
//                    categoryId = c;
//                }
//            }
//        } catch (NumberFormatException ignore) {
//        }
//
//        CategoryDAO cdao = new CategoryDAO();
//        RecipeDAO rdao = new RecipeDAO();
//
//        List<Category> categories = cdao.getAllCategories();
//        List<Recipe> recipes = rdao.findRecipes(categoryId, search);
//
//        Category currentCategory = (categoryId != null)
//                ? cdao.getCategoryById(categoryId)
//                : null;
//
//       
//        request.setAttribute("categories", categories);
//        request.setAttribute("recipes", recipes);
//        request.setAttribute("totalRecipes", recipes.size());
//        request.setAttribute("currentCategory", currentCategory);
//        request.setAttribute("search", search);
//        request.setAttribute("categoryId", categoryId);
//
//        RequestDispatcher rd = request.getRequestDispatcher("views/User/ListRecipe.jsp");
//        rd.forward(request, response);
//    }
//
//    @Override
//    protected void doPost(HttpServletRequest request, HttpServletResponse response)
//            throws ServletException, IOException {
//
//    }
//
//    @Override
//    public String getServletInfo() {
//        return "Short description";
//    }// </editor-fold>
//
//}

package controllers;
public class UserCategoryController extends jakarta.servlet.http.HttpServlet {
 @Override protected void doGet(jakarta.servlet.http.HttpServletRequest req,jakarta.servlet.http.HttpServletResponse res)throws java.io.IOException {
  String raw=req.getParameter("categoryId");int id=0;try{id=Integer.parseInt(raw);}catch(Exception ignored){}
  res.sendRedirect(req.getContextPath()+"/listRecipe"+(id>0?"?categoryId="+id:""));
 }
}
