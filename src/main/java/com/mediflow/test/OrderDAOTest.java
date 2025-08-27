package com.mediflow.test;

import com.mediflow.dao.OrderDAO;
import com.mediflow.model.Order;
import java.sql.SQLException;
import java.util.List;

/**
 * OrderDAO 전용 테스트 클래스
 */
public class OrderDAOTest {
    
    public static void main(String[] args) {
        System.out.println("=== OrderDAO 테스트 시작 ===");
        
        OrderDAO orderDAO = new OrderDAO();
        
        try {
            // 1. 주문 수 조회 테스트
            testOrderCount(orderDAO);
            
            // 2. 모든 활성 주문 조회 테스트
            testGetAllActiveOrders(orderDAO);
            
            // 3. 주문 ID로 조회 테스트
            testGetOrderById(orderDAO);
            
            // 4. 긴급 주문 조회 테스트
            testGetUrgentOrders(orderDAO);
            
            // 5. 연체 주문 조회 테스트
            testGetOverdueOrders(orderDAO);
            
            System.out.println("✅ 모든 OrderDAO 테스트 완료!");
            
        } catch (Exception e) {
            System.err.println("❌ OrderDAO 테스트 중 오류 발생: " + e.getMessage());
            e.printStackTrace();
        }
    }
    
    /**
     * 주문 수 조회 테스트
     */
    private static void testOrderCount(OrderDAO orderDAO) throws SQLException {
        System.out.println("\n--- 주문 수 조회 테스트 ---");
        
        int count = orderDAO.getOrderCount();
        System.out.println("✅ 전체 활성 주문 수: " + count + "개");
    }
    
    /**
     * 모든 활성 주문 조회 테스트
     */
    private static void testGetAllActiveOrders(OrderDAO orderDAO) throws SQLException {
        System.out.println("\n--- 모든 활성 주문 조회 테스트 ---");
        
        List<Order> orders = orderDAO.getAllActiveOrders();
        System.out.println("✅ 활성 주문 조회 성공: " + orders.size() + "개");
        
        if (!orders.isEmpty()) {
            System.out.println("첫 번째 주문 정보:");
            Order firstOrder = orders.get(0);
            System.out.println("  - ID: " + firstOrder.getOrderId());
            System.out.println("  - 번호: " + firstOrder.getOrderNumber());
            System.out.println("  - 공급업체 ID: " + firstOrder.getSupplierId());
            System.out.println("  - 부서 ID: " + firstOrder.getDepartmentId());
            System.out.println("  - 상태: " + firstOrder.getOrderStatus());
            System.out.println("  - 총액: " + firstOrder.getTotalAmount());
        }
    }
    
    /**
     * 주문 ID로 조회 테스트
     */
    private static void testGetOrderById(OrderDAO orderDAO) throws SQLException {
        System.out.println("\n--- 주문 ID로 조회 테스트 ---");
        
        // 먼저 주문 목록을 가져와서 첫 번째 주문의 ID를 사용
        List<Order> orders = orderDAO.getAllActiveOrders();
        if (!orders.isEmpty()) {
            Long orderId = orders.get(0).getOrderId();
            Order order = orderDAO.getOrderById(orderId);
            
            if (order != null) {
                System.out.println("✅ 주문 ID " + orderId + " 조회 성공");
                System.out.println("  - 번호: " + order.getOrderNumber());
                System.out.println("  - 상태: " + order.getOrderStatus());
            } else {
                System.out.println("❌ 주문 ID " + orderId + " 조회 실패");
            }
        } else {
            System.out.println("ℹ️ 조회할 주문이 없습니다.");
        }
    }
    
    /**
     * 긴급 주문 조회 테스트
     */
    private static void testGetUrgentOrders(OrderDAO orderDAO) throws SQLException {
        System.out.println("\n--- 긴급 주문 조회 테스트 ---");
        
        List<Order> urgentOrders = orderDAO.getUrgentOrders();
        System.out.println("✅ 긴급 주문 조회 성공: " + urgentOrders.size() + "개");
        
        if (!urgentOrders.isEmpty()) {
            System.out.println("긴급 주문 목록:");
            for (Order order : urgentOrders) {
                System.out.println("  - " + order.getOrderNumber() + " (" + order.getOrderStatus() + ")");
            }
        }
    }
    
    /**
     * 연체 주문 조회 테스트
     */
    private static void testGetOverdueOrders(OrderDAO orderDAO) throws SQLException {
        System.out.println("\n--- 연체 주문 조회 테스트 ---");
        
        List<Order> overdueOrders = orderDAO.getOverdueOrders();
        System.out.println("✅ 연체 주문 조회 성공: " + overdueOrders.size() + "개");
        
        if (!overdueOrders.isEmpty()) {
            System.out.println("연체 주문 목록:");
            for (Order order : overdueOrders) {
                System.out.println("  - " + order.getOrderNumber() + " (필요일: " + order.getRequiredDate() + ")");
            }
        }
    }
} 