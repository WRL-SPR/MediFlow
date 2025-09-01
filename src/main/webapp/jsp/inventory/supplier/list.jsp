<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<%@ include file="../../common/header.jsp" %>

<div class="container">
    <h2>공급업체 목록</h2>
    <a href="${pageContext.request.contextPath}/supplier?action=form" class="btn">새 공급업체 등록</a>
    
    <!-- 통계 정보 -->
    <div style="background-color: #f0f0f0; padding: 10px; margin: 10px 0; border-radius: 5px;">
        <strong>통계 정보:</strong><br>
        전체 공급업체: ${totalCount}<br>
        활성 공급업체: ${activeCount}<br>
        선호 공급업체: ${preferredCount}<br>
        총 주문 수: ${orderCount}
    </div>
    
    <!-- 디버깅 정보 -->
    <div style="background-color: #fff3cd; padding: 10px; margin: 10px 0; border-radius: 5px; border: 1px solid #ffeaa7;">
        <strong>디버깅 정보:</strong><br>
        supplierList 객체: ${supplierList != null ? "존재함" : "null"}<br>
        supplierList 크기: ${supplierList != null ? supplierList.size() : "N/A"}<br>
        요청 URI: ${pageContext.request.requestURI}<br>
        컨텍스트 경로: ${pageContext.request.contextPath}
    </div>
    
    <!-- 검색 및 필터 -->
    <div style="margin: 20px 0;">
        <form id="searchForm" method="get" style="display: flex; gap: 10px; align-items: end;">
            <div>
                <label for="searchTerm">검색어:</label>
                <input type="text" id="searchTerm" name="searchTerm" 
                       value="${param.searchTerm}" placeholder="공급업체명, 코드, 연락처 검색">
            </div>
            <div>
                <label for="supplierType">공급업체 유형:</label>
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
            <div>
                <label for="creditRating">신용등급:</label>
                <select id="creditRating" name="creditRating">
                    <option value="">전체 등급</option>
                    <option value="A" ${param.creditRating == 'A' ? 'selected' : ''}>A (우수)</option>
                    <option value="B" ${param.creditRating == 'B' ? 'selected' : ''}>B (양호)</option>
                    <option value="C" ${param.creditRating == 'C' ? 'selected' : ''}>C (보통)</option>
                    <option value="D" ${param.creditRating == 'D' ? 'selected' : ''}>D (주의)</option>
                    <option value="E" ${param.creditRating == 'E' ? 'selected' : ''}>E (위험)</option>
                </select>
            </div>
            <div>
                <label for="status">상태:</label>
                <select id="status" name="status">
                    <option value="">전체 상태</option>
                    <option value="active" ${param.status == 'active' ? 'selected' : ''}>활성</option>
                    <option value="inactive" ${param.status == 'inactive' ? 'selected' : ''}>비활성</option>
                </select>
            </div>
            <div>
                <button type="submit" class="btn">검색</button>
                <button type="button" class="btn" onclick="resetSearch()">초기화</button>
            </div>
        </form>
    </div>
    
    <!-- 일괄 작업 버튼 -->
    <div style="margin: 20px 0;">
        <button type="button" class="btn" onclick="bulkActivate()">일괄 활성화</button>
        <button type="button" class="btn" onclick="bulkDeactivate()">일괄 비활성화</button>
        <button type="button" class="btn" onclick="bulkDelete()">일괄 삭제</button>
        <button type="button" class="btn" onclick="exportSuppliers()">내보내기</button>
    </div>
    
    <!-- 공급업체 목록 테이블 -->
    <table>
        <thead>
            <tr>
                <th><input type="checkbox" id="selectAll" onchange="toggleSelectAll()"></th>
                <th>공급업체 코드</th>
                <th>공급업체명</th>
                <th>업종 분류</th>
                <th>담당자</th>
                <th>연락처</th>
                <th>신용등급</th>
                <th>상태</th>
                <th>등록일</th>
                <th>작업</th>
            </tr>
        </thead>
        <tbody>
            <c:choose>
                <c:when test="${empty supplierList}">
                    <tr>
                        <td colspan="10" style="text-align: center; padding: 20px;">
                            등록된 공급업체가 없습니다.
                        </td>
                    </tr>
                </c:when>
                <c:otherwise>
                    <c:forEach var="supplier" items="${supplierList}" varStatus="status">
                        <tr>
                            <td>
                                <input type="checkbox" class="supplier-checkbox" value="${supplier.supplierId}">
                            </td>
                            <td>${supplier.supplierCode}</td>
                            <td>
                                ${supplier.supplierName}
                                <c:if test="${supplier.isPreferred}">
                                    <span style="color: #ff9800;">⭐</span>
                                </c:if>
                            </td>
                            <td>${supplier.supplierType}</td>
                            <td>${supplier.contactPerson}</td>
                            <td>${supplier.phone}</td>
                            <td>
                                <c:choose>
                                    <c:when test="${supplier.creditRating == 'A'}">
                                        <span style="padding: 2px 6px; border-radius: 3px; background-color: #4caf50; color: white; font-size: 12px;">${supplier.creditRating}</span>
                                    </c:when>
                                    <c:when test="${supplier.creditRating == 'B'}">
                                        <span style="padding: 2px 6px; border-radius: 3px; background-color: #2196f3; color: white; font-size: 12px;">${supplier.creditRating}</span>
                                    </c:when>
                                    <c:when test="${supplier.creditRating == 'C'}">
                                        <span style="padding: 2px 6px; border-radius: 3px; background-color: #ff9800; color: white; font-size: 12px;">${supplier.creditRating}</span>
                                    </c:when>
                                    <c:when test="${supplier.creditRating == 'D'}">
                                        <span style="padding: 2px 6px; border-radius: 3px; background-color: #f44336; color: white; font-size: 12px;">${supplier.creditRating}</span>
                                    </c:when>
                                    <c:otherwise>
                                        <span style="padding: 2px 6px; border-radius: 3px; background-color: #9e9e9e; color: white; font-size: 12px;">${supplier.creditRating}</span>
                                    </c:otherwise>
                                </c:choose>
                            </td>
                            <td>
                                <c:choose>
                                    <c:when test="${supplier.isActive}">
                                        <span style="padding: 2px 6px; border-radius: 3px; background-color: #4caf50; color: white; font-size: 12px;">활성</span>
                                    </c:when>
                                    <c:otherwise>
                                        <span style="padding: 2px 6px; border-radius: 3px; background-color: #f44336; color: white; font-size: 12px;">비활성</span>
                                    </c:otherwise>
                                </c:choose>
                            </td>
                            <td>
                                <c:if test="${supplier.createdDate != null}">
                                    <fmt:formatDate value="${supplier.createdDate}" pattern="yyyy-MM-dd"/>
                                </c:if>
                                <c:if test="${supplier.createdDate == null}">
                                    -
                                </c:if>
                            </td>
                            <td>
                                <a href="${pageContext.request.contextPath}/supplier?action=view&id=${supplier.supplierId}" class="btn">보기</a>
                                <a href="${pageContext.request.contextPath}/supplier?action=form&id=${supplier.supplierId}" class="btn">수정</a>
                                <button type="button" class="btn" onclick="deleteSupplier(${supplier.supplierId})">삭제</button>
                            </td>
                        </tr>
                    </c:forEach>
                </c:otherwise>
            </c:choose>
        </tbody>
    </table>
    
    <!-- 페이지네이션 -->
    <c:if test="${totalPages > 1}">
        <div style="margin: 20px 0; text-align: center;">
            <c:if test="${currentPage > 1}">
                <a href="?page=${currentPage - 1}&searchTerm=${param.searchTerm}&supplierType=${param.supplierType}&creditRating=${param.creditRating}&status=${param.status}" class="btn">← 이전</a>
            </c:if>
            
            <c:forEach var="pageNum" begin="1" end="${totalPages}">
                <c:choose>
                    <c:when test="${pageNum == currentPage}">
                        <span class="btn" style="background-color: #666;">${pageNum}</span>
                    </c:when>
                    <c:otherwise>
                        <a href="?page=${pageNum}&searchTerm=${param.searchTerm}&supplierType=${param.supplierType}&creditRating=${param.creditRating}&status=${param.status}" class="btn">${pageNum}</a>
                    </c:otherwise>
                </c:choose>
            </c:forEach>
            
            <c:if test="${currentPage < totalPages}">
                <a href="?page=${currentPage + 1}&searchTerm=${param.searchTerm}&supplierType=${param.supplierType}&creditRating=${param.creditRating}&status=${param.status}" class="btn">다음 →</a>
            </c:if>
        </div>
    </c:if>
