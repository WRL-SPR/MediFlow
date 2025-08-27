package com.mediflow.dao;

import com.mediflow.model.User;
import com.mediflow.util.DBUtil;

import java.sql.*;

public class UserDAO {

    public User findByUsername(String username) {
        final String sql = """
            SELECT user_id, username, password, role, employee_id, is_active
            FROM users
            WHERE username = ?
            """;
        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) return null;
                User u = new User();
                u.setUserId(rs.getLong("user_id"));
                u.setUsername(rs.getString("username"));
                u.setPassword(rs.getString("password"));
                u.setRole(rs.getString("role"));
                Object empId = rs.getObject("employee_id");
                if (empId != null) u.setEmployeeId(rs.getLong("employee_id"));
                // is_active 컬럼이 Y/N인 경우 예시:
                // u.setActive("Y".equalsIgnoreCase(rs.getString("is_active")));
                return u;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return null;
        }
    }

    public boolean existsByUsername(String username) {
        final String sql = "SELECT 1 FROM users WHERE username = ?";
        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            e.printStackTrace();
            // 보수적으로 true 반환 → 중복으로 간주
            return true;
        }
    }

    public boolean createUserWithEncodedPassword(String username, String encodedPassword, String role) {
        final String sql = """
            INSERT INTO users (user_id, username, password, role, is_active, created_date)
            VALUES (SEQ_USERS_ID.NEXTVAL, ?, ?, ?, 'Y', SYSDATE)
            """;
        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, username);
            ps.setString(2, encodedPassword);
            ps.setString(3, role);
            return ps.executeUpdate() == 1;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
}
