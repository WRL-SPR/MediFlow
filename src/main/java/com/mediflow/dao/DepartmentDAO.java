package com.mediflow.dao;

import com.mediflow.model.Department;
import com.mediflow.model.Employee;
import com.mediflow.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.HashMap;

/**
 * 부서 데이터 접근 객체
 * DBUtil을 사용하여 기존 DB 연결 방식과 통일
 */
public class DepartmentDAO {
    
    /**
     * 부서 ID로 조회
     */
    public Department getDepartmentById(Long departmentId) throws SQLException {
        String sql = "SELECT * FROM departments WHERE department_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setLong(1, departmentId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToDepartment(rs);
                }
            }
        }
        
        return null;
    }
    
    /**
     * 부서 코드로 조회
     */
    public Department getDepartmentByCode(String deptCode) throws SQLException {
        String sql = "SELECT * FROM departments WHERE dept_code = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, deptCode);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToDepartment(rs);
                }
            }
        }
        
        return null;
    }
    
    /**
     * 부서 생성
     */
    public boolean createDepartment(Department department) throws SQLException {
        String sql = "INSERT INTO departments (dept_code, dept_name, dept_type, budget, description, created_by) " +
                    "VALUES (?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            pstmt.setString(1, department.getDeptCode());
            pstmt.setString(2, department.getDeptName());
            pstmt.setString(3, department.getDeptType());
            pstmt.setBigDecimal(4, department.getBudget());
            pstmt.setString(5, department.getDescription());
            pstmt.setString(6, department.getCreatedBy());
            
            int result = pstmt.executeUpdate();
            if (result > 0) {
                try (ResultSet rs = pstmt.getGeneratedKeys()) {
                    if (rs.next()) {
                        department.setDepartmentId(rs.getLong(1));
                        return true;
                    }
                }
            }
        }
        
        return false;
    }
    
    /**
     * 모든 부서 조회
     */
    public List<Department> getAllDepartments() throws SQLException {
        String sql = "SELECT * FROM departments WHERE is_active = 'Y' ORDER BY dept_code";
        List<Department> departments = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                departments.add(mapResultSetToDepartment(rs));
            }
        }
        
        return departments;
    }
    
    /**
     * 부서 유형별 조회
     */
    public List<Department> getDepartmentsByType(String deptType) throws SQLException {
        String sql = "SELECT * FROM departments WHERE dept_type = ? AND is_active = 'Y' ORDER BY dept_code";
        List<Department> departments = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, deptType);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    departments.add(mapResultSetToDepartment(rs));
                }
            }
        }
        
        return departments;
    }
    
    /**
     * 부서별 통계 조회
     */
    public List<Department> getDepartmentsWithStats() throws SQLException {
        String sql = "SELECT d.department_id, d.dept_code, d.dept_name, d.dept_type, d.budget, " +
                    "d.is_active, d.created_date, d.updated_date, d.created_by, d.updated_by, " +
                    "COUNT(e.employee_id) as employee_count, NVL(AVG(e.base_salary), 0) as avg_salary " +
                    "FROM departments d " +
                    "LEFT JOIN employees e ON d.department_id = e.department_id AND e.is_active = 'Y' " +
                    "WHERE d.is_active = 'Y' " +
                    "GROUP BY d.department_id, d.dept_code, d.dept_name, d.dept_type, d.budget, " +
                    "d.is_active, d.created_date, d.updated_date, d.created_by, d.updated_by " +
                    "ORDER BY d.dept_code";
        List<Department> departments = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                departments.add(mapResultSetToDepartmentWithStats(rs));
            }
        }
        
        return departments;
    }
    
    /**
     * 부서 수정
     */
    public boolean updateDepartment(Department department) throws SQLException {
        String sql = "UPDATE departments SET dept_code = ?, dept_name = ?, dept_type = ?, budget = ?, " +
                    "description = ?, updated_date = SYSDATE, updated_by = ? WHERE department_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, department.getDeptCode());
            pstmt.setString(2, department.getDeptName());
            pstmt.setString(3, department.getDeptType());
            pstmt.setBigDecimal(4, department.getBudget());
            pstmt.setString(5, department.getDescription());
            pstmt.setString(6, department.getUpdatedBy());
            pstmt.setLong(7, department.getDepartmentId());
            
            return pstmt.executeUpdate() > 0;
        }
    }
    
    /**
     * 부서 삭제 (비활성화)
     */
    public boolean deactivateDepartment(Long departmentId) throws SQLException {
        String sql = "UPDATE departments SET is_active = 'N', updated_date = SYSDATE, updated_by = ? WHERE department_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, "SYSTEM");
            pstmt.setLong(2, departmentId);
            
            return pstmt.executeUpdate() > 0;
        }
    }
    
    /**
     * 부서 수 조회
     */
    public int getDepartmentCount() throws SQLException {
        String sql = "SELECT COUNT(*) FROM departments WHERE is_active = 'Y'";
        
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
     * 부서 유형별 수 조회
     */
    public int getDepartmentCountByType(String deptType) throws SQLException {
        String sql = "SELECT COUNT(*) FROM departments WHERE dept_type = ? AND is_active = 'Y'";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, deptType);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        
        return 0;
    }
    
    public void debugDepartmentTable() throws SQLException {
        // 디버그용 메서드 - 테이블 구조 출력
        String sql = "SELECT * FROM departments ORDER BY department_id";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            System.out.println("=== Department Table Debug ===");
            while (rs.next()) {
                System.out.println("ID: " + rs.getLong("department_id") + 
                                 ", Code: " + rs.getString("dept_code") + 
                                 ", Name: " + rs.getString("dept_name"));
            }
        }
    }
    
    // 누락된 메서드들 추가
    public List<Department> findAll() throws SQLException {
        return getAllDepartments();
    }
    
    public Department findById(Long id) throws SQLException {
        return getDepartmentById(id);
    }
    
    public boolean insert(Department department) throws SQLException {
        return createDepartment(department);
    }
    
    public boolean update(Department department) throws SQLException {
        return updateDepartment(department);
    }
    
    public boolean delete(Long id) throws SQLException {
        return deactivateDepartment(id);
    }
    
    public boolean isDepartmentInUse(Long departmentId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM employees WHERE department_id = ? AND is_active = 'Y'";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setLong(1, departmentId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        }
        
        return false;
    }
    
    public int getEmployeeCountByDepartment(Long departmentId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM employees WHERE department_id = ? AND is_active = 'Y'";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setLong(1, departmentId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        
        return 0;
    }
    
    public List<Map<String, Object>> getEmployeeCountByDepartment() throws SQLException {
        String sql = "SELECT d.department_id, d.dept_name, COUNT(e.employee_id) as employee_count " +
                    "FROM departments d " +
                    "LEFT JOIN employees e ON d.department_id = e.department_id AND e.is_active = 'Y' " +
                    "WHERE d.is_active = 'Y' " +
                    "GROUP BY d.department_id, d.dept_name " +
                    "ORDER BY d.dept_name";
        
        List<Map<String, Object>> result = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                row.put("department_id", rs.getLong("department_id"));
                row.put("dept_name", rs.getString("dept_name"));
                row.put("employee_count", rs.getInt("employee_count"));
                result.add(row);
            }
        }
        
        return result;
    }
    
    /**
     * ResultSet을 Department 객체로 매핑
     */
    private Department mapResultSetToDepartment(ResultSet rs) throws SQLException {
        Department department = new Department();
        
        department.setDepartmentId(rs.getLong("department_id"));
        department.setDeptCode(rs.getString("dept_code"));
        department.setDeptName(rs.getString("dept_name"));
        department.setDeptType(rs.getString("dept_type"));
        department.setBudget(rs.getBigDecimal("budget"));
        department.setManagerId(rs.getObject("manager_id") != null ? rs.getLong("manager_id") : null);
        department.setParentDeptId(rs.getObject("parent_dept_id") != null ? rs.getLong("parent_dept_id") : null);
        department.setDescription(rs.getString("description"));
        department.setIsActive(rs.getString("is_active"));
        department.setCreatedDate(rs.getTimestamp("created_date"));
        department.setUpdatedDate(rs.getTimestamp("updated_date"));
        department.setCreatedBy(rs.getString("created_by"));
        department.setUpdatedBy(rs.getString("updated_by"));
        
        return department;
    }

    /**
     * ResultSet을 Department 객체로 매핑 (통계 포함)
     */
    private Department mapResultSetToDepartmentWithStats(ResultSet rs) throws SQLException {
        Department department = new Department();
        
        department.setDepartmentId(rs.getLong("department_id"));
        department.setDeptCode(rs.getString("dept_code"));
        department.setDeptName(rs.getString("dept_name"));
        department.setDeptType(rs.getString("dept_type"));
        department.setBudget(rs.getBigDecimal("budget"));
        department.setIsActive(rs.getString("is_active"));
        department.setCreatedDate(rs.getTimestamp("created_date"));
        department.setUpdatedDate(rs.getTimestamp("updated_date"));
        department.setCreatedBy(rs.getString("created_by"));
        department.setUpdatedBy(rs.getString("updated_by"));
        
        return department;
    }
} 