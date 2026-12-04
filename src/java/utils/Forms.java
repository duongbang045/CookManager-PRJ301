package utils;
import jakarta.servlet.http.HttpServletRequest;
public final class Forms {
    private Forms() {}
    public static String text(HttpServletRequest req,String key,int max,boolean required) {
        String value=req.getParameter(key); value=value==null?"":value.trim();
        if ((required && value.isEmpty()) || value.length()>max || value.contains("<") || value.contains(">")) throw new IllegalArgumentException("Trường "+key+" không hợp lệ (tối đa "+max+" ký tự, không chứa thẻ HTML).");
        return value;
    }
    public static int number(HttpServletRequest req,String key,int min,int max) {
        try { int n=Integer.parseInt(req.getParameter(key)); if(n<min||n>max)throw new NumberFormatException(); return n; }
        catch(Exception e){throw new IllegalArgumentException("Giá trị "+key+" phải từ "+min+" đến "+max+".");}
    }
    public static String email(HttpServletRequest req) {
        String email=text(req,"email",254,true).toLowerCase(java.util.Locale.ROOT);
        if(!email.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$"))throw new IllegalArgumentException("Email không hợp lệ."); return email;
    }
}
