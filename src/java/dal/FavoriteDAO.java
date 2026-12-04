/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package dal;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
import models.RecipeCard;

public class FavoriteDAO extends DBContext {

    private PreparedStatement stm;
    private ResultSet rs;

    // Đã lưu chưa?
    public boolean hasFavorited(String accountId, int recipeId) {
        try {
            String sql = "SELECT 1 FROM Favorites WHERE accountId = ? AND recipeId = ?";
            stm = connection.prepareStatement(sql);
            stm.setString(1, accountId);
            stm.setInt(2, recipeId);
            rs = stm.executeQuery();
            return rs.next();
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // Lưu vào Favorites (idempotent nhờ PK)
    public boolean addFavorite(String accountId, int recipeId) {
        try {
            String sql = "INSERT INTO Favorites (accountId, recipeId) VALUES (?, ?)";
            stm = connection.prepareStatement(sql);
            stm.setString(1, accountId);
            stm.setInt(2, recipeId);
            return stm.executeUpdate() > 0;
        } catch (Exception e) {
            // Nếu trùng PK (đã tồn tại) thì coi như đã lưu, không throw
            if (!String.valueOf(e.getMessage()).toLowerCase().contains("duplicate")) {
                e.printStackTrace();
            }
        }
        return false;
    }
    public boolean removeFavorite(String accountId, int recipeId) {
        try {
            String sql = "DELETE FROM Favorites WHERE accountId = ? AND recipeId = ?";
            stm = connection.prepareStatement(sql);
            stm.setString(1, accountId);
            stm.setInt(2, recipeId);
            return stm.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }
    public int countFavorites(String accountId, String keyword) {
        int total = 0;
        try {
            String sql = """
                SELECT COUNT(*) AS total
                FROM Favorites f
                JOIN Recipes r ON r.recipeId = f.recipeId
                WHERE f.accountId = ?
                  AND r.isActive = 1 AND r.moderationStatus = 'APPROVED'
                  AND ( ? IS NULL OR ? = '' OR r.title LIKE ? OR r.ingredients LIKE ? )
            """;
            stm = connection.prepareStatement(sql);
            String like = (keyword == null || keyword.isBlank()) ? null : "%" + keyword.trim() + "%";
            stm.setString(1, accountId);
            stm.setString(2, keyword);
            stm.setString(3, keyword);
            stm.setString(4, like);
            stm.setString(5, like);
            rs = stm.executeQuery();
            if (rs.next()) total = rs.getInt("total");
        } catch (Exception e) {
            e.printStackTrace();
        }
        return total;
    }

    // Lấy danh sách RecipeCard user đã lưu (phân trang + sort)
    public List<RecipeCard> listFavoriteCards(String accountId, String keyword,
                                              int page, int pageSize, String sort) {
        List<RecipeCard> list = new ArrayList<>();
        try {
            String base = """
                SELECT r.recipeId, r.title, r.image, r.cookingTime, r.difficulty,
                       r.servings, r.viewCount, r.likeCount, r.createdAt,
                       c.categoryName,
                       up.displayName, up.avatar
                FROM Favorites f
                JOIN Recipes r      ON r.recipeId = f.recipeId
                JOIN Categories c    ON r.categoryId = c.categoryId
                LEFT JOIN UserProfiles up ON up.accountId = r.accountId
                WHERE f.accountId = ?
                  AND r.isActive = 1 AND r.moderationStatus = 'APPROVED'
                  AND ( ? IS NULL OR ? = '' OR r.title LIKE ? OR r.ingredients LIKE ? )
            """;

            String orderBy;
            switch (sort) {
                case "popular":
                    orderBy = " ORDER BY ISNULL(r.viewCount,0) DESC, ISNULL(r.likeCount,0) DESC, r.createdAt DESC ";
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

            stm = connection.prepareStatement(sql);
            String like = (keyword == null || keyword.isBlank()) ? null : "%" + keyword.trim() + "%";
            int offset = (page - 1) * pageSize;

            stm.setString(1, accountId);
            stm.setString(2, keyword);
            stm.setString(3, keyword);
            stm.setString(4, like);
            stm.setString(5, like);
            stm.setInt(6, offset);
            stm.setInt(7, pageSize);

            rs = stm.executeQuery();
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
                list.add(rc);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

}
