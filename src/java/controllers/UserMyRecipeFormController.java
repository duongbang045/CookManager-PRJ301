package controllers;

/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
import dal.CategoryDAO;
import dal.RecipeDAO;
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
import models.Category;
import models.Recipe;

/**
 *
 * @author Admin
 */
@jakarta.servlet.annotation.MultipartConfig(maxFileSize=4194304,maxRequestSize=5242880)
public class UserMyRecipeFormController extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        String accountId = (session != null) ? (String) session.getAttribute("accountId") : null;

        if (accountId == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String idRaw = request.getParameter("id");
        Recipe recipe = null;

        if (idRaw != null && !idRaw.isBlank()) {
            try {
                int id = Integer.parseInt(idRaw);
                recipe = new RecipeDAO().getRecipeById(id);
            } catch (NumberFormatException ignored) {
            }
        }

        if (recipe != null && !accountId.equals(recipe.getAccount().getAccountId())) {
            response.sendError(403, "Bạn không có quyền sửa công thức này."); return;
        }
        // load categories
        List<Category> categories = new CategoryDAO().getAllCategories();

        request.setAttribute("mode", recipe == null ? "create" : "edit");
        request.setAttribute("recipe", recipe);
        request.setAttribute("categories", categories);

        RequestDispatcher rd = request.getRequestDispatcher("/views/User/RecipeForm.jsp");
        rd.forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        String accountId = (session != null) ? (String) session.getAttribute("accountId") : null;

        if (accountId == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        request.setCharacterEncoding("UTF-8");

        String idRaw = request.getParameter("recipeId");
        String title = request.getParameter("title");
        String description = request.getParameter("description");
        String image = request.getParameter("image");
        try { String uploaded = utils.Uploads.save(request); if (uploaded != null) image = uploaded; }
        catch (Exception e) { response.sendError(400,"Ảnh không hợp lệ. Chỉ nhận JPEG, PNG, GIF tối đa 4 MB."); return; }
        String ingredients = request.getParameter("ingredients");
        String steps = request.getParameter("steps");
        String difficulty = request.getParameter("difficulty");
        String cookingTimeRaw = request.getParameter("cookingTime");
        String servingsRaw = request.getParameter("servings");
        String categoryIdRaw = request.getParameter("categoryId");
        String videoUrl = request.getParameter("videoUrl");

        Integer cookingTime = null, servings = null, categoryId = null;
        try {
            cookingTime = Integer.parseInt(cookingTimeRaw);
        } catch (Exception ignored) {
        }
        try {
            servings = Integer.parseInt(servingsRaw);
        } catch (Exception ignored) {
        }
        try {
            categoryId = Integer.parseInt(categoryIdRaw);
        } catch (Exception ignored) {
        }

        if (description == null || description.isBlank() || description.length() > 2000
                || title == null || title.contains("<") || title.contains(">") || description.contains("<") || description.contains(">")
                || (ingredients != null && (ingredients.contains("<") || ingredients.contains(">")))
                || (steps != null && (steps.contains("<") || steps.contains(">"))) || title.isBlank() || title.length() > 200 || ingredients == null || ingredients.isBlank()
                || ingredients.length() > 12000 || steps == null || steps.isBlank() || steps.length() > 20000
                || cookingTime == null || cookingTime < 1 || cookingTime > 1440 || servings == null || servings < 1 || servings > 100
                || categoryId == null || new CategoryDAO().getCategoryById(categoryId) == null
                || !java.util.List.of("Dễ", "Trung bình", "Khó").contains(difficulty == null ? "" : difficulty)) {
            response.sendError(400, "Kiểm tra tên, nguyên liệu, cách làm, danh mục, thời gian (1–1440 phút) và khẩu phần (1–100)."); return;
        }
        if (image == null || image.isBlank()) image = "../assets/recipe.svg";
        if(image.startsWith("https://")) {
            try { java.net.URI url=java.net.URI.create(image); if(url.getHost()==null || url.getUserInfo()!=null)throw new IllegalArgumentException(); }
            catch(Exception e){response.sendError(400,"URL ảnh không hợp lệ.");return;}
        }
        if (image.length() > 2048 || !(image.matches("[a-zA-Z0-9_./-]+") || image.startsWith("https://"))) {
            response.sendError(400, "Ảnh phải là đường dẫn ảnh hoặc URL HTTPS hợp lệ."); return;
        }
        if (videoUrl != null && !videoUrl.isBlank() && !videoUrl.matches("https://(www\\.)?(youtube\\.com|youtu\\.be)/[a-zA-Z0-9_?=&/.-]+")) {
            response.sendError(400, "Video phải là URL YouTube HTTPS hợp lệ."); return;
        }
        Recipe recipe = new Recipe();
        recipe.setTitle(title);
        recipe.setDescription(description);
        recipe.setImage(image);
        recipe.setIngredients(ingredients);
        recipe.setSteps(steps);
        recipe.setDifficulty(difficulty);
        recipe.setCookingTime(cookingTime == null ? 0 : cookingTime);
        recipe.setServings(servings);
        recipe.setVideoUrl(videoUrl);

        Account account = new Account();
        account.setAccountId(accountId);
        recipe.setAccount(account);

        Category category = new Category();
        category.setCategoryId(categoryId == null ? 0 : categoryId);
        recipe.setCategory(category);

        RecipeDAO dao = new RecipeDAO();
        if (idRaw == null || idRaw.isBlank()) {
            if(dao.createRecipe(recipe)==null){response.sendError(503,"Không thể lưu công thức. Vui lòng thử lại.");return;}
        } else {
            try {
                recipe.setRecipeId(Integer.parseInt(idRaw));
            } catch (Exception ignored) {
            }
            Recipe owned = dao.getRecipeById(recipe.getRecipeId());
            if (owned == null || !accountId.equals(owned.getAccount().getAccountId())) {
                response.sendError(403, "Bạn không có quyền sửa công thức này."); return;
            }
            if(!dao.updateRecipe(recipe)){response.sendError(503,"Không thể cập nhật công thức. Vui lòng thử lại.");return;}
        }

        request.getSession().setAttribute("notice", "Đã gửi công thức, vui lòng chờ quản trị viên duyệt.");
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
