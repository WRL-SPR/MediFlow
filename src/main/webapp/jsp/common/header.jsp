<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<%@ page import="com.mediflow.model.*" %>
<%@ page import="com.mediflow.dao.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="java.sql.Date" %>
<%@ page import="java.sql.Timestamp" %>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${pageTitle} - MediFlow</title>
    
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome -->
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <!-- 디자인 시스템 CSS -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/design-system.css">
    <!-- 공통 CSS -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/common.css">
    
    <style>
        /* ERP 시스템에 최적화된 네비게이션 바 스타일 - 1280x1024 & 16:9 최적화 */
        .navbar {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            box-shadow: 0 2px 12px rgba(0, 0, 0, 0.1);
            padding: 0.5rem 0;
            min-height: 45px;
        }
        
        .navbar-brand {
            font-size: 1.2rem;
            font-weight: 700;
            color: #ffffff !important;
            text-shadow: 0 1px 3px rgba(0, 0, 0, 0.3);
            transition: all 0.3s ease;
        }
        
        .navbar-brand:hover {
            transform: translateY(-1px);
            text-shadow: 0 2px 5px rgba(0, 0, 0, 0.4);
        }
        
        .navbar-nav .nav-link {
            color: rgba(255, 255, 255, 0.9) !important;
            font-weight: 500;
            padding: 0.4rem 0.8rem !important;
            margin: 0 0.1rem;
            border-radius: 16px;
            transition: all 0.3s ease;
            position: relative;
            white-space: nowrap;
            font-size: 0.75rem;
        }
        
        .navbar-nav .nav-link:hover,
        .navbar-nav .nav-link.active {
            color: #ffffff !important;
            background: rgba(255, 255, 255, 0.15);
            transform: translateY(-1px);
        }
        
        .navbar-nav .nav-link.active::after {
            content: '';
            position: absolute;
            bottom: 0;
            left: 50%;
            transform: translateX(-50%);
            width: 20px;
            height: 2px;
            background: #ffffff;
            border-radius: 1px;
        }
        
        .dropdown-menu {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            border: none;
            border-radius: 10px;
            box-shadow: 0 6px 20px rgba(0, 0, 0, 0.2);
            padding: 0.6rem 0;
            min-width: 160px;
        }
        
        .dropdown-item {
            padding: 0.5rem 1rem;
            color: #333;
            transition: all 0.3s ease;
            border-radius: 5px;
            margin: 0 0.3rem;
            font-size: 0.75rem;
        }
        
        .dropdown-item:hover {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: #ffffff;
            transform: translateX(5px);
        }
        
        /* 사용자 상태 표시 스타일 - 1280x1024 & 16:9 최적화 */
        .user-status {
            background: rgba(255, 255, 255, 0.1);
            border-radius: 12px;
            padding: 0.5rem 0.8rem;
            backdrop-filter: blur(10px);
            border: 1px solid rgba(255, 255, 255, 0.2);
            min-width: 140px;
        }
        
        .user-status-header {
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        
        .user-status-icon {
            width: 28px;
            height: 28px;
            background: rgba(255, 255, 255, 0.2);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }
        
        .user-status-icon i {
            color: #ffffff;
            font-size: 0.9rem;
        }
        
        .user-info {
            display: flex;
            flex-direction: column;
            gap: 0.2rem;
            min-width: 0;
        }
        
        .user-name {
            color: #ffffff;
            font-weight: 600;
            font-size: 0.75rem;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        
        .user-role-badge {
            background: linear-gradient(135deg, #ffd700, #ffed4e);
            color: #2c3e50;
            padding: 0.15rem 0.4rem;
            border-radius: 8px;
            font-size: 0.6rem;
            font-weight: 700;
            text-align: center;
            text-transform: uppercase;
            letter-spacing: 0.3px;
            box-shadow: 0 1px 4px rgba(255, 215, 0, 0.3);
            white-space: nowrap;
        }
        
        .user-role-badge:hover {
            transform: translateY(-1px);
            box-shadow: 0 2px 6px rgba(255, 215, 0, 0.4);
        }
        
        /* 반응형 디자인 - 1280x1024 & 16:9 최적화 */
        @media (max-width: 1280px) {
            .navbar-nav .nav-link {
                padding: 0.5rem 0.9rem !important;
                margin: 0 0.1rem;
                font-size: 0.8rem;
            }
            
            .user-status {
                min-width: 160px;
                padding: 0.7rem 1rem;
            }
            
            .user-status-icon {
                width: 35px;
                height: 35px;
            }
            
            .user-name {
                font-size: 0.85rem;
            }
        }
        
        @media (max-width: 1200px) {
            .navbar-nav .nav-link {
                padding: 0.5rem 0.8rem !important;
                margin: 0 0.1rem;
                font-size: 0.75rem;
            }
            
            .user-status {
                min-width: 150px;
                padding: 0.6rem 0.9rem;
            }
        }
        
        @media (max-width: 992px) {
            .navbar-nav .nav-link {
                padding: 0.4rem 0.7rem !important;
                font-size: 0.7rem;
            }
            
            .navbar-brand {
                font-size: 1.3rem;
            }
            
            .user-status {
                min-width: 140px;
                padding: 0.6rem 0.8rem;
            }
        }
        
        @media (max-width: 768px) {
            .navbar-nav .nav-link {
                padding: 0.5rem 1rem !important;
                margin: 0.2rem 0;
                text-align: center;
            }
            
            .user-status {
                margin: 1rem 0;
                text-align: center;
                min-width: auto;
            }
            
            .dropdown-menu {
                min-width: 180px;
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
        
        /* ERP 시스템에 최적화된 메인 콘텐츠 영역 */
        .main-content {
            padding: 2rem 0;
            min-height: calc(100vh - 140px);
            background: #f8f9fa;
        }
        
        /* ERP 시스템에 적합한 컨테이너 */
        .container {
            max-width: 1400px;
            margin: 0 auto;
            padding: 0 1rem;
        }
        
        .container-fluid {
            padding: 0 2rem;
        }
        
        /* ERP 시스템에 최적화된 테이블 스타일 */
        table {
            width: 100%;
            border-collapse: collapse;
            background: #ffffff;
            border-radius: 8px;
            overflow: hidden;
            box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1);
            margin: 1rem 0;
        }
        
        th, td {
            padding: 1rem;
            text-align: left;
            border-bottom: 1px solid #e9ecef;
        }
        
        th {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: #ffffff;
            font-weight: 600;
            font-size: 0.9rem;
        }
        
        tr:hover {
            background: #f8f9fa;
        }
        
        /* ERP 시스템에 최적화된 폼 스타일 */
        .form-group {
            margin-bottom: 1.5rem;
        }
        
        label {
            display: block;
            margin-bottom: 0.5rem;
            font-weight: 600;
            color: #495057;
        }
        
        input[type="text"], input[type="email"], input[type="tel"], 
        input[type="number"], input[type="date"], select, textarea {
            width: 100%;
            padding: 0.75rem;
            border: 2px solid #e9ecef;
            border-radius: 8px;
            font-size: 1rem;
            transition: border-color 0.3s ease;
        }
        
        input[type="text"]:focus, input[type="email"]:focus, input[type="tel"]:focus,
        input[type="number"]:focus, input[type="date"]:focus, select:focus, textarea:focus {
            outline: none;
            border-color: #667eea;
            box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
        }
        
        /* ERP 시스템에 최적화된 버튼 스타일 */
        .btn {
            display: inline-block;
            padding: 0.75rem 1.5rem;
            border: none;
            border-radius: 8px;
            font-size: 1rem;
            font-weight: 600;
            text-decoration: none;
            cursor: pointer;
            transition: all 0.3s ease;
            text-align: center;
            min-width: 120px;
        }
        
        .btn-primary {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: #ffffff;
        }
        
        .btn-primary:hover {
            background: linear-gradient(135deg, #5a6fd8 0%, #6a4190 100%);
            transform: translateY(-2px);
            box-shadow: 0 4px 15px rgba(102, 126, 234, 0.4);
        }
        
        .btn-secondary {
            background: #6c757d;
            color: #ffffff;
        }
        
        .btn-secondary:hover {
            background: #5a6268;
            transform: translateY(-2px);
        }
        
        .btn-danger {
            background: #dc3545;
            color: #ffffff;
        }
        
        .btn-danger:hover {
            background: #c82333;
            transform: translateY(-2px);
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
                    
                    <!-- 로그인된 사용자만 접근 가능한 메뉴들 -->
                    <c:if test="${not empty sessionScope.userId}">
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
                        <li class="nav-item">
                            <a class="nav-link ${fn:contains(pageContext.request.requestURI, '/employee') ? 'active' : ''}" 
                               href="${pageContext.request.contextPath}/employee">
                                <i class="fas fa-users me-1"></i>직원관리
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link ${fn:contains(pageContext.request.requestURI, '/reports') ? 'active' : ''}" 
                               href="${pageContext.request.contextPath}/reports">
                                <i class="fas fa-chart-bar me-1"></i>리포트
                            </a>
                        </li>
                    </c:if>
                </ul>
                
                <!-- 사용자 상태 및 메뉴 -->
                <c:if test="${not empty sessionScope.userId}">
                    <div class="navbar-nav">
                        <!-- 사용자 상태 표시 -->
                        <div class="user-status me-3">
                            <div class="user-status-header">
                                <div class="user-status-icon">
                                    <i class="fas fa-user"></i>
                                </div>
                                <div class="user-info">
                                    <div class="user-name">${sessionScope.username}님</div>
                                    <div class="user-role-badge">${sessionScope.role}</div>
                                </div>
                            </div>
                        </div>
                        
                        <!-- 사용자 드롭다운 메뉴 -->
                        <div class="nav-item dropdown">
                            <a class="nav-link dropdown-toggle" href="#" role="button" data-bs-toggle="dropdown">
                                <i class="fas fa-user-circle me-1"></i>${sessionScope.username}님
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
                        <a class="nav-link" href="${pageContext.request.contextPath}/signup">
                            <i class="fas fa-user-plus me-1"></i>회원가입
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
