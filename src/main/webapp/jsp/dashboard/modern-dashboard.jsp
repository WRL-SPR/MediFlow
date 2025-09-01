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
    <title>MediFlow 현대적 ERP 대시보드</title>
    
    <!-- Google Fonts - Inter -->
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <!-- MediFlow 통합 디자인 시스템 -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/design-system.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/components.css">
    
    <!-- Chart.js -->
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
</head>
<body>
    <!-- 네비게이션 포함 -->
    <jsp:include page="../common/navigation.jsp" />
    
    <!-- 메인 콘텐츠 -->
    <main class="main-content">
        <!-- 페이지 헤더 -->
        <div class="page-header">
            <div class="page-title">
                <h1>대시보드</h1>
                <p class="page-subtitle">MediFlow 시스템 현황 및 주요 지표</p>
            </div>
            <div class="page-actions">
                <button class="btn btn-primary" onclick="refreshDashboard()">
                    <i class="fas fa-sync-alt"></i>
                    새로고침
                </button>
                <button class="btn btn-outline" onclick="exportDashboard()">
                    <i class="fas fa-download"></i>
                    내보내기
                </button>
            </div>
        </div>

        <!-- 통계 카드 그리드 -->
        <div class="dashboard-stats grid grid-cols-4">
            <!-- 총 물품 수 -->
            <div class="stat-card">
                <div class="stat-header">
                    <div class="stat-icon">
                        <i class="fas fa-boxes"></i>
                    </div>
                    <div class="stat-change positive">
                        <i class="fas fa-arrow-up"></i>
                        <span>+12%</span>
                    </div>
                </div>
                <div class="stat-value">1,247</div>
                <div class="stat-label">총 물품 수</div>
            </div>

            <!-- 재고 부족 물품 -->
            <div class="stat-card warning">
                <div class="stat-header">
                    <div class="stat-icon">
                        <i class="fas fa-exclamation-triangle"></i>
                    </div>
                    <div class="stat-change negative">
                        <i class="fas fa-arrow-down"></i>
                        <span>-5%</span>
                    </div>
                </div>
                <div class="stat-value">23</div>
                <div class="stat-label">재고 부족 물품</div>
            </div>

            <!-- 이번 달 주문 -->
            <div class="stat-card success">
                <div class="stat-header">
                    <div class="stat-icon">
                        <i class="fas fa-shopping-cart"></i>
                    </div>
                    <div class="stat-change positive">
                        <i class="fas fa-arrow-up"></i>
                        <span>+8%</span>
                    </div>
                </div>
                <div class="stat-value">156</div>
                <div class="stat-label">이번 달 주문</div>
            </div>

            <!-- 총 직원 수 -->
            <div class="stat-card medical">
                <div class="stat-header">
                    <div class="stat-icon">
                        <i class="fas fa-users"></i>
                    </div>
                    <div class="stat-change positive">
                        <i class="fas fa-arrow-up"></i>
                        <span>+3%</span>
                    </div>
                </div>
                <div class="stat-value">89</div>
                <div class="stat-label">총 직원 수</div>
            </div>
        </div>

        <!-- 메인 콘텐츠 그리드 -->
        <div class="dashboard-content grid grid-cols-3">
            <!-- 차트 섹션 -->
            <div class="dashboard-charts">
                <!-- 월별 재고 현황 차트 -->
                <div class="card">
                    <div class="card-header">
                        <div class="card-title">월별 재고 현황</div>
                        <div class="card-actions">
                            <select class="form-control" id="chartPeriod">
                                <option value="6">최근 6개월</option>
                                <option value="12">최근 12개월</option>
                                <option value="24">최근 24개월</option>
                            </select>
                        </div>
                    </div>
                    <div class="card-body">
                        <canvas id="inventoryChart" width="400" height="200"></canvas>
                    </div>
                </div>

                <!-- 카테고리별 물품 분포 -->
                <div class="card">
                    <div class="card-header">
                        <div class="card-title">카테고리별 물품 분포</div>
                    </div>
                    <div class="card-body">
                        <canvas id="categoryChart" width="400" height="200"></canvas>
                    </div>
                </div>
            </div>

            <!-- 최근 활동 및 알림 -->
            <div class="dashboard-activity">
                <!-- 최근 주문 -->
                <div class="card">
                    <div class="card-header">
                        <div class="card-title">최근 주문</div>
                        <a href="${pageContext.request.contextPath}/order?action=list" class="btn btn-sm btn-outline">전체보기</a>
                    </div>
                    <div class="card-body">
                        <div class="activity-list">
                            <div class="activity-item">
                                <div class="activity-icon success">
                                    <i class="fas fa-check"></i>
                                </div>
                                <div class="activity-content">
                                    <div class="activity-title">의료용품 주문 #2024-001</div>
                                    <div class="activity-meta">김의사님이 2분 전에 승인</div>
                                </div>
                                <div class="activity-status">
                                    <span class="badge badge-success">승인됨</span>
                                </div>
                            </div>
                            
                            <div class="activity-item">
                                <div class="activity-icon warning">
                                    <i class="fas fa-clock"></i>
                                </div>
                                <div class="activity-content">
                                    <div class="activity-title">수술용품 주문 #2024-002</div>
                                    <div class="activity-meta">이간호사님이 15분 전에 요청</div>
                                </div>
                                <div class="activity-status">
                                    <span class="badge badge-warning">승인 대기</span>
                                </div>
                            </div>
                            
                            <div class="activity-item">
                                <div class="activity-icon info">
                                    <i class="fas fa-info"></i>
                                </div>
                                <div class="activity-content">
                                    <div class="activity-title">응급용품 주문 #2024-003</div>
                                    <div class="activity-meta">박응급님이 1시간 전에 요청</div>
                                </div>
                                <div class="activity-status">
                                    <span class="badge badge-info">검토 중</span>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- 재고 알림 -->
                <div class="card">
                    <div class="card-header">
                        <div class="card-title">재고 알림</div>
                        <a href="${pageContext.request.contextPath}/inventory?action=low" class="btn btn-sm btn-outline">전체보기</a>
                    </div>
                    <div class="card-body">
                        <div class="alert-list">
                            <div class="alert alert-warning">
                                <i class="fas fa-exclamation-triangle"></i>
                                <span>마스크 재고가 부족합니다 (현재: 50개)</span>
                            </div>
                            <div class="alert alert-danger">
                                <i class="fas fa-exclamation-circle"></i>
                                <span>수술용 장갑 재고가 임계치에 도달했습니다</span>
                            </div>
                            <div class="alert alert-info">
                                <i class="fas fa-info-circle"></i>
                                <span>의료용 테이프 재주문이 필요합니다</span>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- 빠른 액션 및 요약 -->
            <div class="dashboard-summary">
                <!-- 빠른 액션 -->
                <div class="card">
                    <div class="card-header">
                        <div class="card-title">빠른 액션</div>
                    </div>
                    <div class="card-body">
                        <div class="quick-actions">
                            <a href="${pageContext.request.contextPath}/inventory?action=add" class="quick-action-item">
                                <div class="quick-action-icon">
                                    <i class="fas fa-plus"></i>
                                </div>
                                <div class="quick-action-text">새 물품 등록</div>
                            </a>
                            
                            <a href="${pageContext.request.contextPath}/order?action=create" class="quick-action-item">
                                <div class="quick-action-icon">
                                    <i class="fas fa-shopping-cart"></i>
                                </div>
                                <div class="quick-action-text">새 주문 생성</div>
                            </a>
                            
                            <a href="${pageContext.request.contextPath}/hr?action=add" class="quick-action-item">
                                <div class="quick-action-icon">
                                    <i class="fas fa-user-plus"></i>
                                </div>
                                <div class="quick-action-text">직원 등록</div>
                            </a>
                            
                            <a href="${pageContext.request.contextPath}/reports" class="quick-action-item">
                                <div class="quick-action-icon">
                                    <i class="fas fa-chart-bar"></i>
                                </div>
                                <div class="quick-action-text">리포트 생성</div>
                            </a>
                        </div>
                    </div>
                </div>

                <!-- 시스템 상태 -->
                <div class="card">
                    <div class="card-header">
                        <div class="card-title">시스템 상태</div>
                    </div>
                    <div class="card-body">
                        <div class="system-status">
                            <div class="status-item">
                                <div class="status-label">데이터베이스</div>
                                <div class="status-value success">
                                    <i class="fas fa-circle"></i>
                                    정상
                                </div>
                            </div>
                            <div class="status-item">
                                <div class="status-label">백업 시스템</div>
                                <div class="status-value success">
                                    <i class="fas fa-circle"></i>
                                    정상
                                </div>
                            </div>
                            <div class="status-item">
                                <div class="status-label">보안 모니터링</div>
                                <div class="status-value success">
                                    <i class="fas fa-circle"></i>
                                    정상
                                </div>
                            </div>
                            <div class="status-item">
                                <div class="status-label">성능 모니터링</div>
                                <div class="status-value warning">
                                    <i class="fas fa-circle"></i>
                                    주의
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- 오늘의 일정 -->
                <div class="card">
                    <div class="card-header">
                        <div class="card-title">오늘의 일정</div>
                    </div>
                    <div class="card-body">
                        <div class="schedule-list">
                            <div class="schedule-item">
                                <div class="schedule-time">09:00</div>
                                <div class="schedule-content">재고 점검 시작</div>
                            </div>
                            <div class="schedule-item">
                                <div class="schedule-time">14:00</div>
                                <div class="schedule-content">공급업체 미팅</div>
                            </div>
                            <div class="schedule-item">
                                <div class="schedule-time">16:00</div>
                                <div class="schedule-content">일일 리포트 작성</div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </main>

    <!-- 대시보드 전용 스타일 -->
    <style>
    /* 페이지 헤더 */
    .page-header {
        display: flex;
        align-items: center;
        justify-content: space-between;
        margin-bottom: var(--spacing-8);
        padding-bottom: var(--spacing-6);
        border-bottom: 1px solid var(--border-color-light);
    }

    .page-title h1 {
        margin: 0 0 var(--spacing-2) 0;
        color: var(--text-primary);
    }

    .page-subtitle {
        margin: 0;
        color: var(--text-tertiary);
        font-size: var(--font-size-lg);
    }

    .page-actions {
        display: flex;
        gap: var(--spacing-3);
    }

    /* 대시보드 통계 */
    .dashboard-stats {
        margin-bottom: var(--spacing-8);
    }

    /* 대시보드 콘텐츠 */
    .dashboard-content {
        gap: var(--spacing-6);
    }

    .dashboard-charts {
        grid-column: span 2;
    }

    .dashboard-charts .card {
        margin-bottom: var(--spacing-6);
    }

    .dashboard-charts .card:last-child {
        margin-bottom: 0;
    }

    /* 차트 헤더 */
    .card-actions {
        display: flex;
        gap: var(--spacing-3);
    }

    .card-actions .form-control {
        width: auto;
        min-width: 120px;
    }

    /* 활동 목록 */
    .activity-list {
        display: flex;
        flex-direction: column;
        gap: var(--spacing-4);
    }

    .activity-item {
        display: flex;
        align-items: center;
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
        border-radius: 50%;
        display: flex;
        align-items: center;
        justify-content: center;
        color: var(--text-inverse);
        font-size: var(--font-size-sm);
    }

    .activity-icon.success {
        background: var(--success-500);
    }

    .activity-icon.warning {
        background: var(--warning-500);
    }

    .activity-icon.info {
        background: var(--info-500);
    }

    .activity-content {
        flex: 1;
    }

    .activity-title {
        font-weight: var(--font-weight-medium);
        color: var(--text-primary);
        margin-bottom: var(--spacing-1);
    }

    .activity-meta {
        font-size: var(--font-size-sm);
        color: var(--text-tertiary);
    }

    /* 알림 목록 */
    .alert-list {
        display: flex;
        flex-direction: column;
        gap: var(--spacing-3);
    }

    .alert-list .alert {
        display: flex;
        align-items: center;
        gap: var(--spacing-2);
        margin: 0;
        padding: var(--spacing-3);
    }

    .alert-list .alert i {
        flex-shrink: 0;
    }

    /* 빠른 액션 */
    .quick-actions {
        display: grid;
        grid-template-columns: repeat(2, 1fr);
        gap: var(--spacing-3);
    }

    .quick-action-item {
        display: flex;
        flex-direction: column;
        align-items: center;
        gap: var(--spacing-2);
        padding: var(--spacing-4);
        border: 1px solid var(--border-color-light);
        border-radius: var(--border-radius-lg);
        text-decoration: none;
        color: var(--text-primary);
        transition: var(--transition-all);
    }

    .quick-action-item:hover {
        background: var(--bg-secondary);
        border-color: var(--primary-300);
        transform: translateY(-2px);
        box-shadow: var(--shadow-md);
    }

    .quick-action-icon {
        width: 48px;
        height: 48px;
        border-radius: 50%;
        background: var(--bg-gradient-primary);
        display: flex;
        align-items: center;
        justify-content: center;
        color: var(--text-inverse);
        font-size: var(--font-size-xl);
    }

    .quick-action-text {
        font-size: var(--font-size-sm);
        font-weight: var(--font-weight-medium);
        text-align: center;
    }

    /* 시스템 상태 */
    .system-status {
        display: flex;
        flex-direction: column;
        gap: var(--spacing-3);
    }

    .status-item {
        display: flex;
        align-items: center;
        justify-content: space-between;
        padding: var(--spacing-2) 0;
    }

    .status-label {
        font-size: var(--font-size-sm);
        color: var(--text-secondary);
    }

    .status-value {
        display: flex;
        align-items: center;
        gap: var(--spacing-2);
        font-size: var(--font-size-sm);
        font-weight: var(--font-weight-medium);
    }

    .status-value.success {
        color: var(--success-600);
    }

    .status-value.warning {
        color: var(--warning-600);
    }

    .status-value.danger {
        color: var(--danger-600);
    }

    .status-value i {
        font-size: var(--font-size-xs);
    }

    /* 일정 목록 */
    .schedule-list {
        display: flex;
        flex-direction: column;
        gap: var(--spacing-3);
    }

    .schedule-item {
        display: flex;
        align-items: center;
        gap: var(--spacing-3);
        padding: var(--spacing-2) 0;
    }

    .schedule-time {
        font-size: var(--font-size-sm);
        font-weight: var(--font-weight-medium);
        color: var(--primary-600);
        min-width: 50px;
    }

    .schedule-content {
        font-size: var(--font-size-sm);
        color: var(--text-secondary);
    }

    /* 반응형 */
    @media (max-width: 1200px) {
        .dashboard-content {
            grid-template-columns: 1fr;
        }
        
        .dashboard-charts {
            grid-column: span 1;
        }
    }

    @media (max-width: 768px) {
        .page-header {
            flex-direction: column;
            align-items: flex-start;
            gap: var(--spacing-4);
        }
        
        .page-actions {
            width: 100%;
            justify-content: flex-end;
        }
        
        .dashboard-stats {
            grid-template-columns: repeat(2, 1fr);
        }
        
        .quick-actions {
            grid-template-columns: 1fr;
        }
    }

    @media (max-width: 640px) {
        .dashboard-stats {
            grid-template-columns: 1fr;
        }
    }
    </style>

    <!-- 대시보드 JavaScript -->
    <script>
    document.addEventListener('DOMContentLoaded', function() {
        initializeCharts();
        initializeDashboard();
    });

    function initializeCharts() {
        // 월별 재고 현황 차트
        const inventoryCtx = document.getElementById('inventoryChart').getContext('2d');
        const inventoryChart = new Chart(inventoryCtx, {
            type: 'line',
            data: {
                labels: ['1월', '2월', '3월', '4월', '5월', '6월'],
                datasets: [{
                    label: '총 재고량',
                    data: [1200, 1350, 1280, 1420, 1380, 1247],
                    borderColor: '#0ea5e9',
                    backgroundColor: 'rgba(14, 165, 233, 0.1)',
                    tension: 0.4,
                    fill: true
                }, {
                    label: '재고 부족 물품',
                    data: [15, 22, 18, 25, 20, 23],
                    borderColor: '#f59e0b',
                    backgroundColor: 'rgba(245, 158, 11, 0.1)',
                    tension: 0.4,
                    fill: true
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: {
                        position: 'top',
                    }
                },
                scales: {
                    y: {
                        beginAtZero: true
                    }
                }
            }
        });

        // 카테고리별 물품 분포 차트
        const categoryCtx = document.getElementById('categoryChart').getContext('2d');
        const categoryChart = new Chart(categoryCtx, {
            type: 'doughnut',
            data: {
                labels: ['수술용품', '의료용품', '응급용품', '소모품', '기타'],
                datasets: [{
                    data: [35, 25, 20, 15, 5],
                    backgroundColor: [
                        '#0ea5e9',
                        '#22c55e',
                        '#f59e0b',
                        '#ef4444',
                        '#8b5cf6'
                    ]
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: {
                        position: 'bottom',
                    }
                }
            }
        });

        // 차트 기간 변경 이벤트
        document.getElementById('chartPeriod').addEventListener('change', function() {
            const period = parseInt(this.value);
            updateInventoryChart(inventoryChart, period);
        });
    }

    function updateInventoryChart(chart, period) {
        // 실제 구현에서는 서버에서 데이터를 가져와야 함
        const labels = [];
        const data = [];
        
        for (let i = period - 1; i >= 0; i--) {
            const date = new Date();
            date.setMonth(date.getMonth() - i);
            labels.push(date.toLocaleDateString('ko-KR', { month: 'short' }));
            data.push(Math.floor(Math.random() * 500) + 1000);
        }
        
        chart.data.labels = labels;
        chart.data.datasets[0].data = data;
        chart.update();
    }

    function initializeDashboard() {
        // 실시간 업데이트 (5분마다)
        setInterval(function() {
            updateDashboardStats();
        }, 300000);
    }

    function updateDashboardStats() {
        // 실제 구현에서는 서버에서 데이터를 가져와야 함
        console.log('대시보드 통계 업데이트 중...');
    }

    function refreshDashboard() {
        location.reload();
    }

    function exportDashboard() {
        // 대시보드 데이터 내보내기 기능
        alert('대시보드 데이터 내보내기 기능이 개발 중입니다.');
    }
    </script>
</body>
</html>
