package com.mediflow.dao;

import com.mediflow.model.Position;
import com.mediflow.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.HashMap;

/**
 * 직급 데이터 접근 객체
 * DBUtil을 사용하여 기존 DB 연결 방식과 통일
 */
public class PositionDAO {
    
    /**
     * 직급 ID로 조회
     */
    public Position getPositionById(Long positionId) throws SQLException {
        String sql = "SELECT * FROM positions WHERE position_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setLong(1, positionId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToPosition(rs);
                }
            }
        }
        
        return null;
    }
    
    /**
     * 직급명으로 조회
     */
    public Position getPositionByName(String positionName) throws SQLException {
        String sql = "SELECT * FROM positions WHERE position_name = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, positionName);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToPosition(rs);
                }
            }
        }
        
        return null;
    }
    
    /**
     * 직급 생성
     */
    public boolean createPosition(Position position) throws SQLException {
        String sql = "INSERT INTO positions (position_name, position_level, base_salary_min, base_salary_max, " +
                    "authority_level, description, created_by) VALUES (?, ?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            pstmt.setString(1, position.getPositionName());
            pstmt.setInt(2, position.getPositionLevel());
            pstmt.setBigDecimal(3, position.getBaseSalaryMin());
            pstmt.setBigDecimal(4, position.getBaseSalaryMax());
            pstmt.setInt(5, position.getAuthorityLevel());
            pstmt.setString(6, position.getDescription());
            pstmt.setString(7, position.getCreatedBy());
            
            int result = pstmt.executeUpdate();
            if (result > 0) {
                try (ResultSet rs = pstmt.getGeneratedKeys()) {
                    if (rs.next()) {
                        position.setPositionId(rs.getLong(1));
                        return true;
                    }
                }
            }
        }
        
        return false;
    }
    
    /**
     * 모든 직급 조회
     */
    public List<Position> getAllPositions() throws SQLException {
        String sql = "SELECT * FROM positions WHERE is_active = 'Y' ORDER BY position_level";
        List<Position> positions = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                positions.add(mapResultSetToPosition(rs));
            }
        }
        
        return positions;
    }
    
    /**
     * 직급 레벨별 조회
     */
    public List<Position> getPositionsByLevel(int positionLevel) throws SQLException {
        String sql = "SELECT * FROM positions WHERE position_level = ? AND is_active = 'Y' ORDER BY position_name";
        List<Position> positions = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, positionLevel);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    positions.add(mapResultSetToPosition(rs));
                }
            }
        }
        
        return positions;
    }
    
    /**
     * 직급별 직원 수 조회
     */
    public List<Position> getPositionsWithEmployeeCount() throws SQLException {
        String sql = "SELECT p.position_id, p.position_name, p.position_level, p.base_salary_min, " +
                    "p.base_salary_max, p.authority_level, p.is_active, p.created_date, " +
                    "p.updated_date, p.created_by, p.updated_by, " +
                    "COUNT(e.employee_id) as employee_count " +
                    "FROM positions p " +
                    "LEFT JOIN employees e ON p.position_id = e.position_id AND e.is_active = 'Y' " +
                    "WHERE p.is_active = 'Y' " +
                    "GROUP BY p.position_id, p.position_name, p.position_level, p.base_salary_min, " +
                    "p.base_salary_max, p.authority_level, p.is_active, p.created_date, " +
                    "p.updated_date, p.created_by, p.updated_by " +
                    "ORDER BY p.position_level";
        List<Position> positions = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                positions.add(mapResultSetToPositionWithStats(rs));
            }
        }
        
        return positions;
    }
    
    /**
     * 직급 수정
     */
    public boolean updatePosition(Position position) throws SQLException {
        String sql = "UPDATE positions SET position_name = ?, position_level = ?, base_salary_min = ?, " +
                    "base_salary_max = ?, authority_level = ?, description = ?, updated_date = SYSDATE, " +
                    "updated_by = ? WHERE position_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, position.getPositionName());
            pstmt.setInt(2, position.getPositionLevel());
            pstmt.setBigDecimal(3, position.getBaseSalaryMin());
            pstmt.setBigDecimal(4, position.getBaseSalaryMax());
            pstmt.setInt(5, position.getAuthorityLevel());
            pstmt.setString(6, position.getDescription());
            pstmt.setString(7, position.getUpdatedBy());
            pstmt.setLong(8, position.getPositionId());
            
            return pstmt.executeUpdate() > 0;
        }
    }
    
    /**
     * 직급 삭제 (비활성화)
     */
    public boolean deactivatePosition(Long positionId) throws SQLException {
        String sql = "UPDATE positions SET is_active = 'N', updated_date = SYSDATE, updated_by = ? WHERE position_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, "SYSTEM");
            pstmt.setLong(2, positionId);
            
            return pstmt.executeUpdate() > 0;
        }
    }
    
    /**
     * 직급 수 조회
     */
    public int getPositionCount() throws SQLException {
        String sql = "SELECT COUNT(*) FROM positions WHERE is_active = 'Y'";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            if (rs.next()) {
                return rs.getInt(1);
            }
        }
        
        return 0;
    }
    
    /**
     * 직급 레벨별 수 조회
     */
    public int getPositionCountByLevel(int positionLevel) throws SQLException {
        String sql = "SELECT COUNT(*) FROM positions WHERE position_level = ? AND is_active = 'Y'";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, positionLevel);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        
        return 0;
    }
    
    public void debugPositionTable() throws SQLException {
        // 디버그용 메서드 - 테이블 구조 출력
        String sql = "SELECT * FROM positions ORDER BY position_id";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            System.out.println("=== Position Table Debug ===");
            while (rs.next()) {
                System.out.println("ID: " + rs.getLong("position_id") + 
                                 ", Name: " + rs.getString("position_name") + 
                                 ", Level: " + rs.getInt("position_level"));
            }
        }
    }
    
    // 누락된 메서드들 추가
    public List<Position> findAll() throws SQLException {
        return getAllPositions();
    }
    
    public Position findById(Long id) throws SQLException {
        return getPositionById(id);
    }
    
    public boolean insert(Position position) throws SQLException {
        return createPosition(position);
    }
    
    public boolean update(Position position) throws SQLException {
        return updatePosition(position);
    }
    
    public boolean delete(Long id) throws SQLException {
        return deactivatePosition(id);
    }
    
    public boolean isPositionInUse(Long positionId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM employees WHERE position_id = ? AND is_active = 'Y'";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setLong(1, positionId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        }
        
        return false;
    }
    
    public int getEmployeeCountByPosition(Long positionId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM employees WHERE position_id = ? AND is_active = 'Y'";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setLong(1, positionId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        
        return 0;
    }
    
    public List<Map<String, Object>> getEmployeeCountByPosition() throws SQLException {
        String sql = "SELECT p.position_id, p.position_name, COUNT(e.employee_id) as employee_count " +
                    "FROM positions p " +
                    "LEFT JOIN employees e ON p.position_id = e.position_id AND e.is_active = 'Y' " +
                    "WHERE p.is_active = 'Y' " +
                    "GROUP BY p.position_id, p.position_name " +
                    "ORDER BY p.position_name";
        
        List<Map<String, Object>> result = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                row.put("position_id", rs.getLong("position_id"));
                row.put("position_name", rs.getString("position_name"));
                row.put("employee_count", rs.getInt("employee_count"));
                result.add(row);
            }
        }
        
        return result;
    }
    
    /**
     * ResultSet을 Position 객체로 매핑
     */
    private Position mapResultSetToPosition(ResultSet rs) throws SQLException {
        Position position = new Position();
        
        position.setPositionId(rs.getLong("position_id"));
        position.setPositionName(rs.getString("position_name"));
        position.setPositionLevel(rs.getInt("position_level"));
        position.setBaseSalaryMin(rs.getBigDecimal("base_salary_min"));
        position.setBaseSalaryMax(rs.getBigDecimal("base_salary_max"));
        position.setAuthorityLevel(rs.getInt("authority_level"));
        position.setDescription(rs.getString("description"));
        position.setIsActive(rs.getString("is_active"));
        position.setCreatedDate(rs.getTimestamp("created_date"));
        position.setUpdatedDate(rs.getTimestamp("updated_date"));
        position.setCreatedBy(rs.getString("created_by"));
        position.setUpdatedBy(rs.getString("updated_by"));
        
        return position;
    }

    /**
     * ResultSet을 Position 객체로 매핑 (통계 포함)
     */
    private Position mapResultSetToPositionWithStats(ResultSet rs) throws SQLException {
        Position position = new Position();
        
        position.setPositionId(rs.getLong("position_id"));
        position.setPositionName(rs.getString("position_name"));
        position.setPositionLevel(rs.getInt("position_level"));
        position.setBaseSalaryMin(rs.getBigDecimal("base_salary_min"));
        position.setBaseSalaryMax(rs.getBigDecimal("base_salary_max"));
        position.setAuthorityLevel(rs.getInt("authority_level"));
        position.setIsActive(rs.getString("is_active"));
        position.setCreatedDate(rs.getTimestamp("created_date"));
        position.setUpdatedDate(rs.getTimestamp("updated_date"));
        position.setCreatedBy(rs.getString("created_by"));
        position.setUpdatedBy(rs.getString("updated_by"));
        
        return position;
    }
} 