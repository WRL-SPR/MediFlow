package com.mediflow.dao;

import com.mediflow.model.Employee;
import com.mediflow.model.Department;
import com.mediflow.model.Position;
import com.mediflow.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * 직원 데이터 접근 객체
 * DBUtil을 사용하여 기존 DB 연결 방식과 통일
 */
public class EmployeeDAO {
    
    /**
     * 직원 ID로 조회
     */
    public Employee getEmployeeById(Long employeeId) throws SQLException {
        String sql = "SELECT e.*, d.dept_name, d.dept_code, p.position_name, p.position_level " +
                    "FROM employees e " +
                    "JOIN departments d ON e.department_id = d.department_id " +
                    "JOIN positions p ON e.position_id = p.position_id " +
                    "WHERE e.employee_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setLong(1, employeeId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToEmployee(rs);
                }
            }
        }
        
        return null;
    }
    
    /**
     * 직원 번호로 조회
     */
    public Employee getEmployeeByEmpNo(String empNo) throws SQLException {
        String sql = "SELECT e.*, d.dept_name, d.dept_code, p.position_name, p.position_level " +
                    "FROM employees e " +
                    "JOIN departments d ON e.department_id = d.department_id " +
                    "JOIN positions p ON e.position_id = p.position_id " +
                    "WHERE e.emp_no = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, empNo);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToEmployee(rs);
                }
            }
        }
        
        return null;
    }
    
    /**
     * 이메일 중복 확인
     */
    public boolean isEmailExists(String email) throws SQLException {
        String sql = "SELECT COUNT(*) FROM employees WHERE email = ? AND status = 'ACTIVE'";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, email);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        }
        
        return false;
    }
    
    /**
     * 직원 생성
     */
    public boolean createEmployee(Employee employee) throws SQLException {
        String sql = "INSERT INTO employees (emp_no, name, email, phone, birth_date, hire_date, " +
                    "department_id, position_id, base_salary, employment_type, created_by) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, employee.getEmpNo());
            pstmt.setString(2, employee.getName());
            pstmt.setString(3, employee.getEmail());
            pstmt.setString(4, employee.getPhone());
            pstmt.setDate(5, employee.getBirthDate() != null ? 
                new java.sql.Date(employee.getBirthDate().getTime()) : null);
            pstmt.setDate(6, new java.sql.Date(employee.getHireDate().getTime()));
            pstmt.setLong(7, employee.getDepartmentId());
            pstmt.setLong(8, employee.getPositionId());
            pstmt.setBigDecimal(9, employee.getBaseSalary());
            pstmt.setString(10, employee.getEmploymentType());
            pstmt.setString(11, employee.getCreatedBy());
            
            int result = pstmt.executeUpdate();
            if (result > 0) {
                // 방금 생성된 employee_id 조회 (emp_no로 유니크 식별)
                String selectSql = "SELECT employee_id FROM employees WHERE emp_no = ?";
                try (PreparedStatement selectPstmt = conn.prepareStatement(selectSql)) {
                    selectPstmt.setString(1, employee.getEmpNo());
                    
                    try (ResultSet rs = selectPstmt.executeQuery()) {
                        if (rs.next()) {
                            employee.setEmployeeId(rs.getLong("employee_id"));
                            return true;
                        }
                    }
                }
            }
        }
        
        return false;
    }
    
    /**
     * 모든 활성 직원 조회 (JOIN 없이)
     */
    public List<Employee> getAllActiveEmployeesSimple() throws SQLException {
        String sql = "SELECT * FROM employees WHERE is_active = 'Y' ORDER BY name";
        List<Employee> employees = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                employees.add(mapResultSetToEmployeeSimple(rs));
            }
        }
        
        return employees;
    }
    
    /**
     * 직원 총 수 조회 (디버깅용)
     */
    public int getTotalEmployeeCount() throws SQLException {
        String sql = "SELECT COUNT(*) FROM employees";
        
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
     * 활성 직원 수 조회 (디버깅용)
     */
    public int getActiveEmployeeCount() throws SQLException {
        String sql = "SELECT COUNT(*) FROM employees WHERE is_active = 'Y'";
        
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
     * 모든 활성 직원 조회
     */
    public List<Employee> getAllActiveEmployees() throws SQLException {
        String sql = "SELECT e.*, d.dept_name, d.dept_code, p.position_name, p.position_level " +
                    "FROM employees e " +
                    "JOIN departments d ON e.department_id = d.department_id " +
                    "JOIN positions p ON e.position_id = p.position_id " +
                    "WHERE e.is_active = 'Y' ORDER BY e.name";
        List<Employee> employees = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                employees.add(mapResultSetToEmployee(rs));
            }
        }
        
        return employees;
    }
    
    /**
     * 부서별 직원 조회
     */
    public List<Employee> getEmployeesByDepartment(Long departmentId) throws SQLException {
        String sql = "SELECT e.*, d.dept_name, d.dept_code, p.position_name, p.position_level " +
                    "FROM employees e " +
                    "JOIN departments d ON e.department_id = d.department_id " +
                    "JOIN positions p ON e.position_id = p.position_id " +
                    "WHERE e.department_id = ? AND e.is_active = 'Y' ORDER BY e.name";
        List<Employee> employees = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setLong(1, departmentId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    employees.add(mapResultSetToEmployee(rs));
                }
            }
        }
        
        return employees;
    }
    
    /**
     * 직급별 직원 조회
     */
    public List<Employee> getEmployeesByPosition(Long positionId) throws SQLException {
        String sql = "SELECT e.*, d.dept_name, d.dept_code, p.position_name, p.position_level " +
                    "FROM employees e " +
                    "JOIN departments d ON e.department_id = d.department_id " +
                    "JOIN positions p ON e.position_id = p.position_id " +
                    "WHERE e.position_id = ? AND e.is_active = 'Y' ORDER BY e.name";
        List<Employee> employees = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setLong(1, positionId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    employees.add(mapResultSetToEmployee(rs));
                }
            }
        }
        
        return employees;
    }
    
    /**
     * 직원 수정
     */
    public boolean updateEmployee(Employee employee) throws SQLException {
        String sql = "UPDATE employees SET emp_no = ?, name = ?, email = ?, phone = ?, birth_date = ?, " +
                    "hire_date = ?, department_id = ?, position_id = ?, base_salary = ?, employment_type = ?, " +
                    "updated_date = SYSDATE, updated_by = ? WHERE employee_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, employee.getEmpNo());
            pstmt.setString(2, employee.getName());
            pstmt.setString(3, employee.getEmail());
            pstmt.setString(4, employee.getPhone());
            pstmt.setDate(5, employee.getBirthDate() != null ? 
                new java.sql.Date(employee.getBirthDate().getTime()) : null);
            pstmt.setDate(6, new java.sql.Date(employee.getHireDate().getTime()));
            pstmt.setLong(7, employee.getDepartmentId());
            pstmt.setLong(8, employee.getPositionId());
            pstmt.setBigDecimal(9, employee.getBaseSalary());
            pstmt.setString(10, employee.getEmploymentType());
            pstmt.setString(11, employee.getUpdatedBy());
            pstmt.setLong(12, employee.getEmployeeId());
            
            return pstmt.executeUpdate() > 0;
        }
    }
    
    /**
     * 직원 삭제 (비활성화)
     */
    public boolean deactivateEmployee(Long employeeId) throws SQLException {
        String sql = "UPDATE employees SET is_active = 'N', updated_date = SYSDATE, updated_by = ? WHERE employee_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, "SYSTEM");
            pstmt.setLong(2, employeeId);
            
            return pstmt.executeUpdate() > 0;
        }
    }
    
    /**
     * 직원 퇴사 처리
     */
    public boolean terminateEmployee(Long employeeId, Date terminationDate, String reason) throws SQLException {
        String sql = "UPDATE employees SET termination_date = ?, status = 'TERMINATED', is_active = 'N', " +
                    "updated_date = SYSDATE, updated_by = ? WHERE employee_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setDate(1, new java.sql.Date(terminationDate.getTime()));
            pstmt.setString(2, "SYSTEM");
            pstmt.setLong(3, employeeId);
            
            return pstmt.executeUpdate() > 0;
        }
    }
    
    /**
     * 직원 수 조회
     */
    public int getEmployeeCount() throws SQLException {
        String sql = "SELECT COUNT(*) FROM employees WHERE is_active = 'Y'";
        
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
     * 부서별 직원 수 조회
     */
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
    
    /**
     * 직급별 직원 수 조회
     */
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
    
    /**
     * ResultSet을 Employee 객체로 매핑
     */
    private Employee mapResultSetToEmployee(ResultSet rs) throws SQLException {
        Employee employee = new Employee();
        
        employee.setEmployeeId(rs.getLong("employee_id"));
        employee.setEmpNo(rs.getString("emp_no"));
        employee.setName(rs.getString("name"));
        employee.setEmail(rs.getString("email"));
        employee.setPhone(rs.getString("phone"));
        employee.setBirthDate(rs.getDate("birth_date"));
        employee.setHireDate(rs.getDate("hire_date"));
        employee.setTerminationDate(rs.getDate("termination_date"));
        employee.setDepartmentId(rs.getLong("department_id"));
        employee.setPositionId(rs.getLong("position_id"));
        employee.setBaseSalary(rs.getBigDecimal("base_salary"));
        employee.setEmploymentType(rs.getString("employment_type"));
        employee.setStatus(rs.getString("status"));
        employee.setAddress(rs.getString("address"));
        employee.setEmergencyContact(rs.getString("emergency_contact"));
        employee.setIsActive(rs.getString("is_active"));
        employee.setCreatedDate(rs.getDate("created_date"));
        employee.setUpdatedDate(rs.getDate("updated_date"));
        employee.setCreatedBy(rs.getString("created_by"));
        employee.setUpdatedBy(rs.getString("updated_by"));
        
        // 부서명과 직책명 매핑 추가 (JOIN 쿼리 결과에서 가져옴)
        try {
            employee.setDepartmentName(rs.getString("dept_name"));
        } catch (SQLException e) {
            // dept_name 컬럼이 없는 경우 null로 설정
            employee.setDepartmentName(null);
        }
        
        try {
            employee.setPositionName(rs.getString("position_name"));
        } catch (SQLException e) {
            // position_name 컬럼이 없는 경우 null로 설정
            employee.setPositionName(null);
        }
        
        return employee;
    }

    /**
     * ResultSet을 Employee 객체로 매핑 (JOIN 없이)
     */
    private Employee mapResultSetToEmployeeSimple(ResultSet rs) throws SQLException {
        Employee employee = new Employee();

        employee.setEmployeeId(rs.getLong("employee_id"));
        employee.setEmpNo(rs.getString("emp_no"));
        employee.setName(rs.getString("name"));
        employee.setEmail(rs.getString("email"));
        employee.setPhone(rs.getString("phone"));
        employee.setBirthDate(rs.getDate("birth_date"));
        employee.setHireDate(rs.getDate("hire_date"));
        employee.setTerminationDate(rs.getDate("termination_date"));
        employee.setDepartmentId(rs.getLong("department_id"));
        employee.setPositionId(rs.getLong("position_id"));
        employee.setBaseSalary(rs.getBigDecimal("base_salary"));
        employee.setEmploymentType(rs.getString("employment_type"));
        employee.setStatus(rs.getString("status"));
        employee.setAddress(rs.getString("address"));
        employee.setEmergencyContact(rs.getString("emergency_contact"));
        employee.setIsActive(rs.getString("is_active"));
        employee.setCreatedDate(rs.getDate("created_date"));
        employee.setUpdatedDate(rs.getDate("updated_date"));
        employee.setCreatedBy(rs.getString("created_by"));
        employee.setUpdatedBy(rs.getString("updated_by"));

        return employee;
    }
} 