<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ include file="/jsp/common/header.jsp" %>

<%
// 모델 데이터 가져오기
com.mediflow.model.Position position = (com.mediflow.model.Position) request.getAttribute("position");
Boolean isInUse = (Boolean) request.getAttribute("isInUse");
String errorMessage = (String) request.getAttribute("errorMessage");

// 기본값 설정
if (isInUse == null) {
    isInUse = false;
}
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
            <i class="fas fa-user-tie me-2"></i>직급 상세 정보
        </h2>
        <nav aria-label="breadcrumb">
            <ol class="breadcrumb mb-0">
                <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/dashboard">대시보드</a></li>
                <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/hr/position">직급 관리</a></li>
                <li class="breadcrumb-item active">직급 상세</li>
            </ol>
        </nav>
    </div>
    <div>
        <!-- 수정 - ADMIN, MANAGER만 가능 -->
        <c:choose>
            <c:when test="${sessionScope.user.role == 'ADMIN' || sessionScope.user.role == 'MANAGER'}">
                <a class="btn btn-outline-warning btn-sm me-2" 
                   href="${pageContext.request.contextPath}/hr/position?action=edit&id=${position.positionId}">
                    <i class="fas fa-edit me-1"></i>수정
                </a>
            </c:when>
            <c:otherwise>
                <button type="button" class="btn btn-outline-secondary btn-sm me-2"
                        onclick="showManagerOnlyMessage('수정')"
                        title="수정 (관리자/매니저만 가능)">
                    <i class="fas fa-edit me-1"></i>수정
                </button>
            </c:otherwise>
        </c:choose>
        <a class="btn btn-outline-secondary btn-sm" href="${pageContext.request.contextPath}/hr/position">
            <i class="fas fa-arrow-left me-1"></i>목록으로
        </a>
    </div>
</div>

<!-- 직급 상세 정보 -->
<div class="row">
    <div class="col-lg-8">
        <div class="card">
            <div class="card-header">
                <h5 class="mb-0">
                    <i class="fas fa-info-circle me-2"></i>직급 정보
                </h5>
            </div>
            <div class="card-body">
                <div class="row">
                    <div class="col-md-6">
                        <table class="table table-borderless">
                            <tr>
                                <th class="text-muted" style="width: 120px;">직급명:</th>
                                <td>
                                    <strong class="fs-5">${position.positionName}</strong>
                                </td>
                            </tr>
                            <tr>
                                <th class="text-muted">직급 레벨:</th>
                                <td>
                                    <span class="badge bg-primary fs-6">${position.positionLevel}</span>
                                </td>
                            </tr>
                            <tr>
                                <th class="text-muted">권한 레벨:</th>
                                <td>
                                    <span class="badge bg-info fs-6">${position.authorityLevel}</span>
                                </td>
                            </tr>
                        </table>
                    </div>
                    <div class="col-md-6">
                        <table class="table table-borderless">
                            <tr>
                                <th class="text-muted" style="width: 120px;">기본급 범위:</th>
                                <td>
                                    <c:if test="${not empty position.baseSalaryMin && not empty position.baseSalaryMax}">
                                        <span class="fs-5 text-success">
                                            <fmt:formatNumber value="${position.baseSalaryMin}" pattern="#,###" /> ~ 
                                            <fmt:formatNumber value="${position.baseSalaryMax}" pattern="#,###" />만원
                                        </span>
                                    </c:if>
                                    <c:if test="${empty position.baseSalaryMin || empty position.baseSalaryMax}">
                                        <span class="text-muted">-</span>
                                    </c:if>
                                </td>
                            </tr>
                            <tr>
                                <th class="text-muted">상태:</th>
                                <td>
                                    <c:choose>
                                        <c:when test="${position.active}">
                                            <span class="badge bg-success fs-6">활성</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge bg-secondary fs-6">비활성</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                            </tr>
                            <tr>
                                <th class="text-muted">등록일:</th>
                                <td>
                                    <fmt:formatDate value="${position.createdDate}" pattern="yyyy년 MM월 dd일"/>
                                </td>
                            </tr>
                        </table>
                    </div>
                </div>
                
                <c:if test="${not empty position.description}">
                    <hr>
                    <div>
                        <h6 class="text-muted mb-2">설명</h6>
                        <p class="mb-0">${position.description}</p>
                    </div>
                </c:if>
            </div>
        </div>
    </div>
    
    <div class="col-lg-4">
        <!-- 사용 상태 카드 -->
        <div class="card mb-3">
            <div class="card-body text-center">
                <c:choose>
                    <c:when test="${isInUse}">
                        <i class="fas fa-users fa-3x text-warning mb-3"></i>
                        <h5 class="text-warning">사용 중</h5>
                        <p class="text-muted mb-0">해당 직급에 소속된 직원이 있습니다.</p>
                    </c:when>
                    <c:otherwise>
                        <i class="fas fa-user-slash fa-3x text-muted mb-3"></i>
                        <h5 class="text-muted">미사용</h5>
                        <p class="text-muted mb-0">해당 직급에 소속된 직원이 없습니다.</p>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
        
        <!-- 빠른 액션 -->
        <div class="card">
            <div class="card-header">
                <h6 class="mb-0">
                    <i class="fas fa-bolt me-2"></i>빠른 액션
                </h6>
            </div>
            <div class="card-body">
                <div class="d-grid gap-2">
                    <a href="${pageContext.request.contextPath}/hr/employee?positionId=${position.positionId}" 
                       class="btn btn-outline-primary btn-sm">
                        <i class="fas fa-users me-1"></i>소속 직원 보기
                    </a>
                    <c:if test="${sessionScope.user.role == 'ADMIN' || sessionScope.user.role == 'MANAGER'}">
                        <a href="${pageContext.request.contextPath}/hr/employee?action=add&positionId=${position.positionId}" 
                           class="btn btn-outline-success btn-sm">
                            <i class="fas fa-user-plus me-1"></i>직원 추가
                        </a>
                    </c:if>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- 하단 액션 버튼 -->
