package controllers;

import dal.AppDAO;
import dal.DBContext;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebListener;
import java.util.Map;
import utils.Passwords;

@WebListener
public class Startup implements ServletContextListener {
    @Override public void contextInitialized(ServletContextEvent event) {
        try {
            AppDAO db = new AppDAO();
            for (Map<String,Object> row : db.query("SELECT accountId,password FROM Accounts")) {
                String password = (String) row.get("password");
                if (password != null && !password.startsWith("pbkdf2$"))
                    db.update("UPDATE Accounts SET password=? WHERE accountId=? AND password=?",
                            Passwords.hash(password), row.get("accountId"), password);
            }
        } catch (Exception e) { event.getServletContext().log("Database startup check failed", e); }
        finally { DBContext.closeRequestConnections(); }
    }
    @Override public void contextDestroyed(ServletContextEvent event) {
        DBContext.closeRequestConnections();
        java.util.Enumeration<java.sql.Driver> drivers=java.sql.DriverManager.getDrivers();
        while(drivers.hasMoreElements()) {
            java.sql.Driver driver=drivers.nextElement();
            if(driver.getClass().getClassLoader()==getClass().getClassLoader())try{java.sql.DriverManager.deregisterDriver(driver);}catch(java.sql.SQLException ignored){}
        }
    }
}
