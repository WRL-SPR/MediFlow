package com.mediflow.dao;

import com.mediflow.model.Inventory;
import com.mediflow.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * 재고 정보를 관리하는 DAO 클래스
 */
public class InventoryDAO {
    
    /**
     * 전체 재고 목록 조회
     */
    public List<Inventory> getAllInventory() throws SQLException {
        String sql = "SELECT i.inventory_id, i.item_id, i.department_id, " +
                    "i.current_stock, i.reserved_stock, i.location_code, " +
                    "i.unit_cost, i.batch_number, " +
                    "it.item_name, d.dept_name " +
                    "FROM inventory i " +
                    "LEFT JOIN items it ON i.item_id = it.item_id " +
                    "LEFT JOIN departments d ON i.department_id = d.department_id " +
                    "ORDER BY i.inventory_id DESC";
        
        List<Inventory> inventoryList = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                inventoryList.add(mapResultSetToInventory(rs));
            }
        }
        
        return inventoryList;
    }
    
    /**
     * 재고 부족 품목 조회
     */
    public List<Inventory> getLowStockItems() throws SQLException {
        String sql = "SELECT i.inventory_id, i.item_id, i.department_id, " +
                    "i.current_stock, i.reserved_stock, i.location_code, " +
                    "i.unit_cost, i.batch_number, " +
                    "it.item_name, d.dept_name " +
                    "FROM inventory i " +
                    "LEFT JOIN items it ON i.item_id = it.item_id " +
                    "LEFT JOIN departments d ON i.department_id = d.department_id " +
                    "WHERE i.current_stock <= 10 " +
                    "ORDER BY i.current_stock ASC";
        
        List<Inventory> inventoryList = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                inventoryList.add(mapResultSetToInventory(rs));
            }
        }
        
        return inventoryList;
    }
    
    /**
     * 특정 품목의 재고 조회
     */
    public Inventory getInventoryByItemId(Long itemId) throws SQLException {
        String sql = "SELECT i.inventory_id, i.item_id, i.department_id, " +
                    "i.current_stock, i.reserved_stock, i.location_code, " +
                    "i.unit_cost, i.batch_number, " +
                    "it.item_name, d.dept_name " +
                    "FROM inventory i " +
                    "LEFT JOIN items it ON i.item_id = it.item_id " +
                    "LEFT JOIN departments d ON i.department_id = d.department_id " +
                    "WHERE i.item_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setLong(1, itemId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToInventory(rs);
                }
            }
        }
        
        return null;
    }
    
    /**
     * 재고 수량 업데이트
     */
    public boolean updateStockQuantity(Long inventoryId, Integer newQuantity) throws SQLException {
        String sql = "UPDATE inventory SET current_stock = ?, last_updated = SYSDATE WHERE inventory_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, newQuantity);
            pstmt.setLong(2, inventoryId);
            
            return pstmt.executeUpdate() > 0;
        }
    }
    
    /**
     * 재고 총 개수 조회
     */
    public int getTotalInventoryCount() throws SQLException {
        String sql = "SELECT COUNT(*) FROM inventory";
        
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
     * 재고 부족 품목 개수 조회
     */
    public int getLowStockCount() throws SQLException {
        String sql = "SELECT COUNT(*) FROM inventory WHERE current_stock <= 10";
        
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
     * 새 품목 등록
     */
    public Long createItem(String itemCode, String itemName, String category, 
                          String description, String unit, Double unitCost, 
                          Integer minStock, Integer maxStock, String location) throws SQLException {
        
        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false); // 트랜잭션 시작
            
            // 1. 카테고리 ID 조회 또는 생성
            Long categoryId = getOrCreateCategory(conn, category);
            
            // 2. 품목 등록
            String itemSql = "INSERT INTO items (item_code, item_name, category_id, item_description, " +
                           "unit_of_measure, unit_cost, min_stock_level, max_stock_level, created_by) " +
                           "VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'SYSTEM')";
            
            PreparedStatement itemStmt = conn.prepareStatement(itemSql, new String[]{"item_id"});
            itemStmt.setString(1, itemCode);
            itemStmt.setString(2, itemName);
            itemStmt.setLong(3, categoryId);
            itemStmt.setString(4, description);
            itemStmt.setString(5, unit);
            itemStmt.setDouble(6, unitCost != null ? unitCost : 0.0);
            itemStmt.setInt(7, minStock != null ? minStock : 0);
            itemStmt.setInt(8, maxStock != null ? maxStock : 1000);
            
            int itemResult = itemStmt.executeUpdate();
            if (itemResult == 0) {
                conn.rollback();
                return null;
            }
            
            // 생성된 품목 ID 가져오기
            ResultSet rs = itemStmt.getGeneratedKeys();
            Long itemId = null;
            if (rs.next()) {
                itemId = rs.getLong(1);
            }
            rs.close();
            itemStmt.close();
            
            // 3. 재고 등록 (기본 부서에)
            String inventorySql = "INSERT INTO inventory (item_id, department_id, current_stock, " +
                                "reserved_stock, location_code, unit_cost, created_by) " +
                                "VALUES (?, 1, ?, 0, ?, ?, 'SYSTEM')";
            
            PreparedStatement invStmt = conn.prepareStatement(inventorySql);
            invStmt.setLong(1, itemId);
            invStmt.setInt(2, minStock != null ? minStock : 0);
            invStmt.setString(3, location != null ? location : "A-01-01");
            invStmt.setDouble(4, unitCost != null ? unitCost : 0.0);
            
            int invResult = invStmt.executeUpdate();
            invStmt.close();
            
            if (invResult > 0) {
                conn.commit();
                System.out.println("[InventoryDAO] 품목 등록 성공: " + itemName + " (ID: " + itemId + ")");
                return itemId;
            } else {
                conn.rollback();
                return null;
            }
            
        } catch (SQLException e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            throw e;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
    }
    
    /**
     * 카테고리 ID 조회 또는 생성
     */
    private Long getOrCreateCategory(Connection conn, String categoryName) throws SQLException {
        // 먼저 기존 카테고리 조회
        String selectSql = "SELECT category_id FROM item_categories WHERE category_name = ?";
        PreparedStatement selectStmt = conn.prepareStatement(selectSql);
        selectStmt.setString(1, categoryName);
        
        ResultSet rs = selectStmt.executeQuery();
        if (rs.next()) {
            Long categoryId = rs.getLong("category_id");
            rs.close();
            selectStmt.close();
            return categoryId;
        }
        rs.close();
        selectStmt.close();
        
        // 카테고리가 없으면 생성
        String insertSql = "INSERT INTO item_categories (category_code, category_name, description, created_by) " +
                          "VALUES (?, ?, ?, 'SYSTEM')";
        PreparedStatement insertStmt = conn.prepareStatement(insertSql, new String[]{"category_id"});
        
        String categoryCode = categoryName.substring(0, Math.min(3, categoryName.length())).toUpperCase();
        insertStmt.setString(1, categoryCode);
        insertStmt.setString(2, categoryName);
        insertStmt.setString(3, categoryName + " 카테고리");
        
        int result = insertStmt.executeUpdate();
        if (result == 0) {
            throw new SQLException("카테고리 생성 실패");
        }
        
        // 생성된 카테고리 ID 가져오기
        ResultSet newRs = insertStmt.getGeneratedKeys();
        Long newCategoryId = null;
        if (newRs.next()) {
            newCategoryId = newRs.getLong(1);
        }
        newRs.close();
        insertStmt.close();
        
        return newCategoryId;
    }
    
    /**
     * ResultSet을 Inventory 객체로 매핑
     */
    private Inventory mapResultSetToInventory(ResultSet rs) throws SQLException {
        Inventory inventory = new Inventory();
        
        // 필수 필드들만 안전하게 설정
        inventory.setInventoryId(rs.getLong("inventory_id"));
        inventory.setItemId(rs.getLong("item_id"));
        inventory.setItemName(rs.getString("item_name"));
        inventory.setCurrentStock(rs.getInt("current_stock"));
        
        // 기본값으로 설정
        inventory.setMinStock(10); // 기본 최소 재고량
        inventory.setMaxStock(1000); // 기본 최대 재고량
        inventory.setLocation(rs.getString("location_code"));
        inventory.setStatus("NORMAL"); // 기본 상태
        
        // null로 설정 (데이터베이스에 없는 필드들)
        inventory.setLastUpdated(null);
        inventory.setUpdatedBy(null);
        inventory.setUpdatedByName(rs.getString("dept_name")); // 부서명으로 대체
        inventory.setCreatedAt(null);
        inventory.setExpiryDate(null);
        inventory.setNotes(""); // 기본값
        
        return inventory;
    }
}
