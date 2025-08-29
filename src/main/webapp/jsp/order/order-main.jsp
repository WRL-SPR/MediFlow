<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>주문 관리 | MediFlow</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="container-fluid">
        <div class="row">
            <!-- 사이드바 -->
            <jsp:include page="../common/navigation.jsp" />
            
            <!-- 메인 콘텐츠 -->
            <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4">
                <div class="d-flex justify-content-between flex-wrap flex-md-nowrap align-items-center pt-3 pb-2 mb-3 border-bottom">
                    <h1 class="h2">
                        <i class="fas fa-shopping-cart text-warning me-2"></i>주문 관리 시스템
                    </h1>
                    <div class="btn-toolbar mb-2 mb-md-0">
                        <div class="btn-group me-2">
                            <span class="badge bg-warning text-dark">
                                <i class="fas fa-user me-1"></i>${currentUser.username}님 로그인됨
                            </span>
                        </div>
                        <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-outline-primary">
                            <i class="fas fa-tachometer-alt me-1"></i>대시보드
                        </a>
                    </div>
                </div>

                <!-- 메시지 표시 -->
                <c:if test="${not empty successMessage}">
                    <div class="alert alert-success alert-dismissible fade show" role="alert">
                        <i class="fas fa-check-circle me-2"></i>${successMessage}
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                </c:if>
                
                <c:if test="${not empty errorMessage}">
                    <div class="alert alert-danger alert-dismissible fade show" role="alert">
                        <i class="fas fa-exclamation-circle me-2"></i>${errorMessage}
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                </c:if>

                <!-- 통계 카드 -->
                <div class="row mb-4">
                    <div class="col-md-3">
                        <div class="card text-center border-0 shadow-sm">
                            <div class="card-body" style="background: linear-gradient(135deg, #e67e22 0%, #f39c12 100%); color: white;">
                                <div class="h2 mb-0">${totalOrderCount}</div>
                                <div class="small">이번 달 주문</div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="card text-center border-0 shadow-sm">
                            <div class="card-body" style="background: linear-gradient(135deg, #e74c3c 0%, #c0392b 100%); color: white;">
                                <div class="h2 mb-0">${pendingOrderCount}</div>
                                <div class="small">승인 대기</div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="card text-center border-0 shadow-sm">
                            <div class="card-body" style="background: linear-gradient(135deg, #3498db 0%, #2980b9 100%); color: white;">
                                <div class="h2 mb-0">${urgentOrderCount}</div>
                                <div class="small">긴급 주문</div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="card text-center border-0 shadow-sm">
                            <div class="card-body" style="background: linear-gradient(135deg, #27ae60 0%, #2ecc71 100%); color: white;">
                                <div class="h2 mb-0">89</div>
                                <div class="small">완료된 주문</div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- 빠른 액션 -->
                <div class="row mb-4">
                    <div class="col-md-3">
                        <a href="${pageContext.request.contextPath}/order?action=form" class="card text-decoration-none border-0 shadow-sm h-100">
                            <div class="card-body text-center p-4">
                                <i class="fas fa-plus-circle text-warning mb-3" style="font-size: 3rem;"></i>
                                <h5 class="card-title">새 주문 생성</h5>
                                <p class="card-text text-muted">새로운 주문을 생성합니다</p>
                            </div>
                        </a>
                    </div>
                    <div class="col-md-3">
                        <a href="${pageContext.request.contextPath}/order?action=list" class="card text-decoration-none border-0 shadow-sm h-100">
                            <div class="card-body text-center p-4">
                                <i class="fas fa-list text-info mb-3" style="font-size: 3rem;"></i>
                                <h5 class="card-title">주문 목록</h5>
                                <p class="card-text text-muted">전체 주문 내역을 조회합니다</p>
                            </div>
                        </a>
                    </div>
                    <div class="col-md-3">
                        <a href="${pageContext.request.contextPath}/order?action=pending" class="card text-decoration-none border-0 shadow-sm h-100">
                            <div class="card-body text-center p-4">
                                <i class="fas fa-clock text-warning mb-3" style="font-size: 3rem;"></i>
                                <h5 class="card-title">승인 대기</h5>
                                <p class="card-text text-muted">승인이 필요한 주문들을 관리합니다</p>
                            </div>
                        </a>
                    </div>
                    <div class="col-md-3">
                        <a href="${pageContext.request.contextPath}/reports" class="card text-decoration-none border-0 shadow-sm h-100">
                            <div class="card-body text-center p-4">
                                <i class="fas fa-chart-line text-success mb-3" style="font-size: 3rem;"></i>
                                <h5 class="card-title">주문 통계</h5>
                                <p class="card-text text-muted">주문 관련 통계를 확인합니다</p>
                            </div>
                        </a>
                    </div>
                </div>

                <!-- 최근 주문 현황 -->
                <div class="card border-0 shadow-sm">
                    <div class="card-header bg-light">
                        <h5 class="card-title mb-0">
                            <i class="fas fa-shopping-cart me-2"></i>최근 주문 현황
                        </h5>
                    </div>
                    <div class="card-body">
                        <div class="row">
                            <div class="col-md-6">
                                <div class="d-flex align-items-center mb-3 p-3 bg-light rounded">
                                    <i class="fas fa-clock text-warning me-3" style="font-size: 1.5rem;"></i>
                                    <div class="flex-grow-1">
                                        <strong>의료용 장갑 주문</strong>
                                        <div class="small text-muted">승인 대기중</div>
                                    </div>
                                    <span class="badge bg-warning">대기</span>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="d-flex align-items-center mb-3 p-3 bg-light rounded">
                                    <i class="fas fa-check-circle text-success me-3" style="font-size: 1.5rem;"></i>
                                    <div class="flex-grow-1">
                                        <strong>소독제 주문</strong>
                                        <div class="small text-muted">배송 완료</div>
                                    </div>
                                    <span class="badge bg-success">완료</span>
                                </div>
                            </div>
                        </div>
                        <div class="text-center mt-3">
                            <p class="text-muted">
                                <i class="fas fa-info-circle me-1"></i>
                                주문관리 시스템은 <strong>MediFlow</strong>의 핵심 기능입니다.
                            </p>
                        </div>
                    </div>
                </div>

                <!-- 공급업체 정보 -->
                <div class="row mt-4">
                    <div class="col-md-6">
                        <div class="card border-0 shadow-sm">
                            <div class="card-header bg-primary text-white">
                                <h6 class="card-title mb-0">
                                    <i class="fas fa-building me-2"></i>주요 공급업체
                                </h6>
                            </div>
                            <div class="card-body">
                                <div class="list-group list-group-flush">
                                    <a href="${pageContext.request.contextPath}/supplier?action=view&id=1" class="list-group-item list-group-item-action d-flex justify-content-between align-items-center">
                                        <div>
                                            <strong>대한제약</strong>
                                            <div class="small text-muted">제약업체</div>
                                        </div>
                                        <span class="badge bg-success">A등급</span>
                                    </a>
                                    <a href="${pageContext.request.contextPath}/supplier?action=view&id=2" class="list-group-item list-group-item-action d-flex justify-content-between align-items-center">
                                        <div>
                                            <strong>메디텍코리아</strong>
                                            <div class="small text-muted">의료기기</div>
                                        </div>
                                        <span class="badge bg-warning">AA등급</span>
                                    </a>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="card border-0 shadow-sm">
                            <div class="card-header bg-info text-white">
                                <h6 class="card-title mb-0">
                                    <i class="fas fa-chart-pie me-2"></i>주문 현황
                                </h6>
                            </div>
                            <div class="card-body">
                                <canvas id="orderChart" width="400" height="200"></canvas>
                            </div>
                        </div>
                    </div>
                </div>
            </main>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <script src="${pageContext.request.contextPath}/js/common.js"></script>
    
    <script>
        // 주문 현황 차트
        const ctx = document.getElementById('orderChart').getContext('2d');
        new Chart(ctx, {
            type: 'doughnut',
            data: {
                labels: ['완료', '진행중', '대기', '취소'],
                datasets: [{
                    data: [65, 20, 10, 5],
                    backgroundColor: [
                        '#28a745',
                        '#007bff',
                        '#ffc107',
                        '#dc3545'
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
    </script>
</body>
</html>
