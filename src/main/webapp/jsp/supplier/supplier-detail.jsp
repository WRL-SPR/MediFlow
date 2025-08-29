<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>공급업체 상세정보 | MediFlow</title>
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
                        <i class="fas fa-building text-primary me-2"></i>공급업체 상세정보
                    </h1>
                    <div class="btn-toolbar mb-2 mb-md-0">
                        <div class="btn-group me-2">
                            <a href="${pageContext.request.contextPath}/supplier?action=edit&id=${supplier.supplierId}" 
                               class="btn btn-sm btn-outline-primary">
                                <i class="fas fa-edit me-1"></i>수정
                            </a>
                            <a href="${pageContext.request.contextPath}/supplier?action=list" 
                               class="btn btn-sm btn-outline-secondary">
                                <i class="fas fa-list me-1"></i>목록
                            </a>
                        </div>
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

                <!-- 공급업체 정보 카드 -->
                <div class="row">
                    <div class="col-md-8">
                        <div class="card mb-4">
                            <div class="card-header bg-primary text-white">
                                <h5 class="card-title mb-0">
                                    <i class="fas fa-info-circle me-2"></i>기본 정보
                                </h5>
                            </div>
                            <div class="card-body">
                                <div class="row">
                                    <div class="col-md-6">
                                        <table class="table table-borderless">
                                            <tr>
                                                <th class="text-muted" style="width: 120px;">공급업체 코드:</th>
                                                <td><strong>${supplier.supplierCode}</strong></td>
                                            </tr>
                                            <tr>
                                                <th class="text-muted">공급업체명:</th>
                                                <td><strong>${supplier.supplierName}</strong></td>
                                            </tr>
                                            <tr>
                                                <th class="text-muted">업종:</th>
                                                <td>
                                                    <span class="badge bg-info">${supplier.supplierTypeDisplay}</span>
                                                </td>
                                            </tr>
                                            <tr>
                                                <th class="text-muted">신용등급:</th>
                                                <td>
                                                    <span class="badge bg-${supplier.creditRating == 'A' || supplier.creditRating == 'AA' || supplier.creditRating == 'AAA' ? 'success' : supplier.creditRating == 'B' ? 'warning' : 'danger'}">
                                                        ${supplier.creditRating}
                                                    </span>
                                                </td>
                                            </tr>
                                        </table>
                                    </div>
                                    <div class="col-md-6">
                                        <table class="table table-borderless">
                                            <tr>
                                                <th class="text-muted" style="width: 120px;">선호업체:</th>
                                                <td>
                                                    <c:if test="${supplier.isPreferred}">
                                                        <span class="badge bg-warning text-dark">
                                                            <i class="fas fa-star me-1"></i>선호
                                                        </span>
                                                    </c:if>
                                                    <c:if test="${!supplier.isPreferred}">
                                                        <span class="badge bg-secondary">일반</span>
                                                    </c:if>
                                                </td>
                                            </tr>
                                            <tr>
                                                <th class="text-muted">활성상태:</th>
                                                <td>
                                                    <c:if test="${supplier.isActive}">
                                                        <span class="badge bg-success">활성</span>
                                                    </c:if>
                                                    <c:if test="${!supplier.isActive}">
                                                        <span class="badge bg-danger">비활성</span>
                                                    </c:if>
                                                </td>
                                            </tr>
                                            <tr>
                                                <th class="text-muted">상태:</th>
                                                <td>
                                                    <span class="badge bg-info">${supplier.statusDisplay}</span>
                                                </td>
                                            </tr>
                                            <tr>
                                                <th class="text-muted">결제조건:</th>
                                                <td>${supplier.paymentTerms}일</td>
                                            </tr>
                                            <tr>
                                                <th class="text-muted">배송일수:</th>
                                                <td>${supplier.deliveryDays}일</td>
                                            </tr>
                                        </table>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- 연락처 정보 카드 -->
                        <div class="card mb-4">
                            <div class="card-header bg-info text-white">
                                <h5 class="card-title mb-0">
                                    <i class="fas fa-phone me-2"></i>연락처 정보
                                </h5>
                            </div>
                            <div class="card-body">
                                <div class="row">
                                    <div class="col-md-6">
                                        <table class="table table-borderless">
                                            <tr>
                                                <th class="text-muted" style="width: 120px;">담당자:</th>
                                                <td>${supplier.contactPerson}</td>
                                            </tr>
                                            <tr>
                                                <th class="text-muted">전화번호:</th>
                                                <td>
                                                    <i class="fas fa-phone me-2 text-primary"></i>${supplier.phone}
                                                </td>
                                            </tr>
                                        </table>
                                    </div>
                                    <div class="col-md-6">
                                        <table class="table table-borderless">
                                            <tr>
                                                <th class="text-muted" style="width: 120px;">이메일:</th>
                                                <td>
                                                    <i class="fas fa-envelope me-2 text-primary"></i>${supplier.email}
                                                </td>
                                            </tr>
                                            <tr>
                                                <th class="text-muted">팩스:</th>
                                                <td>
                                                    <i class="fas fa-fax me-2 text-primary"></i>${supplier.fax}
                                                </td>
                                            </tr>
                                        </table>
                                    </div>
                                </div>
                                
                                <div class="mt-3">
                                    <h6 class="text-muted">주소</h6>
                                    <p class="mb-0">
                                        <i class="fas fa-map-marker-alt me-2 text-danger"></i>${supplier.address}
                                    </p>
                                </div>
                            </div>
                        </div>

                        <!-- 비즈니스 정보 카드 -->
                        <div class="card mb-4">
                            <div class="card-header bg-warning text-dark">
                                <h5 class="card-title mb-0">
                                    <i class="fas fa-briefcase me-2"></i>비즈니스 정보
                                </h5>
                            </div>
                            <div class="card-body">
                                <div class="row">
                                    <div class="col-md-6">
                                        <table class="table table-borderless">
                                            <tr>
                                                <th class="text-muted" style="width: 120px;">사업자번호:</th>
                                                <td>${supplier.businessNumber}</td>
                                            </tr>
                                            <tr>
                                                <th class="text-muted">세무번호:</th>
                                                <td>${supplier.taxNumber}</td>
                                            </tr>
                                            <tr>
                                                <th class="text-muted">은행계좌:</th>
                                                <td>${supplier.bankAccount}</td>
                                            </tr>
                                        </table>
                                    </div>
                                    <div class="col-md-6">
                                        <table class="table table-borderless">
                                            <tr>
                                                <th class="text-muted" style="width: 120px;">최소주문금액:</th>
                                                <td>
                                                    <fmt:formatNumber value="${supplier.minimumOrderAmount}" pattern="#,###원"/>
                                                </td>
                                            </tr>
                                            <tr>
                                                <th class="text-muted">할인율:</th>
                                                <td>${supplier.discountRate}%</td>
                                            </tr>
                                            <tr>
                                                <th class="text-muted">웹사이트:</th>
                                                <td>
                                                    <c:if test="${not empty supplier.website}">
                                                        <a href="${supplier.website}" target="_blank" class="text-decoration-none">
                                                            <i class="fas fa-external-link-alt me-1"></i>${supplier.website}
                                                        </a>
                                                    </c:if>
                                                </td>
                                            </tr>
                                        </table>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- 계약 정보 카드 -->
                        <c:if test="${not empty supplier.contractStartDate}">
                        <div class="card mb-4">
                            <div class="card-header bg-success text-white">
                                <h5 class="card-title mb-0">
                                    <i class="fas fa-file-contract me-2"></i>계약 정보
                                </h5>
                            </div>
                            <div class="card-body">
                                <div class="row">
                                    <div class="col-md-6">
                                        <table class="table table-borderless">
                                            <tr>
                                                <th class="text-muted" style="width: 120px;">계약시작일:</th>
                                                <td>
                                                    <fmt:formatDate value="${supplier.contractStartDate}" pattern="yyyy-MM-dd"/>
                                                </td>
                                            </tr>
                                        </table>
                                    </div>
                                    <div class="col-md-6">
                                        <table class="table table-borderless">
                                            <tr>
                                                <th class="text-muted" style="width: 120px;">계약종료일:</th>
                                                <td>
                                                    <fmt:formatDate value="${supplier.contractEndDate}" pattern="yyyy-MM-dd"/>
                                                </td>
                                            </tr>
                                        </table>
                                    </div>
                                </div>
                            </div>
                        </div>
                        </c:if>

                        <!-- 메모 카드 -->
                        <c:if test="${not empty supplier.notes}">
                        <div class="card mb-4">
                            <div class="card-header bg-secondary text-white">
                                <h5 class="card-title mb-0">
                                    <i class="fas fa-sticky-note me-2"></i>메모
                                </h5>
                            </div>
                            <div class="card-body">
                                <p class="mb-0">${supplier.notes}</p>
                            </div>
                        </div>
                        </c:if>
                    </div>

                    <!-- 우측 사이드바 -->
                    <div class="col-md-4">
                        <!-- 통계 정보 -->
                        <div class="card mb-4">
                            <div class="card-header bg-light">
                                <h6 class="card-title mb-0">
                                    <i class="fas fa-chart-bar me-2"></i>통계 정보
                                </h6>
                            </div>
                            <div class="card-body">
                                <div class="text-center">
                                    <div class="mb-3">
                                        <h4 class="text-primary">${supplier.totalOrderCount}</h4>
                                        <small class="text-muted">총 주문 수</small>
                                    </div>
                                    <div class="mb-3">
                                        <h4 class="text-success">${supplier.completedOrderCount}</h4>
                                        <small class="text-muted">완료된 주문</small>
                                    </div>
                                    <div class="mb-3">
                                        <h4 class="text-warning">${supplier.pendingOrderCount}</h4>
                                        <small class="text-muted">진행중인 주문</small>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- 최근 주문 -->
                        <div class="card mb-4">
                            <div class="card-header bg-light">
                                <h6 class="card-title mb-0">
                                    <i class="fas fa-shopping-cart me-2"></i>최근 주문
                                </h6>
                            </div>
                            <div class="card-body">
                                <c:if test="${empty recentOrders}">
                                    <p class="text-muted text-center">최근 주문이 없습니다.</p>
                                </c:if>
                                <c:forEach var="order" items="${recentOrders}" varStatus="status">
                                    <div class="d-flex align-items-center mb-2 p-2 bg-light rounded">
                                        <div class="flex-grow-1">
                                            <strong>${order.orderNumber}</strong>
                                            <div class="small text-muted">
                                                <fmt:formatDate value="${order.orderDate}" pattern="MM-dd"/>
                                            </div>
                                        </div>
                                        <span class="badge bg-${order.orderStatus == 'COMPLETED' ? 'success' : order.orderStatus == 'PENDING' ? 'warning' : 'info'}">
                                            ${order.orderStatusDisplay}
                                        </span>
                                    </div>
                                </c:forEach>
                            </div>
                        </div>

                        <!-- 시스템 정보 -->
                        <div class="card">
                            <div class="card-header bg-light">
                                <h6 class="card-title mb-0">
                                    <i class="fas fa-cog me-2"></i>시스템 정보
                                </h6>
                            </div>
                            <div class="card-body">
                                <table class="table table-sm table-borderless">
                                    <tr>
                                        <th class="text-muted" style="width: 80px;">생성일:</th>
                                        <td>
                                            <fmt:formatDate value="${supplier.createdDate}" pattern="yyyy-MM-dd"/>
                                        </td>
                                    </tr>
                                    <tr>
                                        <th class="text-muted">수정일:</th>
                                        <td>
                                            <fmt:formatDate value="${supplier.updatedDate}" pattern="yyyy-MM-dd"/>
                                        </td>
                                    </tr>
                                    <tr>
                                        <th class="text-muted">생성자:</th>
                                        <td>${supplier.createdBy}</td>
                                    </tr>
                                    <tr>
                                        <th class="text-muted">수정자:</th>
                                        <td>${supplier.updatedBy}</td>
                                    </tr>
                                </table>
                            </div>
                        </div>
                    </div>
                </div>
            </main>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script src="${pageContext.request.contextPath}/js/common.js"></script>
</body>
</html>
