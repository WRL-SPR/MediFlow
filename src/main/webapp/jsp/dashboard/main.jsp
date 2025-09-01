<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<%-- 세션 검증 --%>
<c:if test="${empty sessionScope.userId}">
    <c:redirect url="/login?action=form&error=Login required"/>
</c:if>

<%-- CSRF 토큰 생성 --%>
<c:set var="csrfToken" value="${sessionScope['CSRF_TOKEN']}" scope="request"/>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>대시보드 | MediFlow</title>
    
    <!-- Google Fonts - Inter -->
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <!-- MediFlow 통합 디자인 시스템 -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/design-system.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/components.css">
    
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    
    <!-- Chart.js -->
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    
    <!-- MediFlow UI 유틸리티 -->
    <script src="${pageContext.request.contextPath}/js/mediflow-ui.js" defer></script>
</head>
<body>
    <!-- 네비게이션 포함 -->
    <jsp:include page="../common/navigation.jsp" />
    
    <!-- 메인 콘텐츠 -->
    <main class="main-content">
        <!-- 페이지 헤더 -->
        <div class="page-header">
            <div class="page-title">
                <h1>
                    <i class="fas fa-tachometer-alt me-2"></i>
                    대시보드
                </h1>
            </div>
            <div class="page-actions">
                <button class="btn btn-outline" onclick="refreshDashboard()" aria-label="대시보드 새로고침">
                    <i class="fas fa-sync-alt me-1"></i>
                    새로고침
                </button>
                <button class="btn btn-primary" onclick="showQuickActions()" aria-label="빠른 작업">
                    <i class="fas fa-plus me-1"></i>
                    빠른 작업
                </button>
                
                <!-- 사용자 정보 카드와 현재 시간 -->
                <div class="user-time-section">
                    <!-- 현재 시간 -->
                    <div class="current-time">
                        <i class="fas fa-clock me-1"></i>
                        <span id="currentTime" class="highlight-text"></span>
                    </div>
                    
                    <!-- 사용자 정보 드롭다운 카드 -->
                    <div class="user-dropdown-card" onclick="toggleUserDropdown()">
                        <div class="user-card-content">
                            <div class="user-avatar">
                                <i class="fas fa-user"></i>
                            </div>
                            <div class="user-info">
                                <div class="user-name">
                                    <c:out value="${not empty sessionScope.name ? sessionScope.name : sessionScope.username}"/>
                                </div>
                                <div class="user-session-info">
                                    <span class="user-role">권한: ${sessionScope.role}</span>
                                    <span class="session-time">
                                        <fmt:formatDate value="${sessionScope.loginTime}" pattern="HH:mm:ss"/>부터 접속중
                                    </span>
                                </div>
                            </div>
                            <div class="dropdown-arrow">
                                <i class="fas fa-chevron-down"></i>
                            </div>
                        </div>
                        
                        <!-- 드롭다운 메뉴 -->
                        <div class="user-dropdown-menu" id="userDropdownMenu">
                            <div class="dropdown-item">
                                <i class="fas fa-user me-2"></i>
                                프로필
                            </div>
                            <div class="dropdown-item">
                                <i class="fas fa-cog me-2"></i>
                                설정
                            </div>
                            <div class="dropdown-item">
                                <i class="fas fa-shield-alt me-2"></i>
                                권한: <span class="user-role-display">${sessionScope.role}</span>
                            </div>
                            <div class="dropdown-divider"></div>
                            <div class="dropdown-item logout" onclick="logout()">
                                <i class="fas fa-sign-out-alt me-2"></i>
                                로그아웃
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        
        <!-- 페이지 콘텐츠 -->
        <div class="page-content">
            <!-- 빠른 접근 메뉴 -->
            <section class="quick-access-section" role="navigation" aria-label="빠른 접근 메뉴">
                <div class="grid grid-cols-4">
                    <a href="${pageContext.request.contextPath}/inventory" class="quick-access-card" role="button">
                        <div class="quick-access-icon">
                            <i class="fas fa-boxes"></i>
                        </div>
                        <span class="quick-access-label">재고관리</span>
                        <small class="quick-access-desc">품목 관리 및 재고 현황</small>
                    </a>
                    
                    <a href="${pageContext.request.contextPath}/order" class="quick-access-card" role="button">
                        <div class="quick-access-icon">
                            <i class="fas fa-shopping-cart"></i>
                        </div>
                        <span class="quick-access-label">주문관리</span>
                        <small class="quick-access-desc">주문 처리 및 승인</small>
                    </a>
                    
                    <a href="${pageContext.request.contextPath}/employee" class="quick-access-card" role="button">
                        <div class="quick-access-icon">
                            <i class="fas fa-users"></i>
                        </div>
                        <span class="quick-access-label">직원관리</span>
                        <small class="quick-access-desc">직원 정보 및 권한</small>
                    </a>
                    
                    <a href="${pageContext.request.contextPath}/reports" class="quick-access-card" role="button">
                        <div class="quick-access-icon">
                            <i class="fas fa-chart-bar"></i>
                        </div>
                        <span class="quick-access-label">리포트</span>
                        <small class="quick-access-desc">통계 및 분석</small>
                    </a>
                </div>
            </section>

            <!-- 주요 통계 카드 -->
            <section class="stats-section" role="region" aria-label="주요 통계">
                <div class="grid grid-cols-4">
                    <div class="stat-card success">
                        <div class="stat-header">
                            <div class="stat-icon">
                                <i class="fas fa-boxes"></i>
                            </div>
                            <div class="stat-change positive">
                                <i class="fas fa-arrow-up"></i>
                                +5.2%
                            </div>
                        </div>
                        <div class="stat-value" id="totalItems" data-count="${not empty statistics.totalItems ? statistics.totalItems : 0}">
                            0
                        </div>
                        <div class="stat-label">총 품목 수</div>
                    </div>

                    <div class="stat-card medical">
                        <div class="stat-header">
                            <div class="stat-icon">
                                <i class="fas fa-users"></i>
                            </div>
                            <div class="stat-change positive">
                                <i class="fas fa-arrow-up"></i>
                                +2.1%
                            </div>
                        </div>
                        <div class="stat-value" id="totalEmployees" data-count="${not empty statistics.totalEmployees ? statistics.totalEmployees : 0}">
                            0
                        </div>
                        <div class="stat-label">총 직원 수</div>
                    </div>

                    <div class="stat-card warning">
                        <div class="stat-header">
                            <div class="stat-icon">
                                <i class="fas fa-clock"></i>
                            </div>
                            <div class="stat-change ${(not empty statistics.pendingOrders and statistics.pendingOrders > 5) ? 'negative' : 'positive'}">
                                <i class="fas fa-${(not empty statistics.pendingOrders and statistics.pendingOrders > 5) ? 'arrow-down' : 'arrow-up'}"></i>
                                ${(not empty statistics.pendingOrders and statistics.pendingOrders > 5) ? '+' : '-'}${not empty statistics.pendingOrders ? statistics.pendingOrders : 0}
                            </div>
                        </div>
                        <div class="stat-value" id="pendingOrders" data-count="${not empty statistics.pendingOrders ? statistics.pendingOrders : 0}">
                            0
                        </div>
                        <div class="stat-label">승인 대기 주문</div>
                    </div>

                    <div class="stat-card danger">
                        <div class="stat-header">
                            <div class="stat-icon">
                                <i class="fas fa-exclamation-triangle"></i>
                            </div>
                            <div class="stat-change ${(not empty statistics.lowStockCount and statistics.lowStockCount > 0) ? 'negative' : 'positive'}">
                                <i class="fas fa-exclamation-triangle"></i>
                                ${(not empty statistics.lowStockCount and statistics.lowStockCount > 0) ? '주의 필요' : '정상'}
                            </div>
                        </div>
                        <div class="stat-value" id="lowStockCount" data-count="${not empty statistics.lowStockCount ? statistics.lowStockCount : 0}">
                            0
                        </div>
                        <div class="stat-label">재고 부족 품목</div>
                    </div>
                </div>
            </section>

            <!-- 메인 콘텐츠 영역 -->
            <div class="dashboard-main-content">
                <!-- 왼쪽: 차트 영역 -->
                <div class="charts-section">
                    <!-- 월별 주문 통계 차트 -->
                    <div class="card">
                        <div class="card-header">
                            <h5 class="card-title">
                                <i class="fas fa-chart-line me-2"></i>
                                월별 주문 통계
                            </h5>
                            <p class="card-subtitle">최근 6개월간 주문 현황</p>
                        </div>
                        <div class="card-body">
                            <div style="position: relative; height: 300px;">
                                <canvas id="monthlyOrderChart" 
                                        role="img" 
                                        aria-label="월별 주문 통계 차트">
                                </canvas>
                            </div>
                        </div>
                    </div>

                    <!-- 재고 상태 분포 차트 -->
                    <div class="card">
                        <div class="card-header">
                            <h5 class="card-title">
                                <i class="fas fa-chart-pie me-2"></i>
                                재고 상태 분포
                            </h5>
                            <p class="card-subtitle">전체 품목의 재고 상태</p>
                        </div>
                        <div class="card-body">
                            <div style="position: relative; height: 250px;">
                                <canvas id="stockStatusChart" 
                                        role="img" 
                                        aria-label="재고 상태 분포 차트">
                                </canvas>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- 오른쪽: 알림 및 활동 영역 -->
                <div class="sidebar-section">
                    <!-- 시스템 알림 -->
                    <div class="card">
                        <div class="card-header">
                            <h5 class="card-title">
                                <i class="fas fa-bell me-2"></i>
                                시스템 알림
                            </h5>
                        </div>
                        <div class="card-body">
                            <c:if test="${not empty systemNotifications}">
                                <c:forEach var="notification" items="${systemNotifications}" varStatus="status">
                                    <div class="alert alert-${notification.type}">
                                        <i class="${notification.icon} me-2"></i>
                                        <strong>${notification.title}</strong>
                                        <p class="mb-0 mt-1">${notification.message}</p>
                                        <c:if test="${not empty notification.action}">
                                            <a href="${pageContext.request.contextPath}${notification.action}" class="btn btn-sm btn-outline mt-2">
                                                자세히 보기
                                            </a>
                                        </c:if>
                                    </div>
                                </c:forEach>
                            </c:if>
                            <c:if test="${empty systemNotifications}">
                                <p class="text-muted text-center">새로운 알림이 없습니다.</p>
                            </c:if>
                        </div>
                    </div>

                    <!-- 최근 활동 -->
                    <div class="card">
                        <div class="card-header">
                            <h5 class="card-title">
                                <i class="fas fa-history me-2"></i>
                                최근 활동
                            </h5>
                        </div>
                        <div class="card-body">
                            <c:if test="${not empty recentActivities}">
                                <div class="activity-list">
                                    <c:forEach var="activity" items="${recentActivities}" varStatus="status">
                                        <div class="activity-item">
                                            <div class="activity-icon">
                                                <i class="${activity.icon}"></i>
                                            </div>
                                            <div class="activity-content">
                                                <div class="activity-title">${activity.title}</div>
                                                <div class="activity-description">${activity.description}</div>
                                                <div class="activity-time">
                                                    <fmt:formatDate value="${activity.timestamp}" pattern="MM/dd HH:mm"/>
                                                </div>
                                            </div>
                                        </div>
                                    </c:forEach>
                                </div>
                            </c:if>
                            <c:if test="${empty recentActivities}">
                                <p class="text-muted text-center">최근 활동이 없습니다.</p>
                            </c:if>
                        </div>
                    </div>

                    <!-- 재고 부족 품목 -->
                    <c:if test="${not empty lowStockItems}">
                    <div class="card">
                        <div class="card-header">
                            <h5 class="card-title">
                                <i class="fas fa-exclamation-triangle me-2"></i>
                                재고 부족 품목
                            </h5>
                        </div>
                        <div class="card-body">
                            <div class="low-stock-list">
                                <c:forEach var="item" items="${lowStockItems}" varStatus="status">
                                    <div class="low-stock-item">
                                        <div class="item-info">
                                            <div class="item-name">${item.name}</div>
                                            <div class="item-quantity">
                                                <span class="inventory-status critical">
                                                    ${item.currentStock}개 남음
                                                </span>
                                            </div>
                                        </div>
                                        <a href="${pageContext.request.contextPath}/inventory/edit?id=${item.id}" 
                                           class="btn btn-sm btn-outline">
                                            재고 확인
                                        </a>
                                    </div>
                                </c:forEach>
                            </div>
                        </div>
                    </div>
                    </c:if>
                </div>
            </div>
        </div>
    </main>

    <!-- 빠른 작업 모달 -->
    <div class="modal-overlay" id="quickActionsModal" aria-hidden="true">
        <div class="modal">
            <div class="modal-header">
                <h3 class="modal-title">빠른 작업</h3>
                <button class="modal-close" onclick="closeQuickActions()" aria-label="닫기">
                    <i class="fas fa-times"></i>
                </button>
            </div>
            <div class="modal-body">
                <div class="grid grid-cols-2">
                    <a href="${pageContext.request.contextPath}/inventory/add" class="quick-action-item">
                        <i class="fas fa-plus"></i>
                        <span>새 품목 추가</span>
                    </a>
                    <a href="${pageContext.request.contextPath}/order/create" class="quick-action-item">
                        <i class="fas fa-shopping-cart"></i>
                        <span>새 주문 생성</span>
                    </a>
                    <a href="${pageContext.request.contextPath}/employee/add" class="quick-action-item">
                        <i class="fas fa-user-plus"></i>
                        <span>직원 등록</span>
                    </a>
                    <a href="${pageContext.request.contextPath}/reports/generate" class="quick-action-item">
                        <i class="fas fa-file-alt"></i>
                        <span>리포트 생성</span>
                    </a>
                </div>
            </div>
        </div>
    </div>

    <!-- 대시보드 전용 스타일 -->
    <style>
        /* 메인 콘텐츠 레이아웃 - 사이드바 겹침 방지 */
        .main-content {
            margin-left: 280px; /* 사이드바 너비만큼 여백 */
            padding: var(--spacing-6);
            min-height: 100vh;
            transition: margin-left 0.3s ease;
        }

        /* 모바일 반응형 - 사이드바 숨김 시 여백 제거 */
        @media (max-width: 1024px) {
            .main-content {
                margin-left: 0;
                padding-top: 60px; /* 상단 헤더 높이만큼 여백 */
            }
        }

        /* 빠른 접근 섹션 */
        .quick-access-section {
            margin-bottom: var(--spacing-8);
        }

        .quick-access-card {
            display: flex;
            flex-direction: column;
            align-items: center;
            padding: var(--spacing-6);
            background: var(--bg-primary);
            border: var(--border-width-thin) solid var(--border-color-light);
            border-radius: var(--border-radius-xl);
            text-decoration: none;
            color: var(--text-primary);
            transition: var(--transition-all);
            text-align: center;
        }

        .quick-access-card:hover {
            transform: translateY(-4px);
            box-shadow: var(--shadow-lg);
            border-color: var(--primary-300);
        }

        .quick-access-icon {
            width: 64px;
            height: 64px;
            border-radius: var(--border-radius-xl);
            background: var(--bg-gradient-primary);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: var(--font-size-2xl);
            color: var(--text-inverse);
            margin-bottom: var(--spacing-4);
        }

        .quick-access-label {
            font-size: var(--font-size-lg);
            font-weight: var(--font-weight-semibold);
            margin-bottom: var(--spacing-2);
        }

        .quick-access-desc {
            font-size: var(--font-size-sm);
            color: var(--text-tertiary);
            line-height: var(--line-height-tight);
        }

        /* 통계 섹션 */
        .stats-section {
            margin-bottom: var(--spacing-8);
        }

        /* 대시보드 메인 콘텐츠 */
        .dashboard-main-content {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: var(--spacing-8);
        }

        .charts-section {
            display: flex;
            flex-direction: column;
            gap: var(--spacing-6);
        }

        .sidebar-section {
            display: flex;
            flex-direction: column;
            gap: var(--spacing-6);
        }

        /* 활동 목록 */
        .activity-list {
            display: flex;
            flex-direction: column;
            gap: var(--spacing-4);
        }

        .activity-item {
            display: flex;
            gap: var(--spacing-3);
            padding: var(--spacing-3);
            border-radius: var(--border-radius-md);
            transition: var(--transition-colors);
        }

        .activity-item:hover {
            background: var(--bg-secondary);
        }

        .activity-icon {
            width: 32px;
            height: 32px;
            border-radius: var(--border-radius-md);
            background: var(--primary-100);
            color: var(--primary-600);
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }

        .activity-content {
            flex: 1;
        }

        .activity-title {
            font-weight: var(--font-weight-medium);
            margin-bottom: var(--spacing-1);
        }

        .activity-description {
            font-size: var(--font-size-sm);
            color: var(--text-secondary);
            margin-bottom: var(--spacing-1);
        }

        .activity-time {
            font-size: var(--font-size-xs);
            color: var(--text-tertiary);
        }

        /* 재고 부족 목록 */
        .low-stock-list {
            display: flex;
            flex-direction: column;
            gap: var(--spacing-3);
        }

        .low-stock-item {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: var(--spacing-3);
            border-radius: var(--border-radius-md);
            background: var(--danger-50);
            border: 1px solid var(--danger-200);
        }

        .item-name {
            font-weight: var(--font-weight-medium);
            margin-bottom: var(--spacing-1);
        }

        .item-quantity {
            font-size: var(--font-size-sm);
        }

        /* 빠른 작업 모달 */
        .quick-action-item {
            display: flex;
            flex-direction: column;
            align-items: center;
            padding: var(--spacing-6);
            background: var(--bg-primary);
            border: var(--border-width-thin) solid var(--border-color-light);
            border-radius: var(--border-radius-lg);
            text-decoration: none;
            color: var(--text-primary);
            transition: var(--transition-all);
            text-align: center;
        }

        .quick-action-item:hover {
            transform: translateY(-2px);
            box-shadow: var(--shadow-md);
            border-color: var(--primary-300);
        }

        .quick-action-item i {
            font-size: var(--font-size-2xl);
            color: var(--primary-600);
            margin-bottom: var(--spacing-3);
        }

        .quick-action-item span {
            font-weight: var(--font-weight-medium);
        }

        /* 반응형 디자인 */
        @media (max-width: 1024px) {
            .dashboard-main-content {
                grid-template-columns: 1fr;
            }
            
            .grid-cols-4 {
                grid-template-columns: repeat(2, 1fr);
            }
            
            .user-time-section {
                flex-direction: column;
                align-items: flex-end;
                gap: var(--spacing-3);
                margin-left: 0;
            }
            
            .user-dropdown-card {
                width: 100%;
                min-width: auto;
            }
        }

        @media (max-width: 768px) {
            .grid-cols-4 {
                grid-template-columns: 1fr;
            }
            
            .page-header {
                flex-direction: column;
                align-items: flex-start;
                gap: var(--spacing-4);
            }
            
            .page-actions {
                width: 100%;
                justify-content: flex-end;
            }
            
            .user-dropdown-card {
                min-width: 250px;
            }
            
            .user-session-info {
                font-size: 10px;
            }
            
            .user-dropdown-menu {
                left: 0;
                right: 0;
                max-width: 100%;
            }
        }

        /* 하이라이트 텍스트 */
        .highlight-text {
            color: var(--primary-600);
            font-weight: var(--font-weight-semibold);
        }

        /* 사용자 정보 및 시간 섹션 */
        .user-time-section {
            display: flex;
            align-items: center;
            gap: var(--spacing-4);
            margin-left: auto;
        }

        /* 사용자 드롭다운 카드 */
        .user-dropdown-card {
            position: relative;
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(10px);
            border: 1px solid rgba(255, 255, 255, 0.2);
            border-radius: var(--border-radius-xl);
            padding: var(--spacing-4);
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
            min-width: 280px;
        }

        .user-dropdown-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 24px rgba(0, 0, 0, 0.2);
            background: rgba(255, 255, 255, 0.15);
        }

        .user-card-content {
            display: flex;
            align-items: center;
            gap: var(--spacing-3);
            color: var(--text-primary);
        }

        .user-avatar {
            width: 40px;
            height: 40px;
            background: var(--primary-100);
            border-radius: var(--border-radius-full);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: var(--font-size-lg);
            color: var(--primary-600);
        }

        .user-info {
            flex: 1;
        }

        .user-name {
            font-size: var(--font-size-base);
            font-weight: var(--font-weight-semibold);
            margin-bottom: var(--spacing-1);
        }

        .user-session-info {
            display: flex;
            flex-direction: column;
            gap: 2px;
            font-size: var(--font-size-xs);
            opacity: 0.9;
        }

        .user-role {
            font-weight: var(--font-weight-medium);
        }

        .session-time {
            opacity: 0.8;
        }

        .dropdown-arrow {
            transition: transform 0.3s ease;
        }

        .user-dropdown-card.active .dropdown-arrow {
            transform: rotate(180deg);
        }

        /* 드롭다운 메뉴 */
        .user-dropdown-menu {
            position: absolute;
            top: 100%;
            left: 0;
            right: 0;
            background: white;
            border-radius: var(--border-radius-lg);
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.15);
            opacity: 0;
            visibility: hidden;
            transform: translateY(-10px);
            transition: all 0.3s ease;
            z-index: 1000;
            margin-top: var(--spacing-2);
            border: 1px solid var(--border-color-light);
        }

        .user-dropdown-card.active .user-dropdown-menu {
            opacity: 1;
            visibility: visible;
            transform: translateY(0);
        }

        .dropdown-item {
            display: flex;
            align-items: center;
            padding: var(--spacing-3) var(--spacing-4);
            color: var(--text-primary);
            font-size: var(--font-size-sm);
            cursor: pointer;
            transition: background-color 0.2s ease;
        }

        .dropdown-item:hover {
            background: var(--bg-secondary);
        }

        .dropdown-item:first-child {
            border-radius: var(--border-radius-lg) var(--border-radius-lg) 0 0;
        }

        .dropdown-item:last-child {
            border-radius: 0 0 var(--border-radius-lg) var(--border-radius-lg);
        }

        .dropdown-item.logout {
            color: var(--danger-600);
            border-top: 1px solid var(--border-color-light);
        }

        .dropdown-item.logout:hover {
            background: var(--danger-50);
        }

        .dropdown-divider {
            height: 1px;
            background: var(--border-color-light);
            margin: var(--spacing-2) 0;
        }

        .user-role-display {
            font-weight: var(--font-weight-semibold);
            color: var(--primary-600);
        }

        /* 현재 시간 */
        .current-time {
            display: flex;
            align-items: center;
            font-size: var(--font-size-sm);
            color: var(--text-secondary);
        }

        /* 애니메이션 */
        .animate-on-scroll {
            opacity: 0;
            transform: translateY(20px);
            transition: all 0.6s ease-out;
        }

        .animate-on-scroll.animate-in {
            opacity: 1;
            transform: translateY(0);
        }
    </style>

    <!-- 대시보드 전용 스크립트 -->
    <script>
        // 대시보드 초기화
        document.addEventListener('DOMContentLoaded', function() {
            initializeDashboard();
            updateCurrentTime();
            setInterval(updateCurrentTime, 1000);
        });

        // 대시보드 초기화
        function initializeDashboard() {
            // 통계 카드 애니메이션
            animateStatCards();
            
            // 차트 초기화
            initializeCharts();
            
            // 스크롤 애니메이션
            setupScrollAnimations();
        }

        // 통계 카드 애니메이션
        function animateStatCards() {
            const statCards = document.querySelectorAll('.stat-card');
            statCards.forEach((card, index) => {
                setTimeout(() => {
                    card.classList.add('animate-on-scroll');
                    setTimeout(() => card.classList.add('animate-in'), 100);
                }, index * 100);
            });
        }

        // 차트 초기화
        function initializeCharts() {
            // 월별 주문 통계 차트
            const monthlyCtx = document.getElementById('monthlyOrderChart');
            if (monthlyCtx) {
                new Chart(monthlyCtx, {
                    type: 'line',
                    data: {
                        labels: ['1월', '2월', '3월', '4월', '5월', '6월'],
                        datasets: [{
                            label: '주문 수',
                            data: [65, 59, 80, 81, 56, 55],
                            borderColor: 'rgb(59, 130, 246)',
                            backgroundColor: 'rgba(59, 130, 246, 0.1)',
                            tension: 0.4,
                            fill: true
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        plugins: {
                            legend: {
                                display: false
                            }
                        },
                        scales: {
                            y: {
                                beginAtZero: true,
                                grid: {
                                    color: 'rgba(0, 0, 0, 0.1)'
                                }
                            },
                            x: {
                                grid: {
                                    display: false
                                }
                            }
                        }
                    }
                });
            }

            // 재고 상태 분포 차트
            const stockCtx = document.getElementById('stockStatusChart');
            if (stockCtx) {
                new Chart(stockCtx, {
                    type: 'doughnut',
                    data: {
                        labels: ['정상', '부족', '위험'],
                        datasets: [{
                            data: [70, 20, 10],
                            backgroundColor: [
                                'rgb(34, 197, 94)',
                                'rgb(251, 191, 36)',
                                'rgb(239, 68, 68)'
                            ],
                            borderWidth: 0
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        plugins: {
                            legend: {
                                position: 'bottom'
                            }
                        }
                    }
                });
            }
        }

        // 스크롤 애니메이션 설정
        function setupScrollAnimations() {
            const observer = new IntersectionObserver((entries) => {
                entries.forEach(entry => {
                    if (entry.isIntersecting) {
                        entry.target.classList.add('animate-in');
                    }
                });
            }, {
                threshold: 0.1,
                rootMargin: '0px 0px -50px 0px'
            });

            document.querySelectorAll('.animate-on-scroll').forEach(el => {
                observer.observe(el);
            });
        }

        // 현재 시간 업데이트
        function updateCurrentTime() {
            const now = new Date();
            const timeString = now.toLocaleString('ko-KR', {
                year: 'numeric',
                month: '2-digit',
                day: '2-digit',
                hour: '2-digit',
                minute: '2-digit',
                second: '2-digit'
            });
            document.getElementById('currentTime').textContent = timeString;
        }

        // 대시보드 새로고침
        function refreshDashboard() {
            const refreshBtn = event.target.closest('button');
            const originalText = refreshBtn.innerHTML;
            
            // 로딩 상태 표시
            refreshBtn.innerHTML = '<i class="fas fa-spinner fa-spin me-1"></i>새로고침 중...';
            refreshBtn.disabled = true;
            
            // 통계 데이터만 새로고침 (페이지 전체 새로고침 대신)
            updateDashboardStatistics().finally(() => {
                // 원래 상태로 복원
                refreshBtn.innerHTML = originalText;
                refreshBtn.disabled = false;
            });
        }

        // 빠른 작업 모달 표시
        function showQuickActions() {
            document.getElementById('quickActionsModal').classList.add('active');
        }

        // 빠른 작업 모달 닫기
        function closeQuickActions() {
            document.getElementById('quickActionsModal').classList.remove('active');
        }

        // 통계 카드 카운트 애니메이션
        function animateCount(element, targetCount) {
            let currentCount = 0;
            const increment = targetCount / 50;
            const timer = setInterval(() => {
                currentCount += increment;
                if (currentCount >= targetCount) {
                    currentCount = targetCount;
                    clearInterval(timer);
                }
                element.textContent = Math.floor(currentCount);
            }, 20);
        }

        // 페이지 로드 시 통계 카드 애니메이션 및 실시간 업데이트
        window.addEventListener('load', () => {
            // 초기 애니메이션
            document.querySelectorAll('[data-count]').forEach(element => {
                const targetCount = parseInt(element.getAttribute('data-count'));
                if (targetCount > 0) {
                    animateCount(element, targetCount);
                }
            });
            
            // 실시간 통계 업데이트 시작
            startRealTimeUpdates();
        });
        
        // 실시간 통계 업데이트
        function startRealTimeUpdates() {
            // 30초마다 통계 데이터 업데이트
            setInterval(updateDashboardStatistics, 30000);
            
            // 페이지가 활성화될 때마다 업데이트
            document.addEventListener('visibilitychange', () => {
                if (!document.hidden) {
                    updateDashboardStatistics();
                }
            });
        }
        
        // 대시보드 통계 업데이트
        async function updateDashboardStatistics() {
            try {
                const response = await fetch('${pageContext.request.contextPath}/dashboard?action=stats', {
                    method: 'GET',
                    headers: {
                        'X-Requested-With': 'XMLHttpRequest'
                    }
                });
                
                if (response.ok) {
                    const stats = await response.json();
                    updateStatCards(stats);
                }
            } catch (error) {
                console.error('통계 업데이트 실패:', error);
            }
        }
        
        // 통계 카드 업데이트
        function updateStatCards(stats) {
            // 총 품목 수
            const totalItemsElement = document.getElementById('totalItems');
            if (totalItemsElement && stats.totalItems !== undefined) {
                const currentCount = parseInt(totalItemsElement.textContent) || 0;
                const targetCount = stats.totalItems;
                if (currentCount !== targetCount) {
                    animateCount(totalItemsElement, targetCount);
                    totalItemsElement.setAttribute('data-count', targetCount);
                }
            }
            
            // 총 직원 수
            const totalEmployeesElement = document.getElementById('totalEmployees');
            if (totalEmployeesElement && stats.totalEmployees !== undefined) {
                const currentCount = parseInt(totalEmployeesElement.textContent) || 0;
                const targetCount = stats.totalEmployees;
                if (currentCount !== targetCount) {
                    animateCount(totalEmployeesElement, targetCount);
                    totalEmployeesElement.setAttribute('data-count', targetCount);
                }
            }
            
            // 승인 대기 주문
            const pendingOrdersElement = document.getElementById('pendingOrders');
            if (pendingOrdersElement && stats.pendingOrders !== undefined) {
                const currentCount = parseInt(pendingOrdersElement.textContent) || 0;
                const targetCount = stats.pendingOrders;
                if (currentCount !== targetCount) {
                    animateCount(pendingOrdersElement, targetCount);
                    pendingOrdersElement.setAttribute('data-count', targetCount);
                    
                    // 경고 상태 업데이트
                    updateOrderWarningStatus(pendingOrdersElement, targetCount);
                }
            }
            
            // 재고 부족 품목
            const lowStockElement = document.getElementById('lowStockCount');
            if (lowStockElement && stats.lowStockCount !== undefined) {
                const currentCount = parseInt(lowStockElement.textContent) || 0;
                const targetCount = stats.lowStockCount;
                if (currentCount !== targetCount) {
                    animateCount(lowStockElement, targetCount);
                    lowStockElement.setAttribute('data-count', targetCount);
                    
                    // 경고 상태 업데이트
                    updateStockWarningStatus(lowStockElement, targetCount);
                }
            }
        }
        
        // 주문 경고 상태 업데이트
        function updateOrderWarningStatus(element, count) {
            const warningElement = element.closest('.stat-card').querySelector('.stat-change');
            if (warningElement) {
                if (count > 5) {
                    warningElement.innerHTML = '<i class="fas fa-arrow-down"></i>+' + count;
                    warningElement.className = 'stat-change negative';
                } else {
                    warningElement.innerHTML = '<i class="fas fa-arrow-up"></i>+' + count;
                    warningElement.className = 'stat-change positive';
                }
            }
        }
        
        // 재고 경고 상태 업데이트
        function updateStockWarningStatus(element, count) {
            const warningElement = element.closest('.stat-card').querySelector('.stat-change');
            if (warningElement) {
                if (count > 0) {
                    warningElement.innerHTML = '<i class="fas fa-exclamation-triangle"></i>주의 필요';
                    warningElement.className = 'stat-change negative';
                } else {
                    warningElement.innerHTML = '<i class="fas fa-exclamation-triangle"></i>정상';
                    warningElement.className = 'stat-change positive';
                }
            }
        }

        // 사용자 드롭다운 토글
        function toggleUserDropdown() {
            const userCard = document.querySelector('.user-dropdown-card');
            userCard.classList.toggle('active');
        }

        // 외부 클릭시 드롭다운 닫기
        document.addEventListener('click', function(event) {
            const userCard = document.querySelector('.user-dropdown-card');
            if (userCard && !userCard.contains(event.target)) {
                userCard.classList.remove('active');
            }
        });

        // 로그아웃 기능
        function logout() {
            if (confirm('로그아웃 하시겠습니까?')) {
                // 세션 정리 및 로그아웃 처리
                fetch('${pageContext.request.contextPath}/logout', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded',
                        'X-CSRF-Token': '${csrfToken}'
                    }
                }).then(response => {
                    if (response.ok) {
                        window.location.href = '${pageContext.request.contextPath}/login';
                    } else {
                        alert('로그아웃 중 오류가 발생했습니다.');
                    }
                }).catch(error => {
                    console.error('Logout error:', error);
                    // 오류가 발생해도 로그인 페이지로 리다이렉트
                    window.location.href = '${pageContext.request.contextPath}/login';
                });
            }
        }
    </script>
    
    <!-- 세션 연장 모달 포함 -->
    <%@ include file="../common/session-extend-modal.jsp" %>
    
    <!-- Bootstrap JavaScript -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    
    <!-- 세션 관리 JavaScript -->
    <script src="${pageContext.request.contextPath}/js/session-manager.js"></script>
</body>
</html>
