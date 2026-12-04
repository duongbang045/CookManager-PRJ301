package dal;

import java.sql.*;
import java.util.*;

/** Parameterized database access for management, profiles and moderation. */
public class AppDAO extends DBContext {
    public List<Map<String,Object>> query(String sql, Object... values) {
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            bind(ps, values);
            try (ResultSet rs = ps.executeQuery()) {
                List<Map<String,Object>> rows = new ArrayList<>();
                while (rs.next()) {
                    Map<String,Object> row = new LinkedHashMap<>();
                    for (int i = 1; i <= rs.getMetaData().getColumnCount(); i++)
                        row.put(rs.getMetaData().getColumnLabel(i), rs.getObject(i));
                    rows.add(row);
                }
                return rows;
            }
        } catch (SQLException e) { throw new IllegalStateException("Database query failed", e); }
    }
    public int update(String sql, Object... values) {
        try (PreparedStatement ps = connection.prepareStatement(sql)) { bind(ps, values); return ps.executeUpdate(); }
        catch (SQLException e) { throw new IllegalStateException("Database update failed", e); }
    }
    public Object scalar(String sql, Object... values) {
        List<Map<String,Object>> rows = query(sql, values);
        return rows.isEmpty() ? null : rows.get(0).values().iterator().next();
    }
    public boolean exists(String sql, Object... values) { return !query(sql, values).isEmpty(); }
    private void bind(PreparedStatement ps, Object[] values) throws SQLException {
        for (int i = 0; i < values.length; i++) ps.setObject(i + 1, values[i]);
    }
    public void audit(String actor, String action, String target, String detail) {
        update("INSERT AuditLogs(actorId,action,target,detail) VALUES(?,?,?,?)", actor, action, target, detail);
    }
    public void transaction(Runnable action) {
        try {
            connection.setAutoCommit(false);
            try { action.run(); connection.commit(); }
            catch (RuntimeException e) { connection.rollback(); throw e; }
            finally { connection.setAutoCommit(true); }
        } catch (SQLException e) { throw new IllegalStateException("Transaction failed", e); }
    }
}
