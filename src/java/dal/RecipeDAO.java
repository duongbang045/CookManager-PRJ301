/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package dal;

import models.*;
import java.sql.*;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.HashMap;
import java.util.Map;

/**
 *
 * @author Admin
 */
public class RecipeDAO extends DBContext {

    public PreparedStatement stm;
    public ResultSet rs;

    // 🔹 getRecipeById(): Lấy 1 công thức theo id (kèm Category, AccountId)
    public Recipe getRecipeById(int recipeId) {
        Recipe recipe = null;
        try {
            String sql = """
                SELECT r.*, c.categoryName
                FROM Recipes r
                JOIN Categories c ON r.categoryId = c.categoryId
                WHERE r.recipeId = ?
            """;
            stm = connection.prepareStatement(sql);
            stm.setInt(1, recipeId);
            rs = stm.executeQuery();

            if (rs.next()) {
                recipe = mapRecipe(rs);
            }
        } catch (Exception e) {
            System.out.println("getRecipeById: " + e.getMessage());
        }
        return recipe;
    }

    // 🔹 getAllRecipes(): Lấy danh sách công thức đang hiển thị (isActive=1)
    public List<Recipe> getAllRecipes() {
        List<Recipe> list = new ArrayList<>();
        try {
            String sql = """
                SELECT r.*, c.categoryName
                FROM Recipes r
                JOIN Categories c ON r.categoryId = c.categoryId
                WHERE r.isActive = 1 AND r.moderationStatus = 'APPROVED'
                ORDER BY r.createdAt DESC
            """;
            stm = connection.prepareStatement(sql);
            rs = stm.executeQuery();
            while (rs.next()) {
                list.add(mapRecipe(rs));
            }
        } catch (Exception e) {
            System.out.println("getAllRecipes: " + e.getMessage());
        }
        return list;
    }

    // 🔹 getRecipesByAccount(): Lấy danh sách công thức của 1 user (theo accountId)
    public List<Recipe> getRecipesByAccount(String accountId) {
        List<Recipe> list = new ArrayList<>();
        try {
            String sql = """
                SELECT r.*, c.categoryName
                FROM Recipes r
                JOIN Categories c ON r.categoryId = c.categoryId
                WHERE r.accountId = ?
                ORDER BY r.createdAt DESC
            """;
            stm = connection.prepareStatement(sql);
            stm.setString(1, accountId);
            rs = stm.executeQuery();
            while (rs.next()) {
                list.add(mapRecipe(rs));
            }
        } catch (Exception e) {
            System.out.println("getRecipesByAccount: " + e.getMessage());
        }
        return list;
    }

    // 🔹 createRecipe(): Tạo mới công thức (createdAt=GETDATE, isActive=1)
    public Integer createRecipe(Recipe recipe) {
        Integer newId = null;
        try {
            String sql = """
                INSERT INTO Recipes
                  (title, ingredients, steps, image, cookingTime, difficulty,
                   createdAt, accountId, categoryId, isActive, servings, videoUrl, description, moderationStatus)
                VALUES
                  (?, ?, ?, ?, ?, ?, GETDATE(), ?, ?, 1, ?, ?, ?, 'PENDING')
            """;
            stm = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            stm.setString(1, recipe.getTitle());
            stm.setString(2, recipe.getIngredients());
            stm.setString(3, recipe.getSteps());
            stm.setString(4, recipe.getImage());
            stm.setInt(5, recipe.getCookingTime());
            stm.setString(6, recipe.getDifficulty());
            stm.setString(7, recipe.getAccount().getAccountId());
            stm.setInt(8, recipe.getCategory().getCategoryId());
            if (recipe.getServings() == null) {
                stm.setNull(9, Types.INTEGER);
            } else {
                stm.setInt(9, recipe.getServings());
            }
            if (recipe.getVideoUrl() == null) {
                stm.setNull(10, Types.VARCHAR);
            } else {
                stm.setString(10, recipe.getVideoUrl());
            }

            stm.setString(11, recipe.getDescription());
            int rows = stm.executeUpdate();
            if (rows > 0) {
                rs = stm.getGeneratedKeys();
                if (rs.next()) {
                    newId = rs.getInt(1);
                }
            }
        } catch (Exception e) {
            System.out.println("createRecipe: " + e.getMessage());
        }
        return newId;
    }

