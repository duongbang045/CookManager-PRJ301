/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package controllers;

import dal.AccountDAO;
import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.time.LocalDateTime;
import java.util.List;
import models.Account;
import models.Role;

/**
 *
 * @author Admin
 */
public class AdminController extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        AccountDAO dao = new AccountDAO();
        List<Account> accounts = dao.getAllAccounts();

        request.setAttribute("accounts", accounts);
        response.sendRedirect(request.getContextPath() + "/manage");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if ("delete".equals(action) && request.getParameter("accountId").equals(request.getSession().getAttribute("accountId"))) {
            response.sendError(400, "Không được xóa tài khoản đang đăng nhập."); return;
        }
        if ("create".equals(action) && !utils.Passwords.valid(request.getParameter("password"))) {
            response.sendError(400, "Mật khẩu phải có từ 8 đến 128 ký tự."); return;
        }
        if ("create".equals(action) || "update".equals(action)) {
            String email = request.getParameter("email"); String name = request.getParameter("username");
            if (name == null || name.isBlank() || name.length() > 100 || email == null || email.length() > 254
                    || !email.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")
                    || !("1".equals(request.getParameter("roleId")) || "2".equals(request.getParameter("roleId")))) {
                response.sendError(400, "Thông tin tài khoản không hợp lệ."); return;
            }
        }
        AccountDAO dao = new AccountDAO();

        try {
            switch (action) {
                case "create":

                    Account newAccount = new Account();
                    newAccount.setUsername(request.getParameter("username"));
                    newAccount.setPassword(request.getParameter("password"));
                    newAccount.setEmail(request.getParameter("email"));

                    Role role = new Role();
                    role.setRoleId(Integer.parseInt(request.getParameter("roleId")));
                    newAccount.setRole(role);

                    if (dao.createAccountByUser(newAccount)) {
                        request.getSession().setAttribute("message", "Thêm tài khoản thành công!");
                        request.getSession().setAttribute("messageType", "success");
                    } else {
                        request.getSession().setAttribute("message", "Email đã tồn tại hoặc lỗi tạo tài khoản!");
                        request.getSession().setAttribute("messageType", "error");
                    }
                    break;

                case "update":

                    Account updateAccount = new Account();
                    updateAccount.setAccountId(request.getParameter("accountId"));
                    updateAccount.setUsername(request.getParameter("username"));
                    updateAccount.setEmail(request.getParameter("email"));

                    Account existingAcc = dao.getAccountById(request.getParameter("accountId"));
                    updateAccount.setPassword(existingAcc.getPassword());

                    Role updateRole = new Role();
                    updateRole.setRoleId(Integer.parseInt(request.getParameter("roleId")));
                    updateAccount.setRole(updateRole);

                    if (dao.updateAccount(updateAccount)) {
                        request.getSession().setAttribute("message", "Cập nhật thành công!");
                        request.getSession().setAttribute("messageType", "success");
                    } else {
                        request.getSession().setAttribute("message", "Cập nhật thất bại!");
                        request.getSession().setAttribute("messageType", "error");
                    }
                    break;

                case "delete":

                    String accountId = request.getParameter("accountId");
                    if (dao.deleteAccount(accountId)) {
                        request.getSession().setAttribute("message", "Xóa tài khoản thành công!");
                        request.getSession().setAttribute("messageType", "success");
                    } else {
                        request.getSession().setAttribute("message", "Xóa tài khoản thất bại!");
                        request.getSession().setAttribute("messageType", "error");
                    }
                    break;
            }
        } catch (Exception e) {
            request.getSession().setAttribute("message", "Lỗi: " + e.getMessage());
            request.getSession().setAttribute("messageType", "error");
        }

        response.sendRedirect("admin");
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
