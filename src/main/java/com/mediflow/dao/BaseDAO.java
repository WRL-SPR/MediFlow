package com.mediflow.dao;

import java.sql.*;
import java.util.*;
import com.mediflow.util.DBUtil;

/**
 * 데이터 접근 객체 기본 클래스
 * OpenJDK 21 최적화 버전
 */
public abstract class BaseDAO {
    
    /**
     * SELECT 쿼리 - 여러 행 조회 (OpenJDK 21 최적화)
     */
    protected final List<Map<String, Object>> selectList(String sql, Object... params) {
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            // 파라미터 설정
            for (int i = 0; i < params.length; i++) {
                pstmt.setObject(i + 1, params[i]);
            }
            
            try (ResultSet rs = pstmt.executeQuery()) {
                return mapResultSet(rs);
            }
            
        } catch (SQLException e) {
            throw new RuntimeException("데이터 조회 중 오류 발생: " + sql, e);
        }
    }
    
    /**
     * ResultSet을 Map 리스트로 변환 (OpenJDK 21 최적화)
     */
    private List<Map<String, Object>> mapResultSet(ResultSet rs) throws SQLException {
        List<Map<String, Object>> result = new ArrayList<>();
        ResultSetMetaData metaData = rs.getMetaData();
        int columnCount = metaData.getColumnCount();
        
        while (rs.next()) {
            Map<String, Object> row = new HashMap<>();
            for (int i = 1; i <= columnCount; i++) {
                // getColumnLabel을 사용하여 별칭(alias)을 우선적으로 가져옴
                String columnName = metaData.getColumnLabel(i).toLowerCase();
                Object value = rs.getObject(i);
                row.put(columnName, value);
            }
            result.add(row);
        }
        
        return result;
    }
    
    /**
     * SELECT 쿼리 - 단일 행 조회
     */
    protected final Optional<Map<String, Object>> selectOne(String sql, Object... params) {
        List<Map<String, Object>> list = selectList(sql, params);
        return list.isEmpty() ? Optional.empty() : Optional.of(list.get(0));
    }
    
    /**
     * INSERT, UPDATE, DELETE 쿼리
     */
    protected final int executeUpdate(String sql, Object... params) {
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            System.out.println("[BaseDAO] executeUpdate 실행:");
            System.out.println("- SQL: " + sql);
            System.out.println("- 파라미터 개수: " + params.length);
            
            for (int i = 0; i < params.length; i++) {
                System.out.println("- 파라미터[" + i + "]: " + params[i] + " (타입: " + (params[i] != null ? params[i].getClass().getSimpleName() : "null") + ")");
                pstmt.setObject(i + 1, params[i]);
            }
            
            int result = pstmt.executeUpdate();
            System.out.println("[BaseDAO] executeUpdate 완료 - 영향받은 행 수: " + result);
            
            return result;
            
        } catch (SQLException e) {
            System.err.println("[BaseDAO] executeUpdate 오류: " + e.getMessage());
            System.err.println("- SQL: " + sql);
            System.err.println("- SQL State: " + e.getSQLState());
            System.err.println("- Error Code: " + e.getErrorCode());
            e.printStackTrace();
            throw new RuntimeException("데이터 처리 중 오류 발생: " + sql, e);
        }
    }
    
    /**
     * 페이징 처리된 목록 조회 (Oracle 12c+ OFFSET/FETCH 문법)
     */
    protected final List<Map<String, Object>> selectListWithPaging(String sql, int page, int pageSize, Object... params) {
        int offset = (page - 1) * pageSize;
        
        // Oracle 12c+ 표준 페이징 문법 사용
        String pagingSql = sql + " OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";
        
        Object[] newParams = new Object[params.length + 2];
        System.arraycopy(params, 0, newParams, 0, params.length);
        newParams[params.length] = offset;
        newParams[params.length + 1] = pageSize;
        
        return selectList(pagingSql, newParams);
    }
    
    /**
     * 레코드 개수 조회
     */
    protected final int selectCount(String sql, Object... params) {
        String countSql = "SELECT COUNT(*) as cnt FROM (" + sql + ")";
        Optional<Map<String, Object>> result = selectOne(countSql, params);
        
        return result.map(row -> ((Number) row.get("cnt")).intValue()).orElse(0);
    }
}