    // 🔹 updateRecipe(): Cập nhật công thức theo id (trừ accountId/createdAt)
    public boolean updateRecipe(Recipe recipe) {
        try {
            String sql = """
                UPDATE Recipes
                SET title=?, ingredients=?, steps=?, image=?, cookingTime=?, difficulty=?,
                    categoryId=?, servings=?, videoUrl=?, moderationStatus='PENDING', moderationNote=NULL, updatedAt=SYSDATETIME(), description=?
                WHERE recipeId=?
            """;
            stm = connection.prepareStatement(sql);
            stm.setString(1, recipe.getTitle());
            stm.setString(2, recipe.getIngredients());
            stm.setString(3, recipe.getSteps());
            stm.setString(4, recipe.getImage());
            stm.setInt(5, recipe.getCookingTime());
            stm.setString(6, recipe.getDifficulty());
            stm.setInt(7, recipe.getCategory().getCategoryId());
            if (recipe.getServings() == null) {
                stm.setNull(8, Types.INTEGER);
            } else {
                stm.setInt(8, recipe.getServings());
            }
            if (recipe.getVideoUrl() == null) {
                stm.setNull(9, Types.VARCHAR);
            } else {
                stm.setString(9, recipe.getVideoUrl());
            }
            stm.setString(10, recipe.getDescription());
            stm.setInt(11, recipe.getRecipeId());

            return stm.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("updateRecipe: " + e.getMessage());
        }
        return false;
    }
    
