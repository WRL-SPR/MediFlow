// /src/main/java/com/mediflow/controller/order/OrderServlet.java
package com.mediflow.controller.order;

import com.mediflow.controller.BaseServlet;
import com.mediflow.dao.DepartmentDAO;
import com.mediflow.dao.EmployeeDAO;
import com.mediflow.dao.OrderDAO;
import com.mediflow.dao.OrderItemDAO;
import com.mediflow.dao.SupplierDAO;

import com.mediflow.model.Order;
import com.mediflow.model.OrderItem;
import com.mediflow.model.Supplier;
import com.mediflow.model.Department;
import com.mediflow.model.Employee;
import com.mediflow.model.Item;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;
import java.sql.SQLException;
import java.util.Date;
import java.util.List;
import java.math.BigDecimal;

public class OrderServlet extends BaseServlet {
    private OrderDAO orderDAO;
    private OrderItemDAO orderItemDAO;
    private SupplierDAO supplierDAO;
    private DepartmentDAO departmentDAO;
    private EmployeeDAO employeeDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        this.orderDAO = new OrderDAO();
        this.orderItemDAO = new OrderItemDAO();
        this.supplierDAO = new SupplierDAO();
        this.departmentDAO = new DepartmentDAO();
        this.employeeDAO = new EmployeeDAO();
    }

    @Override
    protected void handleGet(HttpServletRequest req, HttpServletResponse resp, String action) throws Exception {
        // 로그인 체크는 BaseServlet에서 처리됨
        
        switch (action) {
            case "list":
                handleOrderList(req, resp);
                break;
            case "form":
                handleOrderForm(req, resp);
                break;
            case "view":
                handleOrderView(req, resp);
                break;
            case "edit":
                handleOrderEdit(req, resp);
                break;
            case "delete":
                handleOrderDelete(req, resp);
                break;
            case "pending":
                handlePendingOrders(req, resp);
                break;
            case "urgent":
                handleUrgentOrders(req, resp);
                break;
            default:
                handleOrderMain(req, resp);
                break;
        }
    }

    @Override
    protected void handlePost(HttpServletRequest req, HttpServletResponse resp, String action) throws Exception {
        switch (action) {
            case "save":
                handleOrderSave(req, resp);
                break;
            case "update-status":
                handleOrderStatusUpdate(req, resp);
                break;
            default:
                setErrorMessage(req, "잘못된 요청입니다.");
                redirectTo(resp, req.getContextPath() + "/order?action=list");
                break;
        }
    }

    /**
     * 주문 관리 메인 페이지
     */
    private void handleOrderMain(HttpServletRequest req, HttpServletResponse resp) throws Exception {
        try {
            int totalOrderCount = orderDAO.getOrderCount();
            int pendingOrderCount = orderDAO.getOrdersByStatus("PENDING").size();
            int urgentOrderCount = orderDAO.getUrgentOrders().size();
            
            req.setAttribute("totalOrderCount", totalOrderCount);
            req.setAttribute("pendingOrderCount", pendingOrderCount);
            req.setAttribute("urgentOrderCount", urgentOrderCount);
            
            forwardToJSP(req, resp, "/jsp/order/order-main.jsp");
        } catch (SQLException e) {
            setErrorMessage(req, "주문 통계 조회 중 오류가 발생했습니다.");
            e.printStackTrace();
            forwardToJSP(req, resp, "/jsp/order/order-main.jsp");
        }
    }

    /**
     * 주문 목록 조회
     */
    private void handleOrderList(HttpServletRequest req, HttpServletResponse resp) throws Exception {
        try {
            System.out.println("=== OrderServlet.handleOrderList() 시작 ===");
            
            List<Order> orderList = orderDAO.getAllActiveOrders();
            System.out.println("OrderDAO에서 가져온 주문 수: " + (orderList != null ? orderList.size() : "null"));
            
            req.setAttribute("orderList", orderList);
            System.out.println("request에 orderList 속성 설정 완료");
            
            forwardToJSP(req, resp, "/jsp/order/order-list.jsp");
            System.out.println("=== OrderServlet.handleOrderList() 완료 ===");
        } catch (SQLException e) {
            System.err.println("주문 목록 조회 중 SQL 오류: " + e.getMessage());
            setErrorMessage(req, "주문 목록 조회 중 오류가 발생했습니다.");
            e.printStackTrace();
            forwardToJSP(req, resp, "/jsp/order/order-list.jsp");
        } catch (Exception e) {
            System.err.println("주문 목록 조회 중 일반 오류: " + e.getMessage());
            setErrorMessage(req, "주문 목록 조회 중 오류가 발생했습니다.");
            e.printStackTrace();
            forwardToJSP(req, resp, "/jsp/order/order-list.jsp");
        }
    }

    /**
     * 주문 등록/수정 폼
     */
    private void handleOrderForm(HttpServletRequest req, HttpServletResponse resp) throws Exception {
        try {
            // 공급업체 목록 로드
            List<Supplier> suppliers = supplierDAO.getAllActiveSuppliers();
            req.setAttribute("suppliers", suppliers);
            
            // 부서 목록 로드
            List<Department> departments = departmentDAO.getAllDepartments();
            req.setAttribute("departments", departments);
            
            // 직원 목록 로드
            List<Employee> employees = employeeDAO.getAllActiveEmployees();
            req.setAttribute("employees", employees);
            
            List<Item> allItems = orderDAO.getAllitems();
            req.setAttribute("allItems", allItems);
            
            
            // 수정인 경우 기존 주문 정보 로드
            String orderIdParam = req.getParameter("id");
            if (orderIdParam != null && !orderIdParam.isEmpty()) {
                Long orderId = Long.parseLong(orderIdParam);
                Order order = orderDAO.getOrderById(orderId);
                if (order != null) {
                    req.setAttribute("order", order);
                    
                    // 주문 항목도 로드
                    List<OrderItem> orderItems = orderItemDAO.getOrderItemsByOrderId(orderId);
                    req.setAttribute("orderItems", orderItems);
                }
            }
            
            forwardToJSP(req, resp, "/jsp/order/order-form.jsp");
        } catch (SQLException e) {
            setErrorMessage(req, "주문 폼 로드 중 오류가 발생했습니다.");
            e.printStackTrace();
            forwardToJSP(req, resp, "/jsp/order/order-form.jsp");
        }
    }

    /**
     * 주문 상세 조회
     */
    private void handleOrderView(HttpServletRequest req, HttpServletResponse resp) throws Exception {
        String orderIdParam = req.getParameter("id");
        if (orderIdParam == null || orderIdParam.isEmpty()) {
            setErrorMessage(req, "주문 ID가 필요합니다.");
            redirectTo(resp, req.getContextPath() + "/order?action=list");
            return;
        }

        try {
            Long orderId = Long.parseLong(orderIdParam);
            Order order = orderDAO.getOrderById(orderId);
            
            if (order == null) {
                setErrorMessage(req, "주문을 찾을 수 없습니다.");
                redirectTo(resp, req.getContextPath() + "/order?action=list");
                return;
            }

            // 주문 항목 로드
            List<OrderItem> orderItems = orderItemDAO.getOrderItemsByOrderId(orderId);
            
            // 공급업체 정보 로드
            Supplier supplier = supplierDAO.getSupplierById(order.getSupplierId());
            
            req.setAttribute("order", order);
            req.setAttribute("orderItems", orderItems);
            req.setAttribute("supplier", supplier);
            
            forwardToJSP(req, resp, "/jsp/order/order-detail.jsp");
        } catch (SQLException e) {
            setErrorMessage(req, "주문 상세 조회 중 오류가 발생했습니다.");
            e.printStackTrace();
            redirectTo(resp, req.getContextPath() + "/order?action=list");
        }
    }

    /**
     * 주문 수정
     */
    private void handleOrderEdit(HttpServletRequest req, HttpServletResponse resp) throws Exception {
        handleOrderForm(req, resp); // 폼과 동일한 로직
    }

    /**
     * 주문 삭제
     */
    private void handleOrderDelete(HttpServletRequest req, HttpServletResponse resp) throws Exception {
        String message;
        try {
            Long orderId = Long.parseLong(req.getParameter("id"));
            boolean isDeleted = orderDAO.deleteOrder(orderId);
            
            if (isDeleted) {
                message = "successMessage=" + URLEncoder.encode("주문이 성공적으로 삭제되었습니다.", "UTF-8");
            } else {
                message = "errorMessage=" + URLEncoder.encode("주문 삭제에 실패했습니다.", "UTF-8");
            }
        } catch (Exception e) {
            message = "errorMessage=" + URLEncoder.encode("주문 삭제 중 오류가 발생했습니다: " + e.getMessage(), "UTF-8");
            e.printStackTrace();
        }
        
        redirectTo(resp, req.getContextPath() + "/order?action=list&" + message);
    }

    /**
     * 승인 대기 주문 목록
     */
    private void handlePendingOrders(HttpServletRequest req, HttpServletResponse resp) throws Exception {
        try {
            List<Order> pendingOrderList = orderDAO.getOrdersByStatus("PENDING");
            req.setAttribute("pendingOrderList", pendingOrderList);
            forwardToJSP(req, resp, "/jsp/order/order-pending.jsp");
        } catch (SQLException e) {
            setErrorMessage(req, "승인 대기 주문 조회 중 오류가 발생했습니다.");
            e.printStackTrace();
            forwardToJSP(req, resp, "/jsp/order/order-pending.jsp");
        }
    }

    /**
     * 긴급 주문 목록
     */
    private void handleUrgentOrders(HttpServletRequest req, HttpServletResponse resp) throws Exception {
        try {
            List<Order> urgentOrderList = orderDAO.getUrgentOrders();
            req.setAttribute("urgentOrderList", urgentOrderList);
            forwardToJSP(req, resp, "/jsp/order/order-urgent.jsp");
        } catch (SQLException e) {
            setErrorMessage(req, "긴급 주문 조회 중 오류가 발생했습니다.");
            e.printStackTrace();
            forwardToJSP(req, resp, "/jsp/order/order-urgent.jsp");
        }
    }

    /**
     * 주문 저장 (등록/수정)
     */
    private void handleOrderSave(HttpServletRequest req, HttpServletResponse resp) throws Exception {
        String message;
        try {
            String orderIdParam = req.getParameter("orderId");
            Long orderId = null;
            
            if (orderIdParam != null && !orderIdParam.isEmpty()) {
                orderId = Long.parseLong(orderIdParam);
            }

            Order order = createOrderFromRequest(req);
            
            if (orderId != null) {
                // 수정
                order.setOrderId(orderId);
                order.setUpdatedDate(new Date());
                orderDAO.updateOrder(order);
                
                // 기존 주문 항목 삭제 후 새로 저장
                orderItemDAO.deleteOrderItemsByOrderId(orderId);
                saveOrderItems(req, orderId);
                
                // 주문 총액 계산 및 업데이트
                calculateAndUpdateOrderTotal(orderId);
                
                message = "successMessage=" + URLEncoder.encode("주문이 성공적으로 수정되었습니다.", "UTF-8");
            } else {
                // 등록
                order.setCreatedDate(new Date());
                order.setUpdatedDate(new Date());
                orderId = orderDAO.createOrder(order);
                
                
                // 주문 항목 저장
                saveOrderItems(req, orderId);
                
                // 주문 총액 계산 및 업데이트
                calculateAndUpdateOrderTotal(orderId);
                
                message = "successMessage=" + URLEncoder.encode("주문이 성공적으로 등록되었습니다.", "UTF-8");
            }
        } catch (Exception e) {
            message = "errorMessage=" + URLEncoder.encode("주문 저장 중 오류가 발생했습니다: " + e.getMessage(), "UTF-8");
            e.printStackTrace();
        }

        redirectTo(resp, req.getContextPath() + "/order?action=list&" + message);
    }

    /**
     * 주문 상태 업데이트
     */
    private void handleOrderStatusUpdate(HttpServletRequest req, HttpServletResponse resp) throws Exception {
        String message;
        try {
            Long orderId = Long.parseLong(req.getParameter("orderId"));
            String newStatus = req.getParameter("newStatus");
            
            boolean isUpdated = orderDAO.updateOrderStatus(orderId, newStatus);
            
            if (isUpdated) {
                message = "successMessage=" + URLEncoder.encode("주문 상태가 성공적으로 업데이트되었습니다.", "UTF-8");
            } else {
                message = "errorMessage=" + URLEncoder.encode("주문 상태 업데이트에 실패했습니다.", "UTF-8");
            }
        } catch (Exception e) {
            message = "errorMessage=" + URLEncoder.encode("주문 상태 업데이트 중 오류가 발생했습니다: " + e.getMessage(), "UTF-8");
            e.printStackTrace();
        }

        redirectTo(resp, req.getContextPath() + "/order?action=list&" + message);
    }

    /**
     * 요청 파라미터로부터 Order 객체 생성
     */
    private Order createOrderFromRequest(HttpServletRequest req) {
        Order order = new Order();
        
        // 기본 정보
        order.setOrderNumber(generateOrderNumber());
        order.setSupplierId(parseLong(req.getParameter("supplierId")));
        order.setDepartmentId(parseLong(req.getParameter("departmentId")));
        order.setEmployeeId(parseLong(req.getParameter("orderedBy")));
        
        // 날짜 정보
        order.setOrderDate(parseDate(req.getParameter("orderDate")));
        order.setRequiredDate(parseDate(req.getParameter("requiredDate")));
        order.setPromisedDate(parseDate(req.getParameter("promisedDate")));
        
        // 주문 정보
        order.setOrderStatus(req.getParameter("orderStatus"));
        order.setOrderType(req.getParameter("orderType"));
        order.setPriority(req.getParameter("priority"));
        
        // 금액 정보
        order.setSubtotalAmount(parseBigDecimal(req.getParameter("subtotalAmount")));
        order.setTaxAmount(parseBigDecimal(req.getParameter("taxAmount")));
        order.setDiscountAmount(parseBigDecimal(req.getParameter("discountAmount")));
        order.setTotalAmount(parseBigDecimal(req.getParameter("totalAmount")));
        
        // 기타 정보
        order.setCurrency(req.getParameter("currency"));
        order.setPaymentMethod(req.getParameter("paymentMethod"));
        order.setPaymentStatus(req.getParameter("paymentStatus"));
        order.setDeliveryAddress(req.getParameter("deliveryAddress"));
        order.setSpecialInstructions(req.getParameter("specialInstructions"));
        order.setInternalNotes(req.getParameter("internalNotes"));
        order.setIsUrgent(req.getParameter("isUrgent"));
        order.setIsActive("Y");
        
        // 생성자 정보
        order.setCreatedBy("SYSTEM");
        order.setUpdatedBy("SYSTEM");
        
        return order;
    }
    private OrderItem createOrderItemFromRequest(HttpServletRequest req) {
        OrderItem orderItem = new OrderItem();
        
        // 기본 정보
        orderItem.setOrderId(parseLong(req.getParameter("orderId")));
        orderItem.setItemCode(req.getParameter("itemCode"));
        orderItem.setItemName(req.getParameter("itemName"));
        
        // 수량 및 가격 정보
        orderItem.setOrderedQuantity(parseBigDecimal(req.getParameter("quantity")));
        orderItem.setUnitPrice(parseBigDecimal(req.getParameter("unitPrice")));
        
        // 상태 정보
//        orderItem.setItemStatus("ACTIVE");
        
        // 생성자 정보
        orderItem.setCreatedBy("SYSTEM");
        orderItem.setUpdatedBy("SYSTEM");
        
        return orderItem;
    }

    /**
     * 주문 번호 생성
     */
    private String generateOrderNumber() {
        java.util.Date now = new java.util.Date();
        java.text.SimpleDateFormat formatter = new java.text.SimpleDateFormat("yyyyMMdd-HHmmss");
        return "ORD-" + formatter.format(now);
    }

    /**
     * 유틸리티 메서드들
     */
    private Long parseLong(String value) {
        try {
            return value != null && !value.trim().isEmpty() ? Long.parseLong(value.trim()) : null;
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private java.util.Date parseDate(String value) {
        try {
            if (value != null && !value.trim().isEmpty()) {
                java.text.SimpleDateFormat formatter = new java.text.SimpleDateFormat("yyyy-MM-dd");
                return formatter.parse(value.trim());
            }
            return null;
        } catch (Exception e) {
            return null;
        }
    }

    private java.math.BigDecimal parseBigDecimal(String value) {
        try {
            return value != null && !value.trim().isEmpty() ? 
                   new java.math.BigDecimal(value.trim()) : java.math.BigDecimal.ZERO;
        } catch (NumberFormatException e) {
            return java.math.BigDecimal.ZERO;
        }
    }
    
    /**
     * 주문 항목들을 저장
     */
    private void saveOrderItems(HttpServletRequest req, Long orderId) throws Exception {
        // 폼에서 전송된 품목 데이터 파싱
        String[] itemCodes = req.getParameterValues("itemCode");
        String[] itemNames = req.getParameterValues("itemName");
        String[] quantities = req.getParameterValues("quantity");
        String[] unitPrices = req.getParameterValues("unitPrice");
        
        if (itemCodes != null && quantities != null && unitPrices != null) {
            for (int i = 0; i < itemCodes.length; i++) {
                if (itemCodes[i] != null && !itemCodes[i].isEmpty() && 
                    quantities[i] != null && !quantities[i].isEmpty() && 
                    unitPrices[i] != null && !unitPrices[i].isEmpty()) {
                    
                    OrderItem orderItem = new OrderItem();
                    orderItem.setOrderId(orderId);
                    // itemId는 OrderItem에 저장하지 않음 (OrderItem은 주문 항목이므로)
                    orderItem.setItemCode(itemCodes[i]);
                    orderItem.setItemName(itemNames[i]);
                    orderItem.setOrderedQuantity(parseBigDecimal(quantities[i])); // BigDecimal로 저장
                    orderItem.setUnitPrice(parseBigDecimal(unitPrices[i]));
//                    orderItem.setItemStatus("ACTIVE");
                    orderItem.setCreatedDate(new Date());
//                    orderItem.setUpdatedDate(new Date());
//                    orderItem.setCreatedBy("SYSTEM");
//                    orderItem.setUpdatedBy("SYSTEM");
                    
                    orderItemDAO.createOrderItem(orderItem);
                }
            }
        }
    }
    
    /**
     * 주문 총액 계산 및 업데이트
     */
    private void calculateAndUpdateOrderTotal(Long orderId) throws Exception {
        try {
            // 주문 항목들 조회
            List<OrderItem> orderItems = orderItemDAO.getOrderItemsByOrderId(orderId);
            
            // 총액 계산
            java.math.BigDecimal totalAmount = java.math.BigDecimal.ZERO;
            for (OrderItem item : orderItems) {
                if (item.getUnitPrice() != null && item.getOrderedQuantity() != null) {
                    java.math.BigDecimal itemTotal = item.getUnitPrice().multiply(item.getOrderedQuantity());
                    totalAmount = totalAmount.add(itemTotal);
                }
            }
            
            // 주문 총액 업데이트
            Order order = orderDAO.getOrderById(orderId);
            if (order != null) {
                order.setTotalAmount(totalAmount);
                order.setSubtotalAmount(totalAmount); // 부가세, 할인 등이 없으므로 subtotal도 동일
                order.setUpdatedDate(new Date());
                orderDAO.updateOrder(order);
            }
            
        } catch (Exception e) {
            System.err.println("주문 총액 계산 중 오류 발생: " + e.getMessage());
            e.printStackTrace();
        }
    }
}