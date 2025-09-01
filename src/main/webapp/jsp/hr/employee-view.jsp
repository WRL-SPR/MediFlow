<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="com.mediflow.model.Employee"%>
<%@ include file="/jsp/common/header.jsp"%>

<%
Employee employee = (Employee) request.getAttribute("employee");
String errorMessage = (String) request.getAttribute("errorMessage");

System.out.println("=== 직원 상세보기 JSP 디버깅 ===");
System.out.println("employee: " + (employee != null ? "존재" : "null"));
System.out.println("employeeId: " + (employee != null ? employee.getEmployeeId() : "N/A"));
System.out.println("================");
%>

<style>
/* 수정 페이지와 동일한 스타일 적용 */
.form-section {
	background: #f8f9fa;
	border-left: 4px solid #0d47a1;
	margin-bottom: 25px;
	border-radius: 5px;
}

.section-title {
	background: linear-gradient(90deg, #e3f2fd, #f8f9fa);
	padding: 12px 20px;
	margin: 0;
	font-weight: 600;
	color: #0d47a1;
	border-bottom: 1px solid #dee2e6;
}

.section-content {
	padding: 20px;
	background: white;
}

.form-label {
	font-weight: 600;
	color: #495057;
	margin-bottom: 8px;
}

.form-control, .form-select {
	border: 2px solid #e9ecef;
	border-radius: 6px;
	background-color: #f8f9fa;
	color: #495057;
	opacity: 0.8;
	pointer-events: none;
}

.form-text {
	color: #6c757d;
	font-size: 0.875rem;
	margin-top: 5px;
}

.form-text i {
	color: #0d6efd;
	margin-right: 5px;
}

.input-group-addon {
	background: #e9ecef;
	border: 2px solid #e9ecef;
	border-right: none;
	display: flex;
	align-items: center;
	padding: 0 12px;
	border-radius: 6px 0 0 6px;
	opacity: 0.7;
}

.form-control.with-addon {
	border-left: none;
	border-radius: 0 6px 6px 0;
}

.btn-enhanced {
	padding: 10px 25px;
	font-weight: 600;
	border-radius: 6px;
	transition: all 0.3s ease;
}

.card-enhanced {
	border: none;
	box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1);
	border-radius: 10px;
}

