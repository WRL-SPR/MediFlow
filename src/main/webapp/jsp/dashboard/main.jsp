<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<c:set var="pageTitle" value="대시보드" scope="request"/>
<jsp:include page="../common/header.jsp"/>

<!-- 대시보드 전용 스타일 -->
<style>
/* 대시보드 카드 그리드 */
.dashboard-grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
    gap: 1.5rem;
    margin-bottom: 2rem;
}

/* 통계 카드 */
.stat-card {
    background: white;
    border-radius: 15px;
    padding: 1.5rem;
    box-shadow: 0 4px 20px rgba(30, 74, 114, 0.1);
    border-left: 4px solid;
    transition: all 0.3s ease;
    position: relative;
    overflow: hidden;
}

.stat-card::before {
    content: '';
    position: absolute;
    top: 0;
    right: 0;
    width: 60px;
    height: 60px;
    opacity: 0.1;
    background-size: contain;
    background-repeat: no-repeat;
}

.stat-card:hover {
    transform: translateY(-5px);
    box-shadow: 0 8px 30px rgba(30, 74, 114, 0.2);
}

.stat-card.primary { border-left-color: var(--mediflow-primary); }
.stat-card.success { border-left-color: var(--mediflow-success); }
.stat-card.warning { border-left-color: var(--mediflow-warning); }
.stat-card.danger { border-left-color: var(--mediflow-danger); }

.stat-number {
    font-size: 2.5rem;
    font-weight: 700;
    margin-bottom: 0.5rem;
    background: var(--mediflow-gradient);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
    background-clip: text;
}

.stat-label {
    color: var(--mediflow-secondary);
    font-size: 0.9rem;
    font-weight: 500;
    margin-bottom: 0.5rem;
}

.stat-change {
    font-size: 0.8rem;
    font-weight: 600;
    padding: 0.2rem 0.5rem;
    border-radius: 12px;
}

.stat-change.positive {
    background: rgba(39, 174, 96, 0.1);
    color: var(--mediflow-success);
}

.stat-change.negative {
    background: rgba(231, 76, 60, 0.1);
    color: var(--mediflow-danger);
}

/* 차트 컨테이너 */
.chart-container {
    background: white;
    border-radius: 15px;
    padding: 1.5rem;
    box-shadow: 0 4px 20px rgba(30, 74, 114, 0.1);
    margin-bottom: 2rem;
}

.chart-header {
    margin-bottom: 1rem;
    padding-bottom: 1rem;
    border-bottom: 2px solid #f1f3f4;
}

/* 활동 로그 */
.activity-item {
    display: flex;
    align-items: center;
    padding: 1rem;
    border-bottom: 1px solid #f1f3f4;
    transition: all 0.2s ease;
}

.activity-item:hover {
    background-color: rgba(30, 74, 114, 0.03);
}

.activity-icon {
    width: 40px;
    height: 40px;
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
    margin-right: 1rem;
    font-size: 1rem;
}

.activity-icon.order { background: rgba(52, 152, 219, 0.1); color: var(--mediflow-info); }
.activity-icon.inventory { background: rgba(39, 174, 96, 0.1); color: var(--mediflow-success); }
.activity-icon.user { background: rgba(243, 156, 18, 0.1); color: var(--mediflow-warning); }

/* 알림 카드 */
.notification-item {
    padding: 1rem;
    border-left: 4px solid;
    margin-bottom: 0.5rem;
    border-radius: 8px;
    transition: all 0.2s ease;
}

.notification-item:hover {
    transform: translateX(5px);
}

.notification-item.warning {
    background: rgba(243, 156, 18, 0.05);
    border-left-color: var(--mediflow-warning);
}

.notification-item.info {
    background: rgba(52, 152, 219, 0.05);
    border-left-color: var(--mediflow-info);
}

.notification-item.success {
    background: rgba(39, 174, 96, 0.05);
    border-left-color: var(--mediflow-success);
}

/* 빠른 액세스 버튼 */
.quick-access-grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
    gap: 1rem;
    margin-bottom: 2rem;
}

