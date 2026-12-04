/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package dal;

import models.Account;
import models.Comment;
import models.Recipe;

import java.sql.*;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

public class CommentDAO extends DBContext {

    // 🔹 Lấy danh sách bình luận cho 1 recipe, mới nhất trước
    public List<Comment> listByRecipe(int recipeId) {
        List<Comment> list = new ArrayList<>();
        String sql = """
            SELECT c.commentId, c.content, c.rating, c.createdAt,
                   a.accountId,
                   COALESCE(up.displayName, a.username) AS displayName
            FROM Comments c
            JOIN Accounts a ON c.accountId = a.accountId
            LEFT JOIN UserProfiles up ON up.accountId = a.accountId
            WHERE c.recipeId = ?
            ORDER BY c.createdAt DESC
        """;
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setInt(1, recipeId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Comment cm = new Comment();
                    cm.setCommentId(rs.getInt("commentId"));
                    cm.setContent(rs.getString("content"));
                    cm.setRating(rs.getInt("rating"));
                    Timestamp ts = rs.getTimestamp("createdAt");
                    cm.setCreatedAt(ts == null ? null : ts.toLocalDateTime());

                    Recipe r = new Recipe();
                    r.setRecipeId(recipeId);
                    cm.setRecipe(r);

                    Account acc = new Account();
                    acc.setAccountId(rs.getString("accountId"));
                    acc.setUsername(rs.getString("displayName"));
                    cm.setAccount(acc);

                    list.add(cm);
                }
            }
        } catch (SQLException e) {
            System.out.println("listByRecipe: " + e.getMessage());
        }
        return list;
    }

    // ✅ Tạo bình luận mới
    public boolean create(Comment cmt) {
        if(cmt.getContent()==null || cmt.getContent().isBlank() || cmt.getContent().length()>4000) return false;
        if(cmt.getParentComment()!=null && !new AppDAO().exists("SELECT 1 FROM Comments WHERE commentId=? AND recipeId=?",cmt.getParentComment().getCommentId(),cmt.getRecipe().getRecipeId())) return false;
        if(cmt.getRating()>0 && new AppDAO().exists("SELECT 1 FROM Comments WHERE accountId=? AND recipeId=? AND rating IS NOT NULL",cmt.getAccount().getAccountId(),cmt.getRecipe().getRecipeId())) return false;
        String sql = "INSERT INTO Comments (content, rating, recipeId, accountId, parentCommentId, createdAt) "
                + "VALUES (?, ?, ?, ?, ?, GETDATE())";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setString(1, cmt.getContent());
            if (cmt.getRating() <= 0) {
                ps.setNull(2, Types.INTEGER);
            } else {
                ps.setInt(2, cmt.getRating()); // 1..5
            }
            ps.setInt(3, cmt.getRecipe().getRecipeId());
            ps.setString(4, cmt.getAccount().getAccountId());

            if (cmt.getParentComment() == null) {
                ps.setNull(5, Types.INTEGER);
            } else {
                ps.setInt(5, cmt.getParentComment().getCommentId());
            }

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.out.println("create: " + e.getMessage());
            return false;
        }
    }

    // ✅ Cập nhật nội dung/rating (ràng buộc: chỉ chủ comment được sửa)
    public boolean update(Comment cmt) {
        if(cmt.getContent()==null || cmt.getContent().isBlank() || cmt.getContent().length()>4000) return false;
        if(cmt.getRating()>0 && new AppDAO().exists("SELECT 1 FROM Comments c JOIN Comments own ON own.recipeId=c.recipeId WHERE own.commentId=? AND c.accountId=? AND c.rating IS NOT NULL AND c.commentId<>?",cmt.getCommentId(),cmt.getAccount().getAccountId(),cmt.getCommentId())) return false;
        String sql = "UPDATE Comments SET content = ?, rating = ? WHERE commentId = ? AND accountId = ?";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setString(1, cmt.getContent());
            if (cmt.getRating() <= 0) {
                ps.setNull(2, Types.INTEGER);
            } else {
                ps.setInt(2, cmt.getRating());
            }
            ps.setInt(3, cmt.getCommentId());
            ps.setString(4, cmt.getAccount().getAccountId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.out.println("update: " + e.getMessage());
            return false;
        }
    }
}