    public boolean updateLikeCount(int recipeId, int likeCount) {
        try {
            String sql = "UPDATE Recipes SET likeCount = ? WHERE recipeId = ?";
            stm = connection.prepareStatement(sql);
            stm.setInt(1, likeCount);
            stm.setInt(2, recipeId);
            return stm.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // 🔹 deleteRecipe(): Xóa cứng công thức theo id
    //    (Nếu muốn ẩn thay vì xóa, dùng hideRecipe)
    public boolean deleteRecipe(int recipeId) {
        try {
            String sql = "DELETE FROM Recipes WHERE recipeId = ?";
            stm = connection.prepareStatement(sql);
            stm.setInt(1, recipeId);
            return stm.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("deleteRecipe: " + e.getMessage());
        }
        return false;
    }

    // 🔹 hideRecipe(): Bật/tắt hiển thị (isActive) cho công thức
    public boolean hideRecipe(int recipeId, boolean isActive) {
        try {
            String sql = "UPDATE Recipes SET isActive=? WHERE recipeId=?";
            stm = connection.prepareStatement(sql);
            stm.setBoolean(1, isActive);
            stm.setInt(2, recipeId);
            return stm.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("hideRecipe: " + e.getMessage());
        }
        return false;
    }

    // 🔹 searchRecipes(): Tìm kiếm theo từ khóa + lọc danh mục (isActive=1)
    public List<Recipe> searchRecipes(String keyword, Integer categoryId) {
        List<Recipe> list = new ArrayList<>();
        try {
            String sql = """
                SELECT r.*, c.categoryName
                FROM Recipes r
                JOIN Categories c ON r.categoryId = c.categoryId
                WHERE r.isActive = 1 AND r.moderationStatus = 'APPROVED'
                  AND (r.title LIKE ? OR r.ingredients LIKE ?)
            """;
            if (categoryId != null && categoryId > 0) {
                sql += " AND r.categoryId = ? ";
            }
            sql += " ORDER BY r.createdAt DESC";

            stm = connection.prepareStatement(sql);
            String like = "%" + (keyword == null ? "" : keyword) + "%";
            stm.setString(1, like);
            stm.setString(2, like);
            if (categoryId != null && categoryId > 0) {
                stm.setInt(3, categoryId);
            }

            rs = stm.executeQuery();
            while (rs.next()) {
                list.add(mapRecipe(rs));
            }
        } catch (Exception e) {
            System.out.println("searchRecipes: " + e.getMessage());
        }
        return list;
    }

    // 🔹 incrementViewCount(): Tăng view cho công thức
    public boolean incrementViewCount(int recipeId) {
        try {
            String sql = "UPDATE Recipes SET viewCount = ISNULL(viewCount,0) + 1 WHERE recipeId = ?";
            stm = connection.prepareStatement(sql);
            stm.setInt(1, recipeId);
            return stm.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("incrementViewCount: " + e.getMessage());
        }
        return false;
    }

    // ===== Helper map từ ResultSet sang Recipe (kèm Category & Account tối thiểu) =====
    private Recipe mapRecipe(ResultSet rs) throws SQLException {
        Recipe r = new Recipe();
        r.setRecipeId(rs.getInt("recipeId"));
        r.setTitle(rs.getString("title"));
        try { r.setDescription(rs.getString("description"));r.setModerationStatus(rs.getString("moderationStatus"));r.setModerationNote(rs.getString("moderationNote")); }catch(SQLException ignored){}
        r.setIngredients(rs.getString("ingredients"));
        r.setSteps(rs.getString("steps"));
        r.setImage(rs.getString("image"));
        r.setCookingTime(rs.getInt("cookingTime"));
        r.setDifficulty(rs.getString("difficulty"));
        Timestamp ts = rs.getTimestamp("createdAt");
        if (ts != null) {
            r.setCreatedAt(ts.toLocalDateTime());
        }
        r.setActive(rs.getBoolean("isActive"));
        int sv = rs.getInt("servings");
        r.setServings(rs.wasNull() ? null : sv);
        r.setVideoUrl(rs.getString("videoUrl"));
        int vc = rs.getInt("viewCount");
        r.setViewCount(rs.wasNull() ? null : vc);
        int lc = rs.getInt("likeCount");
        r.setLikeCount(rs.wasNull() ? null : lc);

        // Category
        Category c = new Category();
        c.setCategoryId(rs.getInt("categoryId"));
        try {
            c.setCategoryName(rs.getString("categoryName"));
        } catch (SQLException ignore) {
        }
        r.setCategory(c);

        // Account (tối thiểu accountId)
        Account a = new Account();
        a.setAccountId(rs.getString("accountId"));
        r.setAccount(a);

        return r;
    }

    //homepage
    public List<RecipeCard> listPublicCards(String keyword, Integer categoryId, int page, int pageSize, String sort) {
        List<RecipeCard> list = new ArrayList<>();

        String base = """
SELECT r.recipeId, r.title, r.image, r.cookingTime, r.difficulty,
       r.servings, r.viewCount, r.likeCount, r.createdAt,
       r.description,                      -- 🆕 lấy mô tả
       c.categoryName,
       up.displayName, up.avatar,
       cm.avgRating, cm.ratingCount
FROM Recipes r
JOIN Categories c ON r.categoryId = c.categoryId
LEFT JOIN UserProfiles up ON up.accountId = r.accountId
LEFT JOIN (
    SELECT recipeId,
           AVG(CAST(rating AS FLOAT)) AS avgRating,
           COUNT(*) AS ratingCount
    FROM Comments
    GROUP BY recipeId
) cm ON cm.recipeId = r.recipeId
WHERE r.isActive = 1 AND r.moderationStatus = 'APPROVED'
  AND ( ? IS NULL OR ? = '' OR r.title LIKE ? OR r.ingredients LIKE ? )
  AND ( ? IS NULL OR r.categoryId = ? )
""";

        // ORDER BY theo 'sort'
        String orderBy;
        switch (sort) {
            case "popular":
                orderBy = " ORDER BY ISNULL(r.viewCount,0) DESC, ISNULL(r.likeCount,0) DESC, r.createdAt DESC ";
                break;
            case "rating":
                orderBy = " ORDER BY ISNULL(cm.avgRating,0) DESC, ISNULL(cm.ratingCount,0) DESC, r.createdAt DESC ";
                break;
            case "time":
                orderBy = " ORDER BY r.cookingTime ASC, r.createdAt DESC ";
                break;
            case "new":
            default:
                orderBy = " ORDER BY r.createdAt DESC ";
        }

        String paging = " OFFSET ? ROWS FETCH NEXT ? ROWS ONLY ";
        String sql = base + orderBy + paging;

        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            String like = (keyword == null || keyword.isBlank()) ? null : "%" + keyword.trim() + "%";
            ps.setString(1, keyword);
            ps.setString(2, keyword);
            ps.setString(3, like);
            ps.setString(4, like);
            if (categoryId == null) {
                ps.setNull(5, java.sql.Types.INTEGER);
                ps.setNull(6, java.sql.Types.INTEGER);
            } else {
                ps.setInt(5, categoryId);
                ps.setInt(6, categoryId);
            }
            int offset = (page - 1) * pageSize;
            ps.setInt(7, offset);
            ps.setInt(8, pageSize);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    RecipeCard rc = new RecipeCard();
                    rc.setRecipeId(rs.getInt("recipeId"));
                    rc.setTitle(rs.getString("title"));
                    rc.setImage(rs.getString("image"));
                    rc.setCookingTime(rs.getInt("cookingTime"));
                    rc.setDifficulty(rs.getString("difficulty"));
                    int sv = rs.getInt("servings");
                    rc.setServings(rs.wasNull() ? null : sv);
                    int vc = rs.getInt("viewCount");
                    rc.setViewCount(rs.wasNull() ? null : vc);
                    int lc = rs.getInt("likeCount");
                    rc.setLikeCount(rs.wasNull() ? null : lc);
                    java.sql.Timestamp ts = rs.getTimestamp("createdAt");
                    rc.setCreatedAt(ts == null ? null : ts.toLocalDateTime());
                    rc.setCategoryName(rs.getString("categoryName"));
                    rc.setDisplayName(rs.getString("displayName"));
                    rc.setAvatar(rs.getString("avatar"));
                    rc.setDescription(rs.getString("description"));

                    list.add(rc);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Map<String, Object>> listTopChefsRaw(int limit) {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = """
        WITH stats AS (
            SELECT r.accountId,
                   COUNT(*) AS recipeCount,
                   SUM(ISNULL(r.likeCount,0)) AS totalLikes
            FROM Recipes r
            WHERE r.isActive = 1 AND r.moderationStatus = 'APPROVED'
            GROUP BY r.accountId
        )
        SELECT TOP (?)
               a.accountId,
               up.displayName,
               up.avatar,
               up.bio,
               ISNULL(s.recipeCount, 0) AS recipeCount,
               ISNULL(s.totalLikes, 0)  AS totalLikes
        FROM Accounts a
        LEFT JOIN UserProfiles up ON up.accountId = a.accountId
        LEFT JOIN stats s ON s.accountId = a.accountId
        WHERE up.displayName IS NOT NULL
        ORDER BY ISNULL(s.totalLikes,0) DESC, ISNULL(s.recipeCount,0) DESC, a.accountId
        """;

        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new HashMap<>();
                    row.put("accountId", rs.getString("accountId"));
                    row.put("displayName", rs.getString("displayName"));
                    row.put("avatar", rs.getString("avatar"));
                    row.put("bio", rs.getString("bio"));
                    row.put("recipeCount", rs.getInt("recipeCount"));
                    row.put("totalLikes", rs.getInt("totalLikes"));
                    list.add(row);
                }
            }
        } catch (Exception e) {
            System.out.println("listTopChefsRaw: " + e.getMessage());
        }
        return list;
    }

