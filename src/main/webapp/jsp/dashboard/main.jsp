<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<%-- 캐시 방지 메타 태그 --%>
<meta http-equiv="Cache-Control" content="no-cache, no-store, must-revalidate">
<meta http-equiv="Pragma" content="no-cache">
<meta http-equiv="Expires" content="0">

<%-- 세션 검증 --%>
<c:if test="${empty sessionScope.userId}">
    <c:redirect url="/login?action=form&error=Login required"/>
</c:if>

<%-- CSRF 토큰 생성 --%>
<c:set var="csrfToken" value="${sessionScope['CSRF_TOKEN']}" scope="request"/>

<c:set var="pageTitle" value="대시보드" scope="request"/>
<jsp:include page="../common/header.jsp"/>

<!-- 대시보드 전용 CSS -->
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard.css">

<!-- 로딩 오버레이 -->
<div class="loading-overlay" id="loadingOverlay" aria-hidden="true">
    <div class="loading-spinner" role="status" aria-label="로딩 중"></div>
</div>

<div class="dashboard-container" role="main">
    <!-- 대시보드 헤더 -->
    <div class="dashboard-header" role="banner">
        <div class="d-flex justify-content-between align-items-center flex-wrap">
            <div>
                <h1 class="dashboard-title highlight-text" id="dashboardTitle">
                    <i class="fas fa-tachometer-alt me-2" aria-hidden="true"></i>대시보드
                </h1>
                <div class="dashboard-subtitle" role="status" aria-live="polite">
                    <i class="fas fa-user me-1" aria-hidden="true"></i>
                    <span class="highlight-text"><c:out value="${not empty sessionScope.name ? sessionScope.name : sessionScope.username}"/></span>님, 환영합니다! | 
                    <i class="fas fa-clock me-1" aria-hidden="true"></i>
                    <span id="currentTime" class="highlight-text" aria-label="현재 시간"></span>
                </div>
            </div>
            <div>
                <button class="btn btn-outline-primary btn-sm" 
                        onclick="refreshDashboard()" 
                        aria-label="대시보드 새로고침"
                        title="대시보드 새로고침">
                    <i class="fas fa-sync-alt me-1" aria-hidden="true"></i>새로고침
                </button>
            </div>
        </div>
    </div>

    <!-- 빠른 접근 메뉴 -->
    <nav class="quick-links-grid" role="navigation" aria-label="빠른 접근 메뉴">
        <a href="${pageContext.request.contextPath}/inventory" 
           class="quick-link-card" 
           role="button"
           aria-label="재고관리 바로가기">
            <div class="icon">
                <i class="fas fa-boxes" aria-hidden="true"></i>
            </div>
            <span>재고관리</span>
        </a>
        <a href="${pageContext.request.contextPath}/order" 
           class="quick-link-card" 
           role="button"
           aria-label="주문관리 바로가기">
            <div class="icon">
                <i class="fas fa-shopping-cart" aria-hidden="true"></i>
            </div>
            <span>주문관리</span>
        </a>
        <a href="${pageContext.request.contextPath}/employee" 
           class="quick-link-card" 
           role="button"
           aria-label="직원관리 바로가기">
            <div class="icon">
                <i class="fas fa-users" aria-hidden="true"></i>
            </div>
            <span>직원관리</span>
        </a>
        <a href="${pageContext.request.contextPath}/reports" 
           class="quick-link-card" 
           role="button"
           aria-label="리포트 바로가기">
            <div class="icon">
                <i class="fas fa-chart-bar" aria-hidden="true"></i>
            </div>
            <span>리포트</span>
        </a>
    </nav>

    <!-- 주요 통계 카드 -->
    <section class="stats-grid" role="region" aria-label="주요 통계">
        <article class="stat-card success" role="article" aria-labelledby="totalItemsLabel">
            <div class="d-flex justify-content-between align-items-start">
                <div class="flex-grow-1">
                    <div class="stat-number" 
                         id="totalItems" 
                         data-count="${not empty statistics.totalItems ? statistics.totalItems : 0}"
                         aria-describedby="totalItemsLabel totalItemsChange">0</div>
                    <div class="stat-label" id="totalItemsLabel">총 품목 수</div>
                    <div class="stat-change positive" id="totalItemsChange" role="status" aria-live="polite">
                        <i class="fas fa-arrow-up" aria-hidden="true"></i>+5.2%
                    </div>
                </div>
                <div class="stat-icon">
                    <i class="fas fa-boxes" aria-hidden="true"></i>
                </div>
            </div>
        </article>


        
        <article class="stat-card info" role="article" aria-labelledby="totalEmployeesLabel">
            <div class="d-flex justify-content-between align-items-start">
                <div class="flex-grow-1">
                    <div class="stat-number" 
                         id="totalEmployees" 
                         data-count="${not empty statistics.totalEmployees ? statistics.totalEmployees : 0}"
                         aria-describedby="totalEmployeesLabel totalEmployeesChange">${not empty statistics.totalEmployees ? statistics.totalEmployees : 0}</div>
                    <div class="stat-label" id="totalEmployeesLabel">총 직원 수</div>
                    <div class="stat-change positive" id="totalEmployeesChange" role="status" aria-live="polite">
                        <i class="fas fa-arrow-up" aria-hidden="true"></i>+2.1%
                    </div>
                </div>
                <div class="stat-icon">
                    <i class="fas fa-users" aria-hidden="true"></i>
                </div>
            </div>
        </article>
        


        <article class="stat-card warning" role="article" aria-labelledby="pendingOrdersLabel">
            <div class="d-flex justify-content-between align-items-start">
                <div class="flex-grow-1">
                    <div class="stat-number" 
                         id="pendingOrders" 
                         data-count="${not empty statistics.pendingOrders ? statistics.pendingOrders : 0}"
                         aria-describedby="pendingOrdersLabel pendingOrdersChange">0</div>
                    <div class="stat-label" id="pendingOrdersLabel">승인 대기 주문</div>
                    <div class="stat-change ${(not empty statistics.pendingOrders and statistics.pendingOrders > 5) ? 'negative' : 'positive'}" 
                         id="pendingOrdersChange" role="status" aria-live="polite">
                        <i class="fas fa-${(not empty statistics.pendingOrders and statistics.pendingOrders > 5) ? 'arrow-down' : 'arrow-up'}" aria-hidden="true"></i>
                        ${(not empty statistics.pendingOrders and statistics.pendingOrders > 5) ? '+' : '-'}${not empty statistics.pendingOrders ? statistics.pendingOrders : 0}
                    </div>
                </div>
                <div class="stat-icon">
                    <i class="fas fa-clock" aria-hidden="true"></i>
                </div>
            </div>
        </article>

        <article class="stat-card danger" role="article" aria-labelledby="lowStockCountLabel">
            <div class="d-flex justify-content-between align-items-start">
                <div class="flex-grow-1">
                    <div class="stat-number" 
                         id="lowStockCount" 
                         data-count="${not empty statistics.lowStockCount ? statistics.lowStockCount : 0}"
                         aria-describedby="lowStockCountLabel lowStockChange">0</div>
                    <div class="stat-label" id="lowStockCountLabel">재고 부족 품목</div>
                    <div class="stat-change ${(not empty statistics.lowStockCount and statistics.lowStockCount > 0) ? 'negative' : 'positive'}" 
                         id="lowStockChange" role="status" aria-live="polite">
                        <i class="fas fa-exclamation-triangle" aria-hidden="true"></i>
                        ${(not empty statistics.lowStockCount and statistics.lowStockCount > 0) ? '주의 필요' : '정상'}
                    </div>
                </div>
                <div class="stat-icon">
                    <i class="fas fa-exclamation-triangle" aria-hidden="true"></i>
                </div>
            </div>
        </article>
    </section>

    <!-- 메인 콘텐츠 영역 추가 -->
    <div class="dashboard-main-content">
        <!-- 왼쪽: 차트 영역 -->
        <div class="charts-section">
            <!-- 월별 주문 통계 차트 -->
            <section class="chart-container" role="region" aria-labelledby="monthlyChartTitle">
                <div class="chart-header">
                    <h5 id="monthlyChartTitle">
                        <i class="fas fa-chart-line me-2" aria-hidden="true"></i>월별 주문 통계
                    </h5>
                    <small class="text-muted">최근 6개월간 주문 현황</small>
                </div>
                <div style="position: relative; height: 300px;">
                    <canvas id="monthlyOrderChart" 
                            role="img" 
                            aria-label="월별 주문 통계 차트"
                            style="max-height: 300px;"></canvas>
                </div>
            </section>

            <!-- 재고 상태 분포 차트 -->
            <section class="chart-container" role="region" aria-labelledby="stockChartTitle">
                <div class="chart-header">
                    <h5 id="stockChartTitle">
                        <i class="fas fa-chart-pie me-2" aria-hidden="true"></i>재고 상태 분포
                    </h5>
                    <small class="text-muted">전체 품목의 재고 상태</small>
                </div>
                <div style="position: relative; height: 250px;">
                    <canvas id="stockStatusChart" 
                            role="img" 
                            aria-label="재고 상태 분포 차트"
                            style="max-height: 250px;"></canvas>
                </div>
            </section>
        </div>

        <!-- 오른쪽: 사이드바 -->
        <div class="dashboard-sidebar">
            <!-- 시스템 알림 -->
            <section class="sidebar-card" role="region" aria-labelledby="notificationTitle">
                <div class="card-header">
                    <h5 id="notificationTitle">
                        <i class="fas fa-bell me-2" aria-hidden="true"></i>시스템 알림
                    </h5>
                </div>
                <div class="card-body p-0">
                    <c:choose>
                        <c:when test="${not empty systemNotifications}">
                            <c:forEach var="notification" items="${systemNotifications}" varStatus="status">
                                <div class="notification-item ${fn:toLowerCase(notification.type)}"
                                     role="article"
                                     aria-describedby="notification-${status.index}">
                                    <div class="d-flex align-items-center">
                                        <i class="${not empty notification.icon ? notification.icon : 'fas fa-info-circle'} me-2" aria-hidden="true"></i>
                                        <div class="flex-grow-1" id="notification-${status.index}">
                                            <strong><c:out value="${notification.title}"/></strong>
                                            <div class="small text-muted">
                                                <c:out value="${notification.message}"/>
                                            </div>
                                        </div>

                                    </div>
                                </div>
                            </c:forEach>
                        </c:when>
                        <c:otherwise>
                            <div class="p-3 text-center text-muted">
                                <i class="fas fa-check-circle me-2" aria-hidden="true"></i>
                                새로운 알림이 없습니다.
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </section>

            <!-- 최근 활동 -->
            <section class="sidebar-card" role="region" aria-labelledby="activityTitle">
            <section class="card mb-4" role="region" aria-labelledby="activityTitle">
                <div class="card-header">
                    <h5 id="activityTitle">
                        <i class="fas fa-history me-2" aria-hidden="true"></i>최근 활동
                    </h5>
                </div>
                <div class="card-body p-0">
                    <c:choose>
                        <c:when test="${not empty recentActivities}">
                            <c:forEach var="activity" items="${recentActivities}" varStatus="status">
                                <article class="activity-item ${status.last ? '' : 'border-bottom'}"
                                         role="article"
                                         aria-describedby="activity-${status.index}">
                                    <div class="activity-icon ${fn:toLowerCase(activity.type)}">
                                        <i class="${not empty activity.icon ? activity.icon : 'fas fa-circle'}" aria-hidden="true"></i>
                                    </div>
                                    <div class="flex-grow-1" id="activity-${status.index}">
                                        <strong class="d-block">
                                            <c:out value="${activity.title}"/>
                                        </strong>
                                        <small class="text-muted">
                                            <c:out value="${activity.description}"/>
                                        </small>
                                        <div class="small text-muted">
                                            <c:choose>
                                                <c:when test="${not empty activity.timestamp}">
                                                    <fmt:formatDate value="${activity.timestamp}" pattern="MM/dd HH:mm"/>
                                                </c:when>
                                                <c:otherwise>
                                                    방금 전
                                                </c:otherwise>
                                            </c:choose>
                                        </div>
                                    </div>
                                    <span class="badge bg-${fn:toLowerCase(not empty activity.status ? activity.status : 'secondary')}">
                                        <c:out value="${not empty activity.status ? activity.status : '완료'}"/>
                                    </span>
                                </article>
                            </c:forEach>
                        </c:when>
                        <c:otherwise>
                            <div class="p-3 text-center text-muted">
                                <i class="fas fa-clock me-2" aria-hidden="true"></i>
                                최근 활동이 없습니다.
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </section>

            <!-- 재고 경고 -->
            <c:if test="${not empty lowStockItems}">
                <section class="card" role="region" aria-labelledby="lowStockTitle">
                    <div class="card-header">
                        <h5 id="lowStockTitle">
                            <i class="fas fa-exclamation-triangle text-warning me-2" aria-hidden="true"></i>재고 부족 경고
                        </h5>
                    </div>
                    <div class="card-body">
                        <c:forEach var="item" items="${lowStockItems}" varStatus="status">
                            <article class="d-flex justify-content-between align-items-center mb-2"
                                     role="article"
                                     aria-describedby="lowStock-${status.index}">
                                <div id="lowStock-${status.index}">
                                    <strong><c:out value="${item.itemName}"/></strong>
                                    <br><small class="text-muted">
                                        위치: <c:out value="${not empty item.location ? item.location : '미지정'}"/>
                                    </small>
                                </div>
                                <div class="text-end">
                                    <span class="badge bg-warning text-dark" 
                                          role="status"
                                          aria-label="현재 재고 ${item.currentStock}개, 최소 재고 ${item.minStock}개">
                                        ${not empty item.currentStock ? item.currentStock : 0}/${not empty item.minStock ? item.minStock : 0}
                                    </span>
                                </div>
                            </article>
                        </c:forEach>
                        <div class="mt-3">
                            <a href="${pageContext.request.contextPath}/inventory?status=low" 
                               class="btn btn-outline-warning btn-sm w-100"
                               aria-label="재고 부족 품목 전체 보기">
                                <i class="fas fa-eye me-1" aria-hidden="true"></i>전체 보기
                            </a>
                        </div>
                    </div>
                </section>
            </c:if>
        </aside>
    </div>