.quick-access-btn {
    background: white;
    border: 2px solid #f1f3f4;
    border-radius: 12px;
    padding: 1rem;
    text-decoration: none;
    color: var(--mediflow-dark);
    transition: all 0.3s ease;
    display: flex;
    align-items: center;
    justify-content: center;
    flex-direction: column;
    min-height: 120px;
}

.quick-access-btn:hover {
    border-color: var(--mediflow-primary);
    transform: translateY(-3px);
    box-shadow: 0 4px 15px rgba(30, 74, 114, 0.15);
    color: var(--mediflow-primary);
    text-decoration: none;
}

.quick-access-btn i {
    font-size: 2rem;
    margin-bottom: 0.5rem;
}

/* 반응형 */
@media (max-width: 768px) {
    .dashboard-grid {
        grid-template-columns: 1fr;
        gap: 1rem;
    }
    
    .stat-number {
        font-size: 2rem;
    }
    
    .quick-access-grid {
        grid-template-columns: repeat(2, 1fr);
    }
}
</style>

<div class="container-fluid">
    <!-- 페이지 헤더 -->
    <div class="d-flex justify-content-between align-items-center mb-4">
        <div>
            <h1 class="h3 mb-0">
                <i class="fas fa-tachometer-alt me-2 text-primary"></i>대시보드
            </h1>
            <small class="text-muted">
                <i class="fas fa-user me-1"></i>${sessionScope.username}님, 환영합니다! | 
                <i class="fas fa-clock me-1"></i><span id="currentTime"></span>
            </small>
        </div>
        <div>
            <button class="btn btn-outline-primary btn-sm" onclick="refreshDashboard()">
                <i class="fas fa-sync-alt me-1"></i>새로고침
            </button>
        </div>
    </div>

    <!-- 빠른 접근 메뉴 -->
    <div class="quick-access-grid">
        <a href="${pageContext.request.contextPath}/inventory" class="quick-access-btn">
            <i class="fas fa-boxes text-primary"></i>
            <span>재고관리</span>
        </a>
        <a href="${pageContext.request.contextPath}/order" class="quick-access-btn">
            <i class="fas fa-shopping-cart text-success"></i>
            <span>주문관리</span>
        </a>
        <a href="${pageContext.request.contextPath}/employee" class="quick-access-btn">
            <i class="fas fa-users text-info"></i>
            <span>직원관리</span>
        </a>
        <a href="${pageContext.request.contextPath}/reports" class="quick-access-btn">
            <i class="fas fa-chart-bar text-warning"></i>
            <span>리포트</span>
        </a>
    </div>

    <!-- 주요 통계 카드 -->
    <div class="dashboard-grid">
        <div class="stat-card primary">
            <div class="d-flex justify-content-between align-items-start">
                <div>
                    <div class="stat-number" id="totalItems">${statistics.totalItems}</div>
                    <div class="stat-label">총 품목 수</div>
                    <div class="stat-change positive">
                        <i class="fas fa-arrow-up me-1"></i>+5.2%
                    </div>
                </div>
                <div>
                    <i class="fas fa-cubes text-primary" style="font-size: 2rem; opacity: 0.3;"></i>
                </div>
            </div>
        </div>

        <div class="stat-card success">
            <div class="d-flex justify-content-between align-items-start">
                <div>
                    <div class="stat-number" id="totalEmployees">${statistics.totalEmployees}</div>
                    <div class="stat-label">총 직원 수</div>
                    <div class="stat-change positive">
                        <i class="fas fa-arrow-up me-1"></i>+2.1%
                    </div>
                </div>
                <div>
                    <i class="fas fa-user-friends text-success" style="font-size: 2rem; opacity: 0.3;"></i>
                </div>
            </div>
        </div>

        <div class="stat-card warning">
            <div class="d-flex justify-content-between align-items-start">
                <div>
                    <div class="stat-number" id="pendingOrders">${statistics.pendingOrders}</div>
                    <div class="stat-label">승인 대기 주문</div>
                    <div class="stat-change ${statistics.pendingOrders > 5 ? 'negative' : 'positive'}">
                        <i class="fas fa-${statistics.pendingOrders > 5 ? 'arrow-down' : 'arrow-up'} me-1"></i>
                        ${statistics.pendingOrders > 5 ? '+' : '-'}${statistics.pendingOrders}
                    </div>
                </div>
                <div>
                    <i class="fas fa-clock text-warning" style="font-size: 2rem; opacity: 0.3;"></i>
                </div>
            </div>
        </div>

        <div class="stat-card danger">
            <div class="d-flex justify-content-between align-items-start">
                <div>
                    <div class="stat-number" id="lowStockCount">${statistics.lowStockCount}</div>
                    <div class="stat-label">재고 부족 품목</div>
                    <div class="stat-change ${statistics.lowStockCount > 0 ? 'negative' : 'positive'}">
                        <i class="fas fa-exclamation-triangle me-1"></i>
                        ${statistics.lowStockCount > 0 ? '주의 필요' : '정상'}
                    </div>
                </div>
                <div>
                    <i class="fas fa-exclamation-triangle text-danger" style="font-size: 2rem; opacity: 0.3;"></i>
                </div>
            </div>
        </div>
    </div>

    <div class="row">
        <!-- 차트 영역 -->
        <div class="col-lg-8">
            <!-- 월별 주문 통계 차트 -->
            <div class="chart-container">
                <div class="chart-header">
                    <h5><i class="fas fa-chart-line me-2"></i>월별 주문 통계</h5>
                    <small class="text-muted">최근 6개월간 주문 현황</small>
                </div>
                <canvas id="monthlyOrderChart" height="300"></canvas>
            </div>

            <!-- 재고 상태 분포 차트 -->
            <div class="chart-container">
                <div class="chart-header">
                    <h5><i class="fas fa-chart-pie me-2"></i>재고 상태 분포</h5>
                    <small class="text-muted">전체 품목의 재고 상태</small>
                </div>
                <canvas id="stockStatusChart" height="250"></canvas>
            </div>
        </div>

        <!-- 사이드바 -->
        <div class="col-lg-4">
            <!-- 시스템 알림 -->
            <div class="card mb-4">
                <div class="card-header">
                    <h5><i class="fas fa-bell me-2"></i>시스템 알림</h5>
                </div>
                <div class="card-body p-0">
                    <c:forEach var="notification" items="${systemNotifications}">
                        <div class="notification-item ${fn:toLowerCase(notification.type)}">
                            <div class="d-flex align-items-center">
                                <i class="${notification.icon} me-2"></i>
                                <div class="flex-grow-1">
                                    <strong>${notification.title}</strong>
                                    <div class="small text-muted">${notification.message}</div>
                                </div>
                                <c:if test="${not empty notification.action}">
                                    <a href="${pageContext.request.contextPath}${notification.action}" 
                                       class="btn btn-sm btn-outline-primary">
                                        <i class="fas fa-arrow-right"></i>
                                    </a>
                                </c:if>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </div>

            <!-- 최근 활동 -->
            <div class="card mb-4">
                <div class="card-header">
                    <h5><i class="fas fa-history me-2"></i>최근 활동</h5>
                </div>
                <div class="card-body p-0">
                    <c:forEach var="activity" items="${recentActivities}" varStatus="status">
                        <div class="activity-item ${status.last ? '' : 'border-bottom'}">
                            <div class="activity-icon ${fn:toLowerCase(activity.type)}">
                                <i class="${activity.icon}"></i>
                            </div>
                            <div class="flex-grow-1">
                                <strong class="d-block">${activity.title}</strong>
                                <small class="text-muted">${activity.description}</small>
                                <div class="small text-muted">
                                    <fmt:formatDate value="${activity.timestamp}" pattern="MM/dd HH:mm"/>
                                </div>
                            </div>
                            <span class="badge badge-${fn:toLowerCase(activity.status)}">${activity.status}</span>
                        </div>
                    </c:forEach>
                </div>
            </div>

            <!-- 재고 경고 -->
            <c:if test="${not empty lowStockItems}">
                <div class="card">
                    <div class="card-header">
                        <h5><i class="fas fa-exclamation-triangle text-warning me-2"></i>재고 부족 경고</h5>
                    </div>
                    <div class="card-body">
                        <c:forEach var="item" items="${lowStockItems}">
                            <div class="d-flex justify-content-between align-items-center mb-2">
                                <div>
                                    <strong>${item.itemName}</strong>
                                    <br><small class="text-muted">위치: ${item.location}</small>
                                </div>
                                <div class="text-end">
                                    <span class="badge bg-warning text-dark">
                                        ${item.currentStock}/${item.minStock}
                                    </span>
                                </div>
                            </div>
                        </c:forEach>
                        <div class="mt-3">
                            <a href="${pageContext.request.contextPath}/inventory?status=low" 
                               class="btn btn-outline-warning btn-sm w-100">
                                <i class="fas fa-eye me-1"></i>전체 보기
                            </a>
                        </div>
                    </div>
                </div>
            </c:if>
        </div>
    </div>
