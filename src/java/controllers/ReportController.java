package controllers;
import dal.AppDAO;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import utils.Forms;
@WebServlet("/report")
public class ReportController extends HttpServlet {
    @Override protected void doPost(HttpServletRequest req,HttpServletResponse res)throws IOException {
        String actor=(String)req.getSession().getAttribute("accountId");
        if(actor==null){res.sendRedirect(req.getContextPath()+"/login");return;}
        try {
            int recipe=Forms.number(req,"recipeId",1,Integer.MAX_VALUE);
            String reason=Forms.text(req,"reason",1000,true);String comment=req.getParameter("commentId");
            AppDAO db=new AppDAO();
            if(!db.exists("SELECT 1 FROM Recipes WHERE recipeId=? AND isActive=1 AND moderationStatus='APPROVED'",recipe)){res.sendError(404);return;}
            if(comment!=null&&!comment.isBlank()) {
                int id=Forms.number(req,"commentId",1,Integer.MAX_VALUE);
                if(!db.exists("SELECT 1 FROM Comments WHERE commentId=? AND recipeId=?",id,recipe)){res.sendError(404);return;}
                if(!db.exists("SELECT 1 FROM Reports WHERE accountId=? AND commentId=? AND status='OPEN'",actor,id))db.update("INSERT Reports(commentId,accountId,reason) VALUES(?,?,?)",id,actor,reason);
            }else if(!db.exists("SELECT 1 FROM Reports WHERE accountId=? AND recipeId=? AND status='OPEN'",actor,recipe))db.update("INSERT Reports(recipeId,accountId,reason) VALUES(?,?,?)",recipe,actor,reason);
            req.getSession().setAttribute("notice","Đã gửi báo cáo đến quản trị viên.");
            res.sendRedirect(req.getContextPath()+"/recipedetail?id="+recipe);
        }catch(IllegalArgumentException e){res.sendError(400,e.getMessage());}
    }
}
