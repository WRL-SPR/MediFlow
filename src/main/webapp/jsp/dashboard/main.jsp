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
                <p class="page-subtitle">
                    <i class="fas fa-user me-1"></i>
                    <span class="highlight-text">
                        <c:out value="${not empty sessionScope.name ? sessionScope.name : sessionScope.username}"/>
                    </span>님, 환영합니다! | 
                    <i class="fas fa-clock me-1"></i>
                    <span id="currentTime" class="highlight-text"></span>
                </p>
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
        }

        /* 하이라이트 텍스트 */
        .highlight-text {
            color: var(--primary-600);
            font-weight: var(--font-weight-semibold);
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
            
            // 실제 새로고침
            setTimeout(() => {
                location.reload();
            }, 1000);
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

        // 페이지 로드 시 통계 카드 애니메이션
        window.addEventListener('load', () => {
            document.querySelectorAll('[data-count]').forEach(element => {
                const targetCount = parseInt(element.getAttribute('data-count'));
                if (targetCount > 0) {
                    animateCount(element, targetCount);
                }
            });
        });
    </script>
</body>
</html>
