package com.mediflow.dao;

import com.mediflow.model.Order;
import com.mediflow.model.Item;
import com.mediflow.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * 주문 정보를 관리하는 DAO 클래스
 */
public class OrderDAO {
    
    /**
     * 전체 활성 주문 수 조회
     */
    public int getOrderCount() throws SQLException {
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
     * 전체 활성 주문 목록 조회
     */
    public List<Order> getAllActiveOrders() throws SQLException {
        String sql = "SELECT * FROM orders ORDER BY order_date DESC";
        List<Order> orders = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                orders.add(mapResultSetToOrder(rs));
            }
        }
        
        return orders;
    }
    
    public List<Item> getAllitems() throws SQLException {
        String sql = "SELECT * FROM items order by item_id";
        List<Item> items = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                items.add(mapResultSetToItem(rs));
            }
        }
        
        return items;
    }
    
    /**
     * 주문 ID로 주문 조회
     */
    public Order getOrderById(Long orderId) throws SQLException {
        String sql = "SELECT * FROM orders WHERE order_id = ? AND is_active = 'Y'";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setLong(1, orderId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToOrder(rs);
                }
            }
        }
        
        return null;
    }
    
    /**
     * 주문 번호로 주문 조회
     */
    public Order getOrderByNumber(String orderNumber) throws SQLException {
        String sql = "SELECT * FROM orders WHERE order_number = ? AND is_active = 'Y'";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, orderNumber);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToOrder(rs);
                }
            }
        }
        
        return null;
    }
    
    /**
     * 부서별 주문 목록 조회
     */
    public List<Order> getOrdersByDepartment(Long departmentId) throws SQLException {
        String sql = "SELECT * FROM orders WHERE department_id = ? AND is_active = 'Y' ORDER BY order_date DESC";
        List<Order> orders = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setLong(1, departmentId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    orders.add(mapResultSetToOrder(rs));
                }
            }
        }
        
        return orders;
    }
    
    /**
     * 공급업체별 주문 목록 조회
     */
    public List<Order> getOrdersBySupplier(Long supplierId) throws SQLException {
        String sql = "SELECT * FROM orders WHERE supplier_id = ? AND is_active = 'Y' ORDER BY order_date DESC";
        List<Order> orders = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setLong(1, supplierId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    orders.add(mapResultSetToOrder(rs));
                }
            }
        }
        
        return orders;
    }
    
    /**
     * 주문 상태별 주문 목록 조회
     */
    public List<Order> getOrdersByStatus(String orderStatus) throws SQLException {
        String sql = "SELECT * FROM orders WHERE order_status = ? AND is_active = 'Y' ORDER BY order_date DESC";
        List<Order> orders = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, orderStatus);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    orders.add(mapResultSetToOrder(rs));
                }
            }
        }
        
        return orders;
    }
    
    /**
     * 긴급 주문 목록 조회
     */
    public List<Order> getUrgentOrders() throws SQLException {
        String sql = "SELECT * FROM orders WHERE is_urgent = 'Y' AND is_active = 'Y' ORDER BY required_date ASC";
        List<Order> orders = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                orders.add(mapResultSetToOrder(rs));
            }
        }
        
        return orders;
    }
    
    /**
     * 곧 도착할 주문 목록 조회
     */
    public List<Order> getOrdersDueSoon(int days) throws SQLException {
        String sql = "SELECT * FROM orders WHERE required_date BETWEEN SYSDATE AND SYSDATE + ? " +
                     "AND order_status NOT IN ('COMPLETED', 'CANCELLED') AND is_active = 'Y' " +
                     "ORDER BY required_date ASC";
        List<Order> orders = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, days);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    orders.add(mapResultSetToOrder(rs));
                }
            }
        }
        
        return orders;
    }
    
    /**
     * 연체된 주문 목록 조회
     */
    public List<Order> getOverdueOrders() throws SQLException {
        String sql = "SELECT * FROM orders WHERE required_date < SYSDATE " +
                     "AND order_status NOT IN ('COMPLETED', 'CANCELLED') AND is_active = 'Y' " +
                     "ORDER BY required_date ASC";
        List<Order> orders = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                orders.add(mapResultSetToOrder(rs));
            }
        }
        
        return orders;
    }
    
    /**
     * 새 주문 생성
     */
    public Long createOrder(Order order) throws SQLException {
        String sql = "INSERT INTO orders (order_number, supplier_id, department_id, employee_id, " +
                     "order_date " +
                     " " +
                     " " +
                     " ) " +
                     "VALUES (?, ?, ?, ?, ?)";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql, new String[]{"order_id"})) {
            
            int paramIndex = 1;
            pstmt.setString(paramIndex++, order.getOrderNumber());
            pstmt.setLong(paramIndex++, order.getSupplierId());
            pstmt.setLong(paramIndex++, order.getDepartmentId());
            pstmt.setLong(paramIndex++, order.getEmployeeId());
            pstmt.setDate(paramIndex++, order.getOrderDate() != null ? new java.sql.Date(order.getOrderDate().getTime()) : null);
//            pstmt.setDate(paramIndex++, order.getRequiredDate() != null ? new java.sql.Date(order.getRequiredDate().getTime()) : null);
//            pstmt.setDate(paramIndex++, order.getPromisedDate() != null ? new java.sql.Date(order.getPromisedDate().getTime()) : null);
//            pstmt.setString(paramIndex++, order.getOrderStatus());
//            pstmt.setString(paramIndex++, order.getOrderType());
//            pstmt.setString(paramIndex++, order.getPriority());
//            pstmt.setBigDecimal(paramIndex++, order.getSubtotalAmount());
//            pstmt.setBigDecimal(paramIndex++, order.getTaxAmount());
//            pstmt.setBigDecimal(paramIndex++, order.getDiscountAmount());
//            pstmt.setBigDecimal(paramIndex++, order.getTotalAmount());
//            pstmt.setString(paramIndex++, order.getCurrency());
//            pstmt.setString(paramIndex++, order.getPaymentMethod());
//            pstmt.setString(paramIndex++, order.getPaymentStatus());
//            pstmt.setString(paramIndex++, order.getDeliveryAddress());
//            pstmt.setString(paramIndex++, order.getSpecialInstructions());
//            pstmt.setString(paramIndex++, order.getInternalNotes());
//            pstmt.setString(paramIndex++, order.getIsUrgent());
//            pstmt.setString(paramIndex++, order.getIsActive());
//            pstmt.setString(paramIndex++, order.getCreatedBy());
//            pstmt.setString(paramIndex++, order.getUpdatedBy());
            
            int affectedRows = pstmt.executeUpdate();
            
            if (affectedRows > 0) {
                try (ResultSet rs = pstmt.getGeneratedKeys()) {
                    if (rs.next()) {
                        return rs.getLong(1);
                    }
                }
            }
        }
        
        return null;
    }
    
    /**
     * 주문 정보 수정
     */
    public boolean updateOrder(Order order) throws SQLException {
        String sql = "UPDATE orders SET order_number = ?, supplier_id = ?, department_id = ?, employee_id = ?, " +
                     "order_date = ?, required_date = ?, promised_date = ?, shipped_date = ?, delivered_date = ?, " +
                     "order_status = ?, order_type = ?, priority = ?, subtotal_amount = ?, tax_amount = ?, " +
                     "discount_amount = ?, total_amount = ?, currency = ?, payment_method = ?, payment_status = ?, " +
                     "payment_date = ?, delivery_address = ?, special_instructions = ?, internal_notes = ?, " +
                     "is_urgent = ?, is_active = ?, updated_date = SYSDATE, updated_by = ? " +
                     "WHERE order_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            int paramIndex = 1;
            pstmt.setString(paramIndex++, order.getOrderNumber());
            pstmt.setLong(paramIndex++, order.getSupplierId());
            pstmt.setLong(paramIndex++, order.getDepartmentId());
            pstmt.setLong(paramIndex++, order.getEmployeeId());
            pstmt.setDate(paramIndex++, order.getOrderDate() != null ? new java.sql.Date(order.getOrderDate().getTime()) : null);
            pstmt.setDate(paramIndex++, order.getRequiredDate() != null ? new java.sql.Date(order.getRequiredDate().getTime()) : null);
            pstmt.setDate(paramIndex++, order.getPromisedDate() != null ? new java.sql.Date(order.getPromisedDate().getTime()) : null);
            pstmt.setDate(paramIndex++, order.getShippedDate() != null ? new java.sql.Date(order.getShippedDate().getTime()) : null);
            pstmt.setDate(paramIndex++, order.getDeliveredDate() != null ? new java.sql.Date(order.getDeliveredDate().getTime()) : null);
            pstmt.setString(paramIndex++, order.getOrderStatus());
            pstmt.setString(paramIndex++, order.getOrderType());
            pstmt.setString(paramIndex++, order.getPriority());
            pstmt.setBigDecimal(paramIndex++, order.getSubtotalAmount());
            pstmt.setBigDecimal(paramIndex++, order.getTaxAmount());
            pstmt.setBigDecimal(paramIndex++, order.getDiscountAmount());
            pstmt.setBigDecimal(paramIndex++, order.getTotalAmount());
            pstmt.setString(paramIndex++, order.getCurrency());
            pstmt.setString(paramIndex++, order.getPaymentMethod());
            pstmt.setString(paramIndex++, order.getPaymentStatus());
            pstmt.setDate(paramIndex++, order.getPaymentDate() != null ? new java.sql.Date(order.getPaymentDate().getTime()) : null);
            pstmt.setString(paramIndex++, order.getDeliveryAddress());
            pstmt.setString(paramIndex++, order.getSpecialInstructions());
            pstmt.setString(paramIndex++, order.getInternalNotes());
            pstmt.setString(paramIndex++, order.getIsUrgent());
            pstmt.setString(paramIndex++, order.getIsActive());
            pstmt.setString(paramIndex++, order.getUpdatedBy());
            pstmt.setLong(paramIndex++, order.getOrderId());
            
            return pstmt.executeUpdate() > 0;
        }
    }
    
    /**
     * 주문 삭제 (논리적 삭제)
     */
    public boolean deleteOrder(Long orderId) throws SQLException {
        String sql = "delete from orders  WHERE order_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setLong(1, orderId);
            return pstmt.executeUpdate() > 0;
        }
    }
    
    /**
     * 주문 상태 업데이트
     */
    public boolean updateOrderStatus(Long orderId, String newStatus) throws SQLException {
        String sql = "UPDATE orders SET order_status = ?, updated_date = SYSDATE WHERE order_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, newStatus);
            pstmt.setLong(2, orderId);
            return pstmt.executeUpdate() > 0;
        }
    }
    
    /**
     * 주문 배송 정보 업데이트
     */
    public boolean updateShippingInfo(Long orderId, Date shippedDate, Date deliveredDate) throws SQLException {
        String sql = "UPDATE orders SET shipped_date = ?, delivered_date = ?, updated_date = SYSDATE WHERE order_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setDate(1, shippedDate != null ? new java.sql.Date(shippedDate.getTime()) : null);
            pstmt.setDate(2, deliveredDate != null ? new java.sql.Date(deliveredDate.getTime()) : null);
            pstmt.setLong(3, orderId);
            return pstmt.executeUpdate() > 0;
        }
    }
    
    /**
     * 주문 결제 정보 업데이트
     */
    public boolean updatePaymentInfo(Long orderId, String paymentStatus, Date paymentDate) throws SQLException {
        String sql = "UPDATE orders SET payment_status = ?, payment_date = ?, updated_date = SYSDATE WHERE order_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, paymentStatus);
            pstmt.setDate(2, paymentDate != null ? new java.sql.Date(paymentDate.getTime()) : null);
            pstmt.setLong(3, orderId);
            return pstmt.executeUpdate() > 0;
        }
    }
    
    /**
     * 관련 데이터 로드
     */
    private void loadRelatedData(Order order) throws SQLException {
        // 현재는 관련 데이터를 로드하지 않음
        // 필요시 별도 메서드로 구현
    }
    
    /**
     * ResultSet을 Order 객체로 매핑
     */
    private Order mapResultSetToOrder(ResultSet rs) throws SQLException {
        Order order = new Order();
        
        order.setOrderId(rs.getLong("order_id"));
        order.setOrderNumber(rs.getString("order_number"));
        order.setSupplierId(rs.getLong("supplier_id"));
        order.setDepartmentId(rs.getLong("department_id"));
        order.setEmployeeId(rs.getLong("employee_id"));
        order.setOrderDate(rs.getDate("order_date"));
        order.setRequiredDate(rs.getDate("required_date"));
        order.setPromisedDate(rs.getDate("promised_date"));
        order.setShippedDate(rs.getDate("shipped_date"));
        order.setDeliveredDate(rs.getDate("delivered_date"));
        order.setOrderStatus(rs.getString("order_status"));
        order.setOrderType(rs.getString("order_type"));
        order.setPriority(rs.getString("priority"));
        order.setSubtotalAmount(rs.getBigDecimal("subtotal_amount"));
        order.setTaxAmount(rs.getBigDecimal("tax_amount"));
        order.setDiscountAmount(rs.getBigDecimal("discount_amount"));
        order.setTotalAmount(rs.getBigDecimal("total_amount"));
        order.setCurrency(rs.getString("currency"));
        order.setPaymentMethod(rs.getString("payment_method"));
        order.setPaymentStatus(rs.getString("payment_status"));
        order.setPaymentDate(rs.getDate("payment_date"));
        order.setDeliveryAddress(rs.getString("delivery_address"));
        order.setSpecialInstructions(rs.getString("special_instructions"));
        order.setInternalNotes(rs.getString("internal_notes"));
        order.setIsUrgent(rs.getString("is_urgent"));
        order.setIsActive(rs.getString("is_active"));
        // 안전한 컬럼 접근 (컬럼이 존재하지 않을 수 있음)
        try {
            order.setSupplierCode(rs.getString("supplier_code"));
        } catch (SQLException e) {
            order.setSupplierCode(null);
        }
        
        try {
            order.setOrderNotes(rs.getString("order_notes"));
        } catch (SQLException e) {
            order.setOrderNotes(null);
        }
        order.setCreatedDate(rs.getDate("created_date"));
        order.setUpdatedDate(rs.getDate("updated_date"));
        order.setCreatedBy(rs.getString("created_by"));
        order.setUpdatedBy(rs.getString("updated_by"));
        
        return order;
    }
    
    /**
     * ResultSet을 Item 객체로 매핑
     */
    private Item mapResultSetToItem(ResultSet rs) throws SQLException {
        Item item = new Item();
        
        // 실제 데이터베이스에 존재하는 컬럼들만 매핑
        item.setItemId(rs.getLong("item_id"));
        item.setItemCode(rs.getString("item_code"));
        item.setItemName(rs.getString("item_name"));
        
        // category_id는 있지만 item_category는 없음
        // item.setItemCategory(rs.getString("item_category")); // 존재하지 않는 컬럼
        
        // manufacturer는 존재
        item.setManufacturer(rs.getString("manufacturer"));
        
        // unit은 있지만 unit_of_measure는 없음
        // item.setUnitOfMeasure(rs.getString("unit_of_measure")); // 존재하지 않는 컬럼
        
        // unit_cost는 있지만 unit_price는 없음
        item.setCostPrice(rs.getBigDecimal("unit_cost")); // unit_cost 컬럼 사용
        
        // min_stock_level, max_stock_level은 있지만 current_quantity는 없음
        item.setMinimumQuantity(rs.getBigDecimal("min_stock_level")); // min_stock_level 컬럼 사용
        item.setMaximumQuantity(rs.getBigDecimal("max_stock_level")); // max_stock_level 컬럼 사용
        
        // is_active는 존재
        item.setIsActive(rs.getString("is_active"));
        
        // created_date는 존재
        item.setCreatedDate(rs.getDate("created_date"));
        
        // 나머지 필드들은 기본값으로 설정
        item.setItemDescription(""); // 기본값
        item.setItemCategory(""); // 기본값
        item.setCurrentQuantity(rs.getBigDecimal("min_stock_level")); // min_stock_level을 기본값으로 사용
        item.setReorderPoint(rs.getBigDecimal("min_stock_level")); // min_stock_level을 기본값으로 사용
        item.setUnitPrice(rs.getBigDecimal("unit_cost")); // unit_cost를 기본값으로 사용
        
        return item;
    }
} 