</div>

<!-- Chart.js 라이브러리 -->
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.min.js" 
        integrity="sha384-7lePLdYwIJuDNOQGz7NsIgKJgqNgM8n+0kGLhMvLNT3wxHK0r2j3N3j7T5B+oF2f" 
        crossorigin="anonymous" defer></script>

<!-- 대시보드 JavaScript -->
<script>
'use strict';

// 대시보드 관리 객체
const Dashboard = {
    // 설정
    config: {
        refreshInterval: 30000, // 30초
        animationDuration: 1500,
        chartColors: {
            primary: '#1e4a72',
            success: '#27ae60',
            warning: '#f39c12',
            danger: '#e74c3c',
            info: '#3498db'
        }
    },
    
    // 상태
    state: {
        isLoading: false,
        charts: {},
        timers: []
    },
    
    // 초기화
    init() {
        this.updateCurrentTime();
        this.setupEventListeners();
        this.fetchStatistics(); // 통계 데이터 즉시 업데이트
        this.animateNumbers();
        this.createCharts();
        this.startRealTimeUpdates();
        
        console.log('🏥 MediFlow 대시보드 초기화 완료');
    },
    
    // 이벤트 리스너 설정
    setupEventListeners() {
        // 시간 업데이트 타이머
        this.state.timers.push(setInterval(() => {
            this.updateCurrentTime();
        }, 1000));
        
        // 키보드 접근성
        document.addEventListener('keydown', (e) => {
            if (e.ctrlKey && e.key === 'r') {
                e.preventDefault();
                this.refreshDashboard();
            }
        });
        
        // 차트 반응형 처리
        window.addEventListener('resize', () => {
            Object.values(this.state.charts).forEach(chart => {
                if (chart && typeof chart.resize === 'function') {
                    chart.resize();
                }
            });
        });
        
        // 페이지 가시성 변경 시 처리
        document.addEventListener('visibilitychange', () => {
            if (document.hidden) {
                this.pauseRealTimeUpdates();
            } else {
                this.startRealTimeUpdates();
            }
        });
    },
    
    // 실시간 시계 업데이트
    updateCurrentTime() {
        try {
            const now = new Date();
            const timeString = now.toLocaleString('ko-KR', {
                year: 'numeric',
                month: '2-digit',
                day: '2-digit',
                hour: '2-digit',
                minute: '2-digit',
                second: '2-digit'
            });
            
            const timeElement = document.getElementById('currentTime');
            if (timeElement) {
                timeElement.textContent = timeString;
                timeElement.setAttribute('datetime', now.toISOString());
            }
        } catch (error) {
            console.error('시간 업데이트 오류:', error);
        }
    },
    
    // 숫자 애니메이션
    animateNumbers() {
        const numberElements = document.querySelectorAll('.stat-number');
        
        numberElements.forEach(element => {
            const finalNumber = parseInt(element.dataset.count) || 0;
            if (finalNumber === 0) return;
            
            const duration = this.config.animationDuration;
            const steps = Math.min(finalNumber, 50);
            const increment = finalNumber / steps;
            let currentNumber = 0;
            let step = 0;
            
            const timer = setInterval(() => {
                currentNumber += increment;
                step++;
                
                if (step >= steps) {
                    element.textContent = finalNumber.toLocaleString();
                    clearInterval(timer);
                } else {
                    element.textContent = Math.floor(currentNumber).toLocaleString();
                }
            }, duration / steps);
            
            this.state.timers.push(timer);
        });
    },
    
    // 차트 생성
    createCharts() {
        // Chart.js가 로드되었는지 확인
        if (typeof Chart === 'undefined') {
            console.warn('Chart.js가 로드되지 않았습니다.');
            return;
        }
        
        this.createMonthlyOrderChart();
        this.createStockStatusChart();
    },
    
    // 월별 주문 차트
    createMonthlyOrderChart() {
        const ctx = document.getElementById('monthlyOrderChart');
        if (!ctx) return;
        
        try {
            this.state.charts.monthlyOrder = new Chart(ctx, {
                type: 'line',
                data: {
                    labels: ['1월', '2월', '3월', '4월', '5월', '6월'],
                    datasets: [{
                        label: '주문 수',
                        data: [65, 59, 80, 81, 56, 85],
                        borderColor: this.config.chartColors.primary,
                        backgroundColor: this.config.chartColors.primary + '1A',
                        tension: 0.4,
                        fill: true,
                        pointBackgroundColor: this.config.chartColors.primary,
                        pointBorderColor: '#ffffff',
                        pointBorderWidth: 2,
                        pointRadius: 6,
                        pointHoverRadius: 8
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: {
                            display: false
                        },
                        tooltip: {
                            backgroundColor: 'rgba(0, 0, 0, 0.8)',
                            titleColor: '#ffffff',
                            bodyColor: '#ffffff',
                            cornerRadius: 6,
                            displayColors: false
                        }
                    },
                    scales: {
                        x: {
                            grid: {
                                display: false
                            },
                            ticks: {
                                color: this.config.chartColors.primary
                            }
                        },
                        y: {
                            beginAtZero: true,
                            grid: {
                                color: 'rgba(0, 0, 0, 0.1)'
                            },
                            ticks: {
                                color: this.config.chartColors.primary
                            }
                        }
                    },
                    interaction: {
                        intersect: false,
                        mode: 'index'
                    }
                }
            });
        } catch (error) {
            console.error('월별 주문 차트 생성 오류:', error);
        }
    },
    
    // 재고 상태 차트
    createStockStatusChart() {
        const ctx = document.getElementById('stockStatusChart');
        if (!ctx) return;
        
        try {
            this.state.charts.stockStatus = new Chart(ctx, {
                type: 'doughnut',
                data: {
                    labels: ['정상', '부족', '위험', '과재고'],
                    datasets: [{
                        data: [65, 20, 10, 5],
                        backgroundColor: [
                            this.config.chartColors.success,
                            this.config.chartColors.warning,
                            this.config.chartColors.danger,
                            this.config.chartColors.info
                        ],
                        borderWidth: 0,
                        hoverBorderWidth: 3,
                        hoverBorderColor: '#ffffff'
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: {
                            position: 'bottom',
                            labels: {
                                padding: 20,
                                usePointStyle: true,
                                color: this.config.chartColors.primary
                            }
                        },
                        tooltip: {
                            backgroundColor: 'rgba(0, 0, 0, 0.8)',
                            titleColor: '#ffffff',
                            bodyColor: '#ffffff',
                            cornerRadius: 6,
                            callbacks: {
                                label: function(context) {
                                    const label = context.label || '';
                                    const value = context.parsed || 0;
                                    const total = context.dataset.data.reduce((a, b) => a + b, 0);
                                    const percentage = ((value / total) * 100).toFixed(1);
                                    return `${label}: ${value}개 (${percentage}%)`;
                                }
                            }
                        }
                    },
                    cutout: '60%'
                }
            });
        } catch (error) {
            console.error('재고 상태 차트 생성 오류:', error);
        }
    },
    
    // 실시간 데이터 업데이트 시작
    startRealTimeUpdates() {
        if (this.state.updateTimer) {
            clearInterval(this.state.updateTimer);
        }
        
        this.state.updateTimer = setInterval(() => {
            this.fetchStatistics();
        }, this.config.refreshInterval);
    },
    
    // 실시간 업데이트 일시중지
    pauseRealTimeUpdates() {
        if (this.state.updateTimer) {
            clearInterval(this.state.updateTimer);
            this.state.updateTimer = null;
        }
    },
    
    // 통계 데이터 가져오기
    async fetchStatistics() {
        if (this.state.isLoading) return;
        
        try {
            this.state.isLoading = true;
            
            // 서버에서 받은 통계 데이터 사용
            const data = {
                totalItems: parseInt('${not empty statistics.totalItems ? statistics.totalItems : 0}') || 0,
                totalEmployees: parseInt('${not empty statistics.totalEmployees ? statistics.totalEmployees : 0}') || 0,
                pendingOrders: parseInt('${not empty statistics.pendingOrders ? statistics.pendingOrders : 0}') || 0,
                lowStockCount: parseInt('${not empty statistics.lowStockCount ? statistics.lowStockCount : 0}') || 0
            };
            
            console.log('통계 데이터:', data);
            console.log('totalEmployees 값:', data.totalEmployees);
            console.log('서버에서 받은 totalEmployees:', '${statistics.totalEmployees}');
            
            this.updateStatistics(data);
            
        } catch (error) {
            console.warn('통계 업데이트 실패:', error.message);
        } finally {
            this.state.isLoading = false;
        }
    },
    
    // 통계 업데이트
    updateStatistics(data) {
        const updates = [
            { id: 'totalItems', value: data.totalItems },
            { id: 'totalEmployees', value: data.totalEmployees },
            { id: 'pendingOrders', value: data.pendingOrders },
            { id: 'lowStockCount', value: data.lowStockCount }
        ];
        
        updates.forEach(({ id, value }) => {
            const element = document.getElementById(id);
            if (element && value !== undefined && value !== null) {
                const numValue = parseInt(value) || 0;
                element.textContent = numValue.toLocaleString();
                element.dataset.count = numValue;
                console.log(`${id} 업데이트: ${numValue}`);
            }
        });
    },
    
    // 로딩 오버레이 표시/숨김
    showLoading() {
        const overlay = document.getElementById('loadingOverlay');
        if (overlay) {
            overlay.classList.add('active');
            overlay.setAttribute('aria-hidden', 'false');
        }
    },
    
    hideLoading() {
        const overlay = document.getElementById('loadingOverlay');
        if (overlay) {
            overlay.classList.remove('active');
            overlay.setAttribute('aria-hidden', 'true');
        }
    },
    
    // 대시보드 새로고침
    async refreshDashboard() {
        try {
            this.showLoading();
            
            // 통계 업데이트
            await this.fetchStatistics();
            
            // 짧은 지연 후 로딩 숨김 (사용자 피드백)
            setTimeout(() => {
                this.hideLoading();
            }, 500);
            
        } catch (error) {
            console.error('대시보드 새로고침 오류:', error);
            this.hideLoading();
        }
    },
    
    // 정리
    cleanup() {
        // 타이머 정리
        this.state.timers.forEach(timer => clearInterval(timer));
        this.state.timers = [];
        
        if (this.state.updateTimer) {
            clearInterval(this.state.updateTimer);
        }
        
        // 차트 정리
        Object.values(this.state.charts).forEach(chart => {
            if (chart && typeof chart.destroy === 'function') {
                chart.destroy();
            }
        });
        this.state.charts = {};
        
        console.log('대시보드 정리 완료');
    }
};

// 전역 함수 (하위 호환성)
function refreshDashboard() {
    Dashboard.refreshDashboard();
}

// 페이지 로드 시 초기화
document.addEventListener('DOMContentLoaded', function() {
    Dashboard.init();
});

// 페이지 언로드 시 정리
window.addEventListener('beforeunload', function() {
    Dashboard.cleanup();
});

// 접근성: 스킵 링크 처리
document.addEventListener('keydown', function(e) {
    if (e.key === 'Tab' && e.shiftKey === false) {
        const activeElement = document.activeElement;
        if (activeElement && activeElement.classList.contains('skip-link')) {
            const targetId = activeElement.getAttribute('href');
            if (targetId) {
                const target = document.querySelector(targetId);
                if (target) {
                    target.focus();
                    e.preventDefault();
                }
            }
        }
    }
});
</script>

<jsp:include page="../common/footer.jsp"/>
