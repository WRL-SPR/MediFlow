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
        resp.setContentType("text/html; charset=UTF-8");
        resp.getWriter().write(createSimplePage("주문 목록", "전체 주문 내역을 조회합니다.", req.getContextPath()));
    }
    
    private void handlePendingOrders(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        resp.setContentType("text/html; charset=UTF-8");
        resp.getWriter().write(createSimplePage("승인 대기 주문", "승인이 필요한 주문들을 관리합니다.", req.getContextPath()));
    }
    
    private void handleCreateOrder(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        resp.setContentType("text/html; charset=UTF-8");
        resp.getWriter().write(createSimplePage("주문 생성", "새로운 주문을 생성합니다.", req.getContextPath()));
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
