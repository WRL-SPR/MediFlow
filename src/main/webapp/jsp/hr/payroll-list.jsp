<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.util.Map"%>
<%@ page import="java.util.HashMap"%>
<%@ taglib prefix="c" uri="jakarta.tags.core"%>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt"%>
<%@ include file="/jsp/common/header.jsp"%>

<!-- jsPDF 라이브러리 추가 -->
<script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf/2.5.1/jspdf.umd.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf-autotable/3.5.29/jspdf.plugin.autotable.min.js"></script>

<style>
/* 테이블 행 번갈아가며 배경색 적용 */
.table-row-light {
    background-color: #ffffff;
}

.table-row-gray {
    background-color: #f8f9fa;
}

/* 테이블 헤더 스타일 */
.table-dark th {
    background-color: #0d6efd;
    border-color: #0d6efd;
    color: white;
    font-weight: 600;
}

/* 배지 스타일 개선 */
.badge {
    font-size: 0.75em;
    padding: 0.35em 0.65em;
}

/* 사번 스타일 */
code.text-primary {
    background-color: #e7f3ff;
    padding: 0.2em 0.4em;
    border-radius: 0.25rem;
    font-size: 0.875em;
}

/* 테이블 호버 효과 */
.table-hover tbody tr:hover {
    background-color: #e9ecef;
}

/* 카드 그림자 효과 */
.card {
    box-shadow: 0 0.125rem 0.25rem rgba(0, 0, 0, 0.075);
    border: 1px solid rgba(0, 0, 0, 0.125);
}

/* 버튼 스타일 */
.btn-outline-primary {
    border-color: #0d6efd;
    color: #0d6efd;
}

.btn-outline-primary:hover {
    background-color: #0d6efd;
    border-color: #0d6efd;
    color: white;
}

/* 상태 배지 스타일 */
.badge-calculated {
    background-color: #17a2b8;
    color: white;
}

.badge-approved {
    background-color: #28a745;
    color: white;
}

.badge-paid {
    background-color: #6c757d;
    color: white;
}

