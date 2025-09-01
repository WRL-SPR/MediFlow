// /src/main/java/com/mediflow/controller/order/OrderServlet.java
package com.mediflow.controller.order;

import com.mediflow.util.SessionUtil;
import com.mediflow.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.*;
import java.sql.*;
import com.mediflow.model.*;
import com.mediflow.util.DBUtil;
import com.mediflow.dao.OrderItemDAO;

public class OrderServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        
        // 임시로 로그인 체크 비활성화 (테스트용)
        User loggedInUser = SessionUtil.getLoggedInUser(req);
        if (loggedInUser == null) {
            // 로그인하지 않은 사용자도 접근 허용 (테스트용)
            System.out.println("[OrderServlet] 비로그인 사용자 접근 허용 (테스트용)");
        } else {
            System.out.println("[OrderServlet] 로그인 사용자 접근: " + loggedInUser.getUsername());
        }

        String action = req.getParameter("action");
        System.out.println("[OrderServlet] 주문관리 접근 - User: " + loggedInUser.getUsername() + ", Action: " + action);
        
        req.setAttribute("currentUser", loggedInUser);
        
        switch (action != null ? action : "") {
            case "list" -> handleOrderList(req, resp);
            case "pending" -> handlePendingOrders(req, resp);
            case "create" -> handleCreateOrder(req, resp);
            case "form" -> handleOrderForm(req, resp); // 주문 수정 폼 처리
            case "delete" -> handleOrderDelete(req, resp); // 주문 삭제 처리
            case "save" -> handleOrderSave(req, resp);
            default -> handleMain(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        doGet(req, resp);
    }
    
    private void handleMain(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        resp.setContentType("text/html; charset=UTF-8");
        resp.getWriter().write(createOrderMainPage(req));
    }
    
    private void handleOrderList(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        try {
            // OrderDAO를 사용하여 주문 목록 조회
            com.mediflow.dao.OrderDAO orderDAO = new com.mediflow.dao.OrderDAO();
            List<com.mediflow.model.Order> orders = orderDAO.getAllActiveOrders();
            
            // 디버깅 정보 출력
            System.out.println("[OrderServlet] 조회된 주문 수: " + (orders != null ? orders.size() : 0));
            
            // 주문 목록을 request에 설정
            req.setAttribute("orderList", orders);
            
            // JSP 페이지로 포워딩
            req.getRequestDispatcher("/jsp/order/order-list.jsp").forward(req, resp);
            
        } catch (Exception e) {
            System.err.println("[OrderServlet] 주문 목록 조회 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            // 오류 발생 시 빈 목록으로 설정
            req.setAttribute("orderList", new ArrayList<>());
            req.setAttribute("error", "주문 목록을 불러오는 중 오류가 발생했습니다: " + e.getMessage());
        req.getRequestDispatcher("/jsp/order/order-list.jsp").forward(req, resp);
        }
    }
    
    private void handlePendingOrders(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        // 실제 구현된 JSP 페이지로 포워딩
        req.getRequestDispatcher("/jsp/order/pending-orders.jsp").forward(req, resp);
    }
    
    private void handleCreateOrder(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        try {
            // 필요한 데이터들을 직접 SQL로 조회하여 request에 설정
            
            // 공급업체 목록 로드
            List<Supplier> suppliers = loadSuppliers();
            req.setAttribute("suppliers", suppliers);
            
            // 부서 목록 로드
            List<Department> departments = loadDepartments();
            req.setAttribute("departments", departments);
            
            // 직원 목록 로드
            List<Employee> employees = loadEmployees();
            req.setAttribute("employees", employees);
            
            // 품목 목록 로드
            List<Item> allItems = loadItems();
            req.setAttribute("allItems", allItems);
            
            // 디버깅 정보 출력
            System.out.println("[OrderServlet] 주문 폼 데이터 로드:");
            System.out.println("  - 공급업체 수: " + (suppliers != null ? suppliers.size() : 0));
            System.out.println("  - 부서 수: " + (departments != null ? departments.size() : 0));
            System.out.println("  - 직원 수: " + (employees != null ? employees.size() : 0));
            System.out.println("  - 품목 수: " + (allItems != null ? allItems.size() : 0));
            
            // JSP 페이지로 포워딩
            req.getRequestDispatcher("/jsp/order/order-form.jsp").forward(req, resp);
            
        } catch (Exception e) {
            System.err.println("[OrderServlet] 주문 폼 데이터 로드 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            // 오류 발생 시 빈 목록으로 설정
            req.setAttribute("suppliers", new ArrayList<>());
            req.setAttribute("departments", new ArrayList<>());
            req.setAttribute("employees", new ArrayList<>());
            req.setAttribute("allItems", new ArrayList<>());
            req.setAttribute("error", "데이터를 불러오는 중 오류가 발생했습니다: " + e.getMessage());
            
            req.getRequestDispatcher("/jsp/order/order-form.jsp").forward(req, resp);
        }
    }
    
    // 공급업체 목록 로드
    private List<Supplier> loadSuppliers() throws SQLException {
        List<Supplier> suppliers = new ArrayList<>();
        String sql = "SELECT supplier_id, supplier_code, supplier_name, is_active FROM suppliers WHERE is_active = 'Y' ORDER BY supplier_name";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                Supplier supplier = new Supplier();
                supplier.setSupplierId(rs.getLong("supplier_id"));
                supplier.setSupplierCode(rs.getString("supplier_code"));
                supplier.setSupplierName(rs.getString("supplier_name"));
                supplier.setIsActive(rs.getString("is_active"));
                suppliers.add(supplier);
            }
        }
        return suppliers;
    }
    
    // 부서 목록 로드
    private List<Department> loadDepartments() throws SQLException {
        List<Department> departments = new ArrayList<>();
        String sql = "SELECT department_id, dept_name, is_active FROM departments WHERE is_active = 'Y' ORDER BY dept_name";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                Department dept = new Department();
                dept.setDepartmentId(rs.getLong("department_id"));
                dept.setDeptName(rs.getString("dept_name"));
                dept.setIsActive(rs.getString("is_active"));
                departments.add(dept);
            }
        }
        return departments;
    }
    
    // 직원 목록 로드
    private List<Employee> loadEmployees() throws SQLException {
        List<Employee> employees = new ArrayList<>();
        String sql = "SELECT employee_id, emp_no, name, is_active FROM employees WHERE is_active = 'Y' ORDER BY name";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                Employee emp = new Employee();
                emp.setEmployeeId(rs.getLong("employee_id"));
                emp.setEmpNo(rs.getString("emp_no"));
                emp.setName(rs.getString("name"));
                emp.setIsActive(rs.getString("is_active"));
                employees.add(emp);
            }
        }
        return employees;
    }
    
    // 품목 목록 로드
    private List<Item> loadItems() throws SQLException {
        List<Item> items = new ArrayList<>();
        String sql = "SELECT item_id, item_code, item_name, unit_cost, is_active FROM items WHERE is_active = 'Y' ORDER BY item_name";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                Item item = new Item();
                item.setItemId(rs.getLong("item_id"));
                item.setItemCode(rs.getString("item_code"));
                item.setItemName(rs.getString("item_name"));
                
                // unit_cost가 null일 수 있으므로 안전하게 처리
                java.math.BigDecimal unitCost = rs.getBigDecimal("unit_cost");
                if (unitCost != null) {
                    item.setCostPrice(unitCost);
                } else {
                    item.setCostPrice(java.math.BigDecimal.ZERO);
                }
                
                item.setIsActive(rs.getString("is_active"));
                items.add(item);
            }
        }
        return items;
    }
    
    // 주문 수정 폼 처리
    private void handleOrderForm(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        try {
            String orderId = req.getParameter("id");
            System.out.println("[OrderServlet] 주문 수정 폼 요청 - Order ID: " + orderId);
            
            if (orderId != null && !orderId.trim().isEmpty()) {
                // 기존 주문 정보 로드
                com.mediflow.dao.OrderDAO orderDAO = new com.mediflow.dao.OrderDAO();
                com.mediflow.model.Order order = orderDAO.getOrderById(Long.parseLong(orderId));
                req.setAttribute("order", order);
                
                // 주문 항목 정보 로드
                List<com.mediflow.model.OrderItem> orderItems = orderDAO.getOrderItemsByOrderId(Long.parseLong(orderId));
                req.setAttribute("orderItems", orderItems);
            }
            
            // 폼에 필요한 데이터들 로드 (공급업체, 부서, 직원, 품목)
            List<Supplier> suppliers = loadSuppliers();
            req.setAttribute("suppliers", suppliers);
            
            List<Department> departments = loadDepartments();
            req.setAttribute("departments", departments);
            
            List<Employee> employees = loadEmployees();
            req.setAttribute("employees", employees);
            
            List<Item> allItems = loadItems();
            req.setAttribute("allItems", allItems);
            
            // JSP 페이지로 포워딩
            req.getRequestDispatcher("/jsp/order/order-form.jsp").forward(req, resp);
            
        } catch (Exception e) {
            System.err.println("[OrderServlet] 주문 수정 폼 로드 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            req.setAttribute("error", "주문 정보를 불러오는 중 오류가 발생했습니다: " + e.getMessage());
        req.getRequestDispatcher("/jsp/order/order-form.jsp").forward(req, resp);
        }
    }
    
    // 주문 삭제 처리
    private void handleOrderDelete(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        try {
            String orderId = req.getParameter("id");
            System.out.println("[OrderServlet] 주문 삭제 요청 - Order ID: " + orderId);
            
            if (orderId != null && !orderId.trim().isEmpty()) {
                com.mediflow.dao.OrderDAO orderDAO = new com.mediflow.dao.OrderDAO();
                boolean deleted = orderDAO.deleteOrder(Long.parseLong(orderId));
                
                if (deleted) {
                    req.setAttribute("success", "주문이 성공적으로 삭제되었습니다.");
                } else {
                    req.setAttribute("error", "주문 삭제에 실패했습니다.");
                }
            } else {
                req.setAttribute("error", "주문 ID가 유효하지 않습니다.");
            }
            
            // 삭제 후 주문 목록으로 리다이렉트
            resp.sendRedirect(req.getContextPath() + "/order?action=list");
            
        } catch (Exception e) {
            System.err.println("[OrderServlet] 주문 삭제 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            req.setAttribute("error", "주문 삭제 중 오류가 발생했습니다: " + e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/order?action=list");
        }
    }
    
    // 주문 저장 처리
    private void handleOrderSave(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        try {
            System.out.println("[OrderServlet] 주문 저장 요청 처리 시작");
            
            // 현재 로그인된 사용자 정보 가져오기
            User loggedInUser = SessionUtil.getLoggedInUser(req);
            if (loggedInUser == null) {
                req.setAttribute("error", "로그인이 필요합니다.");
                resp.sendRedirect(req.getContextPath() + "/auth/login");
                return;
            }
            
            // 폼 파라미터 가져오기
            String departmentId = req.getParameter("departmentId");
            String supplierId = req.getParameter("supplierId");
            String orderDate = req.getParameter("orderDate");
            String orderedBy = req.getParameter("orderedBy");
            String notes = req.getParameter("notes");
            
            System.out.println("[OrderServlet] 폼 파라미터:");
            System.out.println("  - 부서 ID: " + departmentId);
            System.out.println("  - 공급업체 ID: " + supplierId);
            System.out.println("  - 주문일: " + orderDate);
            System.out.println("  - 주문자: " + orderedBy);
            System.out.println("  - 비고: " + notes);
            
            // 주문 항목 정보 가져오기
            String[] itemIds = req.getParameterValues("itemId");
            String[] itemCodes = req.getParameterValues("itemCode");
            String[] itemNames = req.getParameterValues("itemName");
            String[] quantities = req.getParameterValues("quantity");
            String[] unitPrices = req.getParameterValues("unitPrice");
            
            if (itemIds == null || itemIds.length == 0) {
                req.setAttribute("error", "최소 하나의 품목을 입력해주세요.");
                // 폼 데이터를 다시 로드하여 에러 페이지로 포워딩
                handleCreateOrder(req, resp);
                return;
            }
            
            System.out.println("[OrderServlet] 주문 항목 수: " + itemIds.length);
            
            // 주문 객체 생성
            com.mediflow.model.Order order = new com.mediflow.model.Order();
            order.setOrderNumber(generateOrderNumber());
            order.setDepartmentId(Long.parseLong(departmentId));
            order.setSupplierId(Long.parseLong(supplierId));
            order.setEmployeeId(Long.parseLong(orderedBy));
            order.setInternalNotes(notes);
            order.setIsActive("Y");
            order.setCreatedBy(loggedInUser != null ? loggedInUser.getUsername() : "system");
            order.setUpdatedBy(loggedInUser != null ? loggedInUser.getUsername() : "system");
            
            // 주문일 설정
            if (orderDate != null && !orderDate.trim().isEmpty()) {
                try {
                    java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("yyyy-MM-dd");
                    order.setOrderDate(sdf.parse(orderDate));
                } catch (Exception e) {
                    order.setOrderDate(new java.util.Date());
                }
            } else {
                order.setOrderDate(new java.util.Date());
            }
            
            // 주문 항목 목록 생성
            List<com.mediflow.model.OrderItem> orderItems = new ArrayList<>();
            java.math.BigDecimal totalAmount = java.math.BigDecimal.ZERO;
            
            for (int i = 0; i < itemIds.length; i++) {
                if (itemIds[i] != null && !itemIds[i].trim().isEmpty()) {
                    com.mediflow.model.OrderItem orderItem = new com.mediflow.model.OrderItem();
                    orderItem.setItemCode(itemCodes[i]);
                    orderItem.setItemName(itemNames[i]);
                    orderItem.setOrderedQuantity(new java.math.BigDecimal(quantities[i]));
                    orderItem.setUnitPrice(new java.math.BigDecimal(unitPrices[i]));
                    orderItem.setLineNumber(i + 1);
                    orderItem.setReceivedQuantity(java.math.BigDecimal.ZERO);
                    orderItem.setShelfLifeDays(0);
                    orderItem.setCreatedDate(new java.util.Date());
                    orderItem.setUpdatedDate(new java.util.Date());
                    orderItem.setCreatedBy(loggedInUser != null ? loggedInUser.getUsername() : "system");
                    orderItem.setUpdatedBy(loggedInUser != null ? loggedInUser.getUsername() : "system");
                    
                    // 항목별 총액 계산
                    java.math.BigDecimal lineTotal = orderItem.getOrderedQuantity().multiply(orderItem.getUnitPrice());
                    orderItem.setLineTotal(lineTotal);
                    totalAmount = totalAmount.add(lineTotal);
                    
                    orderItems.add(orderItem);
                    
                    System.out.println("[OrderServlet] 주문 항목 " + (i+1) + ":");
                    System.out.println("  - 품목 ID: " + itemIds[i]);
                    System.out.println("  - 품목명: " + itemNames[i]);
                    System.out.println("  - 수량: " + quantities[i]);
                    System.out.println("  - 단가: " + unitPrices[i]);
                    System.out.println("  - 항목 총액: " + lineTotal);
                }
            }
            
            order.setTotalAmount(totalAmount);
            System.out.println("[OrderServlet] 주문 총액: " + totalAmount);
            
            // OrderDAO를 사용하여 주문 저장
            com.mediflow.dao.OrderDAO orderDAO = new com.mediflow.dao.OrderDAO();
            Long orderId = orderDAO.createOrder(order);
            
            if (orderId != null && orderId > 0) {
                // 주문 항목들도 저장 (OrderItemDAO 사용)
                com.mediflow.dao.OrderItemDAO orderItemDAO = new com.mediflow.dao.OrderItemDAO();
                for (com.mediflow.model.OrderItem orderItem : orderItems) {
                    orderItem.setOrderId(orderId);
                    orderItemDAO.createOrderItem(orderItem);
                }
                
                System.out.println("[OrderServlet] 주문 저장 성공 - Order ID: " + orderId);
                req.setAttribute("success", "주문이 성공적으로 저장되었습니다. (주문번호: " + orderId + ")");
                
                // 성공 후 주문 목록으로 리다이렉트
                resp.sendRedirect(req.getContextPath() + "/order?action=list");
            } else {
                System.out.println("[OrderServlet] 주문 저장 실패");
                req.setAttribute("error", "주문 저장에 실패했습니다.");
                // 폼 데이터를 다시 로드하여 에러 페이지로 포워딩
                handleCreateOrder(req, resp);
            }
            
        } catch (Exception e) {
            System.err.println("[OrderServlet] 주문 저장 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            req.setAttribute("error", "주문 저장 중 오류가 발생했습니다: " + e.getMessage());
            // 폼 데이터를 다시 로드하여 에러 페이지로 포워딩
            handleCreateOrder(req, resp);
        }
    }
    
    private String generateOrderNumber() {
        String datePart = new java.text.SimpleDateFormat("yyyyMMdd").format(new java.util.Date());
        String timePart = new java.text.SimpleDateFormat("HHmmss").format(new java.util.Date());
        int random = (int)(Math.random() * 900) + 100; // 100-999
        return "ORD-" + datePart + "-" + timePart + "-" + random;
    }
    
    private String createOrderMainPage(HttpServletRequest req) {
        String contextPath = req.getContextPath();
        User user = (User) req.getAttribute("currentUser");
        
        return String.format("""
            <!DOCTYPE html>
            <html lang="ko">
            <head>
                <meta charset="UTF-8">
                <title>주문관리 | MediFlow</title>
                <meta name="viewport" content="width=device-width, initial-scale=1">
                <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
                <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
                <style>
                    .stat-card { 
                        background: linear-gradient(135deg, #e67e22 0%%, #f39c12 100%%); 
                        color: white; 
                        border-radius: 15px; 
                        padding: 1.5rem; 
                        margin-bottom: 1rem; 
                        box-shadow: 0 4px 15px rgba(243, 156, 18, 0.3);
                    }
                    .stat-number { font-size: 2rem; font-weight: bold; }
                    .quick-action { 
                        border: 2px solid #f39c12; 
                        border-radius: 10px; 
                        padding: 1rem; 
                        text-decoration: none; 
                        color: #f39c12; 
                        display: block; 
                        transition: all 0.3s; 
                        margin-bottom: 1rem;
                    }
                    .quick-action:hover { 
                        background: #f39c12; 
                        color: white; 
                        text-decoration: none; 
                    }
                </style>
            </head>
            <body>
                <div class="container mt-4">
                    <div class="d-flex justify-content-between align-items-center mb-4">
                        <h1><i class="fas fa-shopping-cart text-warning me-2"></i>주문 관리 시스템</h1>
                        <div>
                            <span class="badge bg-warning text-dark">%s님 로그인됨</span>
                            <a href="%s/dashboard" class="btn btn-outline-primary ms-2">대시보드</a>
                        </div>
                    </div>
                    
                    <!-- 통계 카드 -->
                    <div class="row mb-4">
                        <div class="col-md-3">
                            <div class="stat-card text-center">
                                <div class="stat-number">23</div>
                                <div>이번 달 주문</div>
                            </div>
                        </div>
                        <div class="col-md-3">
                            <div class="stat-card text-center">
                                <div class="stat-number">7</div>
                                <div>승인 대기</div>
                            </div>
                        </div>
                        <div class="col-md-3">
                            <div class="stat-card text-center">
                                <div class="stat-number">16</div>
                                <div>배송 중</div>
                            </div>
                        </div>
                        <div class="col-md-3">
                            <div class="stat-card text-center">
                                <div class="stat-number">89</div>
                                <div>완료된 주문</div>
                            </div>
                        </div>
                    </div>
                    
                    <!-- 빠른 액션 -->
                    <div class="row mb-4">
                        <div class="col-md-3">
                            <a href="%s/order?action=create" class="quick-action text-center">
                                <i class="fas fa-plus-circle d-block mb-2" style="font-size: 2rem;"></i>
                                새 주문 생성
                            </a>
                        </div>
                        <div class="col-md-3">
                            <a href="%s/order?action=list" class="quick-action text-center">
                                <i class="fas fa-list d-block mb-2" style="font-size: 2rem;"></i>
                                주문 목록
                            </a>
                        </div>
                        <div class="col-md-3">
                            <a href="%s/order?action=pending" class="quick-action text-center">
                                <i class="fas fa-clock d-block mb-2" style="font-size: 2rem;"></i>
                                승인 대기
                            </a>
                        </div>
                        <div class="col-md-3">
                            <a href="%s/reports" class="quick-action text-center">
                                <i class="fas fa-chart-line d-block mb-2" style="font-size: 2rem;"></i>
                                주문 통계
                            </a>
                        </div>
                    </div>
                    
                    <!-- 최근 주문 -->
                    <div class="card">
                        <div class="card-header">
                            <h5><i class="fas fa-shopping-cart me-2"></i>최근 주문 현황</h5>
                        </div>
                        <div class="card-body">
                            <div class="row">
                                <div class="col-md-6">
                                    <div class="d-flex align-items-center mb-2 p-2 bg-light rounded">
                                        <i class="fas fa-clock text-warning me-2"></i>
                                        <div class="flex-grow-1">
                                            <strong>의료용 장갑 주문</strong>
                                            <div class="small text-muted">승인 대기중</div>
                                        </div>
                                        <span class="badge bg-warning">대기</span>
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <div class="d-flex align-items-center mb-2 p-2 bg-light rounded">
                                        <i class="fas fa-check-circle text-success me-2"></i>
                                        <div class="flex-grow-1">
                                            <strong>소독제 주문</strong>
                                            <div class="small text-muted">배송 완료</div>
                                        </div>
                                        <span class="badge bg-success">완료</span>
                                    </div>
                                </div>
                            </div>
                            <div class="text-center mt-3">
                                <p class="text-muted">
                                    <i class="fas fa-info-circle me-1"></i>
                                    주문관리 시스템은 <strong>팀원C</strong>가 개발 중입니다.
                                </p>
                            </div>
                        </div>
                    </div>
                </div>
            </body>
            </html>
            """, 
            user.getDisplayName(), contextPath, contextPath, contextPath, contextPath, contextPath);
    }
    
    private String createSimplePage(String title, String description, String contextPath) {
        return String.format("""
            <!DOCTYPE html>
            <html lang="ko">
            <head>
                <meta charset="UTF-8">
                <title>%s | MediFlow</title>
                <meta name="viewport" content="width=device-width, initial-scale=1">
                <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
                <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
            </head>
            <body>
                <div class="container mt-5">
                    <div class="card">
                        <div class="card-header bg-warning text-dark">
                            <h4><i class="fas fa-shopping-cart me-2"></i>%s</h4>
                        </div>
                        <div class="card-body text-center py-5">
                            <i class="fas fa-cogs text-muted mb-3" style="font-size: 3rem;"></i>
                            <h5>기능 개발 중</h5>
                            <p class="text-muted">%s</p>
                            <div class="mt-4">
                                <a href="%s/order" class="btn btn-warning me-2">주문관리 메인</a>
                                <a href="%s/dashboard" class="btn btn-outline-primary">대시보드</a>
                            </div>
                        </div>
                    </div>
                </div>
            </body>
            </html>
            """, title, title, description, contextPath, contextPath);
    }
}
