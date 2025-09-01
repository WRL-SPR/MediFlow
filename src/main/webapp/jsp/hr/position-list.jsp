<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ include file="/jsp/common/header.jsp" %>

<%
// 모델 데이터 가져오기
@SuppressWarnings("unchecked")
java.util.List<com.mediflow.model.Position> positionList = 
    (java.util.List<com.mediflow.model.Position>) request.getAttribute("positionList");
@SuppressWarnings("unchecked")
java.util.List<java.util.Map<String, Object>> positionStats = 
    (java.util.List<java.util.Map<String, Object>>) request.getAttribute("positionStats");
String searchKeyword = (String) request.getAttribute("searchKeyword");
String searchType = (String) request.getAttribute("searchType");
String errorMessage = (String) request.getAttribute("errorMessage");
%>

<!-- 에러 메시지 -->
<c:if test="${not empty errorMessage}">
<div class="alert alert-danger alert-dismissible fade show" role="alert">
    <i class="fas fa-exclamation-triangle me-2"></i>${errorMessage}
    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
</div>
</c:if>

<!-- 페이지 헤더 -->
<div class="d-flex justify-content-between align-items-center mb-4">
    <div>
        <h2 class="mb-1">
            <i class="fas fa-user-tie me-2"></i>직급 관리
        </h2>
        <nav aria-label="breadcrumb">
            <ol class="breadcrumb mb-0">
                <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/dashboard">대시보드</a></li>
                <li class="breadcrumb-item active">직급 관리</li>
            </ol>
        </nav>
    </div>
    <div>
        <!-- 신규 등록 - ADMIN, MANAGER만 가능 -->
        <c:choose>
            <c:when test="${sessionScope.user.role == 'ADMIN' || sessionScope.user.role == 'MANAGER'}">
                <a class="btn btn-primary btn-sm me-2"
                   href="${pageContext.request.contextPath}/hr/position?action=add">
                    <i class="fas fa-plus me-1"></i>신규 등록
                </a>
            </c:when>
            <c:otherwise>
                <button type="button" class="btn btn-secondary btn-sm me-2"
                        onclick="showPermissionMessage('신규 등록')"
                        title="신규 등록 (관리자/매니저만 가능)">
                    <i class="fas fa-plus me-1"></i>신규 등록
                </button>
            </c:otherwise>
        </c:choose>
        <a class="btn btn-outline-secondary btn-sm" href="${pageContext.request.contextPath}/dashboard">
            <i class="fas fa-arrow-left me-1"></i>돌아가기
        </a>
    </div>
</div>

<!-- 통계 카드 -->
<div class="row mb-4">
    <div class="col-md-3">
        <div class="card bg-primary text-white">
            <div class="card-body text-center">
                <div class="mb-3">
                    <i class="fas fa-user-tie fa-3x"></i>
                </div>
                <h6 class="card-title">총 직급 수</h6>
                <h3 class="mb-0"><%= positionList != null ? positionList.size() : 0 %></h3>
            </div>
        </div>
    </div>
    <div class="col-md-3">
        <div class="card bg-success text-white">
            <div class="card-body text-center">
                <div class="mb-3">
                    <i class="fas fa-check-circle fa-3x"></i>
                </div>
                <h6 class="card-title">활성 직급</h6>
                <h3 class="mb-0">
                    <%= positionList != null ? 
                        positionList.stream().filter(p -> p.isActive()).count() : 0 %>
                </h3>
            </div>
        </div>
    </div>
    <div class="col-md-3">
        <div class="card bg-info text-white">
            <div class="card-body text-center">
                <div class="mb-3">
                    <i class="fas fa-users fa-3x"></i>
                </div>
                <h6 class="card-title">총 직원 수</h6>
                <h3 class="mb-0">
                    <%= positionStats != null ? 
                        positionStats.stream()
                            .mapToInt(stat -> {
                                Object value = stat.get("activeemployees");
                                return value instanceof Number ? ((Number) value).intValue() : 0;
                            })
                            .sum() : 0 %>
                </h3>
            </div>
        </div>
    </div>
    <div class="col-md-3">
        <div class="card bg-warning text-white">
            <div class="card-body text-center">
                <div class="mb-3">
                    <i class="fas fa-money-bill-wave fa-3x"></i>
                </div>
                <h6 class="card-title">평균 급여</h6>
                <h3 class="mb-0">
                    <fmt:formatNumber 
                        value="<%= positionList != null ? 
                            positionList.stream()
                                .filter(p -> p.getBaseSalaryMin() != null)
                                .mapToDouble(p -> p.getBaseSalaryMin().doubleValue())
                                .average().orElse(0.0) : 0.0 %>" 
                        pattern="#,###" />만원
                </h3>
            </div>
        </div>
    </div>
