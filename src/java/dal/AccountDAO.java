/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package dal;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import models.Account;
import models.Role;
import java.sql.*;
import utils.Utils;

/**
 *
 * @author Admin
 */
public class AccountDAO extends DBContext {

    public PreparedStatement stm;
    public ResultSet rs;

    // 🔹 getAccountByEmail(): Lấy thông tin tài khoản theo email (dùng cho đăng nhập)
    public Account getAccountByEmail(String email) {
        Account account = null;
        try {
            String strSQL = "SELECT a.accountId, a.username, a.password, a.email, a.createdAt, a.roleId, r.roleName "
                    + "FROM Accounts a "
                    + "JOIN Roles r ON a.roleId = r.roleId "
                    + "WHERE a.email = ? AND a.isEnabled = 1";

            stm = connection.prepareStatement(strSQL);
            stm.setString(1, email);
            rs = stm.executeQuery();

            if (rs.next()) {
                Role role = new Role(
                        rs.getInt("roleId"),
                        rs.getString("roleName")
                );

                account = new Account(
                        rs.getString("accountId"),
                        rs.getString("username"),
                        rs.getString("password"),
                        rs.getString("email"),
                        rs.getTimestamp("createdAt").toLocalDateTime(),
                        role
                );
            }

        } catch (Exception e) {
            System.out.println("getAccountByEmail: " + e.getMessage());
        }
        return account;
    }

    // 🔹 createAccountByUser(): Tạo tài khoản mới khi người dùng đăng ký
    public boolean createAccountByUser(Account account) {
        try {
            // Tạo accountId 8 ký tự
            String accountId = Utils.generateId(8);
            account.setAccountId(accountId);

            String strSQL = "INSERT INTO Accounts(accountId, username, password, email, roleId, createdAt) "
                    + "VALUES(?, ?, ?, ?, ?, GETDATE())";

            stm = connection.prepareStatement(strSQL);
            stm.setString(1, account.getAccountId());
            stm.setString(2, account.getUsername());
            stm.setString(3, utils.Passwords.hash(account.getPassword())); 
            stm.setString(4, account.getEmail());
            stm.setInt(5, account.getRole().getRoleId());

            int rows = stm.executeUpdate();
            return rows > 0;
        } catch (Exception e) {
            System.out.println("createAccount: " + e.getMessage());
            return false;
        }
    }

    // 🔹 Lấy Account theo accountId
    public Account getAccountById(String accountId) {
        Account account = null;
        try {
            String strSQL = """
                SELECT a.*, r.roleName
                FROM Accounts a
                JOIN Roles r ON a.roleId = r.roleId
                WHERE a.accountId = ?
            """;
            stm = connection.prepareStatement(strSQL);
            stm.setString(1, accountId);
            rs = stm.executeQuery();

            if (rs.next()) {
                Role role = new Role(
                        rs.getInt("roleId"),
                        rs.getString("roleName")
                );

                account = new Account(
                        rs.getString("accountId"),
                        rs.getString("username"),
                        rs.getString("password"),
                        rs.getString("email"),
                        rs.getTimestamp("createdAt").toLocalDateTime(),
                        role
                );
            }
        } catch (Exception e) {
            System.out.println("getAccountById: " + e.getMessage());
        }
        return account;
    }

    // 🔹 Lấy danh sách tất cả Account
    public List<Account> getAllAccounts() {
        List<Account> accounts = new ArrayList<>();
        try {
            String strSQL = """
                SELECT a.*, r.roleName
                FROM Accounts a
                JOIN Roles r ON a.roleId = r.roleId
            """;

            stm = connection.prepareStatement(strSQL);
            rs = stm.executeQuery();

            while (rs.next()) {

                Role role = new Role(
                        rs.getInt("roleId"),
                        rs.getString("roleName")
                );

                Account account = new Account(
                        rs.getString("accountId"),
                        rs.getString("username"),
                        rs.getString("password"),
                        rs.getString("email"),
                        rs.getTimestamp("createdAt").toLocalDateTime(),
                        role
                );

                accounts.add(account);
            }
        } catch (Exception e) {
            System.out.println("getAllAccounts: " + e.getMessage());
        }
        return accounts;
    }
    

    // 🔹 Cập nhật Account theo accountId
    public boolean updateAccount(Account account) {
        try {
            String strSQL = """
                UPDATE Accounts
                SET username=?, password=?, email=?, roleId=?
                WHERE accountId=?
            """;
            stm = connection.prepareStatement(strSQL);
            stm.setString(1, account.getUsername());
            stm.setString(2, account.getPassword());
            stm.setString(3, account.getEmail());
            stm.setInt(4, account.getRole().getRoleId());
            stm.setString(5, account.getAccountId());

            return stm.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("updateAccount: " + e.getMessage());
        }
        return false;
    }

    // 🔹 Xóa Account theo accountId
    public boolean deleteAccount(String accountId) {
        try {
            String strSQL = "DELETE FROM Accounts WHERE accountId = ?";
            stm = connection.prepareStatement(strSQL);
            stm.setString(1, accountId);
            return stm.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("deleteAccount: " + e.getMessage());
        }
        return false;
    }

    // 🔹 Tìm kiếm Account theo accountId hoặc username, có thể lọc role
    public List<Account> searchAccount(String searchText, int roleId) {
        List<Account> accounts = new ArrayList<>();
        try {
            String strSQL = """
                SELECT a.*, r.roleName
                FROM Accounts a
                JOIN Roles r ON a.roleId = r.roleId
                WHERE a.accountId LIKE ? OR a.username LIKE ?
            """;

            if (roleId > 0) {
                strSQL += " AND r.roleId = ?";
            }

            stm = connection.prepareStatement(strSQL);
            stm.setString(1, "%" + searchText + "%");
            stm.setString(2, "%" + searchText + "%");
            if (roleId > 0) {
                stm.setInt(3, roleId);
            }

            rs = stm.executeQuery();
            while (rs.next()) {
                Role role = new Role(
                        rs.getInt("roleId"),
                        rs.getString("roleName")
                );

                Account account = new Account(
                        rs.getString("accountId"),
                        rs.getString("username"),
                        rs.getString("password"),
                        rs.getString("email"),
                        rs.getTimestamp("createdAt").toLocalDateTime(),
                        role
                );
                accounts.add(account);
            }
        } catch (Exception e) {
            System.out.println("searchAccount: " + e.getMessage());
        }
        return accounts;
    }
    
    

}
