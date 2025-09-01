// /src/main/java/com/mediflow/controller/inventory/InventoryServlet.java
package com.mediflow.controller.inventory;

import com.mediflow.util.SessionUtil;
import com.mediflow.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.*;

public class InventoryServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        
        // 임시로 로그인 체크 비활성화 (테스트용)
        User loggedInUser = SessionUtil.getLoggedInUser(req);
        if (loggedInUser == null) {
            // 로그인하지 않은 사용자도 접근 허용 (테스트용)
            System.out.println("[InventoryServlet] 비로그인 사용자 접근 허용 (테스트용)");
        } else {
            System.out.println("[InventoryServlet] 로그인 사용자 접근: " + loggedInUser.getUsername());
        }

        String action = req.getParameter("action");
        String status = req.getParameter("status");
        
        System.out.println("[InventoryServlet] 재고관리 접근 - User: " + loggedInUser.getUsername() + ", Action: " + action + ", Status: " + status);
        
        // 기본 데이터 설정
        req.setAttribute("currentUser", loggedInUser);
        req.setAttribute("contextPath", req.getContextPath());
        
        // 액션별 처리
        switch (action != null ? action : "") {
            case "list" -> handleItemList(req, resp);
            case "low" -> handleLowStock(req, resp);
            case "add" -> handleAddItem(req, resp);
            default -> handleMain(req, resp);
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        
        String action = req.getParameter("action");
        
        if ("add" == null ? false : action.equals("add")) {
            handleAddItemPost(req, resp);
        } else {
            doGet(req, resp);
        }
    }
    
    private void handleMain(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        // 임시 통계 데이터
        Map<String, Object> stats = new HashMap<>();
        stats.put("totalItems", 245);
        stats.put("lowStockItems", 12);
        stats.put("expiredItems", 3);
        stats.put("recentMovements", 56);
        
        req.setAttribute("inventoryStats", stats);
        
        // 임시 재고 데이터
        List<Map<String, Object>> recentMovements = createSampleMovements();
        req.setAttribute("recentMovements", recentMovements);
        
        resp.setContentType("text/html; charset=UTF-8");
        resp.getWriter().write(createInventoryMainPage(req));
    }
    
    private void handleItemList(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        try {
            // InventoryDAO를 사용하여 재고 목록 조회
            com.mediflow.dao.InventoryDAO inventoryDAO = new com.mediflow.dao.InventoryDAO();
            List<com.mediflow.model.Inventory> inventoryList = inventoryDAO.getAllInventory();
            
            // 디버깅 정보 출력
            System.out.println("[InventoryServlet] 조회된 재고 항목 수: " + (inventoryList != null ? inventoryList.size() : 0));
            
            // 재고 목록을 request에 설정
            req.setAttribute("inventoryList", inventoryList);
            
            // JSP 페이지로 포워딩 (간단한 버전 사용)
            req.getRequestDispatcher("/jsp/inventory/simple-inventory-list.jsp").forward(req, resp);
            
        } catch (Exception e) {
            System.err.println("[InventoryServlet] 재고 목록 조회 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            // 오류 발생 시 빈 목록으로 설정
            req.setAttribute("inventoryList", new ArrayList<>());
            req.setAttribute("error", "재고 목록을 불러오는 중 오류가 발생했습니다: " + e.getMessage());
            req.getRequestDispatcher("/jsp/inventory/simple-inventory-list.jsp").forward(req, resp);
        }
    }
    
    private void handleLowStock(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        try {
            // InventoryDAO를 사용하여 재고 부족 품목 조회
            com.mediflow.dao.InventoryDAO inventoryDAO = new com.mediflow.dao.InventoryDAO();
            List<com.mediflow.model.Inventory> lowStockList = inventoryDAO.getLowStockItems();
            
            // 디버깅 정보 출력
            System.out.println("[InventoryServlet] 조회된 재고 부족 품목 수: " + (lowStockList != null ? lowStockList.size() : 0));
            
            // 재고 부족 목록을 request에 설정
            req.setAttribute("lowStockList", lowStockList);
            
            // JSP 페이지로 포워딩
            req.getRequestDispatcher("/jsp/inventory/low-stock.jsp").forward(req, resp);
            
        } catch (Exception e) {
            System.err.println("[InventoryServlet] 재고 부족 품목 조회 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            // 오류 발생 시 빈 목록으로 설정
            req.setAttribute("lowStockList", new ArrayList<>());
            req.setAttribute("error", "재고 부족 품목을 불러오는 중 오류가 발생했습니다: " + e.getMessage());
            req.getRequestDispatcher("/jsp/inventory/low-stock.jsp").forward(req, resp);
        }
    }
    
    private void handleAddItem(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        // 간단한 등록 폼으로 포워딩
        req.getRequestDispatcher("/jsp/inventory/simple-item-form.jsp").forward(req, resp);
    }
    
    private void handleAddItemPost(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        try {
            // 요청 파라미터 읽기
            String itemCode = req.getParameter("itemCode");
            String itemName = req.getParameter("itemName");
            String category = req.getParameter("category");
            String description = req.getParameter("description");
            String unit = req.getParameter("unit");
            String unitCostStr = req.getParameter("unitCost");
            String safetyStockStr = req.getParameter("safetyStock");
            String currentStockStr = req.getParameter("currentStock");
            String location = req.getParameter("location");
            
            // 파라미터 검증
            if (itemCode == null || itemName == null || category == null) {
                resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "필수 파라미터가 누락되었습니다.");
                return;
            }
            
            // 숫자 파라미터 변환
            Double unitCost = null;
            Integer safetyStock = null;
            Integer currentStock = null;
            
            try {
                if (unitCostStr != null && !unitCostStr.trim().isEmpty()) {
                    unitCost = Double.parseDouble(unitCostStr);
                }
                if (safetyStockStr != null && !safetyStockStr.trim().isEmpty()) {
                    safetyStock = Integer.parseInt(safetyStockStr);
                }
                if (currentStockStr != null && !currentStockStr.trim().isEmpty()) {
                    currentStock = Integer.parseInt(currentStockStr);
                }
            } catch (NumberFormatException e) {
                resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "숫자 형식이 올바르지 않습니다.");
                return;
            }
            
            // InventoryDAO를 사용하여 품목 등록
            com.mediflow.dao.InventoryDAO inventoryDAO = new com.mediflow.dao.InventoryDAO();
            Long newItemId = inventoryDAO.createItem(itemCode, itemName, category, description, 
                                                   unit, unitCost, safetyStock, 1000, location);
            
            if (newItemId != null) {
                // 성공 시 목록 페이지로 리다이렉트
                resp.sendRedirect(req.getContextPath() + "/inventory?action=list&success=true");
            } else {
                // 실패 시 에러 페이지로
                req.setAttribute("error", "품목 등록에 실패했습니다.");
                req.getRequestDispatcher("/jsp/inventory/item-form.jsp").forward(req, resp);
            }
            
        } catch (Exception e) {
            System.err.println("[InventoryServlet] 품목 등록 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            req.setAttribute("error", "품목 등록 중 오류가 발생했습니다: " + e.getMessage());
            req.getRequestDispatcher("/jsp/inventory/item-form.jsp").forward(req, resp);
        }
    }
    
    private List<Map<String, Object>> createSampleMovements() {
        List<Map<String, Object>> movements = new ArrayList<>();
        
        Map<String, Object> movement1 = new HashMap<>();
        movement1.put("itemName", "수술용 마스크");
        movement1.put("type", "입고");
        movement1.put("quantity", 500);
        movement1.put("timestamp", new Date());
        movements.add(movement1);
        
        Map<String, Object> movement2 = new HashMap<>();
        movement2.put("itemName", "일회용 장갑");
        movement2.put("type", "출고");
        movement2.put("quantity", -100);
        movement2.put("timestamp", new Date(System.currentTimeMillis() - 3600000));
        movements.add(movement2);
        
        return movements;
    }
    
    private String createInventoryMainPage(HttpServletRequest req) {
        String contextPath = req.getContextPath();
        User user = (User) req.getAttribute("currentUser");
        
        return String.format("""
            <!DOCTYPE html>
            <html lang="ko">
            <head>
                <meta charset="UTF-8">
                <title>재고관리 | MediFlow</title>
                <meta name="viewport" content="width=device-width, initial-scale=1">
                <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
                <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
                <style>
                    .stat-card { 
                        background: linear-gradient(135deg, #27ae60 0%%, #2ecc71 100%%); 
                        color: white; 
                        border-radius: 15px; 
                        padding: 1.5rem; 
                        margin-bottom: 1rem; 
                        box-shadow: 0 4px 15px rgba(39, 174, 96, 0.3);
                    }
                    .stat-number { font-size: 2rem; font-weight: bold; }
                    .quick-action { 
                        border: 2px solid #27ae60; 
                        border-radius: 10px; 
                        padding: 1rem; 
                        text-decoration: none; 
                        color: #27ae60; 
                        display: block; 
                        transition: all 0.3s; 
                        margin-bottom: 1rem;
                    }
                    .quick-action:hover { 
                        background: #27ae60; 
                        color: white; 
                        text-decoration: none; 
                    }
                </style>
            </head>
            <body>
                <div class="container mt-4">
                    <div class="d-flex justify-content-between align-items-center mb-4">
                        <h1><i class="fas fa-boxes text-success me-2"></i>재고 관리 시스템</h1>
                        <div>
                            <span class="badge bg-success">%s님 로그인됨</span>
                            <a href="%s/dashboard" class="btn btn-outline-primary ms-2">대시보드</a>
                        </div>
                    </div>
                    
                    <!-- 통계 카드 -->
                    <div class="row mb-4">
                        <div class="col-md-3">
                            <div class="stat-card text-center">
                                <div class="stat-number">245</div>
                                <div>총 품목 수</div>
                            </div>
                        </div>
                        <div class="col-md-3">
                            <div class="stat-card text-center">
                                <div class="stat-number">12</div>
                                <div>재고 부족</div>
                            </div>
                        </div>
                        <div class="col-md-3">
                            <div class="stat-card text-center">
                                <div class="stat-number">3</div>
                                <div>유효기간 임박</div>
                            </div>
                        </div>
                        <div class="col-md-3">
                            <div class="stat-card text-center">
                                <div class="stat-number">56</div>
                                <div>오늘 입출고</div>
                            </div>
                        </div>
                    </div>
                    
                    <!-- 빠른 액션 -->
                    <div class="row mb-4">
                        <div class="col-md-3">
                            <a href="%s/inventory?action=list" class="quick-action text-center">
                                <i class="fas fa-list d-block mb-2" style="font-size: 2rem;"></i>
                                전체 품목 보기
                            </a>
                        </div>
                        <div class="col-md-3">
                            <a href="%s/inventory?action=add" class="quick-action text-center">
                                <i class="fas fa-plus-circle d-block mb-2" style="font-size: 2rem;"></i>
                                품목 추가
                            </a>
                        </div>
                        <div class="col-md-3">
                            <a href="%s/inventory?action=low" class="quick-action text-center">
                                <i class="fas fa-exclamation-triangle d-block mb-2" style="font-size: 2rem;"></i>
                                재고 부족 확인
                            </a>
                        </div>
                        <div class="col-md-3">
                            <a href="%s/reports" class="quick-action text-center">
                                <i class="fas fa-chart-bar d-block mb-2" style="font-size: 2rem;"></i>
                                재고 리포트
                            </a>
                        </div>
                    </div>
                    
                    <!-- 최근 활동 -->
                    <div class="card">
                        <div class="card-header">
                            <h5><i class="fas fa-history me-2"></i>최근 입출고 내역</h5>
                        </div>
                        <div class="card-body">
                            <div class="row">
                                <div class="col-md-6">
                                    <div class="d-flex align-items-center mb-2">
                                        <i class="fas fa-arrow-up text-success me-2"></i>
                                        <strong>수술용 마스크</strong> (+500개)
                                        <small class="text-muted ms-auto">방금 전</small>
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <div class="d-flex align-items-center mb-2">
                                        <i class="fas fa-arrow-down text-danger me-2"></i>
                                        <strong>일회용 장갑</strong> (-100개)
                                        <small class="text-muted ms-auto">1시간 전</small>
                                    </div>
                                </div>
                            </div>
                            <div class="text-center mt-3">
                                <p class="text-muted">
                                    <i class="fas fa-info-circle me-1"></i>
                                    재고관리 시스템은 <strong>팀원B</strong>가 개발 중입니다.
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
    
    private String createItemListPage(HttpServletRequest req) {
        return createSimplePage("품목 목록", "inventory", "전체 품목 목록이 여기에 표시됩니다.", req.getContextPath());
    }
    
    private String createLowStockPage(HttpServletRequest req) {
        return createSimplePage("재고 부족 품목", "inventory", "재고가 부족한 품목들을 관리합니다.", req.getContextPath());
    }
    
    private String createAddItemPage(HttpServletRequest req) {
        return createSimplePage("품목 추가", "inventory", "새로운 품목을 등록합니다.", req.getContextPath());
    }
    
    private String createSimplePage(String title, String module, String description, String contextPath) {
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
                        <div class="card-header bg-success text-white">
                            <h4><i class="fas fa-boxes me-2"></i>%s</h4>
                        </div>
                        <div class="card-body text-center py-5">
                            <i class="fas fa-cogs text-muted mb-3" style="font-size: 3rem;"></i>
                            <h5>기능 개발 중</h5>
                            <p class="text-muted">%s</p>
                            <div class="mt-4">
                                <a href="%s/inventory" class="btn btn-success me-2">재고관리 메인</a>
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
