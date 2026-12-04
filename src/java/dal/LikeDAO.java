package dal;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class LikeDAO extends DBContext {

    private PreparedStatement stm;
    private ResultSet rs;

    // 🔹 Kiểm tra xem user đã yêu thích công thức chưa
    public boolean hasLiked(String accountId, int recipeId) {
        try {
            String sql = "SELECT 1 FROM Likes WHERE accountId = ? AND recipeId = ?";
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

    // 🔹 Thêm yêu thích (mỗi account chỉ được 1 lần cho 1 recipe)
    public boolean addLike(String accountId, int recipeId) {
        try {
            String sql = "INSERT INTO Likes (accountId, recipeId) VALUES (?, ?)";
            stm = connection.prepareStatement(sql);
            stm.setString(1, accountId);
            stm.setInt(2, recipeId);
            return stm.executeUpdate() > 0;
        } catch (Exception e) {
            // Nếu trùng khóa chính (đã like rồi) thì bỏ qua
            if (!e.getMessage().contains("duplicate")) {
                e.printStackTrace();
            }
        }
        return false;
    }

    public int countLikesByRecipe(int recipeId) {
        int count = 0;
        try {
            String sql = "SELECT COUNT(*) AS cnt FROM Likes WHERE recipeId = ?";
            stm = connection.prepareStatement(sql);
            stm.setInt(1, recipeId);
            rs = stm.executeQuery();
            if (rs.next()) {
                count = rs.getInt("cnt");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return count;
    }

    public boolean removeLike(String accountId, int recipeId) {
        try {
            String sql = "DELETE FROM Likes WHERE accountId = ? AND recipeId = ?";
            stm = connection.prepareStatement(sql);
            stm.setString(1, accountId);
            stm.setInt(2, recipeId);
            return stm.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

}
