<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core"%>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt"%>
<%@ include file="/jsp/common/header.jsp"%>

<!-- 직원 선택 페이지 -->
<div class="card shadow-sm">
	<div
		class="card-header d-flex justify-content-between align-items-center">
		<h5 class="mb-0">
			<i class="fas fa-user-plus me-2"></i>급여 처리할 직원 선택
		</h5>
		<a class="btn btn-info btn-sm" href="${pageContext.request.contextPath}/hr/payroll"> <i
			class="fas fa-arrow-left me-1"></i>급여 목록으로
		</a>
	</div>

	<!-- 검색 및 필터 -->
	<div class="card-body border-bottom">
		<form method="get"
			action="${pageContext.request.contextPath}/hr/payroll"
			class="row g-3 justify-content-center">
			<input type="hidden" name="action" value="selectEmployee" />

			<div class="col-md-3">
				<label class="form-label">부서</label> <select name="departmentId"
					class="form-select" onchange="this.form.submit()">
					<option value="">전체 부서</option>
					<c:forEach var="dept" items="${departments}">
						<option value="${dept.departmentId}"
							${param.departmentId == dept.departmentId ? 'selected' : ''}>
							${dept.deptName}</option>
					</c:forEach>
				</select>
			</div>

			<div class="col-md-3">
				<label class="form-label">직원 검색</label> <input type="text"
					name="searchKeyword" class="form-control"
					value="${param.searchKeyword}" placeholder="직원 이름 또는 사번">
			</div>

			<div class="col-md-4">
				<label class="form-label">급여 처리 월</label>
				<div class="row">
					<div class="col-6">
						<select id="payYear" class="form-select">
							<option value="2023">2023년</option>
							<option value="2024">2024년</option>
							<option value="2025" selected>2025년</option>
							<option value="2026">2026년</option>
						</select>
					</div>
					<div class="col-6">
						<select id="payMonth" class="form-select">
							<c:forEach var="i" begin="1" end="12">
								<option value="${i}"
									${i == java.time.LocalDate.now().monthValue ? 'selected' : ''}>${i}월</option>
							</c:forEach>
						</select>
					</div>
				</div>
			</div>

			<div class="col-md-1">
				<label class="form-label">&nbsp;</label>
				<div class="d-grid">
					<button type="submit" class="btn btn-primary">
						<i class="fas fa-search"></i>
					</button>
				</div>
			</div>

			<div class="col-md-12">
				<div class="d-flex gap-2 justify-content-center align-items-center">
					<button type="button" class="btn btn-outline-secondary btn-sm"
						onclick="resetSearch()">
						<i class="fas fa-undo me-1"></i>초기화
					</button>
					<div class="ms-3">
						<small class="text-muted"> 총 <span
							class="text-primary fw-bold">${employees != null ? employees.size() : 0}</span>명의
							직원이 검색되었습니다.
						</small>
					</div>
				</div>
			</div>
		</form>
	</div>

	<!-- 직원 목록 -->
	<div class="card-body p-0">
		<div class="table-responsive">
			<table class="table table-striped table-hover mb-0">
				<thead class="table-light">
					<tr>
						<th class="text-center">사번</th>
						<th class="text-center">이름</th>
						<th class="text-center">부서</th>
						<th class="text-center">직급</th>
						<th class="text-center">고용형태</th>
						<th class="text-center">연락처</th>
						<th class="text-center">이메일</th>
						<th class="text-center">상태</th>
						<th class="text-center">기본급</th>
						<th class="text-center">작업</th>
					</tr>
				</thead>
				<tbody>
					<c:choose>
						<c:when test="${not empty employees}">
							<c:forEach var="emp" items="${employees}">
								<tr>
									<td class="text-center"><code class="text-primary">${emp.empNo}</code>
									</td>
									<td class="text-center"><strong>${emp.name}</strong></td>
									<td class="text-center"><span
										class="badge bg-info text-dark">${emp.departmentName}</span></td>
									<td class="text-center"><span class="badge bg-secondary">${emp.positionName}</span>
									</td>
									<td class="text-center"><c:choose>
											<c:when test="${emp.employmentType == 'FULL_TIME'}">
												<span class="badge bg-primary">정규직</span>
											</c:when>
											<c:when test="${emp.employmentType == 'PART_TIME'}">
												<span class="badge bg-warning">파트타임</span>
											</c:when>
											<c:when test="${emp.employmentType == 'CONTRACT'}">
												<span class="badge bg-info">계약직</span>
											</c:when>
											<c:otherwise>
												<span class="badge bg-secondary">${emp.employmentType}</span>
											</c:otherwise>
										</c:choose></td>
									<td class="text-center"><c:choose>
											<c:when test="${not empty emp.phone}">
												<small><i class="fas fa-phone me-1"></i>${emp.phone}</small>
											</c:when>
											<c:otherwise>
												<span class="text-muted">-</span>
											</c:otherwise>
										</c:choose></td>
									<td class="text-center"><c:choose>
											<c:when test="${not empty emp.email}">
												<small><i class="fas fa-envelope me-1"></i>${emp.email}</small>
											</c:when>
											<c:otherwise>
												<span class="text-muted">-</span>
											</c:otherwise>
										</c:choose></td>
									<td class="text-center"><c:choose>
											<c:when test="${emp.status == 'ACTIVE'}">
												<span class="badge bg-success">재직</span>
											</c:when>
											<c:when test="${emp.status == 'LEAVE'}">
												<span class="badge bg-warning">휴직</span>
											</c:when>
											<c:when test="${emp.status == 'RESIGN'}">
												<span class="badge bg-danger">퇴직</span>
											</c:when>
											<c:otherwise>
												<span class="badge bg-secondary">${emp.status}</span>
											</c:otherwise>
										</c:choose></td>
									<td class="text-center"><strong class="text-primary">
											<fmt:formatNumber value="${emp.baseSalary}" pattern="#,###" />원
									</strong></td>
									<td class="text-center"><c:if
											test="${emp.status == 'ACTIVE'}">
											<button type="button" class="btn btn-primary btn-sm"
												onclick="createPayrollForEmployee(${emp.employeeId}, '${emp.name}')">
												<i class="fas fa-plus me-1"></i>급여 생성
											</button>
										</c:if> <c:if test="${emp.status != 'ACTIVE'}">
											<span class="text-muted">-</span>
										</c:if></td>
								</tr>
							</c:forEach>
						</c:when>
						<c:otherwise>
							<tr>
								<td colspan="10" class="text-center text-muted py-5"><i
									class="fas fa-users-slash fa-2x mb-3 d-block"></i> 조건에 맞는 직원이
									없습니다. <br> <small>검색 조건을 변경하거나 <a
										href="${pageContext.request.contextPath}/hr/employees?action=form">새
											직원을 등록</a>해보세요.
								</small></td>
							</tr>
						</c:otherwise>
					</c:choose>
				</tbody>
			</table>
		</div>
	</div>

	<!-- 하단 안내 -->
	<div class="card-footer bg-light">
		<div class="row align-items-center">
			<div class="col-md-8">
				<small class="text-muted"> <i
					class="fas fa-info-circle me-1"></i> 재직 중인 직원만 급여 처리가 가능합니다. 선택한
					직원의 급여 정보를 입력하실 수 있습니다.
				</small>
			</div>
		</div>
	</div>
</div>

<script>
// 검색 초기화
function resetSearch() {
    const form = document.querySelector('form');
    form.querySelectorAll('input[type="text"], select').forEach(element => {
        if (element.name !== 'action' && element.id !== 'payYear' && element.id !== 'payMonth') {
            element.value = '';
        }
    });
    form.submit();
}

// 선택한 직원에 대한 급여 생성
function createPayrollForEmployee(employeeId, employeeName) {
    const payYear = document.getElementById('payYear').value;
    const payMonth = document.getElementById('payMonth').value;
    
    if (confirm(`${employeeName}님의 ${payYear}년 ${payMonth}월 급여를 생성하시겠습니까?`)) {
        // 급여 입력 폼으로 이동
        window.location.href = `${pageContext.request.contextPath}/hr/payroll?action=form&employeeId=${employeeId}&payYear=${payYear}&payMonth=${payMonth}`;
    }
}

// 현재 연도/월을 기본값으로 설정
document.addEventListener('DOMContentLoaded', function() {
    const now = new Date();
    document.getElementById('payYear').value = now.getFullYear();
    document.getElementById('payMonth').value = now.getMonth() + 1;
});
</script>

<%@ include file="/jsp/common/footer.jsp"%>