</div>

<%@ include file="../../common/footer.jsp" %>

<script>
    // 검색 폼 초기화
    function resetSearch() {
        document.getElementById('searchForm').reset();
        window.location.href = '${pageContext.request.contextPath}/supplier';
    }

    // 전체 선택/해제
    function toggleSelectAll() {
        const selectAll = document.getElementById('selectAll');
        const checkboxes = document.querySelectorAll('.supplier-checkbox');
        
        checkboxes.forEach(checkbox => {
            checkbox.checked = selectAll.checked;
        });
    }

    // 공급업체 삭제
    function deleteSupplier(supplierId) {
        if (confirm('정말로 이 공급업체를 삭제하시겠습니까?\n\n삭제된 공급업체는 복구할 수 없습니다.')) {
            // 삭제 요청
            fetch('${pageContext.request.contextPath}/supplier', {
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

        fetch('${pageContext.request.contextPath}/supplier', {
            method: 'POST',
            body: formData
        })
        .then(response => response.text())
        .then(data => {
            if (data.includes('success')) {
                let actionText = '';
                if (action === 'activate') {
                    actionText = '활성화';
                } else if (action === 'deactivate') {
                    actionText = '비활성화';
                } else if (action === 'delete') {
                    actionText = '삭제';
                }
                alert(`일괄 ${actionText}가 완료되었습니다.`);
                location.reload();
            } else {
                let actionText = '';
                if (action === 'activate') {
                    actionText = '활성화';
                } else if (action === 'deactivate') {
                    actionText = '비활성화';
                } else if (action === 'delete') {
                    actionText = '삭제';
                }
                alert(`일괄 ${actionText}에 실패했습니다.`);
            }
        })
        .catch(error => {
            console.error('Error:', error);
            let actionText = '';
            if (action === 'activate') {
                actionText = '활성화';
            } else if (action === 'deactivate') {
                actionText = '비활성화';
            } else if (action === 'delete') {
                actionText = '삭제';
            }
            alert(`일괄 ${actionText} 중 오류가 발생했습니다.`);
        });
    }

    // 공급업체 내보내기
    function exportSuppliers() {
        const searchParams = new URLSearchParams(window.location.search);
        searchParams.append('action', 'export');
        
        window.open('${pageContext.request.contextPath}/supplier?' + searchParams.toString(), '_blank');
    }
</script> 