    public int countPublicRecipes(String keyword, Integer categoryId) {
        String sql = """
        SELECT COUNT(*) FROM Recipes r
        WHERE r.isActive = 1 AND r.moderationStatus = 'APPROVED'
          AND ( ? IS NULL OR ? = '' OR r.title LIKE ? OR r.ingredients LIKE ? )
          AND ( ? IS NULL OR r.categoryId = ? )
    """;
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            String like = (keyword == null || keyword.isBlank()) ? null : "%" + keyword.trim() + "%";
            ps.setString(1, keyword);
            ps.setString(2, keyword);
            ps.setString(3, like);
            ps.setString(4, like);
            if (categoryId == null) {
                ps.setNull(5, java.sql.Types.INTEGER);
                ps.setNull(6, java.sql.Types.INTEGER);
            } else {
                ps.setInt(5, categoryId);
                ps.setInt(6, categoryId);
            }

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // 🔹 getRecipeDetail(): lấy chi tiết 1 recipe (kèm Category), chỉ trả nếu isActive=1
    public Recipe getRecipeDetail(int recipeId) {
        String sql = """
        SELECT r.*, c.categoryName
        FROM Recipes r
        JOIN Categories c ON r.categoryId = c.categoryId
        WHERE r.recipeId = ? AND r.isActive = 1 AND r.moderationStatus = 'APPROVED'
    """;
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setInt(1, recipeId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRecipeDetail(rs);
                }
            }
        } catch (SQLException e) {
            System.out.println("getRecipeDetail: " + e.getMessage());
        }
        return null;
    }

