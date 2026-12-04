package controllers;
import dal.AppDAO;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import utils.Forms;
@WebServlet("/my-comment")
public class CommentEditController extends HttpServlet {
    @Override protected void doPost(HttpServletRequest req,HttpServletResponse res)throws IOException {
        String actor=(String)req.getSession().getAttribute("accountId");
        if(actor==null){res.sendRedirect(req.getContextPath()+"/login");return;}
        try {
            int id=Forms.number(req,"commentId",1,Integer.MAX_VALUE);AppDAO db=new AppDAO();
            java.util.List<java.util.Map<String,Object>> rows=db.query("SELECT recipeId FROM Comments WHERE commentId=? AND accountId=?",id,actor);
            if(rows.isEmpty()){res.sendError(403);return;}
            int recipe=((Number)rows.get(0).get("recipeId")).intValue();
            if("delete".equals(req.getParameter("action")))db.update("UPDATE Comments SET content=N'[Bình luận đã được tác giả gỡ]',rating=NULL WHERE commentId=? AND accountId=?",id,actor);
            else {
                String content=Forms.text(req,"content",4000,true);int rating=Forms.number(req,"rating",0,5);
                if(rating>0&&db.exists("SELECT 1 FROM Comments WHERE recipeId=? AND accountId=? AND rating IS NOT NULL AND commentId<>?",recipe,actor,id)){res.sendError(400,"Bạn đã đánh giá món này. Hãy sửa đánh giá cũ.");return;}
                db.update("UPDATE Comments SET content=?,rating=? WHERE commentId=? AND accountId=?",content,rating==0?null:rating,id,actor);
            }
            res.sendRedirect(req.getContextPath()+"/recipedetail?id="+recipe);
        }catch(IllegalArgumentException e){res.sendError(400,e.getMessage());}
    }
}
