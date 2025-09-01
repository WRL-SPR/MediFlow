<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>MediFlow - ${pageTitle}</title>
    
    <!-- Bootstrap CSS 5.3 (최신 LTS) -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome 6.5 -->
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" rel="stylesheet">
    <!-- MediFlow 통합 디자인 시스템 -->
    <link href="${pageContext.request.contextPath}/css/design-system.css" rel="stylesheet">
    <!-- 커스텀 CSS -->
    <link href="${pageContext.request.contextPath}/css/common.css" rel="stylesheet">
</head>
<body>
    <!-- 간단한 네비게이션 바 (인증 페이지용) -->
    <nav class="navbar navbar-expand-lg navbar-dark sticky-top">
        <div class="container-fluid">
            <a class="navbar-brand" href="${pageContext.request.contextPath}/">
                <i class="fas fa-heartbeat me-2"></i>MediFlow
            </a>
            
            <div class="navbar-nav ms-auto">
                <%
                // 로그인 상태 확인 (정적 메서드 사용)
                if (com.mediflow.util.SessionUtil.isLoggedIn(request)) {
                    // 로그인된 사용자는 대시보드로
                %>
                    <a class="nav-link" href="${pageContext.request.contextPath}/dashboard">
                        <i class="fas fa-tachometer-alt me-1"></i>대시보드
                    </a>
                <%
                } else {
                    // 로그인되지 않은 사용자는 메인 페이지로
                %>
                    <a class="nav-link" href="${pageContext.request.contextPath}/">
                        <i class="fas fa-home me-1"></i>홈으로
                    </a>
                <%
                }
                %>
            </div>
        </div>
    </nav>
    
    <!-- 메인 컨텐츠 시작 -->
    <div class="container-fluid mt-4">
    
    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</div>
</body>
</html> 