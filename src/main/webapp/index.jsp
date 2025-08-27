<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="com.mediflow.util.SessionUtil" %>
<%@ page import="com.mediflow.model.User" %>
<%
    // 로그인 상태 확인 (홈 페이지는 모든 사용자가 접근 가능)
    User loggedInUser = SessionUtil.getLoggedInUser(request);
%>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>MediFlow - 의료 업무 흐름 관리 시스템</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body { 
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); 
            min-height: 100vh; 
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
        }
        .main-container { 
            background: rgba(255, 255, 255, 0.95); 
            backdrop-filter: blur(10px);
            border-radius: 25px; 
            box-shadow: 0 20px 40px rgba(0,0,0,0.15); 
            padding: 3.5rem;
            margin-top: 4rem;
            border: 1px solid rgba(255, 255, 255, 0.2);
        }
        .brand-title { 
            color: #4f46e5; 
            font-size: 3.5rem; 
            font-weight: 700; 
            margin-bottom: 1rem;
            text-shadow: 0 2px 4px rgba(0,0,0,0.1);
        }
        .brand-subtitle { 
            color: #6b7280; 
            font-size: 1.3rem; 
            margin-bottom: 2.5rem; 
            font-weight: 400;
        }
        .action-btn { 
            padding: 15px 35px; 
            margin: 0 12px; 
            border-radius: 30px; 
            font-weight: 600;
            text-decoration: none;
            font-size: 1.1rem;
            transition: all 0.3s ease;
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
        }
        .login-btn { 
            background: linear-gradient(135deg, #4f46e5 0%, #7c3aed 100%); 
            color: white; 
            border: none;
        }
        .login-btn:hover { 
            background: linear-gradient(135deg, #4338ca 0%, #6d28d9 100%); 
            color: white; 
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(0,0,0,0.2);
        }
        .signup-btn { 
            background: transparent; 
            color: #4f46e5; 
            border: 2px solid #4f46e5; 
        }
        .signup-btn:hover { 
            background: #4f46e5; 
            color: white; 
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(0,0,0,0.2);
        }
        .info-card { 
            background: linear-gradient(135deg, #f8fafc 0%, #f1f5f9 100%); 
            border-radius: 20px; 
            padding: 2.5rem; 
            margin-top: 3rem; 
            border: 1px solid rgba(226, 232, 240, 0.8);
            box-shadow: 0 10px 30px rgba(0,0,0,0.05);
        }
        .navbar {
            backdrop-filter: blur(10px);
            background: rgba(0,0,0,0.1) !important;
            border-bottom: 1px solid rgba(255,255,255,0.1);
        }
        .navbar-brand {
            font-weight: 700;
            font-size: 1.5rem;
        }
        .nav-link {
            font-weight: 500;
            transition: all 0.3s ease;
        }
        .nav-link:hover {
            transform: translateY(-1px);
        }
    </style>
</head>
<body>
    <!-- 상단 네비게이션 (로그인 상태에 따라 동적 표시) -->
    <nav class="navbar navbar-expand-lg navbar-dark" style="background: rgba(0,0,0,0.1);">
        <div class="container">
            <a class="navbar-brand" href="<%= request.getContextPath() %>/">
                <i class="fas fa-heartbeat me-2"></i>MediFlow
            </a>
            
            <div class="navbar-nav ms-auto">
                <% if (loggedInUser != null) { %>
                    <!-- 로그인된 사용자용 메뉴 -->
                    <span class="navbar-text me-3">
                        <i class="fas fa-user me-1"></i><%= loggedInUser.getName() %>님 환영합니다
                    </span>
                    <a class="nav-link" href="<%= request.getContextPath() %>/dashboard">
                        <i class="fas fa-tachometer-alt me-1"></i>대시보드
                    </a>
                    <a class="nav-link" href="<%= request.getContextPath() %>/logout">
                        <i class="fas fa-sign-out-alt me-1"></i>로그아웃
                    </a>
                <% } else { %>
                    <!-- 로그인하지 않은 사용자용 메뉴 -->
                    <a class="nav-link" href="<%= request.getContextPath() %>/login?action=form">
                        <i class="fas fa-sign-in-alt me-1"></i>로그인
                    </a>
                    <a class="nav-link" href="<%= request.getContextPath() %>/signup">
                        <i class="fas fa-user-plus me-1"></i>회원가입
                    </a>
                <% } %>
            </div>
        </div>
    </nav>

    <div class="container">
        <div class="row justify-content-center">
            <div class="col-md-8">
                <!-- 메시지 표시 영역 -->
                <% 
                // 세션에서 성공 메시지 확인
                String successMessage = (String) session.getAttribute("success");
                if (successMessage != null && !successMessage.isEmpty()) { 
                    session.removeAttribute("success"); // 메시지 표시 후 세션에서 제거
                %>
                    <div class="alert alert-success alert-dismissible fade show" role="alert">
                        <i class="fas fa-check-circle me-2"></i><%= successMessage %>
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <% } %>
                
                <div class="main-container text-center">
                    <!-- 브랜드 소개 -->
                    <div class="mb-4">
                        <i class="fas fa-heartbeat" style="font-size: 4rem; color: #667eea; margin-bottom: 1rem;"></i>
                        <h1 class="brand-title">MediFlow</h1>
                        <p class="brand-subtitle">의료 업무 흐름을 효율적으로 관리하는 통합 시스템입니다.</p>
                        <p class="text-muted">재고 관리, 주문 처리, 인사 관리 등 의료 현장의 모든 업무를 지원합니다.</p>
                    </div>

                    <!-- 액션 버튼들 (로그인 상태에 따라 동적 표시) -->
                    <div class="mb-4">
                        <% if (loggedInUser != null) { %>
                            <a href="<%= request.getContextPath() %>/dashboard" class="btn action-btn login-btn">
                                <i class="fas fa-tachometer-alt me-2"></i>대시보드로 이동
                            </a>
                            <a href="<%= request.getContextPath() %>/logout" class="btn action-btn signup-btn">
                                <i class="fas fa-sign-out-alt me-2"></i>로그아웃
                            </a>
                        <% } else { %>
                            <a href="<%= request.getContextPath() %>/login?action=form" class="btn action-btn login-btn">
                                <i class="fas fa-sign-in-alt me-2"></i>로그인
                            </a>
                            <a href="<%= request.getContextPath() %>/signup" class="btn action-btn signup-btn">
                                <i class="fas fa-user-plus me-2"></i>회원가입
                            </a>
                        <% } %>
                    </div>

                    <!-- 시스템 정보 -->
                    <div class="info-card">
                        <h5><i class="fas fa-cogs me-2"></i>시스템 특징</h5>
                        <div class="row mt-3">
                            <div class="col-md-4">
                                <i class="fas fa-boxes text-success mb-2" style="font-size: 2rem;"></i>
                                <h6>재고관리</h6>
                                <small class="text-muted">실시간 재고 현황 및 자동 알림</small>
                            </div>
                            <div class="col-md-4">
                                <i class="fas fa-shopping-cart text-warning mb-2" style="font-size: 2rem;"></i>
                                <h6>주문관리</h6>
                                <small class="text-muted">효율적인 주문 처리 및 추적</small>
                            </div>
                            <div class="col-md-4">
                                <i class="fas fa-users text-info mb-2" style="font-size: 2rem;"></i>
                                <h6>인사관리</h6>
                                <small class="text-muted">직원 정보 및 급여 관리</small>
                            </div>
                        </div>
                    </div>

                    <!-- 시스템 정보 -->
                    <div class="mt-4 pt-4 border-top">
                        <small class="text-muted">시스템 정보</small><br>
                        <div class="mt-2">
                            <span class="badge bg-primary me-2">Apache Tomcat 10.1</span>
                            <span class="badge bg-success me-2">Jakarta EE 10</span>
                            <span class="badge bg-info">OpenJDK 21</span>
                        </div>
                        
                        <!-- 개발자 도구 링크 -->
                        <div class="mt-3" style="opacity: 0.3; transition: opacity 0.3s ease;" 
                             onmouseover="this.style.opacity='1'" onmouseout="this.style.opacity='0.3'">
                            <small class="text-muted">개발자 도구: </small>
                            <a href="<%= request.getContextPath() %>/dev" 
                               class="btn btn-sm btn-outline-info me-2">
                                <i class="fas fa-tools me-1"></i>개발자 도구
                            </a>
                            <a href="<%= request.getContextPath() %>/admin-create?key=MediFlow2024Admin" 
                               class="btn btn-sm btn-outline-warning">
                                <i class="fas fa-user-shield me-1"></i>관리자 생성
                            </a>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- 하단 -->
    <footer class="text-center mt-5 pb-4">
        <div class="container">
            <small class="text-white-50">
                <i class="fas fa-heartbeat me-1"></i>MediFlow - 의료 업무 흐름 관리 시스템 | 
                <i class="fas fa-laptop-code me-1"></i>OpenJDK 21 + Tomcat 10.1 + Jakarta EE 9
            </small>
        </div>
    </footer>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
