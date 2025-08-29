package com.mediflow.dao;

import com.mediflow.model.OrderItem;
import com.mediflow.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * 주문 항목 데이터 접근 객체
 * DBUtil을 사용하여 기존 DB 연결 방식과 통일
 */
public class OrderItemDAO {
    
    /**
     * 주문 ID로 주문 항목들 조회
     */
    public List<OrderItem> getOrderItemsByOrderId(Long orderId) throws SQLException {
        List<OrderItem> orderItems = new ArrayList<>();
        String sql = "SELECT * FROM order_items WHERE order_id = ? ORDER BY line_number";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setLong(1, orderId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    orderItems.add(mapResultSetToOrderItem(rs));
                }
            }
        }
        
        return orderItems;
    }
    
    public List<OrderItem> getAllOrderItems() throws SQLException {
        List<OrderItem> orderItems = new ArrayList<>();
        String sql = "SELECT * FROM order_items  ORDER BY order_id";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
                       
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    orderItems.add(mapResultSetToOrderItem(rs));
                }
            }
        }
        
        return orderItems;
    }
    
    /**
     * 주문 항목 ID로 조회
     */
    public OrderItem getOrderItemById(Long orderItemId) throws SQLException {
        String sql = "SELECT * FROM order_items WHERE order_item_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setLong(1, orderItemId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToOrderItem(rs);
                }
            }
        }
        
        return null;
    }
    
    /**
     * 품목 코드로 주문 항목들 조회
     */
    public List<OrderItem> getOrderItemsByItemCode(String itemCode) throws SQLException {
        List<OrderItem> orderItems = new ArrayList<>();
        String sql = "SELECT * FROM order_items WHERE item_code = ? ORDER BY created_date DESC";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, itemCode);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    orderItems.add(mapResultSetToOrderItem(rs));
                }
            }
        }
        
        return orderItems;
    }
    
    /**
     * 품목 카테고리별 주문 항목들 조회
     */
    public List<OrderItem> getOrderItemsByCategory(String itemCategory) throws SQLException {
        List<OrderItem> orderItems = new ArrayList<>();
        String sql = "SELECT * FROM order_items WHERE item_category = ? ORDER BY created_date DESC";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, itemCategory);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    orderItems.add(mapResultSetToOrderItem(rs));
                }
            }
        }
        
        return orderItems;
    }
    
    /**
     * 주문 항목 상태별 조회
     */
    public List<OrderItem> getOrderItemsByStatus(String itemStatus) throws SQLException {
        List<OrderItem> orderItems = new ArrayList<>();
        String sql = "SELECT * FROM order_items WHERE item_status = ? ORDER BY created_date DESC";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, itemStatus);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    orderItems.add(mapResultSetToOrderItem(rs));
                }
            }
        }
        
        return orderItems;
    }
    
    /**
     * 품질 상태별 주문 항목들 조회
     */
    public List<OrderItem> getOrderItemsByQualityStatus(String qualityStatus) throws SQLException {
        List<OrderItem> orderItems = new ArrayList<>();
        String sql = "SELECT * FROM order_items WHERE quality_status = ? ORDER BY created_date DESC";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, qualityStatus);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    orderItems.add(mapResultSetToOrderItem(rs));
                }
            }
        }
        
        return orderItems;
    }
    
    /**
     * 만료 예정인 주문 항목들 조회
     */
    public List<OrderItem> getOrderItemsExpiringSoon(int days) throws SQLException {
        List<OrderItem> orderItems = new ArrayList<>();
        String sql = "SELECT * FROM order_items WHERE expiry_date <= SYSDATE + ? AND expiry_date > SYSDATE " +
                    "ORDER BY expiry_date ASC";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, days);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    orderItems.add(mapResultSetToOrderItem(rs));
                }
            }
        }
        
        return orderItems;
    }
    
    /**
     * 만료된 주문 항목들 조회
     */
    public List<OrderItem> getExpiredOrderItems() throws SQLException {
        List<OrderItem> orderItems = new ArrayList<>();
        String sql = "SELECT * FROM order_items WHERE expiry_date < SYSDATE ORDER BY expiry_date ASC";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                orderItems.add(mapResultSetToOrderItem(rs));
            }
        }
        
        return orderItems;
    }
    
    /**
     * 주문 항목 등록
     */
    public Long createOrderItem(OrderItem orderItem) throws SQLException {
        String sql = "INSERT INTO order_items (order_id, item_code, item_name, " +
                    "ordered_quantity, unit_price, line_total) " +
                    "VALUES (?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql, new String[]{"order_item_id"})) {
            
            int paramIndex = 1;
            pstmt.setLong(paramIndex++, orderItem.getOrderId());
//            pstmt.setInt(paramIndex++, orderItem.getLineNumber());
            pstmt.setString(paramIndex++, orderItem.getItemCode());
            pstmt.setString(paramIndex++, orderItem.getItemName());
//            pstmt.setString(paramIndex++, orderItem.getItemCategory());
//            pstmt.setString(paramIndex++, orderItem.getItemDescription());
//            pstmt.setString(paramIndex++, orderItem.getManufacturer());
//            pstmt.setString(paramIndex++, orderItem.getModelNumber());
//            pstmt.setString(paramIndex++, orderItem.getBatchLotNumber());
//            pstmt.setDate(paramIndex++, orderItem.getExpiryDate() != null ? 
//                new java.sql.Date(orderItem.getExpiryDate().getTime()) : null);
//            pstmt.setString(paramIndex++, orderItem.getUnitOfMeasure());
            // ordered_quantity 설정 (이미 BigDecimal)
            pstmt.setBigDecimal(paramIndex++, orderItem.getOrderedQuantity());
//            pstmt.setBigDecimal(paramIndex++, orderItem.getReceivedQuantity());
            pstmt.setBigDecimal(paramIndex++, orderItem.getUnitPrice());
            
            // line_total 계산 및 설정
            java.math.BigDecimal lineTotal = orderItem.getUnitPrice().multiply(orderItem.getOrderedQuantity());
            pstmt.setBigDecimal(paramIndex++, lineTotal);
//            pstmt.setBigDecimal(paramIndex++, orderItem.getDiscountPercent());
//            pstmt.setBigDecimal(paramIndex++, orderItem.getDiscountAmount());
//            pstmt.setBigDecimal(paramIndex++, orderItem.getTaxPercent());
//            pstmt.setBigDecimal(paramIndex++, orderItem.getTaxAmount());
//            pstmt.setBigDecimal(paramIndex++, orderItem.getLineTotal());
//            pstmt.setString(paramIndex++, orderItem.getItemStatus());
//            pstmt.setString(paramIndex++, orderItem.getQualityStatus());
//            pstmt.setString(paramIndex++, orderItem.getStorageLocation());
//            pstmt.setString(paramIndex++, orderItem.getStorageConditions());
//            pstmt.setString(paramIndex++, orderItem.getHandlingInstructions());
//            pstmt.setString(paramIndex++, orderItem.getRegulatoryInfo());
//            pstmt.setString(paramIndex++, orderItem.getIsControlledSubstance());
//            pstmt.setString(paramIndex++, orderItem.getRequiresPrescription());
//            pstmt.setString(paramIndex++, orderItem.getIsHazardous());
//            pstmt.setInt(paramIndex++, orderItem.getShelfLifeDays());
//            pstmt.setBigDecimal(paramIndex++, orderItem.getMinimumStockLevel());
//            pstmt.setBigDecimal(paramIndex++, orderItem.getMaximumStockLevel());
//            pstmt.setBigDecimal(paramIndex++, orderItem.getReorderPoint());
//            pstmt.setString(paramIndex++, orderItem.getItemNotes());
//            pstmt.setDate(paramIndex++, new java.sql.Date(orderItem.getCreatedDate().getTime()));
//            pstmt.setDate(paramIndex++, new java.sql.Date(orderItem.getUpdatedDate().getTime()));
//            pstmt.setString(paramIndex++, orderItem.getCreatedBy());
//            pstmt.setString(paramIndex++, orderItem.getUpdatedBy());
            
            int affectedRows = pstmt.executeUpdate();
            if (affectedRows == 0) {
                throw new SQLException("주문 항목 생성 실패");
            }
            
            try (ResultSet generatedKeys = pstmt.getGeneratedKeys()) {
                if (generatedKeys.next()) {
                    return generatedKeys.getLong(1);
                } else {
                    throw new SQLException("주문 항목 ID 생성 실패");
                }
            }
        }
    }
    
    /**
     * 주문 항목 수정
     */
    public boolean updateOrderItem(OrderItem orderItem) throws SQLException {
        String sql = "UPDATE order_items SET order_id = ?, line_number = ?, item_code = ?, item_name = ?, " +
                    "item_category = ?, item_description = ?, manufacturer = ?, model_number = ?, " +
                    "batch_lot_number = ?, expiry_date = ?, unit_of_measure = ?, ordered_quantity = ?, " +
                    "received_quantity = ?, unit_price = ?, discount_percent = ?, discount_amount = ?, " +
                    "tax_percent = ?, tax_amount = ?, line_total = ?, item_status = ?, quality_status = ?, " +
                    "storage_location = ?, storage_conditions = ?, handling_instructions = ?, regulatory_info = ?, " +
                    "is_controlled_substance = ?, requires_prescription = ?, is_hazardous = ?, shelf_life_days = ?, " +
                    "minimum_stock_level = ?, maximum_stock_level = ?, reorder_point = ?, item_notes = ?, " +
                    "updated_date = ?, updated_by = ? WHERE order_item_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            int paramIndex = 1;
            pstmt.setLong(paramIndex++, orderItem.getOrderId());
            pstmt.setInt(paramIndex++, orderItem.getLineNumber());
            pstmt.setString(paramIndex++, orderItem.getItemCode());
            pstmt.setString(paramIndex++, orderItem.getItemName());
            pstmt.setString(paramIndex++, orderItem.getItemCategory());
            pstmt.setString(paramIndex++, orderItem.getItemDescription());
            pstmt.setString(paramIndex++, orderItem.getManufacturer());
            pstmt.setString(paramIndex++, orderItem.getModelNumber());
            pstmt.setString(paramIndex++, orderItem.getBatchLotNumber());
            pstmt.setDate(paramIndex++, orderItem.getExpiryDate() != null ? 
                new java.sql.Date(orderItem.getExpiryDate().getTime()) : null);
            pstmt.setString(paramIndex++, orderItem.getUnitOfMeasure());
            pstmt.setBigDecimal(paramIndex++, orderItem.getOrderedQuantity());
            pstmt.setBigDecimal(paramIndex++, orderItem.getReceivedQuantity());
            pstmt.setBigDecimal(paramIndex++, orderItem.getUnitPrice());
            pstmt.setBigDecimal(paramIndex++, orderItem.getDiscountPercent());
            pstmt.setBigDecimal(paramIndex++, orderItem.getDiscountAmount());
            pstmt.setBigDecimal(paramIndex++, orderItem.getTaxPercent());
            pstmt.setBigDecimal(paramIndex++, orderItem.getTaxAmount());
            pstmt.setBigDecimal(paramIndex++, orderItem.getLineTotal());
            pstmt.setString(paramIndex++, orderItem.getItemStatus());
            pstmt.setString(paramIndex++, orderItem.getQualityStatus());
            pstmt.setString(paramIndex++, orderItem.getStorageLocation());
            pstmt.setString(paramIndex++, orderItem.getStorageConditions());
            pstmt.setString(paramIndex++, orderItem.getHandlingInstructions());
            pstmt.setString(paramIndex++, orderItem.getRegulatoryInfo());
            pstmt.setString(paramIndex++, orderItem.getIsControlledSubstance());
            pstmt.setString(paramIndex++, orderItem.getRequiresPrescription());
            pstmt.setString(paramIndex++, orderItem.getIsHazardous());
            pstmt.setInt(paramIndex++, orderItem.getShelfLifeDays());
            pstmt.setBigDecimal(paramIndex++, orderItem.getMinimumStockLevel());
            pstmt.setBigDecimal(paramIndex++, orderItem.getMaximumStockLevel());
            pstmt.setBigDecimal(paramIndex++, orderItem.getReorderPoint());
            pstmt.setString(paramIndex++, orderItem.getItemNotes());
            pstmt.setDate(paramIndex++, new java.sql.Date(orderItem.getUpdatedDate().getTime()));
            pstmt.setString(paramIndex++, orderItem.getUpdatedBy());
            pstmt.setLong(paramIndex++, orderItem.getOrderItemId());
            
            return pstmt.executeUpdate() > 0;
        }
    }
    
    /**
     * 주문 항목 상태 업데이트
     */
    public boolean updateOrderItemStatus(Long orderItemId, String newStatus) throws SQLException {
        String sql = "UPDATE order_items SET item_status = ?, updated_date = SYSDATE, updated_by = ? WHERE order_item_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, newStatus);
            pstmt.setString(2, "SYSTEM");
            pstmt.setLong(3, orderItemId);
            
            return pstmt.executeUpdate() > 0;
        }
    }
    
    /**
     * 품질 상태 업데이트
     */
    public boolean updateQualityStatus(Long orderItemId, String newQualityStatus) throws SQLException {
        String sql = "UPDATE order_items SET quality_status = ?, updated_date = SYSDATE, updated_by = ? WHERE order_item_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, newQualityStatus);
            pstmt.setString(2, "SYSTEM");
            pstmt.setLong(3, orderItemId);
            
            return pstmt.executeUpdate() > 0;
        }
    }
    
    /**
     * 수령 수량 업데이트
     */
    public boolean updateReceivedQuantity(Long orderItemId, java.math.BigDecimal receivedQuantity) throws SQLException {
        String sql = "UPDATE order_items SET received_quantity = ?, updated_date = SYSDATE, updated_by = ? WHERE order_item_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setBigDecimal(1, receivedQuantity);
            pstmt.setString(2, "SYSTEM");
            pstmt.setLong(3, orderItemId);
            
            return pstmt.executeUpdate() > 0;
        }
    }
    
    /**
     * 주문 항목 삭제
     */
    public boolean deleteOrderItem(Long orderItemId) throws SQLException {
        String sql = "DELETE FROM order_items WHERE order_item_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setLong(1, orderItemId);
            
            return pstmt.executeUpdate() > 0;
        }
    }
    
    /**
     * 주문 ID로 모든 주문 항목 삭제
     */
    public boolean deleteOrderItemsByOrderId(Long orderId) throws SQLException {
        String sql = "DELETE FROM order_items WHERE order_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setLong(1, orderId);
            
            return pstmt.executeUpdate() > 0;
        }
    }
    
    /**
     * 주문 항목 수 조회
     */
    public int getOrderItemCount() throws SQLException {
        String sql = "SELECT COUNT(*) FROM order_items";
        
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
     * 주문 ID별 주문 항목 수 조회
     */
    public int getOrderItemCountByOrderId(Long orderId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM order_items WHERE order_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setLong(1, orderId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        
        return 0;
    }
    
    /**
     * ResultSet을 OrderItem 객체로 매핑
     */
    private OrderItem mapResultSetToOrderItem(ResultSet rs) throws SQLException {
        OrderItem orderItem = new OrderItem();
        
        orderItem.setOrderItemId(rs.getLong("order_item_id"));
        orderItem.setOrderId(rs.getLong("order_id"));
        orderItem.setLineNumber(rs.getInt("line_number"));
        orderItem.setItemCode(rs.getString("item_code"));
        orderItem.setItemName(rs.getString("item_name"));
        orderItem.setItemCategory(rs.getString("item_category"));
        orderItem.setItemDescription(rs.getString("item_description"));
        orderItem.setManufacturer(rs.getString("manufacturer"));
//        orderItem.setModelNumber(rs.getString("model_number"));
//        orderItem.setBatchLotNumber(rs.getString("batch_lot_number"));
//        orderItem.setExpiryDate(rs.getDate("expiry_date"));
        orderItem.setUnitOfMeasure(rs.getString("unit_of_measure"));
        orderItem.setOrderedQuantity(rs.getBigDecimal("ordered_quantity"));
//        orderItem.setReceivedQuantity(rs.getBigDecimal("received_quantity"));
        orderItem.setUnitPrice(rs.getBigDecimal("unit_price"));
//        orderItem.setDiscountPercent(rs.getBigDecimal("discount_percent"));
//        orderItem.setDiscountAmount(rs.getBigDecimal("discount_amount"));
//        orderItem.setTaxPercent(rs.getBigDecimal("tax_percent"));
//        orderItem.setTaxAmount(rs.getBigDecimal("tax_amount"));
        orderItem.setLineTotal(rs.getBigDecimal("line_total"));
        orderItem.setItemStatus(rs.getString("item_status"));
//        orderItem.setQualityStatus(rs.getString("quality_status"));
//        orderItem.setStorageLocation(rs.getString("storage_location"));
//        orderItem.setStorageConditions(rs.getString("storage_conditions"));
//        orderItem.setHandlingInstructions(rs.getString("handling_instructions"));
//        orderItem.setRegulatoryInfo(rs.getString("regulatory_info"));
//        orderItem.setIsControlledSubstance(rs.getString("is_controlled_substance"));
//        orderItem.setRequiresPrescription(rs.getString("requires_prescription"));
//        orderItem.setIsHazardous(rs.getString("is_hazardous"));
//        orderItem.setShelfLifeDays(rs.getInt("shelf_life_days"));
//        orderItem.setMinimumStockLevel(rs.getBigDecimal("minimum_stock_level"));
//        orderItem.setMaximumStockLevel(rs.getBigDecimal("maximum_stock_level"));
//        orderItem.setReorderPoint(rs.getBigDecimal("reorder_point"));
        orderItem.setItemNotes(rs.getString("item_notes"));
//        orderItem.setQuantity(rs.getString("quantity"));
        orderItem.setCreatedDate(rs.getDate("created_date"));
//        orderItem.setUpdatedDate(rs.getDate("updated_date"));
//        orderItem.setCreatedBy(rs.getString("created_by"));
//        orderItem.setUpdatedBy(rs.getString("updated_by"));
        
        return orderItem;
    }
} 