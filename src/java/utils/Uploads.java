package utils;

import jakarta.servlet.http.*;
import java.nio.file.*;
import java.io.*;
import java.awt.image.BufferedImage;
import javax.imageio.*;
import javax.imageio.stream.ImageInputStream;
import java.util.*;

public final class Uploads {
    public static Path folder() { return Paths.get(System.getenv("LOCALAPPDATA"),"CookManager","uploads"); }
    public static String save(HttpServletRequest req) throws Exception {
        if(req.getContentType()==null || !req.getContentType().startsWith("multipart/"))return null;
        Part part=req.getPart("photo");
        if(part==null || part.getSize()==0)return null;
        if(part.getSize()>4*1024*1024)throw new IllegalArgumentException("Ảnh tối đa 4 MB.");
        BufferedImage image;
        try(InputStream in=part.getInputStream(); ImageInputStream stream=ImageIO.createImageInputStream(in)) {
            Iterator<ImageReader> readers=ImageIO.getImageReaders(stream);
            if(!readers.hasNext())throw new IllegalArgumentException("Chỉ nhận ảnh JPEG, PNG hoặc GIF hợp lệ.");
            ImageReader reader=readers.next();
            try {
                reader.setInput(stream,true,true);
                if(!Set.of("JPEG","JPG","PNG","GIF").contains(reader.getFormatName().toUpperCase(Locale.ROOT)))throw new IllegalArgumentException("Định dạng ảnh không hỗ trợ.");
                if(reader.getWidth(0)>5000 || reader.getHeight(0)>5000)throw new IllegalArgumentException("Kích thước ảnh tối đa 5000 × 5000.");
                image=reader.read(0);
            } finally {reader.dispose();}
        }
        String name=UUID.randomUUID()+".png";
        Files.createDirectories(folder());
        ImageIO.write(image,"png",folder().resolve(name).toFile());
        return req.getContextPath()+"/media/"+name;
    }
}