// 🔹 getAuthorProfile(): lấy UserProfile của tác giả
    public UserProfile getAuthorProfile(String accountId) {
        String sql = """
        SELECT accountId, displayName, avatar, bio
        FROM UserProfiles
        WHERE accountId = ?
    """;
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setString(1, accountId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    UserProfile up = new UserProfile();
                    up.setAccountId(rs.getString("accountId"));
                    up.setDisplayName(rs.getString("displayName"));
                    up.setAvatar(rs.getString("avatar"));
                    up.setBio(rs.getString("bio"));
                    return up;
                }
            }
        } catch (SQLException e) {
            System.out.println("getAuthorProfile: " + e.getMessage());
        }
        return null;
    }

// 🔹 incrementView(): tăng view khi xem chi tiết
    public void incrementView(int recipeId) {
        String sql = "UPDATE Recipes SET viewCount = ISNULL(viewCount,0) + 1 WHERE recipeId = ?";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setInt(1, recipeId);
            ps.executeUpdate();
        } catch (SQLException e) {
            System.out.println("incrementView: " + e.getMessage());
        }
    }

// ===== Helper map cho trang chi tiết =====
    private Recipe mapRecipeDetail(ResultSet rs) throws SQLException {
        Recipe r = new Recipe();
        r.setRecipeId(rs.getInt("recipeId"));
        r.setTitle(rs.getString("title"));
        try { r.setDescription(rs.getString("description"));r.setModerationStatus(rs.getString("moderationStatus"));r.setModerationNote(rs.getString("moderationNote")); }catch(SQLException ignored){}
        r.setIngredients(normalizeMultilineToDollar(rs.getString("ingredients"))); // để JSP dùng delims="$"
        r.setSteps(normalizeMultilineToDollar(rs.getString("steps")));
        r.setImage(rs.getString("image"));
        r.setCookingTime(rs.getInt("cookingTime"));
        r.setDifficulty(rs.getString("difficulty"));
        r.setCreatedAt(rs.getTimestamp("createdAt") == null ? null : rs.getTimestamp("createdAt").toLocalDateTime());
        r.setActive(rs.getBoolean("isActive"));
        // nullables
        Integer sv = (Integer) rs.getObject("servings");
        r.setServings(sv);
        r.setVideoUrl(rs.getString("videoUrl"));
        Integer vc = (Integer) rs.getObject("viewCount");
        r.setViewCount(vc);
        Integer lc = (Integer) rs.getObject("likeCount");
        r.setLikeCount(lc);

        // Category (kèm tên)
        Category c = new Category();
        c.setCategoryId(rs.getInt("categoryId"));
        c.setCategoryName(rs.getString("categoryName"));
        r.setCategory(c);

        // Account (tối thiểu accountId để còn lấy profile)
        Account a = new Account();
        a.setAccountId(rs.getString("accountId"));
        r.setAccount(a);

        return r;
    }

