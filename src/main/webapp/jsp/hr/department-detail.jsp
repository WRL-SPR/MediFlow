<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ include file="/jsp/common/header.jsp" %>

<%
// 모델 데이터 가져오기
com.mediflow.model.Department department = (com.mediflow.model.Department) request.getAttribute("department");
Integer employeeCount = (Integer) request.getAttribute("employeeCount");
String errorMessage = (String) request.getAttribute("errorMessage");

// 기본값 설정
if (employeeCount == null) {
    employeeCount = 0;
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
            <i class="fas fa-building me-2"></i>부서 상세 정보
        </h2>
        <nav aria-label="breadcrumb">
            <ol class="breadcrumb mb-0">
                <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/dashboard">대시보드</a></li>
                <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/hr/department">부서 관리</a></li>
                <li class="breadcrumb-item active">부서 상세</li>
            </ol>
        </nav>
    </div>
    <div>
        <!-- 수정 - ADMIN, MANAGER만 가능 -->
        <c:choose>
            <c:when test="${sessionScope.user.role == 'ADMIN' || sessionScope.user.role == 'MANAGER'}">
                <a class="btn btn-outline-warning btn-sm me-2" 
                   href="${pageContext.request.contextPath}/hr/department?action=edit&id=${department.departmentId}">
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
        <a class="btn btn-outline-secondary btn-sm" href="${pageContext.request.contextPath}/hr/department">
            <i class="fas fa-arrow-left me-1"></i>목록으로
        </a>
    </div>
</div>

<!-- 부서 상세 정보 -->
<div class="row">
    <div class="col-lg-8">
        <div class="card">
            <div class="card-header">
                <h5 class="mb-0">
                    <i class="fas fa-info-circle me-2"></i>부서 정보
                </h5>
            </div>
            <div class="card-body">
                <div class="row">
                    <div class="col-md-6">
                        <table class="table table-borderless">
                            <tr>
                                <th class="text-muted" style="width: 120px;">부서 코드:</th>
                                <td>
                                    <code class="text-primary fs-5">${department.deptCode}</code>
                                </td>
                            </tr>
                            <tr>
                                <th class="text-muted">부서명:</th>
                                <td>
                                    <strong class="fs-5">${department.deptName}</strong>
                                </td>
                            </tr>
                            <tr>
                                <th class="text-muted">부서 유형:</th>
                                <td>
                                    <span class="badge bg-info fs-6">${department.deptType}</span>
                                </td>
                            </tr>
                        </table>
                    </div>
                    <div class="col-md-6">
                        <table class="table table-borderless">
                            <tr>
                                <th class="text-muted" style="width: 120px;">예산:</th>
                                <td>
                                    <c:if test="${not empty department.budget}">
                                        <span class="fs-5 text-success">
                                            <fmt:formatNumber value="${department.budget}" pattern="#,###" />만원
                                        </span>
                                    </c:if>
                                    <c:if test="${empty department.budget}">
                                        <span class="text-muted">-</span>
                                    </c:if>
                                </td>
                            </tr>
                            <tr>
                                <th class="text-muted">상태:</th>
                                <td>
                                    <c:choose>
                                        <c:when test="${department.active}">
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
                                    <fmt:formatDate value="${department.createdDate}" pattern="yyyy년 MM월 dd일"/>
                                </td>
                            </tr>
                        </table>
                    </div>
                </div>
                
                <c:if test="${not empty department.description}">
                    <hr>
                    <div>
                        <h6 class="text-muted mb-2">설명</h6>
                        <p class="mb-0">${department.description}</p>
                    </div>
                </c:if>
            </div>
        </div>
    </div>
    
    <div class="col-lg-4">
        <!-- 통계 카드 -->
        <div class="card mb-3">
            <div class="card-body text-center">
                <i class="fas fa-users fa-3x text-primary mb-3"></i>
                <h3 class="text-primary">${employeeCount}</h3>
                <p class="text-muted mb-0">소속 직원 수</p>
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
                    <a href="${pageContext.request.contextPath}/hr/employee?departmentId=${department.departmentId}" 
                       class="btn btn-outline-primary btn-sm">
                        <i class="fas fa-users me-1"></i>소속 직원 보기
                    </a>
                    <c:if test="${sessionScope.user.role == 'ADMIN' || sessionScope.user.role == 'MANAGER'}">
                        <a href="${pageContext.request.contextPath}/hr/employee?action=add&departmentId=${department.departmentId}" 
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
                    <a href="${pageContext.request.contextPath}/hr/department?action=edit&id=${department.departmentId}" 
                       class="btn btn-warning me-2">
                        <i class="fas fa-edit me-1"></i>수정
                    </a>
                </c:if>
                <c:if test="${sessionScope.user.role == 'ADMIN'}">
                    <button type="button" class="btn btn-danger me-2" onclick="deleteDepartment()">
                        <i class="fas fa-trash me-1"></i>삭제
                    </button>
                </c:if>
                <a href="${pageContext.request.contextPath}/hr/department" class="btn btn-secondary">
                    <i class="fas fa-list me-1"></i>목록으로
                </a>
            </div>
        </div>
    </div>
</div>

<script>
// 부서 삭제
function deleteDepartment() {
    if (!confirm(`'${department.deptName}' 부서를 삭제하시겠습니까?\n\n※ 주의: 해당 부서에 소속된 직원이 있으면 삭제할 수 없습니다.`)) {
        return;
    }
    
    fetch(`/MediFlow/hr/department?action=delete&id=${department.departmentId}`)
        .then(response => response.json())
        .then(data => {
            if (data.success) {
                alert('부서가 성공적으로 삭제되었습니다.');
                window.location.href = '/MediFlow/hr/department';
            } else {
                alert('부서 삭제에 실패했습니다: ' + data.message);
            }
        })
        .catch(error => {
            console.error('부서 삭제 실패:', error);
            alert('부서 삭제에 실패했습니다.');
        });
}

// 관리자/매니저 전용 기능 메시지 표시
function showManagerOnlyMessage(action) {
    let message = '';
    switch(action) {
        case '수정':
            message = '부서 정보 수정은 관리자 또는 매니저 권한이 필요합니다.';
            break;
        default:
            message = '이 기능은 관리자 또는 매니저 권한이 필요합니다.';
    }
    alert(message);
}
</script>

<%@ include file="/jsp/common/footer.jsp" %>
