package controllers;
import dal.AppDAO;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.*;
@WebServlet("/discover")
public class DiscoverController extends HttpServlet {
    @Override protected void doGet(HttpServletRequest req,HttpServletResponse res)throws ServletException,IOException {
        AppDAO db=new AppDAO();String search=req.getParameter("search");search=search==null?"":search.trim();
        String ingredients=req.getParameter("ingredients");ingredients=ingredients==null?"":ingredients.trim();
        String difficulty=req.getParameter("difficulty");difficulty=difficulty==null?"":difficulty;
        if(search.length()>200||ingredients.length()>300){res.sendError(400,"Từ khóa quá dài.");return;}
        String category=req.getParameter("categoryId");String maxTime=req.getParameter("maxTime");
        StringBuilder where=new StringBuilder(" WHERE r.isActive=1 AND r.moderationStatus='APPROVED'");List<Object> args=new ArrayList<>();
        if(!search.isBlank()){where.append(" AND (r.title LIKE ? OR r.ingredients LIKE ?)");args.add("%"+search+"%");args.add("%"+search+"%");}
        for(String token:ingredients.split(",")){if(!token.isBlank()){where.append(" AND r.ingredients LIKE ?");args.add("%"+token.trim()+"%");}}
        if(!difficulty.isBlank()){where.append(" AND r.difficulty=?");args.add(difficulty);}
        try {
            if(category!=null&&!category.isBlank()){where.append(" AND r.categoryId=?");args.add(Integer.parseInt(category));}
            if(maxTime!=null&&!maxTime.isBlank()){int time=Integer.parseInt(maxTime);if(time<1||time>1440)throw new NumberFormatException();where.append(" AND r.cookingTime<=?");args.add(time);}
        }catch(NumberFormatException e){res.sendError(400,"Bộ lọc thời gian hoặc danh mục không hợp lệ.");return;}
        String sort=req.getParameter("sort");String order="r.createdAt DESC,r.recipeId DESC";
        if("time".equals(sort))order="r.cookingTime,r.recipeId";
        if("rating".equals(sort))order="ISNULL(cm.avgRating,0) DESC,r.recipeId DESC";
        if("popular".equals(sort))order="r.viewCount DESC,r.likeCount DESC,r.recipeId DESC";
        int count=((Number)db.scalar("SELECT COUNT(*) FROM Recipes r"+where,args.toArray())).intValue();int pages=Math.max(1,(count+11)/12);int page=1;
        try{page=Math.max(1,Math.min(pages,Integer.parseInt(req.getParameter("page"))));}catch(Exception ignored){}
        List<Object> values=new ArrayList<>(args);values.add((page-1)*12);
        req.setAttribute("recipes",db.query("SELECT r.*,c.categoryName,COALESCE(up.displayName,a.username) displayName,cm.avgRating,ISNULL(cm.ratingCount,0) ratingCount FROM Recipes r JOIN Categories c ON c.categoryId=r.categoryId JOIN Accounts a ON a.accountId=r.accountId LEFT JOIN UserProfiles up ON up.accountId=r.accountId LEFT JOIN (SELECT recipeId,AVG(CAST(rating AS float)) avgRating,COUNT(rating) ratingCount FROM Comments GROUP BY recipeId)cm ON cm.recipeId=r.recipeId"+where+" ORDER BY "+order+" OFFSET ? ROWS FETCH NEXT 12 ROWS ONLY",values.toArray()));
        req.setAttribute("categories",db.query("SELECT * FROM Categories ORDER BY categoryName"));req.setAttribute("total",count);req.setAttribute("page",page);req.setAttribute("pages",pages);
        String actor=(String)req.getSession().getAttribute("accountId");
        req.setAttribute("suggestions",db.query("SELECT TOP 3 r.recipeId,r.title FROM Recipes r WHERE r.isActive=1 AND r.moderationStatus='APPROVED' ORDER BY CASE WHEN r.categoryId IN (SELECT rr.categoryId FROM Favorites f JOIN Recipes rr ON rr.recipeId=f.recipeId WHERE f.accountId=?) THEN 0 ELSE 1 END,r.viewCount DESC,r.recipeId",actor));
        req.getRequestDispatcher("/WEB-INF/views/Discover.jsp").forward(req,res);
    }
}
