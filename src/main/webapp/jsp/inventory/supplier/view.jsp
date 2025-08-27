<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MediFlow - 공급업체 상세정보</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/common.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/inventory.css">
</head>
<body>
    <div class="container">
        <!-- 헤더 -->
        <jsp:include page="../../common/header.jsp" />
        
        <div class="main-content">
            <div class="page-header">
                <h1>👁️ 공급업체 상세정보</h1>
                <nav class="breadcrumb">
                    <a href="${pageContext.request.contextPath}/dashboard">대시보드</a>
                    <span class="separator">/</span>
                    <a href="${pageContext.request.contextPath}/inventory/supplier">공급업체 관리</a>
                    <span class="separator">/</span>
                    <span class="current">${supplier.supplierName}</span>
                </nav>
            </div>

            <c:if test="${not empty supplier}">
                <!-- 공급업체 기본 정보 -->
                <div class="content-card">
                    <div class="card-header">
                        <h2>🏢 ${supplier.supplierName}</h2>
                        <div class="header-actions">
                            <a href="${pageContext.request.contextPath}/inventory/supplier?action=edit&id=${supplier.supplierId}" 
                               class="btn btn-primary">
                                <i class="icon">✏️</i> 수정
                            </a>
                            <button type="button" class="btn btn-danger" onclick="deleteSupplier(${supplier.supplierId})">
                                <i class="icon">🗑️</i> 삭제
                            </button>
                            <a href="${pageContext.request.contextPath}/inventory/supplier" class="btn btn-secondary">
                                <i class="icon">↩️</i> 목록으로
                            </a>
                        </div>
                    </div>

                    <div class="info-grid">
                        <!-- 기본 정보 -->
                        <div class="info-section">
                            <h3>📋 기본 정보</h3>
                            <div class="info-item">
                                <label>공급업체 코드:</label>
                                <span class="value">${supplier.supplierCode}</span>
                            </div>
                            <div class="info-item">
                                <label>공급업체명:</label>
                                <span class="value">${supplier.supplierName}</span>
                            </div>
                            <div class="info-item">
                                <label>공급업체 유형:</label>
                                <span class="value">
                                    <c:choose>
                                        <c:when test="${supplier.supplierType == 'MEDICINE'}">의약품</c:when>
                                        <c:when test="${supplier.supplierType == 'MEDICAL_DEVICE'}">의료기기</c:when>
                                        <c:when test="${supplier.supplierType == 'CONSUMABLE'}">소모품</c:when>
                                        <c:when test="${supplier.supplierType == 'EQUIPMENT'}">장비</c:when>
                                        <c:when test="${supplier.supplierType == 'REAGENT'}">시약</c:when>
                                        <c:when test="${supplier.supplierType == 'SERVICE'}">서비스</c:when>
                                        <c:when test="${supplier.supplierType == 'OTHER'}">기타</c:when>
                                        <c:otherwise>-</c:otherwise>
                                    </c:choose>
                                </span>
                            </div>
                            <div class="info-item">
                                <label>사업자등록번호:</label>
                                <span class="value">${supplier.businessNumber != null ? supplier.businessNumber : '-'}</span>
                            </div>
                        </div>

                        <!-- 연락처 정보 -->
                        <div class="info-section">
                            <h3>📞 연락처 정보</h3>
                            <div class="info-item">
                                <label>전화번호:</label>
                                <span class="value">
                                    <c:if test="${not empty supplier.phone}">
                                        📞 ${supplier.phone}
                                    </c:if>
                                    <c:if test="${empty supplier.phone}">-</c:if>
                                </span>
                            </div>
                            <div class="info-item">
                                <label>이메일:</label>
                                <span class="value">
                                    <c:if test="${not empty supplier.email}">
                                        ✉️ <a href="mailto:${supplier.email}">${supplier.email}</a>
                                    </c:if>
                                    <c:if test="${empty supplier.email}">-</c:if>
                                </span>
                            </div>
                            <div class="info-item">
                                <label>팩스:</label>
                                <span class="value">
                                    <c:if test="${not empty supplier.fax}">
                                        📠 ${supplier.fax}
                                    </c:if>
                                    <c:if test="${empty supplier.fax}">-</c:if>
                                </span>
                            </div>
                            <div class="info-item">
                                <label>웹사이트:</label>
                                <span class="value">
                                    <c:if test="${not empty supplier.website}">
                                        🌐 <a href="${supplier.website}" target="_blank">${supplier.website}</a>
                                    </c:if>
                                    <c:if test="${empty supplier.website}">-</c:if>
                                </span>
                            </div>
                        </div>

                        <!-- 주소 정보 -->
                        <div class="info-section">
                            <h3>📍 주소 정보</h3>
                            <div class="info-item">
                                <label>주소:</label>
                                <span class="value">
                                    <c:if test="${not empty supplier.address}">
                                        📍 ${supplier.address}
                                    </c:if>
                                    <c:if test="${empty supplier.address}">-</c:if>
                                </span>
                            </div>
                        </div>

                        <!-- 비즈니스 정보 -->
                        <div class="info-section">
                            <h3>💼 비즈니스 정보</h3>
                            <div class="info-item">
                                <label>신용등급:</label>
                                <span class="value">
                                    <c:if test="${not empty supplier.creditRating}">
                                        <span class="badge badge-${supplier.creditRating == 'A' ? 'success' : 
                                                                   supplier.creditRating == 'B' ? 'warning' : 'danger'}">
                                            ${supplier.creditRating}
                                        </span>
                                    </c:if>
                                    <c:if test="${empty supplier.creditRating}">-</c:if>
                                </span>
                            </div>
                            <div class="info-item">
                                <label>결제조건:</label>
                                <span class="value">
                                    <c:if test="${not empty supplier.paymentTerms}">
                                        ${supplier.paymentTerms}일
                                    </c:if>
                                    <c:if test="${empty supplier.paymentTerms}">-</c:if>
                                </span>
                            </div>
                            <div class="info-item">
                                <label>최소주문금액:</label>
                                <span class="value">
                                    <c:if test="${not empty supplier.minimumOrderAmount}">
                                        <fmt:formatNumber value="${supplier.minimumOrderAmount}" pattern="#,###"/>원
                                    </c:if>
                                    <c:if test="${empty supplier.minimumOrderAmount}">-</c:if>
                                </span>
                            </div>
                            <div class="info-item">
                                <label>할인율:</label>
                                <span class="value">
                                    <c:if test="${not empty supplier.discountRate}">
                                        ${supplier.discountRate}%
                                    </c:if>
                                    <c:if test="${empty supplier.discountRate}">-</c:if>
                                </span>
                            </div>
                        </div>

                        <!-- 계좌 정보 -->
                        <div class="info-section">
                            <h3>🏦 계좌 정보</h3>
                            <div class="info-item">
                                <label>은행계좌:</label>
                                <span class="value">
                                    <c:if test="${not empty supplier.bankAccount}">
                                        🏦 ${supplier.bankAccount}
                                    </c:if>
                                    <c:if test="${empty supplier.bankAccount}">-</c:if>
                                </span>
                            </div>
                            <div class="info-item">
                                <label>세금계산서 번호:</label>
                                <span class="value">
                                    <c:if test="${not empty supplier.taxNumber}">
                                        📄 ${supplier.taxNumber}
                                    </c:if>
                                    <c:if test="${empty supplier.taxNumber}">-</c:if>
                                </span>
                            </div>
                        </div>

                        <!-- 상태 정보 -->
                        <div class="info-section">
                            <h3>⚙️ 상태 정보</h3>
                            <div class="info-item">
                                <label>상태:</label>
                                <span class="value">
                                    <span class="badge badge-${supplier.isActive == 'Y' ? 'success' : 'danger'}">
                                        ${supplier.isActive == 'Y' ? '활성' : '비활성'}
                                    </span>
                                </span>
                            </div>
                            <div class="info-item">
                                <label>선호 공급업체:</label>
                                <span class="value">
                                    <c:if test="${supplier.isPreferred == 'Y'}">
                                        <span class="badge badge-warning">⭐ 선호</span>
                                    </c:if>
                                    <c:if test="${supplier.isPreferred != 'Y'}">
                                        <span class="badge badge-secondary">일반</span>
                                    </c:if>
                                </span>
                            </div>
                            <div class="info-item">
                                <label>등록일:</label>
                                <span class="value">
                                    <fmt:formatDate value="${supplier.createdDate}" pattern="yyyy-MM-dd HH:mm"/>
                                </span>
                            </div>
                            <div class="info-item">
                                <label>수정일:</label>
                                <span class="value">
                                    <c:if test="${not empty supplier.updatedDate}">
                                        <fmt:formatDate value="${supplier.updatedDate}" pattern="yyyy-MM-dd HH:mm"/>
                                    </c:if>
                                    <c:if test="${empty supplier.updatedDate}">-</c:if>
                                </span>
                            </div>
                        </div>

                        <!-- 비고 -->
                        <c:if test="${not empty supplier.notes}">
                            <div class="info-section full-width">
                                <h3>📝 비고</h3>
                                <div class="notes-content">
                                    ${supplier.notes}
                                </div>
                            </div>
                        </c:if>
                    </div>
                </div>

                <!-- 관련 주문 정보 -->
                <div class="content-card">
                    <div class="card-header">
                        <h3>📦 관련 주문</h3>
                    </div>
                    <div class="orders-summary">
                        <p>이 공급업체와 관련된 주문 정보를 확인할 수 있습니다.</p>
                        <div class="summary-stats">
                            <div class="stat-item">
                                <span class="stat-number">0</span>
                                <span class="stat-label">전체 주문</span>
                            </div>
                            <div class="stat-item">
                                <span class="stat-number">0</span>
                                <span class="stat-label">진행중</span>
                            </div>
                            <div class="stat-item">
                                <span class="stat-number">0</span>
                                <span class="stat-label">완료</span>
                            </div>
                        </div>
                    </div>
                </div>

            </c:if>

            <c:if test="${empty supplier}">
                <div class="content-card">
                    <div class="error-message">
                        <h3>❌ 공급업체 정보를 찾을 수 없습니다</h3>
                        <p>요청하신 공급업체 정보가 존재하지 않거나 삭제되었습니다.</p>
                        <div class="action-buttons">
                            <a href="${pageContext.request.contextPath}/inventory/supplier" class="btn btn-primary">
                                공급업체 목록으로 돌아가기
                            </a>
                        </div>
                    </div>
                </div>
            </c:if>
        </div>

        <!-- 푸터 -->
        <jsp:include page="../../common/footer.jsp" />
    </div>

    <script src="${pageContext.request.contextPath}/js/inventory.js"></script>
    <script>
        // 공급업체 삭제 확인
        function deleteSupplier(supplierId) {
            if (confirm('정말로 이 공급업체를 삭제하시겠습니까?\n\n삭제된 공급업체는 복구할 수 없습니다.')) {
                // 삭제 요청
                fetch('${pageContext.request.contextPath}/inventory/supplier', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded',
                    },
                    body: 'action=delete&id=' + supplierId
                })
                .then(response => response.text())
                .then(data => {
                    if (data.includes('success')) {
                        alert('공급업체가 성공적으로 삭제되었습니다.');
                        window.location.href = '${pageContext.request.contextPath}/inventory/supplier';
                    } else {
                        alert('공급업체 삭제에 실패했습니다.');
                    }
                })
                .catch(error => {
                    console.error('Error:', error);
                    alert('공급업체 삭제 중 오류가 발생했습니다.');
                });
            }
        }
    </script>
</body>
</html> 