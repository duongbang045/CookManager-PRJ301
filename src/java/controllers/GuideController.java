package controllers;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
@WebServlet("/guide")
public class GuideController extends HttpServlet {
    @Override protected void doGet(HttpServletRequest req,HttpServletResponse res)throws ServletException,IOException {
        req.getRequestDispatcher("/WEB-INF/views/Guide.jsp").forward(req,res);
    }
}
