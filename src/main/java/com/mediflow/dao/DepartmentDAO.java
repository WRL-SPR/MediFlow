package com.mediflow.dao;

import com.mediflow.model.Department;
import java.math.BigDecimal;
import java.util.*;
import java.util.Date;

/**
 * 부서 데이터 접근 객체
 * 새로운 6개 부서 구조 (ADMIN, MED, SURG, PHARM, NURSE, IT) 지원
 */
public class DepartmentDAO extends BaseDAO {

    /**
     * 모든 부서 목록 조회
     */
    public List<Department> findAll() {
        System.out.println("=== DepartmentDAO.findAll() 호출 ===");
        
        try {
            String sql = "SELECT department_id, dept_code, dept_name, dept_type, budget, " +
                        "       manager_id, parent_dept_id, description, is_active, " +
                        "       created_date, updated_date, created_by, updated_by " +
                        "FROM departments " +
                        "ORDER BY dept_code";
            
            System.out.println("실행할 SQL: " + sql);
            
            List<Map<String, Object>> rows = selectList(sql);
            System.out.println("조회된 부서 데이터 수: " + (rows != null ? rows.size() : "null"));
            
            List<Department> departments = new ArrayList<>();
            
            if (rows != null) {
                for (Map<String, Object> row : rows) {
                    try {
                        Department dept = mapToDepartment(row);
                        if (dept != null) {
                            departments.add(dept);
                            System.out.println("부서 매핑 성공: " + dept.getDeptName() + " (" + dept.getDeptCode() + ")");
                        } else {
                            System.out.println("경고: 부서 매핑 결과가 null입니다.");
                        }
                    } catch (Exception e) {
                        System.err.println("부서 매핑 중 오류: " + e.getMessage());
                        e.printStackTrace();
                    }
                }
            }
            
            System.out.println("최종 반환할 부서 수: " + departments.size());
            return departments;
            
        } catch (Exception e) {
            System.err.println("DepartmentDAO.findAll() 중 오류: " + e.getMessage());
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    /**
     * 활성 부서만 조회
     */
    public List<Department> findActive() {
        String sql = "SELECT department_id, dept_code, dept_name, dept_type, budget, " +
                    "       manager_id, parent_dept_id, description, is_active, " +
                    "       created_date, updated_date, created_by, updated_by " +
                    "FROM departments " +
                    "WHERE is_active = 'Y' " +
                    "ORDER BY dept_code";
        
        List<Map<String, Object>> rows = selectList(sql);
        List<Department> departments = new ArrayList<>();
        
        for (Map<String, Object> row : rows) {
            departments.add(mapToDepartment(row));
        }
        
        return departments;
    }

    /**
     * 부서 ID로 조회
     */
    public Department findById(Long departmentId) {
        String sql = "SELECT department_id, dept_code, dept_name, dept_type, budget, " +
                    "       manager_id, parent_dept_id, description, is_active, " +
                    "       created_date, updated_date, created_by, updated_by " +
                    "FROM departments " +
                    "WHERE department_id = ?";
        
        Optional<Map<String, Object>> result = selectOne(sql, departmentId);
        return result.map(this::mapToDepartment).orElse(null);
    }

    /**
     * 부서 코드로 조회
     */
    public Department findByCode(String deptCode) {
        String sql = "SELECT department_id, dept_code, dept_name, dept_type, budget, " +
                    "       manager_id, parent_dept_id, description, is_active, " +
                    "       created_date, updated_date, created_by, updated_by " +
                    "FROM departments " +
                    "WHERE dept_code = ?";
        
        Optional<Map<String, Object>> result = selectOne(sql, deptCode);
        return result.map(this::mapToDepartment).orElse(null);
    }

    /**
     * 부서 타입별 조회
     */
    public List<Department> findByType(String deptType) {
        String sql = "SELECT department_id, dept_code, dept_name, dept_type, budget, " +
                    "       manager_id, parent_dept_id, description, is_active, " +
                    "       created_date, updated_date, created_by, updated_by " +
                    "FROM departments " +
                    "WHERE dept_type = ? AND is_active = 'Y' " +
                    "ORDER BY dept_name";
        
        List<Map<String, Object>> rows = selectList(sql, deptType);
        List<Department> departments = new ArrayList<>();
        
        for (Map<String, Object> row : rows) {
            departments.add(mapToDepartment(row));
        }
        
        return departments;
    }

    /**
     * 부서 등록
     */
    public Long insert(Department department) {
        String sql = "INSERT INTO departments " +
                    "(dept_code, dept_name, dept_type, budget, manager_id, parent_dept_id, " +
                    "description, is_active, created_date, updated_date, created_by, updated_by) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, SYSDATE, SYSDATE, ?, ?)";
        
        Object[] params = {
            department.getDeptCode(),
            department.getDeptName(),
            department.getDeptType(),
            department.getBudget(),
            department.getManagerId(),
            null, // parent_dept_id (현재는 null)
            department.getDescription(),
            department.isActive() ? "Y" : "N",
            department.getCreatedBy(),
            department.getUpdatedBy()
        };
        
        int affected = executeUpdate(sql, params);
        
        if (affected > 0) {
            // 새로 생성된 department_id 조회
            String selectSql = "SELECT department_id FROM departments WHERE dept_code = ?";
            Optional<Map<String, Object>> result = selectOne(selectSql, department.getDeptCode());
            if (result.isPresent()) {
                return ((Number) result.get().get("department_id")).longValue();
            }
        }
        return null;
    }

    /**
     * 부서 수정
     */
    public boolean update(Department department) {
        String sql = "UPDATE departments SET " +
                    "dept_name = ?, dept_type = ?, budget = ?, manager_id = ?, " +
                    "description = ?, is_active = ?, updated_date = SYSDATE, updated_by = ? " +
                    "WHERE department_id = ?";
        
        Object[] params = {
            department.getDeptName(),
            department.getDeptType(),
            department.getBudget(),
            department.getManagerId(),
            department.getDescription(),
            department.isActive() ? "Y" : "N",
            department.getUpdatedBy(),
            department.getDepartmentId()
        };
        
        int affected = executeUpdate(sql, params);
        return affected > 0;
    }

    /**
     * 부서 삭제 (논리 삭제)
     */
    public boolean delete(Long departmentId) {
        String sql = "UPDATE departments SET is_active = 'N', updated_date = SYSDATE " +
                    "WHERE department_id = ?";
        
        int affected = executeUpdate(sql, departmentId);
        return affected > 0;
    }

    /**
     * 부서별 직원 수 통계
     */
    public List<Map<String, Object>> getEmployeeCountByDepartment() {
        System.out.println("=== DepartmentDAO.getEmployeeCountByDepartment() 호출 ===");
        
        String sql = "SELECT d.dept_name as departmentName, " +
                    "       d.dept_code as departmentCode, " +
                    "       COUNT(e.employee_id) as totalEmployees, " +
                    "       COUNT(CASE WHEN e.status = 'ACTIVE' THEN 1 END) as activeEmployees, " +
                    "       AVG(e.base_salary) as avgSalary " +
                    "FROM departments d " +
                    "LEFT JOIN employees e ON TO_CHAR(d.department_id) = TO_CHAR(e.department_id) " +
                    "WHERE d.is_active = 'Y' " +
                    "GROUP BY d.department_id, d.dept_name, d.dept_code " +
                    "ORDER BY totalEmployees DESC";
        
        System.out.println("실행할 SQL: " + sql);
        
        List<Map<String, Object>> result = selectList(sql);
        System.out.println("부서별 직원 수 통계 결과: " + (result != null ? result.size() : "null") + "개");
        
        if (result != null) {
            for (Map<String, Object> row : result) {
                System.out.println("- 부서: " + row.get("departmentname") + 
                                 " | 코드: " + row.get("departmentcode") + 
                                 " | 총직원: " + row.get("totalemployees") + 
                                 " | 활성직원: " + row.get("activeemployees"));
            }
        }
        
        return result;
    }

    /**
     * 부서 예산 통계
     */
    public List<Map<String, Object>> getBudgetStatistics() {
        String sql = "SELECT dept_type as departmentType, " +
                    "       COUNT(*) as departmentCount, " +
                    "       SUM(budget) as totalBudget, " +
                    "       AVG(budget) as avgBudget " +
                    "FROM departments " +
                    "WHERE is_active = 'Y' " +
                    "GROUP BY dept_type " +
                    "ORDER BY totalBudget DESC";
        
        return selectList(sql);
    }

    /**
     * 부서 옵션 조회 (드롭다운용)
     */
    public List<Map<String, Object>> getDepartmentOptions() {
        String sql = "SELECT department_id, " +
                    "       dept_name, " +
                    "       dept_code, " +
                    "       dept_type " +
                    "FROM departments " +
                    "WHERE is_active = 'Y' " +
                    "ORDER BY dept_name";
        
        return selectList(sql);
    }

    /**
     * 부서가 사용 중인지 확인
     */
    public boolean isDepartmentInUse(Long departmentId) {
        String sql = "SELECT COUNT(*) as count FROM employees WHERE department_id = ?";
        Optional<Map<String, Object>> result = selectOne(sql, departmentId);
        
        if (result.isPresent()) {
            Object count = result.get().get("count");
            return count instanceof Number && ((Number) count).intValue() > 0;
        }
        return false;
    }

    /**
     * 부서별 직원 수 조회
     */
    public int getEmployeeCountByDepartment(Long departmentId) {
        String sql = "SELECT COUNT(*) as count FROM employees WHERE department_id = ? AND status = 'ACTIVE'";
        Optional<Map<String, Object>> result = selectOne(sql, departmentId);
        
        if (result.isPresent()) {
            Object count = result.get().get("count");
            return count instanceof Number ? ((Number) count).intValue() : 0;
        }
        return 0;
    }

    /**
     * Map을 Department 객체로 변환
     */
    private Department mapToDepartment(Map<String, Object> row) {
        Department dept = new Department();
        
        dept.setDepartmentId(getLong(row, "department_id"));
        dept.setDeptCode(getString(row, "dept_code"));
        dept.setDeptName(getString(row, "dept_name"));
        dept.setDeptType(getString(row, "dept_type"));
        dept.setBudget(getBigDecimal(row, "budget"));
        dept.setManagerId(getLong(row, "manager_id"));
        dept.setActive("Y".equals(getString(row, "is_active")));
        dept.setCreatedDate(getDate(row, "created_date"));
        
        return dept;
    }

    // 유틸리티 메서드들
    private Long getLong(Map<String, Object> row, String key) {
        Object value = row.get(key);
        if (value instanceof Number) {
            return ((Number) value).longValue();
        }
        return null;
    }

    private String getString(Map<String, Object> row, String key) {
        Object value = row.get(key);
        return value != null ? value.toString() : null;
    }

    private BigDecimal getBigDecimal(Map<String, Object> row, String key) {
        Object value = row.get(key);
        if (value instanceof BigDecimal) {
            return (BigDecimal) value;
        } else if (value instanceof Number) {
            return new BigDecimal(value.toString());
        }
        return null;
    }

    private Date getDate(Map<String, Object> row, String key) {
        Object value = row.get(key);
        if (value instanceof java.sql.Date) {
            return (Date) value;
        } else if (value instanceof java.sql.Timestamp) {
            return new Date(((java.sql.Timestamp) value).getTime());
        }
        return null;
    }
    
    /**
     * 디버깅용: 부서 테이블 기본 정보 확인
     */
    public void debugDepartmentTable() {
        System.out.println("=== 부서 테이블 디버깅 ===");
        
        try {
            // 1. 테이블 존재 및 기본 정보 확인
            String countSql = "SELECT COUNT(*) as total FROM departments";
            Optional<Map<String, Object>> countResult = selectOne(countSql);
            
            if (countResult.isPresent()) {
                Object total = countResult.get().get("total");
                System.out.println("부서 테이블 총 레코드 수: " + total);
            }
            
            // 2. 활성 부서 수 확인
            String activeSql = "SELECT COUNT(*) as active FROM departments WHERE is_active = 'Y'";
            Optional<Map<String, Object>> activeResult = selectOne(activeSql);
            
            if (activeResult.isPresent()) {
                Object active = activeResult.get().get("active");
                System.out.println("활성 부서 수: " + active);
            }
            
            // 3. 샘플 데이터 확인 (상위 5개)
            String sampleSql = "SELECT department_id, dept_name, dept_code, is_active FROM departments ORDER BY department_id";
            List<Map<String, Object>> sampleResults = selectList(sampleSql);
            System.out.println("샘플 부서 데이터:");
            for (Map<String, Object> row : sampleResults) {
                System.out.println("- ID:" + row.get("department_id") + 
                                 " 이름:" + row.get("dept_name") + 
                                 " 코드:" + row.get("dept_code") +
                                 " 활성:" + row.get("is_active"));
            }
            
            // 4. 직원 테이블 확인
            String empCountSql = "SELECT COUNT(*) as total FROM employees";
            Optional<Map<String, Object>> empCountResult = selectOne(empCountSql);
            
            if (empCountResult.isPresent()) {
                Object empTotal = empCountResult.get().get("total");
                System.out.println("직원 테이블 총 레코드 수: " + empTotal);
            }
            
            // 5. 직원의 부서 ID 분포 확인
            String empDeptSql = "SELECT department_id, COUNT(*) as count FROM employees GROUP BY department_id";
            List<Map<String, Object>> empDeptResults = selectList(empDeptSql);
            System.out.println("직원 부서 ID 분포:");
            for (Map<String, Object> row : empDeptResults) {
                System.out.println("- 부서ID:" + row.get("department_id") + 
                                 " 직원수:" + row.get("count"));
            }
            
            // 6. 직원 테이블의 department_id 컬럼 값 샘플 확인
            String empSampleSql = "SELECT employee_id, name, department_id FROM employees ORDER BY employee_id";
            List<Map<String, Object>> empSampleResults = selectList(empSampleSql);
            System.out.println("직원 department_id 샘플:");
            for (Map<String, Object> row : empSampleResults) {
                System.out.println("- 직원ID:" + row.get("employee_id") + 
                                 " 이름:" + row.get("name") + 
                                 " 부서ID:" + row.get("department_id") + 
                                 " 타입:" + (row.get("department_id") != null ? row.get("department_id").getClass().getSimpleName() : "null"));
            }
            
            // 7. 실제 JOIN 테스트
            System.out.println("=== 실제 JOIN 테스트 ===");
            String joinTestSql = "SELECT d.department_id as dept_id, d.dept_name, e.employee_id as emp_id, e.name " +
                               "FROM departments d " +
                               "LEFT JOIN employees e ON TO_CHAR(d.department_id) = TO_CHAR(e.department_id) " +
                               "WHERE d.is_active = 'Y' " +
                               "ORDER BY d.department_id, e.employee_id";
            List<Map<String, Object>> joinTestResults = selectList(joinTestSql);
            System.out.println("JOIN 테스트 결과 수: " + joinTestResults.size());
            for (Map<String, Object> row : joinTestResults) {
                System.out.println("- 부서ID:" + row.get("dept_id") + 
                                 " 부서명:" + row.get("dept_name") + 
                                 " 직원ID:" + row.get("emp_id") + 
                                 " 직원명:" + row.get("name"));
            }
            
        } catch (Exception e) {
            System.err.println("부서 테이블 디버깅 중 오류: " + e.getMessage());
            e.printStackTrace();
        }
    }
}