</div>

<!-- 검색 및 필터 -->
<div class="card mb-4">
    <div class="card-body">
        <form method="get" action="${pageContext.request.contextPath}/hr/position" class="row g-3">
            <input type="hidden" name="action" value="list">
            <div class="col-md-3">
                <label for="searchType" class="form-label">검색 유형</label>
                <select class="form-select" id="searchType" name="searchType">
                    <option value="">전체</option>
                    <option value="positionName" <%= "positionName".equals(searchType) ? "selected" : "" %>>직급명</option>
                    <option value="positionLevel" <%= "positionLevel".equals(searchType) ? "selected" : "" %>>직급레벨</option>
                </select>
            </div>
            <div class="col-md-6">
                <label for="searchKeyword" class="form-label">검색어</label>
                <input type="text" class="form-control" id="searchKeyword" name="searchKeyword" 
                       value="<%= searchKeyword != null ? searchKeyword : "" %>" 
                       placeholder="검색어를 입력하세요">
            </div>
            <div class="col-md-3">
                <label class="form-label">&nbsp;</label>
                <div class="d-grid">
                    <button type="submit" class="btn btn-primary">
                        <i class="fas fa-search me-1"></i>검색
                    </button>
                </div>
            </div>
        </form>
    </div>
</div>

<!-- 직급 목록 -->
<div class="card">
    <div class="card-header">
        <h5 class="mb-0">
            <i class="fas fa-list me-2"></i>직급 목록
            <span class="badge bg-secondary ms-2">
                총 <%= positionList != null ? positionList.size() : 0 %>개
            </span>
        </h5>
    </div>
    <div class="card-body">
        <c:choose>
            <c:when test="${empty positionList}">
                <div class="text-center py-5">
                    <i class="fas fa-user-tie fa-3x text-muted mb-3"></i>
                    <h5 class="text-muted">등록된 직급이 없습니다.</h5>
                    <p class="text-muted">새로운 직급을 등록해보세요.</p>
                </div>
            </c:when>
            <c:otherwise>
                <div class="table-responsive">
                    <table class="table table-hover">
                                                 <thead class="table-light">
                             <tr>
                                 <th class="text-center">직급명</th>
                                 <th class="text-center">직급레벨</th>
                                 <th class="text-center">기본급 범위</th>
                                 <th class="text-center">직원수</th>
                                 <th class="text-center">권한레벨</th>
                                 <th class="text-center">상태</th>
                                 <th class="text-center">등록일</th>
                                 <th class="text-center">작업</th>
                             </tr>
                         </thead>
                        <tbody>
                                                         <c:forEach var="pos" items="${positionList}">
                                 <tr>
                                     <td class="text-center">
                                         <strong>${pos.positionName}</strong>
                                     </td>
                                     <td class="text-center">
                                         <span class="badge bg-primary">
                                             <c:choose>
                                                 <c:when test="${pos.positionName == '인턴'}">1</c:when>
                                                 <c:when test="${pos.positionName == '사원'}">2</c:when>
                                                 <c:when test="${pos.positionName == '주임'}">3</c:when>
                                                 <c:when test="${pos.positionName == '대리'}">4</c:when>
                                                 <c:when test="${pos.positionName == '과장'}">5</c:when>
                                                 <c:when test="${pos.positionName == '부장'}">6</c:when>
                                                 <c:when test="${pos.positionName == '이사'}">7</c:when>
                                                 <c:otherwise>${pos.positionLevel}</c:otherwise>
                                             </c:choose>
                                         </span>
                                     </td>
                                     <td class="text-center">
                                         <c:if test="${not empty pos.baseSalaryMin && not empty pos.baseSalaryMax}">
                                             <fmt:formatNumber value="${pos.baseSalaryMin}" pattern="#,###" /> ~ 
                                             <fmt:formatNumber value="${pos.baseSalaryMax}" pattern="#,###" />만원
                                         </c:if>
                                         <c:if test="${empty pos.baseSalaryMin || empty pos.baseSalaryMax}">
                                             <span class="text-muted">-</span>
                                         </c:if>
                                     </td>
                                     <td class="text-center">
                                         <c:set var="employeeCount" value="0"/>
                                         <c:forEach var="stat" items="${positionStats}">
                                             <c:if test="${stat.positionname == pos.positionName}">
                                                 <c:set var="employeeCount" value="${stat.activeemployees}"/>
                                             </c:if>
                                         </c:forEach>
                                         <span class="badge bg-secondary">${employeeCount}명</span>
                                     </td>
                                     <td class="text-center">
                                         <span class="badge bg-info">${pos.authorityLevel}</span>
                                     </td>
                                     <td class="text-center">
                                         <c:choose>
                                             <c:when test="${pos.active}">
                                                 <span class="badge bg-success">활성</span>
                                             </c:when>
                                             <c:otherwise>
                                                 <span class="badge bg-secondary">비활성</span>
                                             </c:otherwise>
                                         </c:choose>
                                     </td>
                                     <td class="text-center">
                                         <fmt:formatDate value="${pos.createdDate}" pattern="yyyy-MM-dd"/>
                                     </td>
                                     <td class="text-center">
                                        <div class="btn-group btn-group-sm" role="group">
                                            <!-- 상세보기 - 모든 권한에서 가능 -->
                                            <a class="btn btn-outline-info"
                                               href="${pageContext.request.contextPath}/hr/position?action=view&id=${pos.positionId}"
                                               title="상세보기" data-bs-toggle="tooltip">
                                                <i class="fas fa-eye"></i>
                                            </a>
                                            
                                            <!-- 수정 - ADMIN, MANAGER만 가능 -->
                                            <c:choose>
                                                <c:when test="${sessionScope.user.role == 'ADMIN' || sessionScope.user.role == 'MANAGER'}">
                                                    <a class="btn btn-outline-success"
                                                       href="${pageContext.request.contextPath}/hr/position?action=edit&id=${pos.positionId}"
                                                       title="수정" data-bs-toggle="tooltip">
                                                        <i class="fas fa-edit"></i>
                                                    </a>
                                                </c:when>
                                                <c:otherwise>
                                                    <button type="button" class="btn btn-outline-secondary"
                                                            onclick="showPermissionMessage('수정')"
                                                            title="수정 (관리자/매니저만 가능)" data-bs-toggle="tooltip">
                                                        <i class="fas fa-edit"></i>
                                                    </button>
                                                </c:otherwise>
                                            </c:choose>
                                            
                                            <!-- 삭제 - ADMIN만 가능 -->
                                            <c:choose>
                                                <c:when test="${sessionScope.user.role == 'ADMIN'}">
                                                    <button type="button" class="btn btn-outline-danger"
                                                            onclick="deletePosition(${pos.positionId}, '${pos.positionName}')"
                                                            title="삭제" data-bs-toggle="tooltip">
                                                        <i class="fas fa-trash"></i>
                                                    </button>
                                                </c:when>
                                                <c:otherwise>
                                                    <button type="button" class="btn btn-outline-secondary"
                                                            onclick="showPermissionMessage('삭제')"
                                                            title="삭제 (관리자만 가능)" data-bs-toggle="tooltip">
                                                        <i class="fas fa-trash"></i>
                                                    </button>
                                                </c:otherwise>
                                            </c:choose>
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </c:otherwise>
        </c:choose>
    </div>