</div>

<!-- Chart.js 라이브러리 -->
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

<!-- 대시보드 JavaScript -->
<script>
// 실시간 시계
function updateCurrentTime() {
    const now = new Date();
    const timeString = now.toLocaleString('ko-KR');
    document.getElementById('currentTime').textContent = timeString;
}

// 대시보드 새로고침
function refreshDashboard() {
    location.reload();
}

// 통계 애니메이션
function animateNumbers() {
    const numberElements = document.querySelectorAll('.stat-number');
    
    numberElements.forEach(element => {
        const finalNumber = parseInt(element.textContent);
        const duration = 1500;
        const steps = 50;
        const increment = finalNumber / steps;
        let currentNumber = 0;
        let step = 0;
        
        const timer = setInterval(() => {
            currentNumber += increment;
            step++;
            
            if (step >= steps) {
                element.textContent = finalNumber;
                clearInterval(timer);
            } else {
                element.textContent = Math.floor(currentNumber);
            }
        }, duration / steps);
    });
}

// 차트 생성
function createCharts() {
    // 월별 주문 차트
    const monthlyCtx = document.getElementById('monthlyOrderChart');
    if (monthlyCtx) {
        new Chart(monthlyCtx, {
            type: 'line',
            data: {
                labels: ['1월', '2월', '3월', '4월', '5월', '6월'],
                datasets: [{
                    label: '주문 수',
                    data: [65, 59, 80, 81, 56, 85],
                    borderColor: '#1e4a72',
                    backgroundColor: 'rgba(30, 74, 114, 0.1)',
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
                        beginAtZero: true
                    }
                }
            }
        });
    }
    
    // 재고 상태 차트
    const stockCtx = document.getElementById('stockStatusChart');
    if (stockCtx) {
        new Chart(stockCtx, {
            type: 'doughnut',
            data: {
                labels: ['정상', '부족', '위험', '과재고'],
                datasets: [{
                    data: [65, 20, 10, 5],
                    backgroundColor: [
                        '#27ae60',
                        '#f39c12',
                        '#e74c3c',
                        '#3498db'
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

// 페이지 로드 시 초기화
document.addEventListener('DOMContentLoaded', function() {
    updateCurrentTime();
    setInterval(updateCurrentTime, 1000);
    
    // 애니메이션 실행
    setTimeout(animateNumbers, 500);
    
    // 차트 생성
    createCharts();
    
    console.log('🏥 MediFlow 대시보드 로드 완료');
});

// 실시간 데이터 업데이트 (30초마다)
setInterval(function() {
    fetch('${pageContext.request.contextPath}/dashboard/api/stats')
        .then(response => response.json())
        .then(data => {
            // 통계 업데이트
            if (data.totalItems) document.getElementById('totalItems').textContent = data.totalItems;
            if (data.totalEmployees) document.getElementById('totalEmployees').textContent = data.totalEmployees;
            if (data.pendingOrders) document.getElementById('pendingOrders').textContent = data.pendingOrders;
            if (data.lowStockCount) document.getElementById('lowStockCount').textContent = data.lowStockCount;
        })
        .catch(error => console.log('통계 업데이트 실패:', error));
}, 30000);
</script>

<jsp:include page="../common/footer.jsp"/>
