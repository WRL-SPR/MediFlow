<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ include file="/jsp/common/header.jsp" %>

<%
// 모델 데이터 가져오기
com.mediflow.model.Position position = (com.mediflow.model.Position) request.getAttribute("position");
Boolean isEdit = (Boolean) request.getAttribute("isEdit");
String errorMessage = (String) request.getAttribute("errorMessage");

// 기본값 설정
if (position == null) {
    position = new com.mediflow.model.Position();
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
            <i class="fas fa-user-tie me-2"></i>
            <%= isEdit ? "직급 수정" : "직급 등록" %>
        </h2>
        <nav aria-label="breadcrumb">
            <ol class="breadcrumb mb-0">
                <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/dashboard">대시보드</a></li>
                <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/hr/position">직급 관리</a></li>
                <li class="breadcrumb-item active"><%= isEdit ? "직급 수정" : "직급 등록" %></li>
            </ol>
        </nav>
    </div>
    <div>
        <a class="btn btn-outline-secondary btn-sm" href="${pageContext.request.contextPath}/hr/position">
            <i class="fas fa-arrow-left me-1"></i>목록으로
        </a>
    </div>
</div>

<!-- 직급 등록/수정 폼 -->
<div class="row justify-content-center">
    <div class="col-lg-8">
        <div class="card">
            <div class="card-header">
                <h5 class="mb-0">
                    <i class="fas fa-edit me-2"></i>
                    <%= isEdit ? "직급 정보 수정" : "새 직급 등록" %>
                </h5>
            </div>
            <div class="card-body">
                <form id="positionForm" method="post">
                    <input type="hidden" name="action" value="<%= isEdit ? "update" : "save" %>">
                    <c:if test="${isEdit}">
                        <input type="hidden" name="positionId" value="${position.positionId}">
                    </c:if>
                    
                    <div class="row">
                        <!-- 직급명 -->
                        <div class="col-md-6 mb-3">
                            <label for="positionName" class="form-label">
                                직급명 <span class="text-danger">*</span>
                            </label>
                            <input type="text" class="form-control" id="positionName" name="positionName" 
                                   value="${position.positionName}" 
                                   placeholder="예: 사장, 부장, 과장, 대리, 사원, 인턴" required>
                        </div>
                        
                        <!-- 직급 레벨 -->
                        <div class="col-md-6 mb-3">
                            <label for="positionLevel" class="form-label">
                                직급 레벨 <span class="text-danger">*</span>
                            </label>
                            <input type="number" class="form-control" id="positionLevel" name="positionLevel" 
                                   value="${position.positionLevel}" 
                                   placeholder="예: 1(최고), 2, 3, 4, 5(최하)" min="1" max="10" required>
                            <div class="form-text">숫자가 작을수록 높은 직급입니다.</div>
                        </div>
                    </div>
                    
                    <div class="row">
                        <!-- 기본급 최소 -->
                        <div class="col-md-6 mb-3">
                            <label for="baseSalaryMin" class="form-label">기본급 최소 (만원)</label>
                            <input type="number" class="form-control" id="baseSalaryMin" name="baseSalaryMin" 
                                   value="<c:if test='${not empty position.baseSalaryMin}'><fmt:formatNumber value='${position.baseSalaryMin}' pattern='#,##0'/></c:if>"
                                   placeholder="예: 3000" min="0" step="100">
                        </div>
                        
                        <!-- 기본급 최대 -->
                        <div class="col-md-6 mb-3">
                            <label for="baseSalaryMax" class="form-label">기본급 최대 (만원)</label>
                            <input type="number" class="form-control" id="baseSalaryMax" name="baseSalaryMax" 
                                   value="<c:if test='${not empty position.baseSalaryMax}'><fmt:formatNumber value='${position.baseSalaryMax}' pattern='#,##0'/></c:if>"
                                   placeholder="예: 5000" min="0" step="100">
                        </div>
                    </div>
                    
                    <div class="row">
                        <!-- 권한 레벨 -->
                        <div class="col-md-6 mb-3">
                            <label for="authorityLevel" class="form-label">권한 레벨</label>
                            <select class="form-select" id="authorityLevel" name="authorityLevel">
                                <option value="1" <%= position.getAuthorityLevel() != null && position.getAuthorityLevel() == 1 ? "selected" : "" %>>1 - 최고 관리자</option>
                                <option value="2" <%= position.getAuthorityLevel() != null && position.getAuthorityLevel() == 2 ? "selected" : "" %>>2 - 관리자</option>
                                <option value="3" <%= position.getAuthorityLevel() != null && position.getAuthorityLevel() == 3 ? "selected" : "" %>>3 - 매니저</option>
                                <option value="4" <%= position.getAuthorityLevel() != null && position.getAuthorityLevel() == 4 ? "selected" : "" %>>4 - 팀장</option>
                                <option value="5" <%= position.getAuthorityLevel() != null && position.getAuthorityLevel() == 5 ? "selected" : "" %>>5 - 일반 직원</option>
                            </select>
                            <div class="form-text">시스템 내 권한 수준을 설정합니다.</div>
                        </div>
                        
                        <!-- 상태 -->
                        <div class="col-md-6 mb-3">
                            <label class="form-label">상태</label>
                            <div class="form-check">
                                <input class="form-check-input" type="checkbox" id="isActive" name="isActive" 
                                       <%= position.isActive() ? "checked" : "" %>>
                                <label class="form-check-label" for="isActive">
                                    활성 상태
                                </label>
                            </div>
                            <div class="form-text">비활성화된 직급은 신규 직원 배정 시 선택할 수 없습니다.</div>
                        </div>
                    </div>
                    
                    <!-- 설명 -->
                    <div class="mb-3">
                        <label for="description" class="form-label">설명</label>
                        <textarea class="form-control" id="description" name="description" rows="3" 
                                  placeholder="직급에 대한 추가 설명을 입력하세요">${position.description}</textarea>
                    </div>
                    
                    <!-- 버튼 그룹 -->
                    <div class="d-flex justify-content-between">
                        <div>
                            <c:if test="${isEdit}">
                                <!-- 삭제 - ADMIN만 가능 -->
                                <c:choose>
                                    <c:when test="${sessionScope.user.role == 'ADMIN'}">
                                        <button type="button" class="btn btn-danger me-2" onclick="deletePosition()">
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
document.getElementById('positionForm').addEventListener('submit', function(e) {
    e.preventDefault();
    
    // 필수 필드 검증
    const positionName = document.getElementById('positionName').value.trim();
    const positionLevel = document.getElementById('positionLevel').value;
    
    if (!positionName) {
        alert('직급명을 입력해주세요.');
        document.getElementById('positionName').focus();
        return;
    }
    
    if (!positionLevel) {
        alert('직급 레벨을 입력해주세요.');
        document.getElementById('positionLevel').focus();
        return;
    }
    
    // 기본급 범위 검증
    const baseSalaryMin = document.getElementById('baseSalaryMin').value;
    const baseSalaryMax = document.getElementById('baseSalaryMax').value;
    
    if (baseSalaryMin && baseSalaryMax && parseInt(baseSalaryMin) > parseInt(baseSalaryMax)) {
        alert('기본급 최소값은 최대값보다 작아야 합니다.');
        document.getElementById('baseSalaryMin').focus();
        return;
    }
    
    // 폼 데이터 수집
    const formData = new FormData(this);
    
    // 활성 상태 체크박스 처리
    formData.set('isActive', document.getElementById('isActive').checked ? 'true' : 'false');
    
    // AJAX 요청
    fetch('/MediFlow/hr/position', {
        method: 'POST',
        body: formData
    })
    .then(response => response.json())
    .then(data => {
        if (data.success) {
            alert(data.message);
            window.location.href = '/MediFlow/hr/position';
        } else {
            alert('저장에 실패했습니다: ' + data.message);
        }
    })
    .catch(error => {
        console.error('저장 실패:', error);
        alert('저장에 실패했습니다.');
    });
});

// 직급 삭제
function deletePosition() {
    if (!confirm('정말로 이 직급을 삭제하시겠습니까?\n\n※ 주의: 해당 직급에 소속된 직원이 있으면 삭제할 수 없습니다.')) {
        return;
    }
    
    const positionId = document.querySelector('input[name="positionId"]').value;
    
    fetch(`/MediFlow/hr/position?action=delete&id=${positionId}`)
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

// 관리자 전용 기능 메시지 표시
function showAdminOnlyMessage() {
    alert('관리자권한으로만 삭제 가능합니다.');
}

// 직급명 입력 시 자동 레벨 설정 (신규 등록 시)
document.addEventListener('DOMContentLoaded', function() {
    const positionNameInput = document.getElementById('positionName');
    const positionLevelInput = document.getElementById('positionLevel');
    
    // 직급명 입력 시 자동 레벨 설정 (신규 등록 시에만)
    if (!positionLevelInput.value) {
        positionNameInput.addEventListener('input', function() {
            const positionName = this.value.trim();
            if (positionName) {
                // 직급명에서 키워드 추출하여 레벨 설정
                let level = 5; // 기본값
                if (positionName.includes('사장') || positionName.includes('CEO')) level = 7;
                else if (positionName.includes('이사')) level = 8;
                else if (positionName.includes('부장')) level = 7;
                else if (positionName.includes('과장') || positionName.includes('팀장')) level = 5;
                else if (positionName.includes('대리')) level = 4;
                else if (positionName.includes('주임')) level = 3;
                else if (positionName.includes('사원')) level = 2;
                else if (positionName.includes('인턴')) level = 1;
                
                positionLevelInput.value = level;
            }
        });
    }
});
</script>

<%@ include file="/jsp/common/footer.jsp" %>