// chuẩn hoá: đổi xuống dòng/;/. thành $
    private String normalizeMultilineToDollar(String s) {
        if (s == null) {
            return "";
        }
        return s.replace("\r\n", "\n")
                .replace("\r", "\n")
                .replace(";", "\n")
                .replace(".", "\n")
                .replace("\n", "$")
                .replaceAll("\\$+", "\\$")
                .trim();
    }

    public List<Recipe> findRecipes(Integer categoryId, String search) {
        List<Recipe> list = new ArrayList<>();
        try {
            StringBuilder sql = new StringBuilder(
                    "SELECT r.recipeId, r.title, r.image, r.cookingTime, r.difficulty, "
                    + "       r.createdAt, r.isActive, r.servings, r.videoUrl, r.viewCount, r.likeCount, "
                    + "       c.categoryId, c.categoryName "
                    + "FROM Recipes r "
                    + "JOIN Categories c ON r.categoryId = c.categoryId "
                    + // đúng FK, nhưng đừng để comment chen giữa chuỗi
                    "WHERE r.isActive = 1 AND r.moderationStatus = 'APPROVED' "
            );

            List<Object> params = new ArrayList<>();
            if (categoryId != null) {
                sql.append(" AND r.categoryId = ? ");
                params.add(categoryId);
            }
            if (search != null && !search.isBlank()) {
                sql.append(" AND (r.title LIKE ? OR r.ingredients LIKE ?) ");
                String kw = "%" + search.trim() + "%";
                params.add(kw);
                params.add(kw);
            }
            sql.append(" ORDER BY r.createdAt DESC ");

            stm = connection.prepareStatement(sql.toString());
            for (int i = 0; i < params.size(); i++) {
                stm.setObject(i + 1, params.get(i));
            }

            rs = stm.executeQuery();
            while (rs.next()) {
                Recipe r = new Recipe();
                r.setRecipeId(rs.getInt("recipeId"));
                r.setTitle(rs.getString("title"));
        try { r.setDescription(rs.getString("description"));r.setModerationStatus(rs.getString("moderationStatus"));r.setModerationNote(rs.getString("moderationNote")); }catch(SQLException ignored){}
                r.setImage(rs.getString("image"));
                r.setCookingTime((Integer) rs.getObject("cookingTime"));
                r.setDifficulty(rs.getString("difficulty"));

                java.sql.Timestamp ts = rs.getTimestamp("createdAt");
                if (ts != null) {
                    r.setCreatedAt(ts.toLocalDateTime());
                }

                // LƯU Ý: method setter phải khớp với model của bạn
                // Nếu field là 'isActive' thì setter có thể là setActive(boolean) hoặc setIsActive(boolean)
                r.setActive(rs.getBoolean("isActive")); // đổi thành setIsActive(...) nếu class Recipe dùng tên đó

                r.setServings((Integer) rs.getObject("servings"));
                r.setVideoUrl(rs.getString("videoUrl"));
                r.setViewCount((Integer) rs.getObject("viewCount"));
                r.setLikeCount((Integer) rs.getObject("likeCount"));

                Category c = new Category(rs.getInt("categoryId"), rs.getString("categoryName"));
                r.setCategory(c);

                list.add(r);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public RecipeCard getFeaturedRecipe() {
        String sql = """
        SELECT TOP 1 
               r.recipeId, 
               r.title, 
               r.image, 
               r.cookingTime, 
               r.difficulty,
               r.servings, 
               r.viewCount, 
               r.likeCount, 
               r.createdAt,
               r.description,      
               c.categoryName,
               up.displayName, 
               up.avatar
        FROM Recipes r
        JOIN Categories c ON r.categoryId = c.categoryId
        LEFT JOIN UserProfiles up ON up.accountId = r.accountId
        WHERE r.isActive = 1 AND r.moderationStatus = 'APPROVED'
        ORDER BY r.viewCount DESC, r.likeCount DESC
        """;

        try (PreparedStatement ps = connection.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {

            if (rs.next()) {
                RecipeCard rc = new RecipeCard();
                rc.setRecipeId(rs.getInt("recipeId"));
                rc.setTitle(rs.getString("title"));
                rc.setImage(rs.getString("image"));
                rc.setCookingTime(rs.getInt("cookingTime"));
                rc.setDifficulty(rs.getString("difficulty"));

                int sv = rs.getInt("servings");
                rc.setServings(rs.wasNull() ? null : sv);

                int vc = rs.getInt("viewCount");
                rc.setViewCount(rs.wasNull() ? null : vc);

                int lc = rs.getInt("likeCount");
                rc.setLikeCount(rs.wasNull() ? null : lc);

                Timestamp ts = rs.getTimestamp("createdAt");
                rc.setCreatedAt(ts == null ? null : ts.toLocalDateTime());

                rc.setCategoryName(rs.getString("categoryName"));
                rc.setDisplayName(rs.getString("displayName"));
                rc.setAvatar(rs.getString("avatar"));

                rc.setDescription(rs.getString("description"));

                return rc;
            }

        } catch (SQLException e) {
            System.out.println("getFeaturedRecipe: " + e.getMessage());
        }

        return null;
    }
}