<div class="row mt-4">
    <div class="col-12">
        <div class="card">
            <div class="card-body text-center">
                <c:if test="${sessionScope.user.role == 'ADMIN' || sessionScope.user.role == 'MANAGER'}">
                    <a href="${pageContext.request.contextPath}/hr/position?action=edit&id=${position.positionId}" 
                       class="btn btn-warning me-2">
                        <i class="fas fa-edit me-1"></i>수정
                    </a>
                </c:if>
                <c:if test="${sessionScope.user.role == 'ADMIN'}">
                    <button type="button" class="btn btn-danger me-2" onclick="deletePosition()">
                        <i class="fas fa-trash me-1"></i>삭제
                    </button>
                </c:if>
                <a href="${pageContext.request.contextPath}/hr/position" class="btn btn-secondary">
                    <i class="fas fa-list me-1"></i>목록으로
                </a>
            </div>
        </div>
    </div>
</div>

<script>
// 직급 삭제
function deletePosition() {
    if (!confirm(`'${position.positionName}' 직급을 삭제하시겠습니까?\n\n※ 주의: 해당 직급에 소속된 직원이 있으면 삭제할 수 없습니다.`)) {
        return;
    }
    
    fetch(`/MediFlow/hr/position?action=delete&id=${position.positionId}`)
        .then(response => response.json())
        .then(data => {
            if (data.success) {
                alert('직급이 성공적으로 삭제되었습니다.');
                window.location.href = '/MediFlow/hr/position';
            } else {
                alert('직급 삭제에 실패했습니다: ' + data.message);
            }
        })
        .catch(error => {
            console.error('직급 삭제 실패:', error);
            alert('직급 삭제에 실패했습니다.');
        });
}

// 관리자/매니저 전용 기능 메시지 표시
function showManagerOnlyMessage(action) {
    let message = '';
    switch(action) {
        case '수정':
            message = '직급 정보 수정은 관리자 또는 매니저 권한이 필요합니다.';
            break;
        default:
            message = '이 기능은 관리자 또는 매니저 권한이 필요합니다.';
    }
    alert(message);
}
</script>

<%@ include file="/jsp/common/footer.jsp" %>
