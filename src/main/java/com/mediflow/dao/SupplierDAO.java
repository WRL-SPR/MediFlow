package com.mediflow.dao;

import com.mediflow.model.Supplier;
import com.mediflow.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * 공급업체 데이터 접근 객체
 * DBUtil을 사용하여 기존 DB 연결 방식과 통일
 */
public class SupplierDAO {
    
    /**
     * 모든 활성 공급업체 조회
     */
    public List<Supplier> getAllActiveSuppliers() throws SQLException {
        List<Supplier> suppliers = new ArrayList<>();
        String sql = "SELECT * FROM suppliers  ORDER BY supplier_name";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                suppliers.add(mapResultSetToSupplier(rs));
            }
        }
        
        return suppliers;
    }

    /**
     * 모든 공급업체 조회 (활성/비활성 구분 없음)
     */
    public List<Supplier> getAllSuppliers() throws SQLException {
        List<Supplier> suppliers = new ArrayList<>();
        String sql = "SELECT * FROM suppliers ORDER BY supplier_name";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                suppliers.add(mapResultSetToSupplier(rs));
            }
        }
        
        return suppliers;
    }
    
    /**
     * 공급업체 ID로 조회
     */
    public Supplier getSupplierById(Long supplierId) throws SQLException {
        String sql = "SELECT * FROM suppliers WHERE supplier_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setLong(1, supplierId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToSupplier(rs);
                }
            }
        }
        
        return null;
    }
    
    /**
     * 공급업체 코드로 조회
     */
    public Supplier getSupplierByCode(String supplierCode) throws SQLException {
        String sql = "SELECT * FROM suppliers WHERE supplier_code = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, supplierCode);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToSupplier(rs);
                }
            }
        }
        
        return null;
    }
    
    /**
     * 공급업체명으로 검색
     */
    public List<Supplier> searchSuppliersByName(String name) throws SQLException {
        List<Supplier> suppliers = new ArrayList<>();
        String sql = "SELECT * FROM suppliers WHERE supplier_name LIKE ? AND is_active = 'Y' ORDER BY supplier_name";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, "%" + name + "%");
            
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    suppliers.add(mapResultSetToSupplier(rs));
                }
            }
        }
        
        return suppliers;
    }
    
    /**
     * 공급업체 유형별 조회
     */
    public List<Supplier> getSuppliersByType(String supplierType) throws SQLException {
        List<Supplier> suppliers = new ArrayList<>();
        String sql = "SELECT * FROM suppliers WHERE supplier_type = ? AND is_active = 'Y' ORDER BY supplier_name";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, supplierType);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    suppliers.add(mapResultSetToSupplier(rs));
                }
            }
        }
        
        return suppliers;
    }
    
    /**
     * 선호 공급업체 조회
     */
    public List<Supplier> getPreferredSuppliers() throws SQLException {
        List<Supplier> suppliers = new ArrayList<>();
        String sql = "SELECT * FROM suppliers WHERE is_preferred = 'Y' AND is_active = 'Y' ORDER BY supplier_name";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                suppliers.add(mapResultSetToSupplier(rs));
            }
        }
        
        return suppliers;
    }
    
    /**
     * 신용등급별 공급업체 조회
     */
    public List<Supplier> getSuppliersByCreditRating(String creditRating) throws SQLException {
        List<Supplier> suppliers = new ArrayList<>();
        String sql = "SELECT * FROM suppliers WHERE credit_rating = ? AND is_active = 'Y' ORDER BY supplier_name";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, creditRating);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    suppliers.add(mapResultSetToSupplier(rs));
                }
            }
        }
        
        return suppliers;
    }
    
    /**
     * 공급업체 등록
     */
    public Long createSupplier(Supplier supplier) throws SQLException {
        String sql = "INSERT INTO suppliers (supplier_code, supplier_name, supplier_type, contact_person, " +
                    "phone, email, address, credit_rating, payment_terms, delivery_days, is_preferred, " +
                    "is_active, notes, created_date, updated_date, created_by, updated_by) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql, new String[]{"supplier_id"})) {
            
            int paramIndex = 1;
            pstmt.setString(paramIndex++, supplier.getSupplierCode());
            pstmt.setString(paramIndex++, supplier.getSupplierName());
            pstmt.setString(paramIndex++, supplier.getSupplierType());
            pstmt.setString(paramIndex++, supplier.getContactPerson());
            pstmt.setString(paramIndex++, supplier.getPhone());
            pstmt.setString(paramIndex++, supplier.getEmail());
            pstmt.setString(paramIndex++, supplier.getAddress());
            pstmt.setString(paramIndex++, supplier.getCreditRating());
            pstmt.setInt(paramIndex++, supplier.getPaymentTerms());
            pstmt.setInt(paramIndex++, supplier.getDeliveryDays());
            pstmt.setString(paramIndex++, supplier.getIsPreferred());
            pstmt.setString(paramIndex++, supplier.getIsActive());
            
            pstmt.setString(paramIndex++, supplier.getNotes());
            pstmt.setDate(paramIndex++, new java.sql.Date(supplier.getCreatedDate().getTime()));
            pstmt.setDate(paramIndex++, new java.sql.Date(supplier.getUpdatedDate().getTime()));
            pstmt.setString(paramIndex++, supplier.getCreatedBy());
            pstmt.setString(paramIndex++, supplier.getUpdatedBy());
            
            int affectedRows = pstmt.executeUpdate();
            if (affectedRows == 0) {
                throw new SQLException("공급업체 생성 실패");
            }
            
            try (ResultSet generatedKeys = pstmt.getGeneratedKeys()) {
                if (generatedKeys.next()) {
                    return generatedKeys.getLong(1);
                } else {
                    throw new SQLException("공급업체 ID 생성 실패");
                }
            }
        }
    }
    
    /**
     * 공급업체 수정
     */
    public boolean updateSupplier(Supplier supplier) throws SQLException {
        String sql = "UPDATE suppliers SET supplier_code = ?, supplier_name = ?, supplier_type = ?, " +
                    "contact_person = ?, phone = ?, email = ?, address = ?, credit_rating = ?, " +
                    "payment_terms = ?, delivery_days = ?, is_preferred = ?, is_active = ?, " +
                    "notes = ?, updated_date = ?, updated_by = ? WHERE supplier_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            int paramIndex = 1;
            pstmt.setString(paramIndex++, supplier.getSupplierCode());
            pstmt.setString(paramIndex++, supplier.getSupplierName());
            pstmt.setString(paramIndex++, supplier.getSupplierType());
            pstmt.setString(paramIndex++, supplier.getContactPerson());
            pstmt.setString(paramIndex++, supplier.getPhone());
            pstmt.setString(paramIndex++, supplier.getEmail());
            pstmt.setString(paramIndex++, supplier.getAddress());
            pstmt.setString(paramIndex++, supplier.getCreditRating());
            pstmt.setInt(paramIndex++, supplier.getPaymentTerms());
            pstmt.setInt(paramIndex++, supplier.getDeliveryDays());
            pstmt.setString(paramIndex++, supplier.getIsPreferred());
            pstmt.setString(paramIndex++, supplier.getIsActive());
            pstmt.setString(paramIndex++, supplier.getNotes());
            pstmt.setDate(paramIndex++, new java.sql.Date(supplier.getUpdatedDate().getTime()));
            pstmt.setString(paramIndex++, supplier.getUpdatedBy());
            pstmt.setLong(paramIndex++, supplier.getSupplierId());
            
            return pstmt.executeUpdate() > 0;
        }
    }
    
    /**
     * 공급업체 삭제 (비활성화)
     */
    public boolean deactivateSupplier(Long supplierId) throws SQLException {
        String sql = "UPDATE suppliers SET is_active = 'N', updated_date = SYSDATE, updated_by = ? WHERE supplier_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, "SYSTEM");
            pstmt.setLong(2, supplierId);
            
            return pstmt.executeUpdate() > 0;
        }
    }
    
    /**
     * 공급업체 완전 삭제 (참조 무결성 체크 포함)
     */
    public boolean deleteSupplier(Long supplierId) throws SQLException {
        // 먼저 참조 무결성 체크
        if (hasReferencedOrders(supplierId)) {
            return false; // 주문 데이터가 연결되어 있으면 삭제 불가
        }
        
        String sql = "DELETE FROM suppliers WHERE supplier_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setLong(1, supplierId);
            
            return pstmt.executeUpdate() > 0;
        }
    }
    
    /**
     * 공급업체에 연결된 주문이 있는지 확인
     */
    private boolean hasReferencedOrders(Long supplierId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM orders WHERE supplier_id = ? AND is_active = 'Y'";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setLong(1, supplierId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        }
        
        return false;
    }
    
    /**
     * 공급업체 활성화
     */
    public boolean activateSupplier(Long supplierId) throws SQLException {
        String sql = "UPDATE suppliers SET is_active = 'Y', updated_date = SYSDATE, updated_by = ? WHERE supplier_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, "SYSTEM");
            pstmt.setLong(2, supplierId);
            
            return pstmt.executeUpdate() > 0;
        }
    }
    
    /**
     * 활성 공급업체 수 조회
     */
    public int getActiveSupplierCount() throws SQLException {
        String sql = "SELECT COUNT(*) FROM suppliers WHERE is_active = 'Y'";
        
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
     * 선호 공급업체 수 조회
     */
    public int getPreferredSupplierCount() throws SQLException {
        String sql = "SELECT COUNT(*) FROM suppliers WHERE is_preferred = 'Y' AND is_active = 'Y'";
        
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
     * 총 주문 수 조회 (공급업체별)
     */
    public int getTotalOrderCount() throws SQLException {
        String sql = "SELECT COUNT(*) FROM orders WHERE is_active = 'Y'";
        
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
     * 필터를 적용한 공급업체 수 조회
     */
    public int getSupplierCountWithFilters(String name, String type, String creditRating, String isPreferred, String isActive) throws SQLException {
        StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM suppliers WHERE 1=1");
        List<Object> params = new ArrayList<>();
        
        if (name != null && !name.trim().isEmpty()) {
            sql.append(" AND supplier_name LIKE ?");
            params.add("%" + name.trim() + "%");
        }
        
        if (type != null && !type.trim().isEmpty()) {
            sql.append(" AND supplier_type = ?");
            params.add(type.trim());
        }
        
        if (creditRating != null && !creditRating.trim().isEmpty()) {
            sql.append(" AND credit_rating = ?");
            params.add(creditRating.trim());
        }
        
        if (isPreferred != null && !isPreferred.trim().isEmpty()) {
            sql.append(" AND is_preferred = ?");
            params.add(isPreferred.trim());
        }
        
        if (isActive != null && !isActive.trim().isEmpty()) {
            sql.append(" AND is_active = ?");
            params.add(isActive.trim());
        }
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql.toString())) {
            
            for (int i = 0; i < params.size(); i++) {
                pstmt.setObject(i + 1, params.get(i));
            }
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        
        return 0;
    }
    
    /**
     * 필터를 적용한 공급업체 검색 (페이징 포함)
     */
    public List<Supplier> searchSuppliersWithFilters(String name, String type, String creditRating, String isPreferred, String isActive, int offset, int limit) throws SQLException {
        StringBuilder sql = new StringBuilder("SELECT * FROM suppliers WHERE 1=1");
        List<Object> params = new ArrayList<>();
        
        if (name != null && !name.trim().isEmpty()) {
            sql.append(" AND supplier_name LIKE ?");
            params.add("%" + name.trim() + "%");
        }
        
        if (type != null && !type.trim().isEmpty()) {
            sql.append(" AND supplier_type = ?");
            params.add(type.trim());
        }
        
        if (creditRating != null && !creditRating.trim().isEmpty()) {
            sql.append(" AND credit_rating = ?");
            params.add(creditRating.trim());
        }
        
        if (isPreferred != null && !isPreferred.trim().isEmpty()) {
            sql.append(" AND is_preferred = ?");
            params.add(isPreferred.trim());
        }
        
        if (isActive != null && !isActive.trim().isEmpty()) {
            sql.append(" AND is_active = ?");
            params.add(isActive.trim());
        }
        
        sql.append(" ORDER BY supplier_name");
        
        if (limit > 0) {
            sql.append(" OFFSET ? ROWS FETCH NEXT ? ROWS ONLY");
            params.add(offset);
            params.add(limit);
        }
        
        List<Supplier> suppliers = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql.toString())) {
            
            for (int i = 0; i < params.size(); i++) {
                pstmt.setObject(i + 1, params.get(i));
            }
            
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    suppliers.add(mapResultSetToSupplier(rs));
                }
            }
        }
        
        return suppliers;
    }
    
    /**
     * 공급업체 수 조회
     */
    public int getSupplierCount() throws SQLException {
        String sql = "SELECT COUNT(*) FROM suppliers WHERE is_active = 'Y'";
        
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
     * 공급업체 유형별 수 조회
     */
    public int getSupplierCountByType(String supplierType) throws SQLException {
        String sql = "SELECT COUNT(*) FROM suppliers WHERE supplier_type = ? AND is_active = 'Y'";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, supplierType);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        
        return 0;
    }
    
    /**
     * ResultSet을 Supplier 객체로 매핑
     */
    private Supplier mapResultSetToSupplier(ResultSet rs) throws SQLException {
        Supplier supplier = new Supplier();
        
        supplier.setSupplierId(rs.getLong("supplier_id"));
        supplier.setSupplierCode(rs.getString("supplier_code"));
        supplier.setSupplierName(rs.getString("supplier_name"));
        supplier.setSupplierType(rs.getString("supplier_type"));
        supplier.setContactPerson(rs.getString("contact_person"));
        supplier.setPhone(rs.getString("phone"));
        supplier.setEmail(rs.getString("email"));
        supplier.setAddress(rs.getString("address"));
        supplier.setCreditRating(rs.getString("credit_rating"));
        supplier.setPaymentTerms(rs.getInt("payment_terms"));
        supplier.setDeliveryDays(rs.getInt("delivery_days"));
        supplier.setIsPreferred(rs.getString("is_preferred"));
        supplier.setIsActive(rs.getString("is_active"));
        
        supplier.setNotes(rs.getString("notes"));
        supplier.setCreatedDate(rs.getDate("created_date"));
        supplier.setUpdatedDate(rs.getDate("updated_date"));
        supplier.setCreatedBy(rs.getString("created_by"));
        supplier.setUpdatedBy(rs.getString("updated_by"));
        
        return supplier;
    }
} 