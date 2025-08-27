<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MediFlow - 공급업체 관리</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/common.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/inventory.css">
</head>
<body>
    <div class="container">
        <!-- 헤더 -->
        <jsp:include page="../../common/header.jsp" />
        
        <div class="main-content">
            <div class="page-header">
                <h1>🏢 공급업체 관리</h1>
                <nav class="breadcrumb">
                    <a href="${pageContext.request.contextPath}/dashboard">대시보드</a>
                    <span class="separator">/</span>
                    <span class="current">공급업체 관리</span>
                </nav>
            </div>

            <!-- 통계 카드 -->
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-icon">🏢</div>
                    <div class="stat-number">${totalCount}</div>
                    <div class="stat-label">전체 공급업체</div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon">✅</div>
                    <div class="stat-number">${activeCount}</div>
                    <div class="stat-label">활성 공급업체</div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon">⭐</div>
                    <div class="stat-number">${preferredCount}</div>
                    <div class="stat-label">선호 공급업체</div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon">📦</div>
                    <div class="stat-number">${orderCount}</div>
                    <div class="stat-label">총 주문 수</div>
                </div>
            </div>

            <!-- 검색 및 필터 -->
            <div class="content-card">
                <div class="card-header">
                    <h3>🔍 검색 및 필터</h3>
                </div>
                
                <form id="searchForm" method="get" class="search-form">
                    <div class="search-row">
                        <div class="search-group">
                            <label for="searchTerm">검색어</label>
                            <input type="text" id="searchTerm" name="searchTerm" 
                                   value="${param.searchTerm}" placeholder="공급업체명, 코드, 연락처 검색">
                        </div>
                        <div class="search-group">
                            <label for="supplierType">공급업체 유형</label>
                            <select id="supplierType" name="supplierType">
                                <option value="">전체 유형</option>
                                <option value="MEDICINE" ${param.supplierType == 'MEDICINE' ? 'selected' : ''}>의약품</option>
                                <option value="MEDICAL_DEVICE" ${param.supplierType == 'MEDICAL_DEVICE' ? 'selected' : ''}>의료기기</option>
                                <option value="CONSUMABLE" ${param.supplierType == 'CONSUMABLE' ? 'selected' : ''}>소모품</option>
                                <option value="EQUIPMENT" ${param.supplierType == 'EQUIPMENT' ? 'selected' : ''}>장비</option>
                                <option value="REAGENT" ${param.supplierType == 'REAGENT' ? 'selected' : ''}>시약</option>
                                <option value="SERVICE" ${param.supplierType == 'SERVICE' ? 'selected' : ''}>서비스</option>
                                <option value="OTHER" ${param.supplierType == 'OTHER' ? 'selected' : ''}>기타</option>
                            </select>
                        </div>
                        <div class="search-group">
                            <label for="creditRating">신용등급</label>
                            <select id="creditRating" name="creditRating">
                                <option value="">전체 등급</option>
                                <option value="A" ${param.creditRating == 'A' ? 'selected' : ''}>A (우수)</option>
                                <option value="B" ${param.creditRating == 'B' ? 'selected' : ''}>B (양호)</option>
                                <option value="C" ${param.creditRating == 'C' ? 'selected' : ''}>C (보통)</option>
                                <option value="D" ${param.creditRating == 'D' ? 'selected' : ''}>D (주의)</option>
                                <option value="E" ${param.creditRating == 'E' ? 'selected' : ''}>E (위험)</option>
                            </select>
                        </div>
                    </div>
                    
                    <div class="search-row">
                        <div class="search-group">
                            <label for="status">상태</label>
                            <select id="status" name="status">
                                <option value="">전체 상태</option>
                                <option value="active" ${param.status == 'active' ? 'selected' : ''}>활성</option>
                                <option value="inactive" ${param.status == 'inactive' ? 'selected' : ''}>비활성</option>
                            </select>
                        </div>
                        <div class="search-group">
                            <label for="isPreferred">선호 공급업체</label>
                            <select id="isPreferred" name="isPreferred">
                                <option value="">전체</option>
                                <option value="Y" ${param.isPreferred == 'Y' ? 'selected' : ''}>선호</option>
                                <option value="N" ${param.isPreferred == 'N' ? 'selected' : ''}>일반</option>
                            </select>
                        </div>
                        <div class="search-group">
                            <label>&nbsp;</label>
                            <div class="search-buttons">
                                <button type="submit" class="btn btn-primary">
                                    <i class="icon">🔍</i> 검색
                                </button>
                                <button type="button" class="btn btn-secondary" onclick="resetSearch()">
                                    <i class="icon">🔄</i> 초기화
                                </button>
                            </div>
                        </div>
                    </div>
                </form>
            </div>

            <!-- 공급업체 목록 -->
            <div class="content-card">
                <div class="card-header">
                    <h3>📋 공급업체 목록</h3>
                    <div class="header-actions">
                        <a href="${pageContext.request.contextPath}/jsp/inventory/supplier/add.jsp" class="btn btn-primary">
                            <i class="icon">➕</i> 새 공급업체 등록
                        </a>
                        <button type="button" class="btn btn-outline" onclick="exportSuppliers()">
                            <i class="icon">📊</i> 내보내기
                        </button>
                    </div>
                </div>

                <c:if test="${not empty suppliers}">
                    <div class="table-container">
                        <table class="data-table">
                            <thead>
                                <tr>
                                    <th width="50">
                                        <input type="checkbox" id="selectAll" onchange="toggleSelectAll()">
                                    </th>
                                    <th width="80">코드</th>
                                    <th width="150">공급업체명</th>
                                    <th width="100">유형</th>
                                    <th width="120">연락처</th>
                                    <th width="80">신용등급</th>
                                    <th width="100">결제조건</th>
                                    <th width="80">상태</th>
                                    <th width="120">작업</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="supplier" items="${suppliers}">
                                    <tr data-supplier-id="${supplier.supplierId}">
                                        <td>
                                            <input type="checkbox" class="supplier-checkbox" value="${supplier.supplierId}">
                                        </td>
                                        <td>
                                            <strong>${supplier.supplierCode}</strong>
                                        </td>
                                        <td>
                                            <div class="supplier-name">
                                                <span class="name">${supplier.supplierName}</span>
                                                <c:if test="${supplier.isPreferred == 'Y'}">
                                                    <span class="badge badge-warning">⭐</span>
                                                </c:if>
                                            </div>
                                        </td>
                                        <td>
                                            <span class="badge badge-info">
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
                                        </td>
                                        <td>
                                            <div class="contact-info">
                                                <c:if test="${not empty supplier.phone}">
                                                    <div>📞 ${supplier.phone}</div>
                                                </c:if>
                                                <c:if test="${not empty supplier.email}">
                                                    <div>✉️ ${supplier.email}</div>
                                                </c:if>
                                            </div>
                                        </td>
                                        <td>
                                            <span class="badge badge-${supplier.creditRating == 'A' ? 'success' : 
                                                                       supplier.creditRating == 'B' ? 'warning' : 'danger'}">
                                                ${supplier.creditRating != null ? supplier.creditRating : '-'}
                                            </span>
                                        </td>
                                        <td>
                                            <c:if test="${not empty supplier.paymentTerms}">
                                                ${supplier.paymentTerms}일
                                            </c:if>
                                            <c:if test="${empty supplier.paymentTerms}">-</c:if>
                                        </td>
                                        <td>
                                            <span class="badge badge-${supplier.isActive == 'Y' ? 'success' : 'danger'}">
                                                ${supplier.isActive == 'Y' ? '활성' : '비활성'}
                                            </span>
                                        </td>
                                        <td>
                                            <div class="action-buttons">
                                                <a href="${pageContext.request.contextPath}/inventory/supplier?action=view&id=${supplier.supplierId}" 
                                                   class="btn btn-sm btn-outline" title="상세보기">
                                                    👁️
                                                </a>
                                                <a href="${pageContext.request.contextPath}/inventory/supplier?action=edit&id=${supplier.supplierId}" 
                                                   class="btn btn-sm btn-primary" title="수정">
                                                    ✏️
                                                </a>
                                                <button type="button" class="btn btn-sm btn-danger" 
                                                        onclick="deleteSupplier(${supplier.supplierId})" title="삭제">
                                                    🗑️
                                                </button>
                                            </div>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>

                    <!-- 일괄 작업 -->
                    <div class="bulk-actions">
                        <span class="selected-count">선택됨: <span id="selectedCount">0</span>개</span>
                        <button type="button" class="btn btn-warning" onclick="bulkActivate()">
                            <i class="icon">✅</i> 일괄 활성화
                        </button>
                        <button type="button" class="btn btn-secondary" onclick="bulkDeactivate()">
                            <i class="icon">❌</i> 일괄 비활성화
                        </button>
                        <button type="button" class="btn btn-danger" onclick="bulkDelete()">
                            <i class="icon">🗑️</i> 일괄 삭제
                        </button>
                    </div>

                    <!-- 페이지네이션 -->
                    <c:if test="${totalPages > 1}">
                        <div class="pagination">
                            <c:if test="${currentPage > 1}">
                                <a href="?page=${currentPage - 1}&searchTerm=${param.searchTerm}&supplierType=${param.supplierType}&creditRating=${param.creditRating}&status=${param.status}&isPreferred=${param.isPreferred}" 
                                   class="page-link">← 이전</a>
                            </c:if>
                            
                            <c:forEach var="pageNum" begin="1" end="${totalPages}">
                                <c:choose>
                                    <c:when test="${pageNum == currentPage}">
                                        <span class="page-link active">${pageNum}</span>
                                    </c:when>
                                    <c:otherwise>
                                        <a href="?page=${pageNum}&searchTerm=${param.searchTerm}&supplierType=${param.supplierType}&creditRating=${param.creditRating}&status=${param.status}&isPreferred=${param.isPreferred}" 
                                           class="page-link">${pageNum}</a>
                                    </c:otherwise>
                                </c:choose>
                            </c:forEach>
                            
                            <c:if test="${currentPage < totalPages}">
                                <a href="?page=${currentPage + 1}&searchTerm=${param.searchTerm}&supplierType=${param.supplierType}&creditRating=${param.creditRating}&status=${param.status}&isPreferred=${param.isPreferred}" 
                                   class="page-link">다음 →</a>
                            </c:if>
                        </div>
                    </c:if>

                </c:if>

                <c:if test="${empty suppliers}">
                    <div class="empty-state">
                        <div class="empty-icon">🏢</div>
                        <h3>등록된 공급업체가 없습니다</h3>
                        <p>새로운 공급업체를 등록하여 관리해보세요.</p>
                        <a href="${pageContext.request.contextPath}/jsp/inventory/supplier/add.jsp" class="btn btn-primary">
                            <i class="icon">➕</i> 첫 공급업체 등록하기
                        </a>
                    </div>
                </c:if>
            </div>
        </div>

        <!-- 푸터 -->
        <jsp:include page="../../common/footer.jsp" />
    </div>

    <script src="${pageContext.request.contextPath}/js/inventory.js"></script>
    <script>
        // 검색 폼 초기화
        function resetSearch() {
            document.getElementById('searchForm').reset();
            window.location.href = '${pageContext.request.contextPath}/inventory/supplier';
        }

        // 전체 선택/해제
        function toggleSelectAll() {
            const selectAll = document.getElementById('selectAll');
            const checkboxes = document.querySelectorAll('.supplier-checkbox');
            
            checkboxes.forEach(checkbox => {
                checkbox.checked = selectAll.checked;
            });
            
            updateSelectedCount();
        }

        // 선택된 항목 수 업데이트
        function updateSelectedCount() {
            const checkboxes = document.querySelectorAll('.supplier-checkbox:checked');
            document.getElementById('selectedCount').textContent = checkboxes.length;
        }

        // 체크박스 변경 이벤트
        document.addEventListener('DOMContentLoaded', function() {
            const checkboxes = document.querySelectorAll('.supplier-checkbox');
            checkboxes.forEach(checkbox => {
                checkbox.addEventListener('change', updateSelectedCount);
            });
        });

        // 공급업체 삭제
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
                        location.reload();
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

        // 일괄 활성화
        function bulkActivate() {
            const selectedIds = getSelectedIds();
            if (selectedIds.length === 0) {
                alert('활성화할 공급업체를 선택해주세요.');
                return;
            }
            
            if (confirm(`선택된 ${selectedIds.length}개 공급업체를 활성화하시겠습니까?`)) {
                bulkAction('activate', selectedIds);
            }
        }

        // 일괄 비활성화
        function bulkDeactivate() {
            const selectedIds = getSelectedIds();
            if (selectedIds.length === 0) {
                alert('비활성화할 공급업체를 선택해주세요.');
                return;
            }
            
            if (confirm(`선택된 ${selectedIds.length}개 공급업체를 비활성화하시겠습니까?`)) {
                bulkAction('deactivate', selectedIds);
            }
        }

        // 일괄 삭제
        function bulkDelete() {
            const selectedIds = getSelectedIds();
            if (selectedIds.length === 0) {
                alert('삭제할 공급업체를 선택해주세요.');
                return;
            }
            
            if (confirm(`선택된 ${selectedIds.length}개 공급업체를 삭제하시겠습니까?\n\n삭제된 공급업체는 복구할 수 없습니다.`)) {
                bulkAction('delete', selectedIds);
            }
        }

        // 선택된 ID 목록 가져오기
        function getSelectedIds() {
            const checkboxes = document.querySelectorAll('.supplier-checkbox:checked');
            return Array.from(checkboxes).map(cb => cb.value);
        }

        // 일괄 작업 실행
        function bulkAction(action, ids) {
            const formData = new FormData();
            formData.append('action', action);
            ids.forEach(id => formData.append('ids', id));

            fetch('${pageContext.request.contextPath}/inventory/supplier', {
                method: 'POST',
                body: formData
            })
            .then(response => response.text())
            .then(data => {
                if (data.includes('success')) {
                    alert(`일괄 ${action === 'activate' ? '활성화' : action === 'deactivate' ? '비활성화' : '삭제'}가 완료되었습니다.`);
                    location.reload();
                } else {
                    alert(`일괄 ${action === 'activate' ? '활성화' : action === 'deactivate' ? '비활성화' : '삭제'}에 실패했습니다.`);
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert(`일괄 ${action === 'activate' ? '활성화' : action === 'deactivate' ? '비활성화' : '삭제'} 중 오류가 발생했습니다.`);
            });
        }

        // 공급업체 내보내기
        function exportSuppliers() {
            const searchParams = new URLSearchParams(window.location.search);
            searchParams.append('action', 'export');
            
            window.open('${pageContext.request.contextPath}/inventory/supplier?' + searchParams.toString(), '_blank');
        }
    </script>
</body>
</html> 