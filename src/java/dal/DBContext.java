package dal;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;
import java.util.logging.Level;
import java.util.logging.Logger;

public class DBContext {
    protected Connection connection;
    private static final ThreadLocal<java.util.List<Connection>> OPEN = ThreadLocal.withInitial(java.util.ArrayList::new);
    public static void closeRequestConnections() {
        for (Connection c : OPEN.get()) try { c.close(); } catch (SQLException ignored) {}
        OPEN.remove();
    }
    public DBContext() {
        //@Students: You are not allowed to edit this method  
        try {
            Properties properties = new Properties();
            InputStream inputStream = getClass().getClassLoader().getResourceAsStream("../ConnectDB.properties");
            if (inputStream == null) throw new IllegalStateException("Missing database configuration");
            try (inputStream) {
                properties.load(inputStream);
            } catch (IOException ex) {
                throw new IllegalStateException("Cannot read database configuration", ex);
            }
            String user = properties.getProperty("userID");
            String pass = properties.getProperty("password");
            String url = properties.getProperty("url");
            Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
            connection = DriverManager.getConnection(url, user, pass);
            OPEN.get().add(connection);
        } catch (ClassNotFoundException | SQLException ex) {
            throw new IllegalStateException("Database temporarily unavailable", ex);
        }
    }
}
