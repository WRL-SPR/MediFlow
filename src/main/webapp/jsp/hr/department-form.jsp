<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ include file="/jsp/common/header.jsp" %>

<%
// 모델 데이터 가져오기
com.mediflow.model.Department department = (com.mediflow.model.Department) request.getAttribute("department");
Boolean isEdit = (Boolean) request.getAttribute("isEdit");
String errorMessage = (String) request.getAttribute("errorMessage");

// 기본값 설정
if (department == null) {
    department = new com.mediflow.model.Department();
}
if (isEdit == null) {
    isEdit = false;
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
            <i class="fas fa-building me-2"></i>
            <%= isEdit ? "부서 수정" : "부서 등록" %>
        </h2>
        <nav aria-label="breadcrumb">
            <ol class="breadcrumb mb-0">
                <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/dashboard">대시보드</a></li>
                <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/hr/department">부서 관리</a></li>
                <li class="breadcrumb-item active"><%= isEdit ? "부서 수정" : "부서 등록" %></li>
            </ol>
        </nav>
    </div>
    <div>
        <a class="btn btn-outline-secondary btn-sm" href="${pageContext.request.contextPath}/hr/department">
            <i class="fas fa-arrow-left me-1"></i>목록으로
        </a>
    </div>
</div>

<!-- 부서 등록/수정 폼 -->
<div class="row justify-content-center">
    <div class="col-lg-8">
        <div class="card">
            <div class="card-header">
                <h5 class="mb-0">
                    <i class="fas fa-edit me-2"></i>
                    <%= isEdit ? "부서 정보 수정" : "새 부서 등록" %>
                </h5>
            </div>
            <div class="card-body">
                <form id="departmentForm" method="post">
                    <input type="hidden" name="action" value="<%= isEdit ? "update" : "save" %>">
                    <c:if test="${isEdit}">
                        <input type="hidden" name="departmentId" value="${department.departmentId}">
                    </c:if>
                    
                    <div class="row">
                        <!-- 부서 코드 -->
                        <div class="col-md-6 mb-3">
                            <label for="deptCode" class="form-label">
                                부서 코드 <span class="text-danger">*</span>
                            </label>
                            <input type="text" class="form-control" id="deptCode" name="deptCode" 
                                   value="${department.deptCode}" 
                                   <%= isEdit ? "readonly" : "" %>
                                   placeholder="예: IT, HR, MED" required>
                            <div class="form-text">
                                <%= isEdit ? "부서 코드는 수정할 수 없습니다." : "부서를 식별하는 고유한 코드를 입력하세요." %>
                            </div>
                        </div>
                        
                        <!-- 부서명 -->
                        <div class="col-md-6 mb-3">
                            <label for="deptName" class="form-label">
                                부서명 <span class="text-danger">*</span>
                            </label>
                            <input type="text" class="form-control" id="deptName" name="deptName" 
                                   value="${department.deptName}" 
                                   placeholder="예: 정보기술팀, 인사팀, 의료팀" required>
                        </div>
                    </div>
                    
                    <div class="row">
                        <!-- 부서 유형 -->
                        <div class="col-md-6 mb-3">
                            <label for="deptType" class="form-label">부서 유형</label>
                            <select class="form-select" id="deptType" name="deptType">
                                <option value="">선택하세요</option>
                                <option value="의료" <%= "의료".equals(department.getDeptType()) ? "selected" : "" %>>의료</option>
                                <option value="간호" <%= "간호".equals(department.getDeptType()) ? "selected" : "" %>>간호</option>
                                <option value="행정" <%= "행정".equals(department.getDeptType()) ? "selected" : "" %>>행정</option>
                                <option value="기술" <%= "기술".equals(department.getDeptType()) ? "selected" : "" %>>기술</option>
                                <option value="보조" <%= "보조".equals(department.getDeptType()) ? "selected" : "" %>>보조</option>
                                <option value="기타" <%= "기타".equals(department.getDeptType()) ? "selected" : "" %>>기타</option>
                            </select>
                        </div>
                        
                        <!-- 예산 -->
                        <div class="col-md-6 mb-3">
                            <label for="budget" class="form-label">예산 (만원)</label>
                            <input type="number" class="form-control" id="budget" name="budget" 
                                   value="<c:if test='${not empty department.budget}'><fmt:formatNumber value='${department.budget}' pattern='#,##0'/></c:if>"
                                   placeholder="예: 10000" min="0" step="1000">
                            <div class="form-text">연간 부서 예산을 만원 단위로 입력하세요.</div>
                        </div>
                    </div>
                    
                    <!-- 설명 -->
                    <div class="mb-3">
                        <label for="description" class="form-label">설명</label>
                        <textarea class="form-control" id="description" name="description" rows="3" 
                                  placeholder="부서에 대한 추가 설명을 입력하세요">${department.description}</textarea>
                    </div>
                    
                    <!-- 버튼 그룹 -->
                    <div class="d-flex justify-content-between">
                        <div>
                            <c:if test="${isEdit}">
                                <!-- 삭제 - ADMIN만 가능 -->
                                <c:choose>
                                    <c:when test="${sessionScope.user.role == 'ADMIN'}">
                                        <button type="button" class="btn btn-danger me-2" onclick="deleteDepartment()">
                                            <i class="fas fa-trash me-1"></i>삭제
                                        </button>
                                    </c:when>
                                    <c:otherwise>
                                        <button type="button" class="btn btn-secondary me-2"
                                                onclick="showAdminOnlyMessage()"
                                                title="삭제 (관리자만 가능)">
                                            <i class="fas fa-trash me-1"></i>삭제
                                        </button>
                                    </c:otherwise>
                                </c:choose>
                            </c:if>
                        </div>
                        <div>
                            <button type="button" class="btn btn-outline-secondary me-2" onclick="history.back()">
                                <i class="fas fa-times me-1"></i>취소
                            </button>
                            <button type="submit" class="btn btn-primary">
                                <i class="fas fa-save me-1"></i>
                                <%= isEdit ? "수정" : "등록" %>
                            </button>
                        </div>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<script>
// 폼 제출 처리
document.getElementById('departmentForm').addEventListener('submit', function(e) {
    e.preventDefault();
    
    // 필수 필드 검증
    const deptCode = document.getElementById('deptCode').value.trim();
    const deptName = document.getElementById('deptName').value.trim();
    
    if (!deptCode) {
        alert('부서 코드를 입력해주세요.');
        document.getElementById('deptCode').focus();
        return;
    }
    
    if (!deptName) {
        alert('부서명을 입력해주세요.');
        document.getElementById('deptName').focus();
        return;
    }
    
    // 폼 데이터 수집
    const formData = new FormData(this);
    
    // AJAX 요청
    fetch('/MediFlow/hr/department', {
        method: 'POST',
        body: formData
    })
    .then(response => response.json())
    .then(data => {
        if (data.success) {
            alert(data.message);
            window.location.href = '/MediFlow/hr/department';
        } else {
            alert('저장에 실패했습니다: ' + data.message);
        }
    })
    .catch(error => {
        console.error('저장 실패:', error);
        alert('저장에 실패했습니다.');
    });
});

// 부서 삭제
function deleteDepartment() {
    if (!confirm('정말로 이 부서를 삭제하시겠습니까?\n\n※ 주의: 해당 부서에 소속된 직원이 있으면 삭제할 수 없습니다.')) {
        return;
    }
    
    const departmentId = document.querySelector('input[name="departmentId"]').value;
    
    fetch(`/MediFlow/hr/department?action=delete&id=${departmentId}`)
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

// 관리자 전용 기능 메시지 표시
function showAdminOnlyMessage() {
    alert('관리자권한으로만 삭제 가능합니다.');
}

// 부서 코드 자동 생성 (신규 등록 시)
document.addEventListener('DOMContentLoaded', function() {
    const deptCodeInput = document.getElementById('deptCode');
    const deptNameInput = document.getElementById('deptName');
    
    // 부서명 입력 시 부서 코드 자동 생성 (신규 등록 시에만)
    if (!deptCodeInput.readOnly) {
        deptNameInput.addEventListener('input', function() {
            if (!deptCodeInput.value.trim()) {
                const deptName = this.value.trim();
                if (deptName) {
                    // 부서명에서 키워드 추출하여 코드 생성
                    let code = '';
                    if (deptName.includes('의료') || deptName.includes('진료')) code = 'MED';
                    else if (deptName.includes('간호')) code = 'NURSE';
                    else if (deptName.includes('행정') || deptName.includes('인사')) code = 'ADMIN';
                    else if (deptName.includes('정보') || deptName.includes('IT')) code = 'IT';
                    else if (deptName.includes('약제') || deptName.includes('약물')) code = 'PHARM';
                    else if (deptName.includes('외과') || deptName.includes('수술')) code = 'SURG';
                    else code = deptName.substring(0, 3).toUpperCase();
                    
                    deptCodeInput.value = code;
                }
            }
        });
    }
});
</script>

<%@ include file="/jsp/common/footer.jsp" %>
