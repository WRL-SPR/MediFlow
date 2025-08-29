package com.mediflow.dao;

import com.mediflow.model.Position;
import java.math.BigDecimal;
import java.util.*;
import java.util.Date;

/**
 * 직급 데이터 접근 객체
 * BaseDAO를 상속하여 기존 패턴과 통일
 */
public class PositionDAO extends BaseDAO {

    /**
     * 모든 직급 목록 조회
     */
    public List<Position> findAll() {
        System.out.println("=== PositionDAO.findAll() 호출 ===");
        
        try {
            String sql = "SELECT position_id, position_name, position_level, base_salary_min, " +
                        "       base_salary_max, authority_level, description, is_active, " +
                        "       created_date, updated_date, created_by, updated_by " +
                        "FROM positions " +
                        "ORDER BY position_level";
            
            System.out.println("실행할 SQL: " + sql);
            
            List<Map<String, Object>> rows = selectList(sql);
            System.out.println("조회된 직급 데이터 수: " + (rows != null ? rows.size() : "null"));
            
            List<Position> positions = new ArrayList<>();
            
            if (rows != null) {
                for (Map<String, Object> row : rows) {
                    try {
                        Position pos = mapToPosition(row);
                        if (pos != null) {
                            positions.add(pos);
                            System.out.println("직급 매핑 성공: " + pos.getPositionName() + " (레벨: " + pos.getPositionLevel() + ")");
                        } else {
                            System.out.println("경고: 직급 매핑 결과가 null입니다.");
                        }
                    } catch (Exception e) {
                        System.err.println("직급 매핑 중 오류: " + e.getMessage());
                        e.printStackTrace();
                    }
                }
            }
            
            System.out.println("최종 반환할 직급 수: " + positions.size());
            return positions;
            
        } catch (Exception e) {
            System.err.println("PositionDAO.findAll() 중 오류: " + e.getMessage());
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    /**
     * 활성 직급만 조회
     */
    public List<Position> findActive() {
        String sql = "SELECT position_id, position_name, position_level, base_salary_min, " +
                    "       base_salary_max, authority_level, description, is_active, " +
                    "       created_date, updated_date, created_by, updated_by " +
                    "FROM positions " +
                    "WHERE is_active = 'Y' " +
                    "ORDER BY position_level";
        
        List<Map<String, Object>> rows = selectList(sql);
        List<Position> positions = new ArrayList<>();
        
        for (Map<String, Object> row : rows) {
            positions.add(mapToPosition(row));
        }
        
        return positions;
    }

    /**
     * 직급 ID로 조회
     */
    public Position findById(Long positionId) {
        String sql = "SELECT position_id, position_name, position_level, base_salary_min, " +
                    "       base_salary_max, authority_level, description, is_active, " +
                    "       created_date, updated_date, created_by, updated_by " +
                    "FROM positions " +
                    "WHERE position_id = ?";
        
        Optional<Map<String, Object>> result = selectOne(sql, positionId);
        return result.map(this::mapToPosition).orElse(null);
    }

    /**
     * 직급명으로 조회
     */
    public Position findByName(String positionName) {
        String sql = "SELECT position_id, position_name, position_level, base_salary_min, " +
                    "       base_salary_max, authority_level, description, is_active, " +
                    "       created_date, updated_date, created_by, updated_by " +
                    "FROM positions " +
                    "WHERE position_name = ?";
        
        Optional<Map<String, Object>> result = selectOne(sql, positionName);
        return result.map(this::mapToPosition).orElse(null);
    }

    /**
     * 직급 등록
     */
    public Long insert(Position position) {
        String sql = "INSERT INTO positions " +
                    "(position_name, position_level, base_salary_min, base_salary_max, " +
                    "authority_level, description, is_active, created_date, updated_date, created_by, updated_by) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, SYSDATE, SYSDATE, ?, ?)";
        
        Object[] params = {
            position.getPositionName(),
            position.getPositionLevel(),
            position.getBaseSalaryMin(),
            position.getBaseSalaryMax(),
            position.getAuthorityLevel(),
            position.getDescription(),
            position.isActive() ? "Y" : "N",
            position.getCreatedBy(),
            position.getUpdatedBy()
        };
        
        int affected = executeUpdate(sql, params);
        
        if (affected > 0) {
            // 새로 생성된 position_id 조회
            String selectSql = "SELECT position_id FROM positions WHERE position_name = ?";
            Optional<Map<String, Object>> result = selectOne(selectSql, position.getPositionName());
            if (result.isPresent()) {
                return ((Number) result.get().get("position_id")).longValue();
            }
        }
        return null;
    }

    /**
     * 직급 수정
     */
    public boolean update(Position position) {
        String sql = "UPDATE positions SET " +
                    "position_name = ?, position_level = ?, base_salary_min = ?, " +
                    "base_salary_max = ?, authority_level = ?, description = ?, " +
                    "is_active = ?, updated_date = SYSDATE, updated_by = ? " +
                    "WHERE position_id = ?";
        
        Object[] params = {
            position.getPositionName(),
            position.getPositionLevel(),
            position.getBaseSalaryMin(),
            position.getBaseSalaryMax(),
            position.getAuthorityLevel(),
            position.getDescription(),
            position.isActive() ? "Y" : "N",
            position.getUpdatedBy(),
            position.getPositionId()
        };
        
        int affected = executeUpdate(sql, params);
        return affected > 0;
    }

    /**
     * 직급 삭제 (논리 삭제)
     */
    public boolean delete(Long positionId) {
        String sql = "UPDATE positions SET is_active = 'N', updated_date = SYSDATE " +
                    "WHERE position_id = ?";
        
        int affected = executeUpdate(sql, positionId);
        return affected > 0;
    }

    /**
     * 직급별 직원 수 통계
     */
    public List<Map<String, Object>> getEmployeeCountByPosition() {
        System.out.println("=== PositionDAO.getEmployeeCountByPosition() 호출 ===");
        
        String sql = "SELECT p.position_name as positionName, " +
                    "       p.position_level as positionLevel, " +
                    "       COUNT(e.employee_id) as totalEmployees, " +
                    "       COUNT(CASE WHEN e.status = 'ACTIVE' THEN 1 END) as activeEmployees, " +
                    "       AVG(e.base_salary) as avgSalary " +
                    "FROM positions p " +
                    "LEFT JOIN employees e ON TO_CHAR(p.position_id) = TO_CHAR(e.position_id) " +
                    "WHERE p.is_active = 'Y' " +
                    "GROUP BY p.position_id, p.position_name, p.position_level " +
                    "ORDER BY p.position_level";
        
        System.out.println("실행할 SQL: " + sql);
        
        List<Map<String, Object>> result = selectList(sql);
        System.out.println("직급별 직원 수 통계 결과: " + (result != null ? result.size() : "null") + "개");
        
        if (result != null) {
            for (Map<String, Object> row : result) {
                System.out.println("- 직급: " + row.get("positionname") + 
                                 " | 레벨: " + row.get("positionlevel") + 
                                 " | 총직원: " + row.get("totalemployees") + 
                                 " | 활성직원: " + row.get("activeemployees"));
            }
        }
        
        return result;
    }

    /**
     * 직급별 급여 통계
     */
    public List<Map<String, Object>> getSalaryStatistics() {
        String sql = "SELECT position_level as positionLevel, " +
                    "       COUNT(*) as positionCount, " +
                    "       AVG(base_salary_min) as avgMinSalary, " +
                    "       AVG(base_salary_max) as avgMaxSalary " +
                    "FROM positions " +
                    "WHERE is_active = 'Y' " +
                    "GROUP BY position_level " +
                    "ORDER BY position_level";
        
        return selectList(sql);
    }

    /**
     * 직급 옵션 조회 (드롭다운용)
     */
    public List<Map<String, Object>> getPositionOptions() {
        String sql = "SELECT position_id, " +
                    "       position_name, " +
                    "       position_level, " +
                    "       base_salary_min " +
                    "FROM positions " +
                    "WHERE is_active = 'Y' " +
                    "ORDER BY position_level";
        
        return selectList(sql);
    }

    /**
     * 직급이 사용 중인지 확인
     */
    public boolean isPositionInUse(Long positionId) {
        String sql = "SELECT COUNT(*) as count FROM employees WHERE position_id = ?";
        Optional<Map<String, Object>> result = selectOne(sql, positionId);
        
        if (result.isPresent()) {
            Object count = result.get().get("count");
            return count instanceof Number && ((Number) count).intValue() > 0;
        }
        return false;
    }

    /**
     * Map을 Position 객체로 변환
     */
    private Position mapToPosition(Map<String, Object> row) {
        Position pos = new Position();
        
        pos.setPositionId(getLong(row, "position_id"));
        pos.setPositionName(getString(row, "position_name"));
        pos.setPositionLevel(getInt(row, "position_level"));
        pos.setBaseSalaryMin(getBigDecimal(row, "base_salary_min"));
        pos.setBaseSalaryMax(getBigDecimal(row, "base_salary_max"));
        pos.setAuthorityLevel(getInt(row, "authority_level"));
        pos.setDescription(getString(row, "description"));
        pos.setIsActive(getString(row, "is_active"));
        pos.setCreatedDate(getDate(row, "created_date"));
        pos.setUpdatedDate(getDate(row, "updated_date"));
        pos.setCreatedBy(getString(row, "created_by"));
        pos.setUpdatedBy(getString(row, "updated_by"));
        
        return pos;
    }

    // 유틸리티 메서드들
    private Long getLong(Map<String, Object> row, String key) {
        Object value = row.get(key);
        if (value instanceof Number) {
            return ((Number) value).longValue();
        }
        return null;
    }

    private Integer getInt(Map<String, Object> row, String key) {
        Object value = row.get(key);
        if (value instanceof Number) {
            return ((Number) value).intValue();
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
     * 디버깅용: 직급 테이블 기본 정보 확인
     */
    public void debugPositionTable() {
        System.out.println("=== 직급 테이블 디버깅 ===");
        
        try {
            // 1. 테이블 존재 및 기본 정보 확인
            String countSql = "SELECT COUNT(*) as total FROM positions";
            Optional<Map<String, Object>> countResult = selectOne(countSql);
            
            if (countResult.isPresent()) {
                Object total = countResult.get().get("total");
                System.out.println("직급 테이블 총 레코드 수: " + total);
            }
            
            // 2. 활성 직급 수 확인
            String activeSql = "SELECT COUNT(*) as active FROM positions WHERE is_active = 'Y'";
            Optional<Map<String, Object>> activeResult = selectOne(activeSql);
            
            if (activeResult.isPresent()) {
                Object active = activeResult.get().get("active");
                System.out.println("활성 직급 수: " + active);
            }
            
            // 3. 샘플 데이터 확인 (상위 5개)
            String sampleSql = "SELECT position_id, position_name, position_level, is_active FROM positions ORDER BY position_level";
            List<Map<String, Object>> sampleResults = selectList(sampleSql);
            System.out.println("샘플 직급 데이터:");
            for (Map<String, Object> row : sampleResults) {
                System.out.println("- ID:" + row.get("position_id") + 
                                 " 이름:" + row.get("position_name") + 
                                 " 레벨:" + row.get("position_level") +
                                 " 활성:" + row.get("is_active"));
            }
            
            // 4. 직원 테이블 확인
            String empCountSql = "SELECT COUNT(*) as total FROM employees";
            Optional<Map<String, Object>> empCountResult = selectOne(empCountSql);
            
            if (empCountResult.isPresent()) {
                Object empTotal = empCountResult.get().get("total");
                System.out.println("직원 테이블 총 레코드 수: " + empTotal);
            }
            
            // 5. 직원의 직급 ID 분포 확인
            String empPosSql = "SELECT position_id, COUNT(*) as count FROM employees GROUP BY position_id";
            List<Map<String, Object>> empPosResults = selectList(empPosSql);
            System.out.println("직원 직급 ID 분포:");
            for (Map<String, Object> row : empPosResults) {
                System.out.println("- 직급ID:" + row.get("position_id") + 
                                 " 직원수:" + row.get("count"));
            }
            
            // 6. 직원 테이블의 position_id 컬럼 값 샘플 확인
            String empSampleSql = "SELECT employee_id, name, position_id FROM employees ORDER BY employee_id";
            List<Map<String, Object>> empSampleResults = selectList(empSampleSql);
            System.out.println("직원 position_id 샘플:");
            for (Map<String, Object> row : empSampleResults) {
                System.out.println("- 직원ID:" + row.get("employee_id") + 
                                 " 이름:" + row.get("name") + 
                                 " 직급ID:" + row.get("position_id") + 
                                 " 타입:" + (row.get("position_id") != null ? row.get("position_id").getClass().getSimpleName() : "null"));
            }
            
            // 7. 실제 JOIN 테스트
            System.out.println("=== 실제 JOIN 테스트 ===");
            String joinTestSql = "SELECT p.position_id as pos_id, p.position_name, e.employee_id as emp_id, e.name " +
                               "FROM positions p " +
                               "LEFT JOIN employees e ON TO_CHAR(p.position_id) = TO_CHAR(e.position_id) " +
                               "WHERE p.is_active = 'Y' " +
                               "ORDER BY p.position_id, e.employee_id";
            List<Map<String, Object>> joinTestResults = selectList(joinTestSql);
            System.out.println("JOIN 테스트 결과 수: " + joinTestResults.size());
            for (Map<String, Object> row : joinTestResults) {
                System.out.println("- 직급ID:" + row.get("pos_id") + 
                                 " 직급명:" + row.get("position_name") + 
                                 " 직원ID:" + row.get("emp_id") + 
                                 " 직원명:" + row.get("name"));
            }
            
        } catch (Exception e) {
            System.err.println("직급 테이블 디버깅 중 오류: " + e.getMessage());
            e.printStackTrace();
        }
    }
} 