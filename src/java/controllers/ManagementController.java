package controllers;

import dal.AppDAO;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.*;
import utils.Forms;
import utils.Passwords;
import utils.Utils;

@WebServlet("/manage")
public class ManagementController extends HttpServlet {
    private String actor(HttpServletRequest req){return (String)req.getSession().getAttribute("accountId");}
    @Override protected void doGet(HttpServletRequest req,HttpServletResponse res)throws ServletException,IOException {
        AppDAO db=new AppDAO();
        String q=req.getParameter("q");q=q==null?"":q.trim();if(q.length()>200)q=q.substring(0,200);
        String status=req.getParameter("status");status=status==null?"":status;
        if(!Set.of("", "PENDING", "APPROVED", "REJECTED", "HIDDEN").contains(status))status="";
        int page=1;try{page=Math.max(1,Integer.parseInt(req.getParameter("page")));}catch(Exception ignored){}
        String where=" WHERE (?='' OR r.title LIKE ? OR a.username LIKE ?) AND (?='' OR r.moderationStatus=?)";
        int total=((Number)db.scalar("SELECT COUNT(*) FROM Recipes r JOIN Accounts a ON a.accountId=r.accountId"+where,q,"%"+q+"%","%"+q+"%",status,status)).intValue();
        page=Math.min(page,Math.max(1,(total+11)/12));
        req.setAttribute("postTotal",total);
        req.setAttribute("postStart",total==0?0:(page-1)*12+1);
        req.setAttribute("postEnd",Math.min(page*12,total));
        req.setAttribute("posts",db.query("SELECT r.*,a.username,c.categoryName FROM Recipes r JOIN Accounts a ON a.accountId=r.accountId JOIN Categories c ON c.categoryId=r.categoryId"+where+" ORDER BY r.createdAt DESC,r.recipeId DESC OFFSET ? ROWS FETCH NEXT 12 ROWS ONLY",q,"%"+q+"%","%"+q+"%",status,status,(page-1)*12));
        req.setAttribute("page",page);req.setAttribute("pages",Math.max(1,(total+11)/12));req.setAttribute("q",q);req.setAttribute("status",status);
        req.setAttribute("stats",db.query("SELECT (SELECT COUNT(*) FROM Accounts) accounts,(SELECT COUNT(*) FROM Recipes) recipes,(SELECT COUNT(*) FROM Recipes WHERE moderationStatus='PENDING') pending,(SELECT COUNT(*) FROM Reports WHERE status='OPEN') reports").get(0));
        req.setAttribute("accounts",db.query("SELECT TOP 100 a.accountId,a.username,a.email,a.roleId,a.isEnabled,r.roleName FROM Accounts a JOIN Roles r ON r.roleId=a.roleId ORDER BY a.createdAt DESC"));
        req.setAttribute("categories",db.query("SELECT c.categoryId,c.categoryName,COUNT(r.recipeId) recipeCount FROM Categories c LEFT JOIN Recipes r ON r.categoryId=c.categoryId GROUP BY c.categoryId,c.categoryName ORDER BY c.categoryName"));
        req.setAttribute("reports",db.query("SELECT TOP 100 p.*,a.username,r.title,c.content FROM Reports p JOIN Accounts a ON a.accountId=p.accountId LEFT JOIN Recipes r ON r.recipeId=p.recipeId LEFT JOIN Comments c ON c.commentId=p.commentId ORDER BY p.createdAt DESC"));
        req.setAttribute("logs",db.query("SELECT TOP 100 l.*,a.username FROM AuditLogs l LEFT JOIN Accounts a ON a.accountId=l.actorId ORDER BY l.logId DESC"));
        req.getRequestDispatcher("/WEB-INF/views/Management.jsp").forward(req,res);
    }
    @Override protected void doPost(HttpServletRequest req,HttpServletResponse res)throws IOException {
        AppDAO db=new AppDAO();String action=req.getParameter("action");String actor=actor(req);
        try {
            if(action==null)throw new IllegalArgumentException("Thiếu thao tác.");
            db.transaction(()->{
                String target="";
                switch(action) {
                    case "moderate": {
                        int id=Forms.number(req,"id",1,Integer.MAX_VALUE);target="recipe:"+id;
                        String status=Forms.text(req,"status",16,true);String note=Forms.text(req,"note",1000,false);
                        if(!Set.of("APPROVED","REJECTED","HIDDEN").contains(status))throw new IllegalArgumentException("Trạng thái không hợp lệ.");
                        if(status.equals("REJECTED") && note.isBlank())throw new IllegalArgumentException("Cần nhập lý do từ chối.");
                        if(db.update("UPDATE Recipes SET moderationStatus=?,moderationNote=?,isActive=?,updatedAt=SYSDATETIME() WHERE recipeId=?",status,note,status.equals("APPROVED"),id)==0)throw new IllegalArgumentException("Không tìm thấy công thức.");
                        break;
                    }
                    case "categorySave": {
                        String name=Forms.text(req,"name",100,true);String id=req.getParameter("id");target="category:"+name;
                        if(db.exists("SELECT 1 FROM Categories WHERE categoryName=? AND categoryId<>?",name,id==null||id.isBlank()?0:Integer.parseInt(id)))throw new IllegalArgumentException("Tên danh mục đã tồn tại.");
                        if(id==null||id.isBlank())db.update("INSERT Categories(categoryName) VALUES(?)",name);
                        else db.update("UPDATE Categories SET categoryName=? WHERE categoryId=?",name,Forms.number(req,"id",1,Integer.MAX_VALUE));
                        break;
                    }
                    case "categoryDelete": {
                        int id=Forms.number(req,"id",1,Integer.MAX_VALUE);target="category:"+id;
                        if(db.exists("SELECT 1 FROM Recipes WHERE categoryId=?",id))throw new IllegalArgumentException("Danh mục đang có bài đăng, không thể xóa.");
                        db.update("DELETE Categories WHERE categoryId=?",id);break;
                    }
                    case "accountSave": {
                        db.query("SELECT accountId FROM Accounts WITH (UPDLOCK,HOLDLOCK) WHERE roleId=1 ORDER BY accountId");
                        String id=Forms.text(req,"id",8,false);String name=Forms.text(req,"username",100,true);String email=Forms.email(req);
                        int role=Forms.number(req,"roleId",1,2);String password=req.getParameter("password");boolean enabled="1".equals(req.getParameter("enabled"));
                        if(db.exists("SELECT 1 FROM Accounts WHERE email=? AND accountId<>?",email,id))throw new IllegalArgumentException("Email đã tồn tại.");
                        if(!id.isBlank() && id.equals(actor) && (role!=1||!enabled))throw new IllegalArgumentException("Không được tự khóa hoặc hạ quyền tài khoản đang dùng.");
                        if(!id.isBlank() && db.exists("SELECT 1 FROM Accounts WHERE accountId=? AND roleId=1 AND isEnabled=1",id) && (role!=1||!enabled)
                                && ((Number)db.scalar("SELECT COUNT(*) FROM Accounts WHERE roleId=1 AND isEnabled=1")).intValue()<=1)throw new IllegalArgumentException("Phải giữ ít nhất một Admin hoạt động.");
                        if(id.isBlank()) {
                            if(!Passwords.valid(password))throw new IllegalArgumentException("Mật khẩu phải có từ 8 đến 128 ký tự.");
                            id=Utils.generateId(8);db.update("INSERT Accounts(accountId,username,email,password,roleId,isEnabled) VALUES(?,?,?,?,?,?)",id,name,email,Passwords.hash(password),role,enabled);
                        } else {
                            db.update("UPDATE Accounts SET username=?,email=?,roleId=?,isEnabled=? WHERE accountId=?",name,email,role,enabled,id);
                            if(password!=null&&!password.isBlank()) {
                                if(!Passwords.valid(password))throw new IllegalArgumentException("Mật khẩu phải có từ 8 đến 128 ký tự.");
                                db.update("UPDATE Accounts SET password=? WHERE accountId=?",Passwords.hash(password),id);
                            }
                        }
                        target="account:"+id;break;
                    }
                    case "resolveReport": {
                        int id=Forms.number(req,"id",1,Integer.MAX_VALUE);target="report:"+id;
                        String status=Forms.text(req,"status",16,true);String note=Forms.text(req,"note",1000,true);
                        if(!Set.of("RESOLVED","DISMISSED").contains(status))throw new IllegalArgumentException("Trạng thái không hợp lệ.");
                        db.update("UPDATE Reports SET status=?,resolution=?,resolvedAt=SYSDATETIME() WHERE reportId=? AND status='OPEN'",status,note,id);break;
                    }
                    case "commentDelete": {
                        int id=Forms.number(req,"id",1,Integer.MAX_VALUE);target="comment:"+id;
                        db.update("UPDATE Comments SET content=N'[Bình luận đã được quản trị viên gỡ]',rating=NULL WHERE commentId=?",id);break;
                    }
                    default:throw new IllegalArgumentException("Thao tác không hợp lệ.");
                }
                db.audit(actor,action,target,Forms.text(req,"note",1000,false));
            });
            req.getSession().setAttribute("notice","Đã lưu thay đổi.");
        }catch(IllegalArgumentException e){req.getSession().setAttribute("notice",e.getMessage());}
        catch(Exception e){req.getServletContext().log("Management update failed",e);req.getSession().setAttribute("notice","Không thể lưu. Kiểm tra dữ liệu hoặc thử lại sau.");}
        res.sendRedirect(req.getContextPath()+"/manage");
    }
}