/* 검색 버튼 스타일 개선 */
.btn-search {
    background: linear-gradient(135deg, #0d6efd 0%, #0b5ed7 100%);
    border: none;
    border-radius: 8px;
    padding: 12px 24px;
    font-weight: 600;
    transition: all 0.3s ease;
    box-shadow: 0 2px 4px rgba(13, 110, 253, 0.2);
}

.btn-search:hover {
    background: linear-gradient(135deg, #0b5ed7 0%, #0a58ca 100%);
    transform: translateY(-1px);
    box-shadow: 0 4px 8px rgba(13, 110, 253, 0.3);
}

.btn-search:active {
    transform: translateY(0);
    box-shadow: 0 2px 4px rgba(13, 110, 253, 0.2);
}
</style>

<!-- 성공 메시지 표시 -->
<%
String successMessage = (String) session.getAttribute("successMessage");
if (successMessage != null && !successMessage.isEmpty()) {
%>
<div class="alert alert-success alert-dismissible fade show"
	role="alert">
	<i class="fas fa-check-circle me-2"></i><%=successMessage%>
	<button type="button" class="btn-close" data-bs-dismiss="alert"></button>
</div>
<%
// 세션에서 메시지 제거 (한 번만 표시)
session.removeAttribute("successMessage");
}
%>

<!-- 급여 목록 카드 -->
<div class="card shadow-sm">
	<div class="card-header d-flex justify-content-between align-items-center">
		<h5 class="mb-0">
			<i class="fas fa-money-bill-wave me-2"></i>${payYear}년 ${payMonth}월 급여 목록
		</h5>
		<div class="btn-group">
			<button type="button" class="btn btn-success btn-sm me-2"
				onclick="openPayrollCalculator()">
				<i class="fas fa-calculator me-1"></i>급여 계산기
			</button>
			<button type="button" class="btn btn-info btn-sm me-2"
				onclick="exportToPDF()">
				<i class="fas fa-file-csv me-1"></i>CSV 내보내기
			</button>
			<c:if test="${sessionScope.user.role == 'ADMIN'}">
				<button type="button" class="btn btn-primary btn-sm me-2"
					onclick="generateAllPayrolls()">
					<i class="fas fa-magic me-1"></i>일괄 급여 생성
				</button>
				<button type="button" class="btn btn-warning btn-sm me-2"
					onclick="approveAllPayrolls()">
					<i class="fas fa-check-double me-1"></i>일괄 승인
				</button>
			</c:if>
		</div>
	</div>
	
	<div class="card-body">
		<!-- 검색 필터 -->
		<div class="card mb-3">
			<div class="card-header">
				<h6 class="mb-0">
					<i class="fas fa-search me-2"></i>급여 검색
				</h6>
			</div>
			<div class="card-body">
				<div class="row g-3">
					<!-- 검색 조건 -->
					<div class="col-md-2">
						<label for="searchType" class="form-label">검색 조건</label>
						<select class="form-select" id="searchType">
							<option value="name" ${searchType == 'name' ? 'selected' : ''}>이름</option>
							<option value="emp_no" ${searchType == 'emp_no' ? 'selected' : ''}>사번</option>
						</select>
					</div>
					<div class="col-md-3">
						<label for="searchKeyword" class="form-label">검색어</label>
						<input type="text" class="form-control" id="searchKeyword" 
						       placeholder="검색어를 입력하세요" value="${searchKeyword}">
					</div>
					<div class="col-md-2">
						<label for="departmentFilter" class="form-label">부서</label>
						<select class="form-select" id="departmentFilter">
							<option value="">전체 부서</option>
							<c:forEach var="dept" items="${departmentList}">
								<option value="${dept.department_id}" 
								        ${departmentId == dept.department_id ? 'selected' : ''}>
									${dept.dept_name}
								</option>
							</c:forEach>
						</select>
					</div>
					<div class="col-md-2">
						<label for="yearFilter" class="form-label">급여 년도</label>
						<select class="form-select" id="yearFilter">
							<c:forEach var="year" begin="2020" end="2030">
								<option value="${year}" ${payYear == year ? 'selected' : ''}>${year}년</option>
							</c:forEach>
						</select>
					</div>
					<div class="col-md-2">
						<label for="monthFilter" class="form-label">급여 월</label>
						<select class="form-select" id="monthFilter">
							<c:forEach var="month" begin="1" end="12">
								<option value="${month}" ${payMonth == month ? 'selected' : ''}>${month}월</option>
							</c:forEach>
						</select>
					</div>
					<div class="col-md-1">
						<label class="form-label">&nbsp;</label>
						<div class="d-grid">
							<button type="button" class="btn btn-search" onclick="searchPayrolls()">
								<i class="fas fa-search me-2"></i>검색
							</button>
						</div>
					</div>
				</div>
				
				<div class="row mt-3">
					<div class="col-md-12 text-center">
						<button type="button" class="btn btn-outline-secondary btn-sm" onclick="resetSearch()">
							<i class="fas fa-undo me-1"></i>검색 조건 초기화
						</button>
					</div>
				</div>
			</div>
		</div>
		
		<!-- 검색 결과 개수 표시 -->
		<div class="row mb-3">
			<div class="col-md-12 text-center">
				<c:choose>
					<c:when test="${not empty payrollList}">
						<p class="text-muted mb-0">
							<i class="fas fa-users me-1"></i>
							총 <strong class="text-primary">${payrollList.size()}</strong>명의 직원이 검색되었습니다.
						</p>
					</c:when>
					<c:otherwise>
						<p class="text-muted mb-0">
							<i class="fas fa-info-circle me-1"></i>
							검색 조건에 맞는 직원이 없습니다.
						</p>
					</c:otherwise>
				</c:choose>
			</div>
		</div>

		<!-- 급여 목록 테이블 -->
		<div class="table-responsive">
			<table class="table table-hover table-striped" id="payrollTable">
				<thead class="table-dark">
					<tr>
						<th class="text-center" style="width: 80px;">사번</th>
						<th class="text-center" style="width: 100px;">이름</th>
						<th class="text-center" style="width: 80px;">부서</th>
						<th class="text-center" style="width: 60px;">직책</th>
						<th class="text-center" style="width: 100px;">기본급</th>
						<th class="text-center" style="width: 100px;">초과근무수당</th>
						<th class="text-center" style="width: 80px;">상여금</th>
						<th class="text-center" style="width: 100px;">총 공제액</th>
						<th class="text-center" style="width: 100px;">실수령액</th>
						<th class="text-center" style="width: 80px;">상태</th>
						<th class="text-center" style="width: 80px;">생성일</th>
						<th class="text-center" style="width: 120px;">작업</th>
					</tr>
				</thead>
				<tbody>
					<c:choose>
						<c:when test="${not empty payrollList}">
							<c:forEach var="payroll" items="${payrollList}" varStatus="status">
								<tr class="${status.index % 2 == 0 ? 'table-row-light' : 'table-row-gray'}">
									<td class="text-center">
										<code class="text-primary">${payroll.emp_no}</code>
									</td>
									<td class="text-center">
										<strong>${payroll.name}</strong>
									</td>
									<td class="text-center">
										<span class="badge bg-info text-dark">${payroll.dept_name != null ? payroll.dept_name : '-'}</span>
									</td>
									<td class="text-center">
										<span class="badge bg-secondary">${payroll.position_name != null ? payroll.position_name : '-'}</span>
									</td>
									<td class="text-end">
										<fmt:formatNumber value="${payroll.base_salary}" pattern="#,###" />원
									</td>
									<td class="text-end">
										<c:choose>
											<c:when test="${payroll.payroll_status != 'NOT_CALCULATED'}">
												<fmt:formatNumber value="${payroll.overtime_pay}" pattern="#,###" />원
											</c:when>
											<c:otherwise>
												<span class="text-muted">-</span>
											</c:otherwise>
										</c:choose>
									</td>
									<td class="text-end">
										<c:choose>
											<c:when test="${payroll.payroll_status != 'NOT_CALCULATED'}">
												<fmt:formatNumber value="${payroll.bonus}" pattern="#,###" />원
											</c:when>
											<c:otherwise>
												<span class="text-muted">-</span>
											</c:otherwise>
										</c:choose>
									</td>
									<td class="text-end text-danger">
										<c:choose>
											<c:when test="${payroll.payroll_status != 'NOT_CALCULATED'}">
												<fmt:formatNumber value="${payroll.total_deduction}" pattern="#,###" />원
											</c:when>
											<c:otherwise>
												<span class="text-muted">-</span>
											</c:otherwise>
										</c:choose>
									</td>
									<td class="text-end text-success fw-bold">
										<c:choose>
											<c:when test="${payroll.payroll_status != 'NOT_CALCULATED'}">
												<fmt:formatNumber value="${payroll.net_pay}" pattern="#,###" />원
											</c:when>
											<c:otherwise>
												<span class="text-muted">-</span>
											</c:otherwise>
										</c:choose>
									</td>
									<td class="text-center">
										<c:choose>
											<c:when test="${payroll.payroll_status == 'CALCULATED'}">
												<span class="badge badge-calculated">계산완료</span>
											</c:when>
											<c:when test="${payroll.payroll_status == 'APPROVED'}">
												<span class="badge badge-approved">승인완료</span>
											</c:when>
											<c:when test="${payroll.payroll_status == 'PAID'}">
												<span class="badge badge-paid">지급완료</span>
											</c:when>
											<c:when test="${payroll.payroll_status == 'NOT_CALCULATED'}">
												<span class="badge bg-warning">급여 미등록</span>
											</c:when>
											<c:otherwise>
												<span class="badge bg-secondary">${payroll.payroll_status}</span>
											</c:otherwise>
										</c:choose>
									</td>
									<td class="text-center">
										<c:choose>
											<c:when test="${payroll.payroll_status != 'NOT_CALCULATED'}">
												<fmt:formatDate value="${payroll.created_date}" pattern="yyyy-MM-dd" />
											</c:when>
											<c:otherwise>
												<span class="text-muted">-</span>
											</c:otherwise>
										</c:choose>
									</td>
									<td class="text-center">
										<div class="btn-group" style="font-size: 0.6rem;">
											<c:choose>
												<c:when test="${payroll.payroll_status == 'NOT_CALCULATED'}">
													<!-- 급여 미등록 상태: 급여 생성 버튼만 표시 -->
													<button type="button" class="btn btn-outline-success" style="padding: 0.1rem 0.3rem; font-size: 0.6rem; line-height: 1;"
														onclick="generatePayroll(${payroll.employee_id}, '${payroll.name}', '${payroll.emp_no}')"
														title="급여 생성">
														<i class="fas fa-magic" style="font-size: 0.6rem;"></i>
													</button>
												</c:when>
												<c:otherwise>
													<!-- 급여 등록된 상태: 기존 버튼들 표시 -->
													<button type="button" class="btn btn-outline-primary" style="padding: 0.1rem 0.3rem; font-size: 0.6rem; line-height: 1;"
														onclick="viewPayrollDetail(${payroll.payroll_id})"
														title="상세보기">
														<i class="fas fa-eye" style="font-size: 0.6rem;"></i>
													</button>
													<button type="button" class="btn btn-outline-info" style="padding: 0.1rem 0.3rem; font-size: 0.6rem; line-height: 1;"
														onclick="generatePayslip(${payroll.payroll_id})"
														title="급여명세서">
														<i class="fas fa-file-invoice" style="font-size: 0.6rem;"></i>
													</button>
													<!-- 수정 - ADMIN, MANAGER만 가능 -->
													<c:choose>
														<c:when test="${sessionScope.user.role == 'ADMIN' || sessionScope.user.role == 'MANAGER'}">
															<button type="button" class="btn btn-outline-warning" style="padding: 0.1rem 0.3rem; font-size: 0.6rem; line-height: 1;"
																onclick="editPayroll(${payroll.payroll_id})"
																title="수정">
																<i class="fas fa-edit" style="font-size: 0.6rem;"></i>
															</button>
														</c:when>
														<c:otherwise>
															<button type="button" class="btn btn-outline-secondary" style="padding: 0.1rem 0.3rem; font-size: 0.6rem; line-height: 1;"
																onclick="showManagerOnlyMessage('수정')"
																title="수정 (관리자/매니저만 가능)">
																<i class="fas fa-edit" style="font-size: 0.6rem;"></i>
															</button>
														</c:otherwise>
													</c:choose>
													<c:if test="${payroll.payroll_status == 'CALCULATED'}">
														<c:choose>
															<c:when test="${sessionScope.user.role == 'ADMIN'}">
																<button type="button" class="btn btn-outline-success" style="padding: 0.1rem 0.3rem; font-size: 0.6rem; line-height: 1;"
																	onclick="approvePayroll(${payroll.payroll_id})"
																	title="승인">
																	<i class="fas fa-check" style="font-size: 0.6rem;"></i>
																</button>
															</c:when>
															<c:otherwise>
																<button type="button" class="btn btn-outline-secondary" style="padding: 0.1rem 0.3rem; font-size: 0.6rem; line-height: 1;"
																	onclick="showAdminOnlyMessage()"
																	title="승인 (관리자만 가능)">
																	<i class="fas fa-check" style="font-size: 0.6rem;"></i>
																</button>
															</c:otherwise>
														</c:choose>
													</c:if>
													<c:if test="${payroll.payroll_status == 'APPROVED'}">
														<c:choose>
															<c:when test="${sessionScope.user.role == 'ADMIN'}">
																<button type="button" class="btn btn-outline-info" style="padding: 0.1rem 0.3rem; font-size: 0.6rem; line-height: 1;"
																	onclick="markAsPaid(${payroll.payroll_id})"
																	title="지급완료">
																	<i class="fas fa-money-bill-wave" style="font-size: 0.6rem;"></i>
																</button>
															</c:when>
															<c:otherwise>
																<button type="button" class="btn btn-outline-secondary" style="padding: 0.1rem 0.3rem; font-size: 0.6rem; line-height: 1;"
																	onclick="showAdminOnlyMessage()"
																	title="지급완료 (관리자만 가능)">
																	<i class="fas fa-money-bill-wave" style="font-size: 0.6rem;"></i>
																</button>
															</c:otherwise>
														</c:choose>
													</c:if>
													<!-- 삭제 - ADMIN만 가능 -->
													<c:choose>
														<c:when test="${sessionScope.user.role == 'ADMIN'}">
															<button type="button" class="btn btn-outline-danger" style="padding: 0.1rem 0.3rem; font-size: 0.6rem; line-height: 1;"
																onclick="deletePayroll(${payroll.payroll_id})"
																title="삭제">
																<i class="fas fa-trash" style="font-size: 0.6rem;"></i>
															</button>
														</c:when>
														<c:otherwise>
															<button type="button" class="btn btn-outline-secondary" style="padding: 0.1rem 0.3rem; font-size: 0.6rem; line-height: 1;"
																onclick="showAdminOnlyMessage()"
																title="삭제 (관리자만 가능)">
																<i class="fas fa-trash" style="font-size: 0.6rem;"></i>
															</button>
														</c:otherwise>
													</c:choose>
												</c:otherwise>
											</c:choose>
										</div>
									</td>
								</tr>
							</c:forEach>
						</c:when>
						<c:otherwise>
							<tr>
								<td colspan="12" class="text-center text-muted py-4">
									<i class="fas fa-inbox fa-2x mb-3"></i>
									<br>등록된 급여 정보가 없습니다.
								</td>
							</tr>
						</c:otherwise>
					</c:choose>
				</tbody>
			</table>
		</div>
	</div>
</div>

<!-- 급여 등록/수정 모달 -->
<div class="modal fade" id="payrollModal" tabindex="-1">
	<div class="modal-dialog modal-lg">
		<div class="modal-content">
			<div class="modal-header">
				<h5 class="modal-title" id="payrollModalTitle">급여 등록</h5>
				<button type="button" class="btn-close" data-bs-dismiss="modal"></button>
			</div>
			<div class="modal-body">
				<form id="payrollForm">
					<input type="hidden" id="payrollId" name="payrollId">
					<div class="row">
						<div class="col-md-6">
							<div class="mb-3">
								<label for="employeeSelect" class="form-label">직원 선택</label>
								<select class="form-select" id="employeeSelect" name="employeeId" required>
									<option value="">직원을 선택하세요</option>
								</select>
							</div>
						</div>
						<div class="col-md-3">
							<div class="mb-3">
								<label for="payYear" class="form-label">급여 년도</label>
								<select class="form-select" id="payYear" name="payYear" required>
									<c:forEach var="year" begin="2020" end="2030">
										<option value="${year}" ${payYear == year ? 'selected' : ''}>${year}년</option>
									</c:forEach>
								</select>
							</div>
						</div>
						<div class="col-md-3">
							<div class="mb-3">
								<label for="payMonth" class="form-label">급여 월</label>
								<select class="form-select" id="payMonth" name="payMonth" required>
									<c:forEach var="month" begin="1" end="12">
										<option value="${month}" ${payMonth == month ? 'selected' : ''}>${month}월</option>
									</c:forEach>
								</select>
							</div>
						</div>
					</div>
					
					<div class="row">
						<div class="col-md-6">
							<div class="mb-3">
								<label for="workingDays" class="form-label">
									<i class="fas fa-calendar-alt text-info me-1"></i>근무일수
									<button type="button" class="btn btn-sm btn-outline-info ms-2" onclick="calculateWorkingDays()" 
									        title="입사일 기반 자동 계산">
										<i class="fas fa-magic"></i> 자동 계산
									</button>
								</label>
								<input type="number" class="form-control" id="workingDays" name="workingDays" 
								       value="22" min="1" max="31" required>
								<div class="form-text">
									<i class="fas fa-info-circle"></i> 
									<span id="workingDaysInfo">기본값: 22일 (자동 계산 버튼을 클릭하여 입사일 기반으로 계산)</span>
								</div>
								<div class="form-text">
									<i class="fas fa-calculator text-success"></i> 
									<span class="text-success">초과근무수당: 직급별 배율 자동 적용 (사원: 1.5배, 과장: 1.4배)</span>
								</div>
								<div class="form-text">
									<i class="fas fa-gift text-warning"></i> 
									<span class="text-warning">상여금: 기본급의 50% + 분기별 10% + 근속연수 보너스 자동 계산</span>
								</div>
							</div>
						</div>
						<div class="col-md-6">
							<div class="mb-3">
								<label for="overtimeHours" class="form-label">초과근무시간</label>
								<input type="number" class="form-control" id="overtimeHours" name="overtimeHours" 
								       value="0" min="0" step="0.5">
							</div>
						</div>
					</div>
					
					<div class="row">
						<div class="col-md-6">
							<div class="mb-3">
								<label for="bonus" class="form-label">상여금</label>
								<input type="number" class="form-control" id="bonus" name="bonus" 
								       value="0" min="0">
							</div>
						</div>
						<div class="col-md-6">
							<div class="mb-3">
								<label for="allowances" class="form-label">수당</label>
								<input type="number" class="form-control" id="allowances" name="allowances" 
								       value="0" min="0">
							</div>
						</div>
					</div>
					
					<div class="row">
						<div class="col-md-12">
							<button type="button" class="btn btn-primary" onclick="calculatePayroll()">
								<i class="fas fa-calculator me-1"></i>급여 계산
							</button>
						</div>
					</div>
					
					<hr>
					
					<!-- 계산 결과 표시 영역 -->
					<div id="calculationResult" style="display: none;">
						<h6>급여 계산 결과</h6>
						<div class="row">
							<div class="col-md-6">
								<div class="mb-3">
									<label class="form-label">조정된 기본급</label>
									<input type="text" class="form-control" id="resultBasePay" readonly>
								</div>
							</div>
							<div class="col-md-6">
								<div class="mb-3">
									<label class="form-label">초과근무수당</label>
									<input type="text" class="form-control" id="resultOvertimePay" readonly>
								</div>
							</div>
						</div>
						<div class="row">
							<div class="col-md-6">
								<div class="mb-3">
									<label class="form-label">총 공제액</label>
									<input type="text" class="form-control text-danger" id="resultTotalDeduction" readonly>
								</div>
							</div>
							<div class="col-md-6">
								<div class="mb-3">
									<label class="form-label">실수령액</label>
									<input type="text" class="form-control text-success fw-bold" id="resultNetPay" readonly>
								</div>
							</div>
						</div>
					</div>
				</form>
			</div>
			<div class="modal-footer">
				<button type="button" class="btn btn-secondary" data-bs-dismiss="modal">취소</button>
				<button type="button" class="btn btn-primary" onclick="savePayroll()">저장</button>
			</div>
		</div>
	</div>
</div>

<!-- 급여 계산기 모달 -->
<div class="modal fade" id="payrollCalculatorModal" tabindex="-1">
	<div class="modal-dialog modal-lg">
		<div class="modal-content">
			<div class="modal-header">
				<h5 class="modal-title">
					<i class="fas fa-calculator me-2"></i>급여 계산기
				</h5>
				<button type="button" class="btn-close" data-bs-dismiss="modal"></button>
			</div>
			<div class="modal-body">
				<div class="row">
					<div class="col-md-6">
						<h6 class="mb-3">
							<i class="fas fa-edit me-1"></i>입력 정보
						</h6>
						<div class="mb-3">
							<label for="calcBaseSalary" class="form-label">기본급</label>
							<input type="number" class="form-control" id="calcBaseSalary" 
							       placeholder="기본급을 입력하세요" value="3000000">
						</div>
						<div class="mb-3">
							<label for="calcWorkingDays" class="form-label">근무일수</label>
							<input type="number" class="form-control" id="calcWorkingDays" 
							       placeholder="근무일수를 입력하세요" value="22" min="1" max="31">
						</div>
						<div class="mb-3">
							<label for="calcOvertimeHours" class="form-label">초과근무시간</label>
							<input type="number" class="form-control" id="calcOvertimeHours" 
							       placeholder="초과근무시간을 입력하세요" value="0" min="0" step="0.5">
						</div>
						<div class="mb-3">
							<label for="calcBonus" class="form-label">상여금</label>
							<input type="number" class="form-control" id="calcBonus" 
							       placeholder="상여금을 입력하세요" value="0" min="0">
						</div>
						<div class="mb-3">
							<label for="calcAllowances" class="form-label">수당</label>
							<input type="number" class="form-control" id="calcAllowances" 
							       placeholder="수당을 입력하세요" value="0" min="0">
						</div>
						<button type="button" class="btn btn-primary w-100" onclick="calculatePayrollSimple()">
							<i class="fas fa-calculator me-1"></i>급여 계산하기
						</button>
					</div>
					<div class="col-md-6">
						<h6 class="mb-3">
							<i class="fas fa-chart-pie me-1"></i>계산 결과
						</h6>
						<div class="card">
							<div class="card-body">
								<div class="mb-3">
									<label class="form-label text-muted">조정된 기본급</label>
									<div class="h5 text-primary" id="calcResultBasePay">0원</div>
								</div>
								<div class="mb-3">
									<label class="form-label text-muted">초과근무수당</label>
									<div class="h5 text-info" id="calcResultOvertimePay">0원</div>
								</div>
								<div class="mb-3">
									<label class="form-label text-muted">상여금</label>
									<div class="h5 text-warning" id="calcResultBonus">0원</div>
								</div>
								<div class="mb-3">
									<label class="form-label text-muted">수당</label>
									<div class="h5 text-secondary" id="calcResultAllowances">0원</div>
								</div>
								<hr>
								<div class="mb-3">
									<label class="form-label text-muted">총 급여</label>
									<div class="h5 text-success" id="calcResultGrossPay">0원</div>
								</div>
								<div class="mb-3">
									<label class="form-label text-muted">국민연금 (4.5%)</label>
									<div class="h6 text-danger" id="calcResultNationalPension">0원</div>
								</div>
								<div class="mb-3">
									<label class="form-label text-muted">건강보험 (3.43%)</label>
									<div class="h6 text-danger" id="calcResultHealthInsurance">0원</div>
								</div>
								<div class="mb-3">
									<label class="form-label text-muted">고용보험 (0.8%)</label>
									<div class="h6 text-danger" id="calcResultEmploymentInsurance">0원</div>
								</div>
								<div class="mb-3">
									<label class="form-label text-muted">소득세 (3.0%)</label>
									<div class="h6 text-danger" id="calcResultIncomeTax">0원</div>
								</div>
								<hr>
								<div class="mb-3">
									<label class="form-label text-muted">총 공제액</label>
									<div class="h5 text-danger" id="calcResultTotalDeduction">0원</div>
								</div>
								<div class="mb-3">
									<label class="form-label fw-bold">실수령액</label>
									<div class="h4 text-success fw-bold" id="calcResultNetPay">0원</div>
								</div>
							</div>
						</div>
					</div>
				</div>
			</div>
			<div class="modal-footer">
				<button type="button" class="btn btn-secondary" data-bs-dismiss="modal">닫기</button>
				<button type="button" class="btn btn-outline-primary" onclick="resetCalculator()">
					<i class="fas fa-undo me-1"></i>초기화
				</button>
			</div>
		</div>
	</div>
</div>

<script>
// 급여 목록 검색
function searchPayrolls() {
    const searchType = document.getElementById('searchType').value;
    const searchKeyword = document.getElementById('searchKeyword').value;
    const departmentId = document.getElementById('departmentFilter').value;
    const year = document.getElementById('yearFilter').value;
    const month = document.getElementById('monthFilter').value;
    
    const url = new URL(window.location);
    url.searchParams.set('action', 'list');
    if (searchKeyword) url.searchParams.set('searchKeyword', searchKeyword);
    if (searchType) url.searchParams.set('searchType', searchType);
    if (departmentId) url.searchParams.set('departmentId', departmentId);
    if (year) url.searchParams.set('payYear', year);
    if (month) url.searchParams.set('payMonth', month);
    
    window.location.href = url.toString();
}

// 검색 초기화
function resetSearch() {
    document.getElementById('searchKeyword').value = '';
    document.getElementById('searchType').value = 'name';
    document.getElementById('departmentFilter').value = '';
    document.getElementById('yearFilter').value = new Date().getFullYear();
    document.getElementById('monthFilter').value = new Date().getMonth() + 1;
}

// 급여 등록 모달 열기
function openPayrollForm() {
    document.getElementById('payrollModalTitle').textContent = '급여 등록';
    document.getElementById('payrollForm').reset();
    document.getElementById('payrollId').value = '';
    document.getElementById('calculationResult').style.display = 'none';
    
    // 직원 목록 로드
    loadEmployees();
    
    const modal = new bootstrap.Modal(document.getElementById('payrollModal'));
    modal.show();
}

// 직원 목록 로드
function loadEmployees() {
    // 직원 목록 페이지와 동일한 조건으로 조회 (ACTIVE 상태)
    fetch('/MediFlow/hr/employee?action=list&format=json&status=ACTIVE')
        .then(response => response.json())
        .then(data => {
            const select = document.getElementById('employeeSelect');
            select.innerHTML = '<option value="">직원을 선택하세요</option>';
            
            console.log('로드된 직원 수:', data.length);
            
            data.forEach(employee => {
                const option = document.createElement('option');
                option.value = employee.employee_id;
                option.textContent = `${employee.name} (${employee.emp_no}) - ${employee.dept_name}`;
                select.appendChild(option);
            });
        })
        .catch(error => {
            console.error('직원 목록 로드 실패:', error);
            alert('직원 목록을 불러오는데 실패했습니다.');
        });
}

// 근무일수 자동 계산 함수
function calculateWorkingDays() {
	const employeeId = document.getElementById('employeeSelect').value;
	const payYear = document.getElementById('payYear').value;
	const payMonth = document.getElementById('payMonth').value;
	
	if (!employeeId) {
		alert('직원을 선택해주세요.');
		return;
	}
	
	// 로딩 표시
	const workingDaysInput = document.getElementById('workingDays');
	const workingDaysInfo = document.getElementById('workingDaysInfo');
	workingDaysInput.disabled = true;
	workingDaysInfo.innerHTML = '<i class="fas fa-spinner fa-spin"></i> 근무일수 계산 중...';
	
	// API 호출
	fetch('/MediFlow/hr/payroll?action=calculateWorkingDays', {
		method: 'POST',
		headers: {
			'Content-Type': 'application/x-www-form-urlencoded',
		},
		body: new URLSearchParams({
			employeeId: employeeId,
			payYear: payYear,
			payMonth: payMonth
		})
	})
	.then(response => response.json())
	.then(data => {
		workingDaysInput.disabled = false;
		
		if (data.success) {
			workingDaysInput.value = data.workingDays;
			workingDaysInfo.innerHTML = '<i class="fas fa-check text-success"></i> ' + data.message + 
				' (입사일 기반, 주말 제외)';
		} else {
			workingDaysInfo.innerHTML = '<i class="fas fa-exclamation-triangle text-warning"></i> ' + data.message;
		}
	})
	.catch(error => {
		console.error('근무일수 계산 오류:', error);
		workingDaysInput.disabled = false;
		workingDaysInfo.innerHTML = '<i class="fas fa-exclamation-triangle text-danger"></i> 계산 중 오류가 발생했습니다.';
	});
}

// 급여 계산
function calculatePayroll() {
    const formData = new FormData(document.getElementById('payrollForm'));
    
    fetch('/MediFlow/hr/payroll?action=calculate', {
        method: 'POST',
        body: formData
    })
    .then(response => response.json())
    .then(data => {
        if (data.error) {
            alert('급여 계산 중 오류가 발생했습니다: ' + data.message);
            return;
        }
        
        // 계산 결과 표시
        document.getElementById('resultBasePay').value = formatCurrency(data.adjustedBaseSalary);
        document.getElementById('resultOvertimePay').value = formatCurrency(data.overtimePay);
        document.getElementById('resultTotalDeduction').value = formatCurrency(data.totalDeduction);
        document.getElementById('resultNetPay').value = formatCurrency(data.netPay);
        
        document.getElementById('calculationResult').style.display = 'block';
    })
    .catch(error => {
        console.error('급여 계산 실패:', error);
        alert('급여 계산에 실패했습니다.');
    });
}

// 급여 저장
function savePayroll() {
    const formData = new FormData(document.getElementById('payrollForm'));
    
    // 계산 결과 값들도 추가
    formData.append('basePay', document.getElementById('resultBasePay').value.replace(/[^\d]/g, ''));
    formData.append('overtimePay', document.getElementById('resultOvertimePay').value.replace(/[^\d]/g, ''));
    formData.append('totalDeduction', document.getElementById('resultTotalDeduction').value.replace(/[^\d]/g, ''));
    formData.append('netPay', document.getElementById('resultNetPay').value.replace(/[^\d]/g, ''));
    
    // payrollId가 있으면 수정, 없으면 새 등록
    const payrollId = document.getElementById('payrollId').value;
    const action = payrollId ? 'update' : 'save';
    
    fetch('/MediFlow/hr/payroll?action=' + action, {
        method: 'POST',
        body: formData
    })
    .then(response => response.json())
    .then(data => {
        if (data.success) {
            alert(payrollId ? '급여가 성공적으로 수정되었습니다.' : '급여가 성공적으로 저장되었습니다.');
            location.reload();
        } else {
            alert((payrollId ? '급여 수정' : '급여 저장') + '에 실패했습니다: ' + data.message);
        }
    })
    .catch(error => {
        console.error('급여 저장/수정 실패:', error);
        alert('급여 저장/수정에 실패했습니다.');
    });
}

// 급여 자동 생성 (급여 미등록 직원용)
function generatePayroll(employeeId, employeeName, empNo) {
    if (!confirm(`"${employeeName}" 직원의 급여를 자동으로 생성하시겠습니까?\n\n자동 계산 내용:\n• 근무일수: 입사일 기반 자동 계산\n• 초과근무수당: 직급별 배율 자동 적용\n• 상여금: 기본급의 50% + 분기별 10% + 근속연수 보너스`)) {
        return;
    }
    
    // 현재 년도와 월 가져오기
    const currentYear = new Date().getFullYear();
    const currentMonth = new Date().getMonth() + 1;
    
    // 로딩 표시
    const button = event.target.closest('button');
    const originalContent = button.innerHTML;
    button.disabled = true;
    button.innerHTML = '<i class="fas fa-spinner fa-spin"></i>';
    
    console.log('급여 자동 생성 시작:', { employeeId, employeeName, empNo, currentYear, currentMonth });
    
    // 새로운 generatePayroll 액션 사용
    fetch('/MediFlow/hr/payroll?action=generatePayroll', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: new URLSearchParams({
            employeeId: employeeId,
            payYear: currentYear,
            payMonth: currentMonth
        })
    })
    .then(response => {
        console.log('Response status:', response.status);
        if (!response.ok) {
            throw new Error(`HTTP error! status: ${response.status}`);
        }
        return response.text().then(text => {
            console.log('Response text:', text);
            try {
                return JSON.parse(text);
            } catch (e) {
                console.error('JSON parse error:', e);
                throw new Error('서버에서 JSON이 아닌 응답을 받았습니다: ' + text.substring(0, 200));
            }
        });
    })
    .then(data => {
        console.log('급여 자동 생성 결과:', data);
        if (data.success) {
            alert(`"${employeeName}" 직원의 급여가 성공적으로 생성되었습니다!`);
            location.reload();
        } else {
            throw new Error('급여 생성 실패: ' + data.message);
        }
    })
    .catch(error => {
        console.error('급여 자동 생성 실패:', error);
        alert('급여 자동 생성에 실패했습니다: ' + error.message);
    })
    .finally(() => {
        // 버튼 상태 복원
        button.disabled = false;
        button.innerHTML = originalContent;
    });
}

// 급여 상세보기
function viewPayrollDetail(payrollId) {
    if (!payrollId || payrollId === 'undefined' || payrollId === 'null') {
        alert('급여 정보가 없습니다. 먼저 급여를 생성해주세요.');
        return;
    }
    window.open('/MediFlow/hr/payroll?action=detail&payrollId=' + payrollId, '_blank');
}

// 급여 수정
function editPayroll(payrollId) {
    if (!payrollId || payrollId === 'undefined' || payrollId === 'null') {
        alert('급여 정보가 없습니다. 먼저 급여를 생성해주세요.');
        return;
    }
    // 기존 급여 데이터 조회
    fetch('/MediFlow/hr/payroll?action=detail&payrollId=' + payrollId + '&format=json')
        .then(response => response.json())
        .then(data => {
            if (data.success) {
                const payroll = data.payroll;
                
                // 모달 제목 변경
                document.getElementById('payrollModalTitle').textContent = '급여 수정';
                
                // 폼에 기존 데이터 설정
                document.getElementById('payrollId').value = payroll.payroll_id;
                document.getElementById('payYear').value = payroll.pay_year;
                document.getElementById('payMonth').value = payroll.pay_month;
                document.getElementById('workingDays').value = '22'; // 기본값
                document.getElementById('overtimeHours').value = '0';
                document.getElementById('bonus').value = payroll.bonus || '0';
                document.getElementById('allowances').value = '0';
                
                // 직원 선택 (기존 직원으로 설정)
                const employeeSelect = document.getElementById('employeeSelect');
                employeeSelect.innerHTML = `<option value="${payroll.employee_id}" selected>${payroll.employee_name} (${payroll.emp_no}) - ${payroll.dept_name}</option>`;
                
                // 계산 결과 표시
                document.getElementById('resultBasePay').value = formatCurrency(payroll.base_pay);
                document.getElementById('resultOvertimePay').value = formatCurrency(payroll.overtime_pay);
                document.getElementById('resultTotalDeduction').value = formatCurrency(payroll.total_deduction);
                document.getElementById('resultNetPay').value = formatCurrency(payroll.net_pay);
                document.getElementById('calculationResult').style.display = 'block';
                
                // 모달 열기
                const modal = new bootstrap.Modal(document.getElementById('payrollModal'));
                modal.show();
            } else {
                alert('급여 정보를 불러오는데 실패했습니다.');
            }
        })
        .catch(error => {
            console.error('급여 정보 조회 실패:', error);
            alert('급여 정보를 불러오는데 실패했습니다.');
        });
}

// 급여 승인
function approvePayroll(payrollId) {
    if (!payrollId || payrollId === 'undefined' || payrollId === 'null') {
        alert('급여 정보가 없습니다. 먼저 급여를 생성해주세요.');
        return;
    }
    if (!confirm('이 급여를 승인하시겠습니까?')) return;
    
    fetch('/MediFlow/hr/payroll?action=approve&payrollId=' + payrollId)
        .then(response => response.json())
        .then(data => {
            if (data.success) {
                alert('급여가 승인되었습니다.');
                location.reload();
            } else {
                alert('급여 승인에 실패했습니다: ' + data.message);
            }
        })
        .catch(error => {
            console.error('급여 승인 실패:', error);
            alert('급여 승인에 실패했습니다.');
        });
}

// 급여 지급완료 처리
function markAsPaid(payrollId) {
    if (!payrollId || payrollId === 'undefined' || payrollId === 'null') {
        alert('급여 정보가 없습니다. 먼저 급여를 생성해주세요.');
        return;
    }
    if (!confirm('이 급여를 지급완료로 처리하시겠습니까?')) return;
    
    fetch('/MediFlow/hr/payroll?action=markAsPaid&payrollId=' + payrollId)
        .then(response => response.json())
        .then(data => {
            if (data.success) {
                alert('급여 지급이 완료되었습니다.');
                location.reload();
            } else {
                alert('급여 지급완료 처리에 실패했습니다: ' + data.message);
            }
        })
        .catch(error => {
            console.error('급여 지급완료 처리 실패:', error);
            alert('급여 지급완료 처리에 실패했습니다.');
        });
}

// 급여명세서 생성
function generatePayslip(payrollId) {
    if (!payrollId || payrollId === 'undefined' || payrollId === 'null') {
        alert('급여 정보가 없습니다. 먼저 급여를 생성해주세요.');
        return;
    }
    window.open('/MediFlow/hr/payroll?action=payslip&payrollId=' + payrollId, '_blank');
}

// 급여 삭제
function deletePayroll(payrollId) {
    if (!payrollId || payrollId === 'undefined' || payrollId === 'null') {
        alert('급여 정보가 없습니다. 먼저 급여를 생성해주세요.');
        return;
    }
    if (!confirm('이 급여를 삭제하시겠습니까?')) return;
    
    fetch('/MediFlow/hr/payroll?action=delete&payrollId=' + payrollId)
        .then(response => response.json())
        .then(data => {
            if (data.success) {
                alert('급여가 삭제되었습니다.');
                location.reload();
            } else {
                alert('급여 삭제에 실패했습니다: ' + data.message);
            }
        })
        .catch(error => {
            console.error('급여 삭제 실패:', error);
            alert('급여 삭제에 실패했습니다.');
        });
}

// CSV 내보내기
function exportToPDF() {
    // 서버 사이드에서 CSV 생성 요청
    const year = document.getElementById('yearFilter').value;
    const month = document.getElementById('monthFilter').value;
    
    // 서버로 CSV 생성 요청
    fetch(`/MediFlow/hr/payroll?action=exportPDF&year=${year}&month=${month}`, {
        method: 'GET',
        headers: {
            'Accept': 'application/pdf'
        }
    })
    .then(response => {
        if (!response.ok) {
            throw new Error('CSV 생성에 실패했습니다.');
        }
        return response.blob();
    })
    .then(blob => {
        // CSV 파일 다운로드
        const url = window.URL.createObjectURL(blob);
        const a = document.createElement('a');
        a.style.display = 'none';
        a.href = url;
        a.download = `급여목록_${year}년${month}월.csv`;
        document.body.appendChild(a);
        a.click();
        window.URL.revokeObjectURL(url);
        document.body.removeChild(a);
    })
    .catch(error => {
        console.error('CSV 내보내기 실패:', error);
        alert('CSV 내보내기에 실패했습니다: ' + error.message);
    });
}

// 통화 포맷팅
function formatCurrency(amount) {
    return new Intl.NumberFormat('ko-KR').format(amount) + '원';
}

// 급여 계산기 모달 열기
function openPayrollCalculator() {
    const modal = new bootstrap.Modal(document.getElementById('payrollCalculatorModal'));
    modal.show();
}

// 간단한 급여 계산 (클라이언트 사이드)
function calculatePayrollSimple() {
    // 입력값 가져오기
    const baseSalary = parseFloat(document.getElementById('calcBaseSalary').value) || 0;
    const workingDays = parseFloat(document.getElementById('calcWorkingDays').value) || 22;
    const overtimeHours = parseFloat(document.getElementById('calcOvertimeHours').value) || 0;
    const bonus = parseFloat(document.getElementById('calcBonus').value) || 0;
    const allowances = parseFloat(document.getElementById('calcAllowances').value) || 0;
    
    // 조정된 기본급 계산 (근무일수 기준)
    const adjustedBaseSalary = (baseSalary * workingDays) / 22;
    
    // 시간당 임금 계산 (월 176시간 기준)
    const hourlyRate = adjustedBaseSalary / 176;
    
    // 초과근무수당 계산 (1.5배율 적용)
    const overtimePay = hourlyRate * overtimeHours * 1.5;
    
    // 총 급여 계산
    const grossPay = adjustedBaseSalary + overtimePay + bonus + allowances;
    
    // 공제액 계산
    const nationalPension = Math.round(adjustedBaseSalary * 0.045); // 국민연금 4.5%
    const healthInsurance = Math.round(adjustedBaseSalary * 0.0343); // 건강보험 3.43%
    const employmentInsurance = Math.round(adjustedBaseSalary * 0.008); // 고용보험 0.8%
    const incomeTax = Math.round(adjustedBaseSalary * 0.03); // 소득세 3.0%
    
    const totalDeduction = nationalPension + healthInsurance + employmentInsurance + incomeTax;
    
    // 실수령액 계산
    const netPay = grossPay - totalDeduction;
    
    // 결과 표시
    document.getElementById('calcResultBasePay').textContent = formatCurrency(adjustedBaseSalary);
    document.getElementById('calcResultOvertimePay').textContent = formatCurrency(overtimePay);
    document.getElementById('calcResultBonus').textContent = formatCurrency(bonus);
    document.getElementById('calcResultAllowances').textContent = formatCurrency(allowances);
    document.getElementById('calcResultGrossPay').textContent = formatCurrency(grossPay);
    document.getElementById('calcResultNationalPension').textContent = formatCurrency(nationalPension);
    document.getElementById('calcResultHealthInsurance').textContent = formatCurrency(healthInsurance);
    document.getElementById('calcResultEmploymentInsurance').textContent = formatCurrency(employmentInsurance);
    document.getElementById('calcResultIncomeTax').textContent = formatCurrency(incomeTax);
    document.getElementById('calcResultTotalDeduction').textContent = formatCurrency(totalDeduction);
    document.getElementById('calcResultNetPay').textContent = formatCurrency(netPay);
}

// 계산기 초기화
function resetCalculator() {
    document.getElementById('calcBaseSalary').value = '3000000';
    document.getElementById('calcWorkingDays').value = '22';
    document.getElementById('calcOvertimeHours').value = '0';
    document.getElementById('calcBonus').value = '0';
    document.getElementById('calcAllowances').value = '0';
    
    // 결과 초기화
    document.getElementById('calcResultBasePay').textContent = '0원';
    document.getElementById('calcResultOvertimePay').textContent = '0원';
    document.getElementById('calcResultBonus').textContent = '0원';
    document.getElementById('calcResultAllowances').textContent = '0원';
    document.getElementById('calcResultGrossPay').textContent = '0원';
    document.getElementById('calcResultNationalPension').textContent = '0원';
    document.getElementById('calcResultHealthInsurance').textContent = '0원';
    document.getElementById('calcResultEmploymentInsurance').textContent = '0원';
    document.getElementById('calcResultIncomeTax').textContent = '0원';
    document.getElementById('calcResultTotalDeduction').textContent = '0원';
    document.getElementById('calcResultNetPay').textContent = '0원';
}

// 관리자 전용 기능 메시지 표시
function showAdminOnlyMessage() {
    alert('관리자권한으로만 승인 가능합니다.');
}

// 관리자/매니저 전용 기능 메시지 표시
function showManagerOnlyMessage(action) {
    let message = '';
    switch(action) {
        case '수정':
            message = '급여 수정은 관리자 또는 매니저 권한이 필요합니다.';
            break;
        default:
            message = '이 기능은 관리자 또는 매니저 권한이 필요합니다.';
    }
    alert(message);
}

// 일괄 승인 함수
function approveAllPayrolls() {
    if (!confirm('현재 월의 모든 "계산완료" 상태 급여를 일괄 승인하시겠습니까?')) {
        return;
    }
    
    const payYear = document.getElementById('yearFilter').value || new Date().getFullYear();
    const payMonth = document.getElementById('monthFilter').value || (new Date().getMonth() + 1);
    
    fetch('${pageContext.request.contextPath}/hr/payroll?action=approveAll&payYear=' + payYear + '&payMonth=' + payMonth, {
        method: 'GET',
        headers: {
            'Content-Type': 'application/json'
        }
    })
    .then(response => response.json())
    .then(data => {
        if (data.success) {
            alert(data.message);
            location.reload(); // 페이지 새로고침
        } else {
            alert('일괄 승인 실패: ' + data.message);
        }
    })
    .catch(error => {
        console.error('일괄 승인 오류:', error);
        alert('일괄 승인 중 오류가 발생했습니다.');
    });
}

// 일괄 급여 생성 함수
function generateAllPayrolls() {
    if (!confirm('현재 월의 모든 "급여 미등록" 직원의 급여를 일괄 생성하시겠습니까?\n\n자동 계산 내용:\n• 근무일수: 입사일 기반 자동 계산\n• 초과근무수당: 직급별 배율 자동 적용\n• 상여금: 기본급의 50% + 분기별 10% + 근속연수 보너스')) {
        return;
    }
    
    const payYear = document.getElementById('yearFilter').value || new Date().getFullYear();
    const payMonth = document.getElementById('monthFilter').value || (new Date().getMonth() + 1);
    
    // 로딩 표시
    const button = event.target.closest('button');
    const originalContent = button.innerHTML;
    button.disabled = true;
    button.innerHTML = '<i class="fas fa-spinner fa-spin"></i> 처리 중...';
    
    fetch('${pageContext.request.contextPath}/hr/payroll?action=generateAllPayrolls&payYear=' + payYear + '&payMonth=' + payMonth, {
        method: 'GET',
        headers: {
            'Content-Type': 'application/json'
        }
    })
    .then(response => response.json())
    .then(data => {
        if (data.success) {
            alert(data.message);
            if (data.failedEmployees && data.failedEmployees.length > 0) {
                alert('실패한 직원: ' + data.failedEmployees.join(', '));
            }
            location.reload(); // 페이지 새로고침
        } else {
            alert('일괄 급여 생성 실패: ' + data.message);
        }
    })
    .catch(error => {
        console.error('일괄 급여 생성 오류:', error);
        alert('일괄 급여 생성 중 오류가 발생했습니다.');
    })
    .finally(() => {
        // 버튼 상태 복원
        button.disabled = false;
        button.innerHTML = originalContent;
    });
}

// 페이지 로드 시 초기화
document.addEventListener('DOMContentLoaded', function() {
    // 검색 필터 변경 시 자동 검색
    document.getElementById('yearFilter').addEventListener('change', searchPayrolls);
    document.getElementById('monthFilter').addEventListener('change', searchPayrolls);
    document.getElementById('departmentFilter').addEventListener('change', searchPayrolls);
    
    // 직원 선택 시 자동으로 근무일수 계산
    const employeeSelect = document.getElementById('employeeSelect');
    if (employeeSelect) {
        employeeSelect.addEventListener('change', function() {
            const selectedOption = this.options[this.selectedIndex];
            if (selectedOption && selectedOption.value) {
                // 직원 선택 시 자동으로 근무일수 계산
                setTimeout(() => {
                    calculateWorkingDays();
                }, 100);
            }
        });
    }
});
</script>

<%@ include file="/jsp/common/footer.jsp"%>