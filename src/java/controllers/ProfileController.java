package controllers;

import dal.AccountDAO;
import dal.RecipeDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import models.Account;

@WebServlet("/profile")
@MultipartConfig(maxFileSize=4194304,maxRequestSize=5242880)
public class ProfileController extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        String accountId = session == null ? null : (String) session.getAttribute("accountId");
        if (accountId == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        Account account = new AccountDAO().getAccountById(accountId);
        if (account == null) {
            response.sendError(HttpServletResponse.SC_SERVICE_UNAVAILABLE,
                    "Không thể tải thông tin tài khoản. Vui lòng thử lại sau.");
            return;
        }
        response.setHeader("Cache-Control", "no-store");
        request.setAttribute("profileAccount", account);
        request.setAttribute("profile", new RecipeDAO().getAuthorProfile(accountId));
        request.getRequestDispatcher("/WEB-INF/views/Profile.jsp").forward(request, response);
    }
    @Override protected void doPost(HttpServletRequest request,HttpServletResponse response) throws IOException {
        String id=(String)request.getSession().getAttribute("accountId");
        if(id==null){response.sendRedirect(request.getContextPath()+"/login");return;}
        try {
            String name=utils.Forms.text(request,"username",100,true);
            String email=utils.Forms.email(request);
            String displayName=utils.Forms.text(request,"displayName",100,true);
            String bio=utils.Forms.text(request,"bio",2000,false);
            dal.AppDAO db=new dal.AppDAO();
            Account current=new AccountDAO().getAccountById(id);
            String newPassword=request.getParameter("newPassword");
            boolean changePassword=newPassword!=null&&!newPassword.isBlank();
            if((changePassword||!email.equalsIgnoreCase(current.getEmail())) && !utils.Passwords.verify(request.getParameter("currentPassword"),current.getPassword()))
                throw new IllegalArgumentException("Mật khẩu hiện tại không đúng.");
            if(changePassword&&!utils.Passwords.valid(newPassword))throw new IllegalArgumentException("Mật khẩu mới phải có từ 8 đến 128 ký tự.");
            if(db.exists("SELECT 1 FROM Accounts WHERE email=? AND accountId<>?",email,id))throw new IllegalArgumentException("Email đã được sử dụng.");
            String avatar=utils.Uploads.save(request);
            db.transaction(()->{
                db.update("UPDATE Accounts SET username=?,email=? WHERE accountId=?",name,email,id);
                if(!db.exists("SELECT 1 FROM UserProfiles WHERE accountId=?",id))db.update("INSERT UserProfiles(accountId) VALUES(?)",id);
                db.update("UPDATE UserProfiles SET displayName=?,bio=? WHERE accountId=?",displayName,bio,id);
                if(avatar!=null)db.update("UPDATE UserProfiles SET avatar=? WHERE accountId=?",avatar,id);
                if(changePassword)db.update("UPDATE Accounts SET password=? WHERE accountId=?",utils.Passwords.hash(newPassword),id);
                db.audit(id,"profileUpdate","account:"+id,"Cập nhật hồ sơ cá nhân");
            });
            current.setUsername(name);current.setEmail(email);
            request.getSession().setAttribute("username",name);
            request.getSession().setAttribute("account",current);
            if(changePassword)request.changeSessionId();
            request.getSession().setAttribute("notice","Đã cập nhật hồ sơ.");
        }catch(IllegalArgumentException e){request.getSession().setAttribute("notice",e.getMessage());}
        catch(Exception e){request.getServletContext().log("Profile update failed",e);request.getSession().setAttribute("notice","Không thể lưu hồ sơ. Ảnh tối đa 4 MB, hãy thử lại.");}
        response.sendRedirect(request.getContextPath()+"/profile");
    }
}