.card-header-enhanced {
	background: linear-gradient(135deg, #0d47a1, #0056b3);
	color: white;
	border-radius: 10px 10px 0 0;
	padding: 20px 25px;
}

.debug-info {
	background: #e7f3ff;
	border: 1px solid #b6d7ff;
	border-radius: 5px;
	padding: 8px 12px;
	font-size: 0.8rem;
	color: #0056b3;
}

.readonly-badge {
	background: #28a745;
	color: white;
	font-size: 0.75rem;
	padding: 2px 8px;
	border-radius: 12px;
	margin-left: 8px;
}

/* 읽기 전용 모드 강화 */
.readonly-mode {
	user-select: none;
	-webkit-user-select: none;
	-moz-user-select: none;
	-ms-user-select: none;
}

.readonly-mode input,
.readonly-mode select,
.readonly-mode textarea {
	background-color: #f8f9fa !important;
	color: #495057 !important;
	opacity: 0.8 !important;
	pointer-events: none !important;
	border-color: #dee2e6 !important;
}
</style>

<%
if (errorMessage != null) {
%>
<div class="alert alert-danger alert-dismissible fade show" role="alert">
	<i class="fas fa-exclamation-triangle me-2"></i> <strong>오류:</strong>
	<%=errorMessage%>
	<button type="button" class="btn-close" data-bs-dismiss="alert"></button>
</div>
<%
}
%>

<div class="card card-enhanced shadow-sm readonly-mode">
	<div class="card-header-enhanced d-flex justify-content-between align-items-center">
		<div>
			<h5 class="mb-1">
				<i class="fas fa-eye me-2"></i>직원 상세 정보
				<span class="readonly-badge">읽기 전용</span>
			</h5>
			<small class="opacity-75">직원의 상세 정보를 확인합니다</small>
		</div>
		<div>
			<a class="btn btn-outline-light btn-sm"
				href="${pageContext.request.contextPath}/hr/employee">
				<i class="fas fa-list me-1"></i>목록
			</a>
		</div>
	</div>

	<div class="card-body" style="padding: 0;">
		<div class="debug-info" style="margin: 20px 25px 0 25px;">
			<i class="fas fa-bug me-1"></i> <strong>현재 모드:</strong> 상세보기
			| <strong>직원 객체:</strong> <%=employee != null ? "존재" : "없음"%>
			<%
			if (employee != null) {
			%>
			| <strong>직원 ID:</strong> <%=employee.getEmployeeId()%>
			<%
			}
			%>
		</div>

		<div style="margin: 20px;">
			<%
			if (employee == null) {
			%>
			<div class="alert alert-warning" role="alert">
				<i class="fas fa-exclamation-triangle me-2"></i>
				<strong>직원을 찾을 수 없습니다.</strong>
				<br>
				<a href="${pageContext.request.contextPath}/hr/employee" class="btn btn-primary btn-sm mt-2">
					<i class="fas fa-list me-1"></i>직원 목록으로
				</a>
			</div>
			<%
			} else {
			%>

			<!-- 기본 정보 섹션 -->
			<div class="form-section">
				<h6 class="section-title">
					<i class="fas fa-id-card me-2"></i>기본 정보
				</h6>
				<div class="section-content">
					<div class="row">
						<div class="col-md-6">
							<div class="mb-3">
								<label class="form-label">
									<i class="fas fa-hashtag text-primary me-1"></i> 사번
								</label>
								<input type="text" class="form-control" value="<%=employee.getEmpNo() != null ? employee.getEmpNo() : ""%>" readonly>
								<div class="form-text">
									<i class="fas fa-info-circle"></i> 직원 고유 사번
								</div>
							</div>
						</div>
						<div class="col-md-6">
							<div class="mb-3">
								<label class="form-label">
									<i class="fas fa-user text-success me-1"></i> 성명
								</label>
								<input type="text" class="form-control" value="<%=employee.getName() != null ? employee.getName() : ""%>" readonly>
								<div class="form-text">
									<i class="fas fa-info-circle"></i> 직원의 이름
								</div>
							</div>
						</div>
					</div>
				</div>
			</div>

			<!-- 연락처 정보 섹션 -->
			<div class="form-section">
				<h6 class="section-title">
					<i class="fas fa-address-book me-2"></i>연락처 정보
				</h6>
				<div class="section-content">
					<div class="row">
						<div class="col-md-6">
							<div class="mb-3">
								<label class="form-label">
									<i class="fas fa-envelope text-info me-1"></i> 이메일 주소
								</label>
								<div class="input-group">
									<span class="input-group-addon">
										<i class="fas fa-at text-muted"></i>
									</span>
									<input type="email" class="form-control with-addon" 
										value="<%=employee.getEmail() != null ? employee.getEmail() : ""%>" readonly>
								</div>
								<div class="form-text">
									<i class="fas fa-info-circle"></i> 업무용 이메일 주소
								</div>
							</div>
						</div>
						<div class="col-md-6">
							<div class="mb-3">
								<label class="form-label">
									<i class="fas fa-phone text-warning me-1"></i> 전화번호
								</label>
								<div class="input-group">
									<span class="input-group-addon">
										<i class="fas fa-phone text-muted"></i>
									</span>
									<input type="text" class="form-control with-addon" 
										value="<%=employee.getPhone() != null ? employee.getPhone() : ""%>" readonly>
								</div>
								<div class="form-text">
									<i class="fas fa-info-circle"></i> 연락 가능한 전화번호
								</div>
							</div>
						</div>
					</div>
				</div>
			</div>

			<!-- 근무 정보 섹션 -->
			<div class="form-section">
				<h6 class="section-title">
					<i class="fas fa-briefcase me-2"></i>근무 정보
				</h6>
				<div class="section-content">
					<div class="row">
						<div class="col-md-6">
							<div class="mb-3">
								<label class="form-label">
									<i class="fas fa-building text-primary me-1"></i> 소속 부서
								</label>
								<input type="text" class="form-control" 
									value="<%=employee.getDepartmentName() != null ? employee.getDepartmentName() : ""%>" readonly>
								<div class="form-text">
									<i class="fas fa-info-circle"></i> 직원이 소속된 부서
								</div>
							</div>
						</div>
						<div class="col-md-6">
							<div class="mb-3">
								<label class="form-label">
									<i class="fas fa-user-tie text-success me-1"></i> 직급/직책
								</label>
								<input type="text" class="form-control" 
									value="<%=employee.getPositionName() != null ? employee.getPositionName() : ""%>" readonly>
								<div class="form-text">
									<i class="fas fa-info-circle"></i> 직원의 직급/직책
								</div>
							</div>
						</div>
					</div>
				</div>
			</div>

			<!-- 고용 조건 섹션 -->
			<div class="form-section">
				<h6 class="section-title">
					<i class="fas fa-handshake me-2"></i>고용 조건
				</h6>
				<div class="section-content">
					<div class="row">
						<div class="col-md-3">
							<div class="mb-3">
								<label class="form-label">
									<i class="fas fa-calendar-alt text-info me-1"></i> 입사일
								</label>
								<input type="text" class="form-control" 
									value="<%=employee.getHireDate() != null ? employee.getHireDate().toString() : ""%>" readonly>
								<div class="form-text">
									<i class="fas fa-info-circle"></i> 실제 입사일
								</div>
							</div>
						</div>
						<div class="col-md-3">
							<div class="mb-3">
								<label class="form-label">
									<i class="fas fa-won-sign text-success me-1"></i> 기본급
								</label>
								<div class="input-group">
									<span class="input-group-addon">
										<i class="fas fa-won-sign text-muted"></i>
									</span>
									<input type="text" class="form-control with-addon" 
										value="<%=employee.getBaseSalary() != null ? String.format("%,d", employee.getBaseSalary().longValue()) : ""%>" readonly>
								</div>
								<div class="form-text">
									<i class="fas fa-info-circle"></i> 월 기본급
								</div>
							</div>
						</div>
						<div class="col-md-3">
							<div class="mb-3">
								<label class="form-label">
									<i class="fas fa-briefcase text-warning me-1"></i> 고용 형태
								</label>
								<input type="text" class="form-control" 
									value="<%=employee.getEmploymentType() != null ? 
										("FULL_TIME".equals(employee.getEmploymentType()) ? "정규직 (풀타임)" :
										 "PART_TIME".equals(employee.getEmploymentType()) ? "파트타임" :
										 "CONTRACT".equals(employee.getEmploymentType()) ? "계약직" : employee.getEmploymentType()) : ""%>" readonly>
								<div class="form-text">
									<i class="fas fa-info-circle"></i> 고용 형태
								</div>
							</div>
						</div>
						<div class="col-md-3">
							<div class="mb-3">
								<label class="form-label">
									<i class="fas fa-user-check text-primary me-1"></i> 재직 상태
								</label>
								<input type="text" class="form-control" 
									value="<%=employee.getStatus() != null ? 
										("ACTIVE".equals(employee.getStatus()) ? "재직 중" :
										 "LEAVE".equals(employee.getStatus()) ? "휴직 중" :
										 "RESIGN".equals(employee.getStatus()) ? "퇴직" : employee.getStatus()) : ""%>" readonly>
								<div class="form-text">
									<i class="fas fa-info-circle"></i> 현재 근무 상태
								</div>
							</div>
						</div>
					</div>
				</div>
			</div>



			<%
			}
			%>
		</div>
	</div>
</div>

<script>
// 읽기 전용 모드 강화
document.addEventListener('DOMContentLoaded', function() {
    console.log('직원 상세보기 페이지 - 읽기 전용 모드 활성화');
    
    // 모든 입력 필드 비활성화
    const inputs = document.querySelectorAll('input, textarea, select');
    inputs.forEach(function(input) {
        input.readOnly = true;
        input.disabled = true;
        input.style.backgroundColor = '#f8f9fa';
        input.style.color = '#495057';
        input.style.opacity = '0.8';
        input.style.pointerEvents = 'none';
    });
    
    // 모든 폼 요소 비활성화
    const forms = document.querySelectorAll('form');
    forms.forEach(function(form) {
        form.addEventListener('submit', function(e) {
            e.preventDefault();
            return false;
        });
    });
    
    // 키보드 이벤트 비활성화
    document.addEventListener('keydown', function(e) {
        if (e.ctrlKey || e.metaKey) {
            e.preventDefault();
            return false;
        }
        // Enter 키 비활성화
        if (e.key === 'Enter') {
            e.preventDefault();
            return false;
        }
    });
    
    // 컨텍스트 메뉴 비활성화
    document.addEventListener('contextmenu', function(e) {
        e.preventDefault();
        return false;
    });
    
    // 페이지 전체를 읽기 전용으로 설정
    document.body.style.userSelect = 'none';
    document.body.style.webkitUserSelect = 'none';
    document.body.style.mozUserSelect = 'none';
    document.body.style.msUserSelect = 'none';
});

// 페이지 로드 완료 후 추가 보안 설정
window.addEventListener('load', function() {
    console.log('직원 상세보기 페이지 완전 로드 - 추가 보안 설정 적용');
    
    // 모든 편집 가능한 요소를 다시 한 번 확인하고 비활성화
    const allEditableElements = document.querySelectorAll('input, textarea, select, button[type="submit"], form');
    allEditableElements.forEach(function(element) {
        element.style.pointerEvents = 'none';
        element.disabled = true;
        element.readOnly = true;
    });
});
</script>

<%@ include file="/jsp/common/footer.jsp"%>