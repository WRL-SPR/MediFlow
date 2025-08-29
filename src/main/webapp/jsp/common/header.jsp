<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">ㄹ 
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${pageTitle} - MediFlow</title>
    
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome -->
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <!-- 공통 CSS -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/common.css">
    
    <style>
        /* 현대적인 네비게이션 바 스타일 */
        .navbar {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
            padding: 1rem 0;
        }
        
        .navbar-brand {
            font-size: 1.8rem;
            font-weight: 700;
            color: #ffffff !important;
            text-shadow: 0 2px 4px rgba(0, 0, 0, 0.3);
            transition: all 0.3s ease;
        }
        
        .navbar-brand:hover {
            transform: translateY(-2px);
            text-shadow: 0 4px 8px rgba(0, 0, 0, 0.4);
        }
        
        .navbar-nav .nav-link {
            color: rgba(255, 255, 255, 0.9) !important;
            font-weight: 500;
            padding: 0.75rem 1.2rem !important;
            margin: 0 0.2rem;
            border-radius: 25px;
            transition: all 0.3s ease;
            position: relative;
        }
        
        .navbar-nav .nav-link:hover,
        .navbar-nav .nav-link.active {
            color: #ffffff !important;
            background: rgba(255, 255, 255, 0.15);
            transform: translateY(-2px);
        }
        
        .navbar-nav .nav-link.active::after {
            content: '';
            position: absolute;
            bottom: 0;
            left: 50%;
            transform: translateX(-50%);
            width: 30px;
            height: 3px;
            background: #ffffff;
            border-radius: 2px;
        }
        
        .dropdown-menu {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            border: none;
            border-radius: 15px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2);
            padding: 1rem 0;
        }
        
        .dropdown-item {
            padding: 0.75rem 1.5rem;
            color: #333;
            transition: all 0.3s ease;
            border-radius: 8px;
            margin: 0 0.5rem;
        }
        
        .dropdown-item:hover {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: #ffffff;
            transform: translateX(5px);
        }
        
        /* 사용자 상태 표시 스타일 */
        .user-status {
            background: rgba(255, 255, 255, 0.1);
            border-radius: 20px;
            padding: 1rem 1.5rem;
            backdrop-filter: blur(10px);
            border: 1px solid rgba(255, 255, 255, 0.2);
        }
        
        .user-status-icon {
            width: 40px;
            height: 40px;
            background: rgba(255, 255, 255, 0.2);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 0.5rem;
        }
        
        .user-status-icon i {
            color: #ffffff;
            font-size: 1.2rem;
        }
        
        .user-status-text {
            color: rgba(255, 255, 255, 0.9);
            font-size: 0.9rem;
            margin-bottom: 0.3rem;
        }
        
        .user-name {
            color: #ffffff;
            font-weight: 600;
        }
        
        .permission-status {
            color: rgba(255, 255, 255, 0.8);
            font-size: 0.8rem;
        }
        
        .permission-icon {
            color: #ffd700;
            margin-right: 0.3rem;
        }
        
        .user-role {
            color: #ffd700;
            font-weight: 600;
        }
        
        /* 반응형 디자인 */
        @media (max-width: 768px) {
            .navbar-nav .nav-link {
                padding: 0.5rem 1rem !important;
                margin: 0.2rem 0;
            }
            
            .user-status {
                margin: 1rem 0;
                text-align: center;
            }
        }
        
        /* 애니메이션 효과 */
        .navbar-nav .nav-item {
            animation: fadeInUp 0.6s ease forwards;
            opacity: 0;
        }
        
        .navbar-nav .nav-item:nth-child(1) { animation-delay: 0.1s; }
        .navbar-nav .nav-item:nth-child(2) { animation-delay: 0.2s; }
        .navbar-nav .nav-item:nth-child(3) { animation-delay: 0.3s; }
        .navbar-nav .nav-item:nth-child(4) { animation-delay: 0.4s; }
        .navbar-nav .nav-item:nth-child(5) { animation-delay: 0.5s; }
        
        @keyframes fadeInUp {
            from {
                opacity: 0;
                transform: translateY(20px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
    </style>
</head>
<body>
    <!-- 네비게이션 바 -->
    <nav class="navbar navbar-expand-lg">
        <div class="container-fluid">
            <!-- 브랜드 로고 -->
            <a class="navbar-brand" href="${pageContext.request.contextPath}/dashboard">
                <i class="fas fa-heartbeat me-2"></i>MediFlow
            </a>
            
            <!-- 반응형 토글 버튼 -->
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
                <span class="navbar-toggler-icon"></span>
            </button>
            
            <!-- 네비게이션 메뉴 -->
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav me-auto">
                    <li class="nav-item">
                        <a class="nav-link ${fn:contains(pageContext.request.requestURI, '/dashboard') ? 'active' : ''}" 
                           href="${pageContext.request.contextPath}/dashboard">
                            <i class="fas fa-tachometer-alt me-1"></i>대시보드
                        </a>
                    </li>
                    <li class="nav-item dropdown">
                        <a class="nav-link dropdown-toggle ${fn:contains(pageContext.request.requestURI, '/inventory') ? 'active' : ''}" 
                           href="#" role="button" data-bs-toggle="dropdown">
                            <i class="fas fa-boxes me-1"></i>물품관리
                        </a>
                        <ul class="dropdown-menu">
                            <li><a class="dropdown-item" href="${pageContext.request.contextPath}/inventory">재고 현황</a></li>
                            <li><a class="dropdown-item" href="${pageContext.request.contextPath}/inventory?action=add">품목 추가</a></li>
                            <li><a class="dropdown-item" href="${pageContext.request.contextPath}/inventory?action=low">재고 부족</a></li>
                        </ul>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link ${fn:contains(pageContext.request.requestURI, '/order') ? 'active' : ''}" 
                           href="${pageContext.request.contextPath}/order">
                            <i class="fas fa-shopping-cart me-1"></i>주문관리
                        </a>
                    </li>
                    <li class="nav-item dropdown">
                        <a class="nav-link dropdown-toggle ${fn:contains(pageContext.request.requestURI, '/hr') ? 'active' : ''}" 
                           href="#" role="button" data-bs-toggle="dropdown">
                            <i class="fas fa-users me-1"></i>인사관리
                        </a>
                        <ul class="dropdown-menu">
                            <li><a class="dropdown-item" href="${pageContext.request.contextPath}/hr/employee">직원 관리</a></li>
                            <li><a class="dropdown-item" href="${pageContext.request.contextPath}/hr/payroll">급여 관리</a></li>
                            <li><hr class="dropdown-divider"></li>
                            <li><a class="dropdown-item" href="${pageContext.request.contextPath}/hr/department">부서 관리</a></li>
                            <li><a class="dropdown-item" href="${pageContext.request.contextPath}/hr/position">직급 관리</a></li>
                        </ul>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link ${fn:contains(pageContext.request.requestURI, '/reports') ? 'active' : ''}" 
                           href="${pageContext.request.contextPath}/reports">
                            <i class="fas fa-chart-bar me-1"></i>리포트
                        </a>
                    </li>
                </ul>
                
                <!-- 사용자 상태 및 메뉴 -->
                <c:if test="${not empty sessionScope.userId}">
                    <div class="navbar-nav">
                        <!-- 사용자 상태 표시 -->
                        <div class="user-status me-3">
                            <div class="user-status-icon">
                                <i class="fas fa-user"></i>
                            </div>
                            <div class="user-status-text">
                                현재 접속: <span class="user-name">${sessionScope.name}님</span>
                            </div>
                            <div class="permission-status">
                                <i class="fas fa-shield-alt permission-icon"></i>
                                권한: <span class="user-role">${sessionScope.role}</span>
                            </div>
                        </div>
                        
                        <!-- 사용자 드롭다운 메뉴 -->
                        <div class="nav-item dropdown">
                            <a class="nav-link dropdown-toggle" href="#" role="button" data-bs-toggle="dropdown">
                                <i class="fas fa-user-circle me-1"></i>${sessionScope.name}님
                            </a>
                            <ul class="dropdown-menu dropdown-menu-end">
                                <li><h6 class="dropdown-header">사용자 정보</h6></li>
                                <li><a class="dropdown-item" href="#"><i class="fas fa-user me-2"></i>프로필</a></li>
                                <li><a class="dropdown-item" href="#"><i class="fas fa-cog me-2"></i>설정</a></li>
                                <li><hr class="dropdown-divider"></li>
                                <li><a class="dropdown-item" href="#"><i class="fas fa-shield-alt me-2"></i>권한: ${sessionScope.role}</a></li>
                                <li><hr class="dropdown-divider"></li>
                                <li><a class="dropdown-item text-danger" href="${pageContext.request.contextPath}/logout">
                                    <i class="fas fa-sign-out-alt me-2"></i>로그아웃
                                </a></li>
                            </ul>
                        </div>
                    </div>
                </c:if>
                
                <!-- 비로그인 상태 -->
                <c:if test="${empty sessionScope.userId}">
                    <div class="navbar-nav">
                        <a class="nav-link" href="${pageContext.request.contextPath}/login">
                            <i class="fas fa-sign-in-alt me-1"></i>로그인
                        </a>
                    </div>
                </c:if>
            </div>
        </div>
    </nav>
    
    <!-- 메인 콘텐츠 시작 -->
    <main class="main-content">
        
        <!-- 알림 메시지 -->
        <c:if test="${not empty sessionScope.successMessage}">
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                <i class="fas fa-check-circle me-2"></i>${sessionScope.successMessage}
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
            <c:remove var="successMessage" scope="session"/>
        </c:if>
        
        <c:if test="${not empty sessionScope.errorMessage}">
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                <i class="fas fa-exclamation-triangle me-2"></i>${sessionScope.errorMessage}
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
            <c:remove var="errorMessage" scope="session"/>
        </c:if>
