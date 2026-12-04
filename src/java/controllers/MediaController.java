package controllers;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.nio.file.*;
import utils.Uploads;
@WebServlet("/media/*")
public class MediaController extends HttpServlet {
    @Override protected void doGet(HttpServletRequest req,HttpServletResponse res)throws IOException {
        String name=req.getPathInfo();
        if(name==null || !name.matches("/[a-f0-9-]{36}\\.png")){res.sendError(404);return;}
        Path file=Uploads.folder().resolve(name.substring(1));
        if(!Files.isRegularFile(file)){res.sendError(404);return;}
        res.setContentType("image/png");res.setHeader("X-Content-Type-Options","nosniff");
        res.setHeader("Cache-Control","public, max-age=86400");Files.copy(file,res.getOutputStream());
    }
}
