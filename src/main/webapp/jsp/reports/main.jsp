<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<c:set var="jsPrefix" value="" scope="page" />

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>리포트 | MediFlow</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
                    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
                <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
                <!-- MediFlow 통합 디자인 시스템 -->
                <link rel="stylesheet" href="${pageContext.request.contextPath}/css/design-system.css">
                <link rel="stylesheet" href="${pageContext.request.contextPath}/css/reports.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
</head>
<body>
    <div class="container-fluid mt-4">
        <!-- 헤더 -->
        <div class="d-flex justify-content-between align-items-center mb-4">
            <h1><i class="fas fa-chart-bar text-primary me-2"></i>통계 및 리포트</h1>
            <div>
                <span class="badge bg-secondary">${user.displayName}님 로그인됨</span>
                <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-outline-primary ms-2">
                    <i class="fas fa-tachometer-alt me-1"></i>대시보드
                </a>
            </div>
        </div>
        
        <!-- 로딩 표시 -->
        <div id="loadingIndicator" class="loading">
            <div class="spinner-border text-primary" role="status">
                <span class="visually-hidden">로딩 중...</span>
            </div>
            <p class="mt-2">데이터를 불러오는 중입니다...</p>
        </div>
        
        <!-- 에러 메시지 -->
        <div id="errorMessage" class="error-message">
            <i class="fas fa-exclamation-triangle me-2"></i>
            <span id="errorText">데이터를 불러오는 중 오류가 발생했습니다.</span>
        </div>
        
        <!-- 메인 콘텐츠 -->
        <div id="mainContent">
            <!-- 실시간 통계 카드 -->
            <div class="row mb-4 fade-in-up">
                <div class="col-md-3">
                    <div class="stat-card">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <div class="stat-number" id="totalItems">-</div>
                                <div>총 품목</div>
                            </div>
                            <i class="fas fa-boxes fa-2x opacity-75"></i>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="stat-card">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <div class="stat-number" id="totalEmployees">-</div>
                                <div>총 직원</div>
                            </div>
                            <i class="fas fa-users fa-2x opacity-75"></i>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="stat-card">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <div class="stat-number" id="pendingOrders">-</div>
                                <div>승인 대기</div>
                            </div>
                            <i class="fas fa-clock fa-2x opacity-75"></i>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="stat-card">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <div class="stat-number" id="lowStockCount">-</div>
                                <div>재고 부족</div>
                            </div>
                            <i class="fas fa-exclamation-triangle fa-2x opacity-75"></i>
                        </div>
                    </div>
                </div>
            </div>
            
            <!-- 리포트 카테고리 -->
            <div class="row mb-4 fade-in-up">
                <div class="col-md-4 mb-3">
                    <div class="card report-card h-100" onclick="showInventoryReport()">
                        <div class="card-body text-center">
                            <i class="fas fa-boxes report-icon text-success"></i>
                            <h5>재고 현황 리포트</h5>
                            <p class="text-muted">품목별 재고 현황 및 입출고 통계</p>
                            <div class="mt-auto">
                                <span class="badge bg-success">사용 가능</span>
                            </div>
                        </div>
                    </div>
                </div>
                
                <div class="col-md-4 mb-3">
                    <div class="card report-card h-100" onclick="showOrderReport()">
                        <div class="card-body text-center">
                            <i class="fas fa-shopping-cart report-icon text-warning"></i>
                            <h5>주문 분석 리포트</h5>
                            <p class="text-muted">주문 패턴 및 공급업체별 통계</p>
                            <div class="mt-auto">
                                <span class="badge bg-success">사용 가능</span>
                            </div>
                        </div>
                    </div>
                </div>
                
                <div class="col-md-4 mb-3">
                    <div class="card report-card h-100" onclick="showHrReport()">
                        <div class="card-body text-center">
                            <i class="fas fa-users report-icon text-info"></i>
                            <h5>인사 관리 리포트</h5>
                            <p class="text-muted">직원 현황 및 급여 통계</p>
                            <div class="mt-auto">
                                <span class="badge bg-success">사용 가능</span>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
            
            <!-- 차트 섹션 -->
            <div class="row mb-4 fade-in-up">
                <div class="col-md-6">
                    <div class="card">
                        <div class="card-header">
                            <h5><i class="fas fa-chart-pie me-2"></i>부서별 직원 분포</h5>
                        </div>
                        <div class="card-body">
                            <div class="chart-container">
                                <canvas id="departmentChart"></canvas>
                            </div>
                        </div>
                    </div>
                </div>
                
                <div class="col-md-6">
                    <div class="card">
                        <div class="card-header">
                            <h5><i class="fas fa-chart-bar me-2"></i>카테고리별 품목 분포</h5>
                        </div>
                        <div class="card-body">
                            <div class="chart-container">
                                <canvas id="categoryChart"></canvas>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
            
            <!-- 상세 정보 테이블 -->
            <div class="row fade-in-up">
                <div class="col-md-6">
                    <div class="card">
                        <div class="card-header">
                            <h5><i class="fas fa-exclamation-triangle me-2"></i>재고 부족 품목</h5>
                        </div>
                        <div class="card-body">
                            <div class="table-responsive">
                                <table class="table table-sm" id="lowStockTable">
                                    <thead>
                                        <tr>
                                            <th>품목명</th>
                                            <th>현재 재고</th>
                                            <th>최소 재고</th>
                                            <th>부족량</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <tr>
                                            <td colspan="4" class="text-center text-muted">데이터를 불러오는 중...</td>
                                        </tr>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div>
                
                <div class="col-md-6">
                    <div class="card">
                        <div class="card-header">
                            <h5><i class="fas fa-list me-2"></i>최근 주문 현황</h5>
                        </div>
                        <div class="card-body">
                            <div class="table-responsive">
                                <table class="table table-sm" id="recentOrdersTable">
                                    <thead>
                                        <tr>
                                            <th>주문일</th>
                                            <th>공급업체</th>
                                            <th>금액</th>
                                            <th>상태</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <tr>
                                            <td colspan="4" class="text-center text-muted">데이터를 불러오는 중...</td>
                                        </tr>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // 전역 변수
        let departmentChart, categoryChart;
        
        // 유틸리티 함수들 (먼저 정의)
        function formatDate(dateString) {
            if (!dateString) return '-';
            const date = new Date(dateString);
            return date.toLocaleDateString('ko-KR');
        }
        
        function formatCurrency(amount) {
            if (!amount) return '0원';
            return new Intl.NumberFormat('ko-KR', {
                style: 'currency',
                currency: 'KRW'
            }).format(amount);
        }
        
        function getStatusBadgeColor(status) {
            switch(status) {
                case 'COMPLETED': return 'success';
                case 'PENDING': return 'warning';
                case 'CANCELLED': return 'danger';
                default: return 'secondary';
            }
        }
        
        // 페이지 로드 시 실행
        document.addEventListener('DOMContentLoaded', function() {
            loadStatistics();
            loadCharts();
            loadTables();
        });
        
        // 통계 데이터 로드
        async function loadStatistics() {
            try {
                showLoading(true);
                
                const response = await fetch('${pageContext.request.contextPath}/reports/api/statistics', {
                    method: 'GET',
                    headers: {
                        'Content-Type': 'application/json',
                        'X-Requested-With': 'XMLHttpRequest'
                    }
                });
                
                if (!response.ok) {
                    throw new Error(`HTTP ${response.status}`);
                }
                
                const data = await response.json();
                updateStatistics(data);
                
            } catch (error) {
                console.error('통계 데이터 로드 실패:', error);
                showError('통계 데이터를 불러오는 중 오류가 발생했습니다.');
            } finally {
                showLoading(false);
            }
        }
        
        // 통계 업데이트
        function updateStatistics(data) {
            document.getElementById('totalItems').textContent = data.totalItems?.toLocaleString() || '0';
            document.getElementById('totalEmployees').textContent = data.totalEmployees?.toLocaleString() || '0';
            document.getElementById('pendingOrders').textContent = data.pendingOrders?.toLocaleString() || '0';
            document.getElementById('lowStockCount').textContent = data.lowStockCount?.toLocaleString() || '0';
        }
        
        // 차트 데이터 로드
        async function loadCharts() {
            try {
                const [deptData, categoryData] = await Promise.all([
                    fetch('${pageContext.request.contextPath}/reports/api/department-stats').then(r => r.json()),
                    fetch('${pageContext.request.contextPath}/reports/api/category-stats').then(r => r.json())
                ]);
                
                createDepartmentChart(deptData);
                createCategoryChart(categoryData);
                
            } catch (error) {
                console.error('차트 데이터 로드 실패:', error);
            }
        }
        
        // 부서별 차트 생성
        function createDepartmentChart(data) {
            const ctx = document.getElementById('departmentChart').getContext('2d');
            
            if (departmentChart) {
                departmentChart.destroy();
            }
            
            departmentChart = new Chart(ctx, {
                type: 'doughnut',
                data: {
                    labels: data.map(item => item.dept_name),
                    datasets: [{
                        data: data.map(item => item.count),
                        backgroundColor: [
                            '#FF6384', '#36A2EB', '#FFCE56', '#4BC0C0',
                            '#9966FF', '#FF9F40', '#FF6384', '#C9CBCF'
                        ]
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
        
        // 카테고리별 차트 생성
        function createCategoryChart(data) {
            const ctx = document.getElementById('categoryChart').getContext('2d');
            
            if (categoryChart) {
                categoryChart.destroy();
            }
            
            categoryChart = new Chart(ctx, {
                type: 'bar',
                data: {
                    labels: data.map(item => item.category_name),
                    datasets: [{
                        label: '품목 수',
                        data: data.map(item => item.count),
                        backgroundColor: '#36A2EB',
                        borderColor: '#2693e6',
                        borderWidth: 1
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    scales: {
                        y: {
                            beginAtZero: true
                        }
                    },
                    plugins: {
                        legend: {
                            display: false
                        }
                    }
                }
            });
        }
        
        // 테이블 데이터 로드
        async function loadTables() {
            try {
                const [lowStockData, recentOrdersData] = await Promise.all([
                    fetch('${pageContext.request.contextPath}/reports/api/low-stock').then(r => r.json()),
                    fetch('${pageContext.request.contextPath}/reports/api/recent-orders').then(r => r.json())
                ]);
                
                updateLowStockTable(lowStockData);
                updateRecentOrdersTable(recentOrdersData);
                
            } catch (error) {
                console.error('테이블 데이터 로드 실패:', error);
            }
        }
        
        // 재고 부족 테이블 업데이트
        function updateLowStockTable(data) {
            const tbody = document.querySelector('#lowStockTable tbody');
            
            if (data.length === 0) {
                tbody.innerHTML = '<tr><td colspan="4" class="text-center text-muted">재고 부족 품목이 없습니다.</td></tr>';
                return;
            }
            
            tbody.innerHTML = data.map(function(item) {
                return '<tr>' +
                       '<td>' + item.item_name + '</td>' +
                       '<td><span class="badge bg-danger">' + item.current_quantity + '</span></td>' +
                       '<td>' + item.min_quantity + '</td>' +
                       '<td><span class="badge bg-warning">' + item.shortage + '</span></td>' +
                       '</tr>';
            }).join('');
        }
        
        // 최근 주문 테이블 업데이트
        function updateRecentOrdersTable(data) {
            const tbody = document.querySelector('#recentOrdersTable tbody');
            
            if (data.length === 0) {
                tbody.innerHTML = '<tr><td colspan="4" class="text-center text-muted">최근 주문이 없습니다.</td></tr>';
                return;
            }
            
            tbody.innerHTML = data.map(function(item) {
                return '<tr>' +
                       '<td>' + formatDate(item.order_date) + '</td>' +
                       '<td>' + (item.supplier_name || '-') + '</td>' +
                       '<td>' + formatCurrency(item.total_amount) + '</td>' +
                       '<td><span class="badge bg-' + getStatusBadgeColor(item.status) + '">' + item.status + '</span></td>' +
                       '</tr>';
            }).join('');
        }
        
        // 리포트 페이지 이동 함수들
        function showInventoryReport() {
            window.location.href = '${pageContext.request.contextPath}/reports/inventory';
        }
        
        function showOrderReport() {
            window.location.href = '${pageContext.request.contextPath}/reports/orders';
        }
        
        function showHrReport() {
            window.location.href = '${pageContext.request.contextPath}/reports/hr';
        }
        
        // 유틸리티 함수들
        function showLoading(show) {
            document.getElementById('loadingIndicator').style.display = show ? 'block' : 'none';
            document.getElementById('mainContent').style.display = show ? 'none' : 'block';
        }
        
        function showError(message) {
            document.getElementById('errorText').textContent = message;
            document.getElementById('errorMessage').style.display = 'block';
        }
    </script>
</body>
</html> 