</div>

<script>
// 권한 부족 메시지 표시
function showPermissionMessage(action) {
    let message = '';
    switch(action) {
        case '신규 등록':
            message = '직급 신규 등록은 관리자 또는 매니저 권한이 필요합니다.';
            break;
        case '수정':
            message = '직급 정보 수정은 관리자 또는 매니저 권한이 필요합니다.';
            break;
        case '삭제':
            message = '직급 삭제는 관리자 권한이 필요합니다.';
            break;
        default:
            message = '이 기능을 사용하려면 적절한 권한이 필요합니다.';
    }
    alert(message);
}

// 직급 삭제
function deletePosition(positionId, positionName) {
    if (!confirm(`'${positionName}' 직급을 삭제하시겠습니까?\n\n※ 주의: 해당 직급에 소속된 직원이 있으면 삭제할 수 없습니다.`)) {
        return;
    }
    
    fetch(`/MediFlow/hr/position?action=delete&id=${positionId}`)
        .then(response => response.json())
        .then(data => {
            if (data.success) {
                alert('직급이 성공적으로 삭제되었습니다.');
                location.reload();
            } else {
                alert('직급 삭제에 실패했습니다: ' + data.message);
            }
        })
        .catch(error => {
            console.error('직급 삭제 실패:', error);
            alert('직급 삭제에 실패했습니다.');
        });
}

// 툴팁 초기화
document.addEventListener('DOMContentLoaded', function() {
    var tooltipTriggerList = [].slice.call(document.querySelectorAll('[data-bs-toggle="tooltip"]'));
    var tooltipList = tooltipTriggerList.map(function (tooltipTriggerEl) {
        return new bootstrap.Tooltip(tooltipTriggerEl);
    });
});
</script>

<%@ include file="/jsp/common/footer.jsp" %>
