package controllers;

import dal.AppDAO;
import dal.DBContext;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.security.SecureRandom;
import java.util.*;

/** Ordered before legacy AuthFilter in web.xml. Protects all request entry points. */
public class RequestGuard implements Filter {
    @Override public void doFilter(ServletRequest input, ServletResponse output, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) input;
        HttpServletResponse res = (HttpServletResponse) output;
        req.setCharacterEncoding("UTF-8"); res.setCharacterEncoding("UTF-8");
        res.setHeader("X-Content-Type-Options", "nosniff");
        res.setHeader("X-Frame-Options", "SAMEORIGIN");
        res.setHeader("Referrer-Policy", "same-origin");
        String path = req.getRequestURI().substring(req.getContextPath().length());
        if (path.startsWith("/images/") || path.startsWith("/assets/") || path.startsWith("/media/")) { chain.doFilter(req,res); return; }
        try {
            if(req.getContentLengthLong()>5242880L){res.sendError(413,"Dung lượng yêu cầu quá lớn. Ảnh tối đa 4 MB.");return;}
            HttpSession session = req.getSession();
            if (session.getAttribute("csrf") == null) {
                byte[] token = new byte[32]; new SecureRandom().nextBytes(token);
                session.setAttribute("csrf", Base64.getUrlEncoder().withoutPadding().encodeToString(token));
            }
            String actor = (String) session.getAttribute("accountId");
            if (actor != null) {
                List<Map<String,Object>> rows = new AppDAO().query("SELECT a.roleId,a.isEnabled,p.avatar FROM Accounts a LEFT JOIN UserProfiles p ON p.accountId=a.accountId WHERE a.accountId=?",actor);
                if (rows.isEmpty() || !Boolean.TRUE.equals(rows.get(0).get("isEnabled"))) {
                    session.invalidate(); res.sendRedirect(req.getContextPath()+"/login"); return;
                }
                session.setAttribute("roleId", rows.get(0).get("roleId"));
                session.setAttribute("avatar", rows.get(0).get("avatar"));
                res.setHeader("Cache-Control", "no-store");
            }
            if (path.startsWith("/views/")) { res.sendError(404); return; }
            if ((path.equals("/admin") || path.equals("/manage")) && !Integer.valueOf(1).equals(session.getAttribute("roleId"))) {
                res.sendError(403, "Chỉ quản trị viên được truy cập."); return;
            }
            if (Set.of("POST","PUT","DELETE","PATCH").contains(req.getMethod())) {
                if(path.equals("/admin")){res.sendError(405,"Dùng trang Quản lý Admin mới để thay đổi dữ liệu.");return;}
                if (!Objects.equals(session.getAttribute("csrf"),req.getParameter("csrf"))) {
                    res.sendError(403,"Phiên biểu mẫu hết hạn. Tải lại trang rồi thử lại."); return;
                }
                if (!path.equals("/login") && !path.equals("/register") && actor == null) {
                    res.sendRedirect(req.getContextPath()+"/login"); return;
                }
                if(path.equals("/comments") || path.equals("/recipedetail")) {
                    int id;try{id=Integer.parseInt(req.getParameter("id"));}catch(Exception e){res.sendError(400,"Thiếu mã công thức.");return;}
                    if(!new AppDAO().exists("SELECT 1 FROM Recipes WHERE recipeId=? AND isActive=1 AND moderationStatus='APPROVED'",id)) {
                        res.sendError(404,"Công thức không khả dụng.");return;
                    }
                }
            }
            if (path.equals("/login") && req.getMethod().equals("POST")) {
                Integer count=(Integer)session.getAttribute("loginAttempts");
                Long until=(Long)session.getAttribute("loginUntil");
                if(until!=null && until>System.currentTimeMillis() && count!=null && count>=10) {
                    res.sendError(429,"Thử lại sau 5 phút."); return;
                }
                if(until==null || until<System.currentTimeMillis()) { session.setAttribute("loginAttempts",0); session.setAttribute("loginUntil",System.currentTimeMillis()+300000); }
                session.setAttribute("loginAttempts",(Integer)session.getAttribute("loginAttempts")+1);
            }
            chain.doFilter(req,res);
        } catch (Exception e) {
            req.getServletContext().log("Request failed: "+path,e);
            if (!res.isCommitted()) { res.reset(); res.sendError(503,"Hệ thống tạm thời không sẵn sàng. Vui lòng thử lại sau."); }
        } finally { DBContext.closeRequestConnections(); }
    }
}
