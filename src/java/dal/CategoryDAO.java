/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package dal;

import java.sql.*;
import java.util.*;
import models.Category;

public class CategoryDAO extends DBContext {

    private PreparedStatement stm;
    private ResultSet rs;

    // 🔹 Lấy tất cả danh mục
    public List<Category> getAllCategories() {
        List<Category> list = new ArrayList<>();
        try {
            String sql = "SELECT categoryId, categoryName FROM Categories ORDER BY categoryName ASC";
            stm = connection.prepareStatement(sql);
            rs = stm.executeQuery();
            while (rs.next()) {
                Category c = new Category();
                c.setCategoryId(rs.getInt("categoryId"));
                c.setCategoryName(rs.getString("categoryName"));
                list.add(c);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // 🔹 Lấy danh mục theo ID
    public Category getCategoryById(int categoryId) {
        Category c = null;
        try {
            String sql = "SELECT categoryId, categoryName FROM Categories WHERE categoryId = ?";
            stm = connection.prepareStatement(sql);
            stm.setInt(1, categoryId);
            rs = stm.executeQuery();
            if (rs.next()) {
                c = new Category();
                c.setCategoryId(rs.getInt("categoryId"));
                c.setCategoryName(rs.getString("categoryName"));
            }
        } catch (Exception e) {
            System.out.println("getCategoryById: " + e.getMessage());
        }
        return c;
    }

    // 🔹 Thêm danh mục mới
    public boolean createCategory(Category c) {
        try {
            String sql = "INSERT INTO Categories (categoryName) VALUES (?)";
            stm = connection.prepareStatement(sql);
            stm.setString(1, c.getCategoryName());
            return stm.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("createCategory: " + e.getMessage());
        }
        return false;
    }

    // 🔹 Cập nhật danh mục
    public boolean updateCategory(Category c) {
        try {
            String sql = "UPDATE Categories SET categoryName = ? WHERE categoryId = ?";
            stm = connection.prepareStatement(sql);
            stm.setString(1, c.getCategoryName());
            stm.setInt(2, c.getCategoryId());
            return stm.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("updateCategory: " + e.getMessage());
        }
        return false;
    }

    // 🔹 Xóa danh mục
    public boolean deleteCategory(int categoryId) {
        try {
            String sql = "DELETE FROM Categories WHERE categoryId = ?";
            stm = connection.prepareStatement(sql);
            stm.setInt(1, categoryId);
            return stm.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("deleteCategory: " + e.getMessage());
        }
        return false;
    }
}
