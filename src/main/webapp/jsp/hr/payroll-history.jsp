<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core"%>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt"%>
<%@ include file="/jsp/common/header.jsp"%>

<style>
.card {
    box-shadow: 0 0.125rem 0.25rem rgba(0, 0, 0, 0.075);
    border: 1px solid rgba(0, 0, 0, 0.125);
}

.table-dark th {
    background-color: #0d6efd;
    border-color: #0d6efd;
    color: white;
    font-weight: 600;
}

.badge {
    font-size: 0.75em;
    padding: 0.35em 0.65em;
}

.status-calculated { background-color: #17a2b8; }
.status-approved { background-color: #ffc107; color: #212529; }
.status-paid { background-color: #28a745; }
</style>

<!-- 성공/오류 메시지 표시 -->
<c:if test="${not empty successMessage}">
<div class="alert alert-success alert-dismissible fade show" role="alert">
    <i class="fas fa-check-circle me-2"></i>${successMessage}
    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
</div>
</c:if>

<c:if test="${not empty errorMessage}">
<div class="alert alert-danger alert-dismissible fade show" role="alert">
    <i class="fas fa-exclamation-triangle me-2"></i>${errorMessage}
    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
</div>
</c:if>

<!-- 급여 지급 내역 카드 -->
<div class="card shadow-sm mb-4">
    <div class="card-header d-flex justify-content-between align-items-center">
        <h5 class="mb-0">
            <i class="fas fa-history me-2"></i>${searchPayYear}년 ${searchPayMonth}월 급여 지급 내역
        </h5>
        <div class="btn-group">
            <a href="${pageContext.request.contextPath}/hr/payroll" class="btn btn-outline-secondary btn-sm">
                <i class="fas fa-arrow-left me-1"></i>급여 계산으로
            </a>
            <button type="button" class="btn btn-success btn-sm" onclick="approvePayroll()">
                <i class="fas fa-check me-1"></i>급여 승인
            </button>
            <button type="button" class="btn btn-primary btn-sm" onclick="markAsPaid()">
                <i class="fas fa-money-bill-wave me-1"></i>지급 완료
            </button>
        </div>
    </div>

    <!-- 검색 및 필터 영역 -->
    <div class="card-body border-bottom">
        <form method="get" action="${pageContext.request.contextPath}/hr/payroll" class="row g-3 justify-content-center">
            <input type="hidden" name="action" value="history">
            <div class="col-md-2">
                <label class="form-label">급여 연도</label> 
                <select name="payYear" class="form-select">
                    <option value="2023" ${searchPayYear == 2023 ? 'selected' : ''}>2023년</option>
                    <option value="2024" ${searchPayYear == 2024 ? 'selected' : ''}>2024년</option>
                    <option value="2025" ${searchPayYear == 2025 ? 'selected' : ''}>2025년</option>
                    <option value="2026" ${searchPayYear == 2026 ? 'selected' : ''}>2026년</option>
                </select>
            </div>
            <div class="col-md-2">
                <label class="form-label">급여 월</label> 
                <select name="payMonth" class="form-select">
                    <c:forEach var="i" begin="1" end="12">
                        <option value="${i}" ${searchPayMonth == i ? 'selected' : ''}>${i}월</option>
                    </c:forEach>
                </select>
            </div>
            <div class="col-md-3">
                <label class="form-label">부서</label> 
                <select name="departmentId" class="form-select">
                    <option value="">전체 부서</option>
                    <c:forEach var="dept" items="${departments}">
                        <option value="${dept.department_id}" ${departmentId == dept.department_id ? 'selected' : ''}>
                            ${dept.dept_name}</option>
                    </c:forEach>
                </select>
            </div>
            <div class="col-md-2">
                <label class="form-label">&nbsp;</label>
                <div class="d-grid">
                    <button type="submit" class="btn btn-outline-primary btn-sm">
                        <i class="fas fa-search me-1"></i>조회
                    </button>
                </div>
            </div>
        </form>
    </div>
</div>

<!-- 급여 통계 카드 -->
<c:if test="${not empty payrollStatistics}">
<div class="row mb-4">
    <div class="col-md-3">
        <div class="card border-primary">
            <div class="card-body text-center">
                <h6 class="card-title text-primary">총 직원 수</h6>
                <h3 class="text-primary">${payrollStatistics.total_employees}명</h3>
            </div>
        </div>
    </div>
    <div class="col-md-3">
        <div class="card border-success">
            <div class="card-body text-center">
                <h6 class="card-title text-success">총 지급액</h6>
                <h3 class="text-success">
                    <fmt:formatNumber value="${payrollStatistics.total_net_pay}" pattern="#,###" />원
                </h3>
            </div>
        </div>
    </div>
    <div class="col-md-3">
        <div class="card border-info">
            <div class="card-body text-center">
                <h6 class="card-title text-info">평균 급여</h6>
                <h3 class="text-info">
                    <fmt:formatNumber value="${payrollStatistics.avg_net_pay}" pattern="#,###" />원
                </h3>
            </div>
        </div>
    </div>
    <div class="col-md-3">
        <div class="card border-warning">
            <div class="card-body text-center">
                <h6 class="card-title text-warning">총 공제액</h6>
                <h3 class="text-warning">
                    <fmt:formatNumber value="${payrollStatistics.total_deduction}" pattern="#,###" />원
                </h3>
            </div>
        </div>
    </div>
</div>
</c:if>

<!-- 급여 지급 내역 테이블 -->
<div class="card shadow-sm">
    <div class="card-header">
        <h6 class="mb-0"><i class="fas fa-list me-2"></i>급여 지급 상세 내역</h6>
    </div>
    <div class="card-body">
        <div class="table-responsive">
            <table class="table table-hover">
                <thead class="table-dark">
                    <tr>
                        <th>사번</th>
                        <th>이름</th>
                        <th>부서</th>
                        <th>직급</th>
                        <th>기본급</th>
                        <th>초과근무수당</th>
                        <th>보너스</th>
                        <th>공제액</th>
                        <th>실수령액</th>
                        <th>상태</th>
                        <th>계산일</th>
                    </tr>
                </thead>
                <tbody>
                    <c:choose>
                        <c:when test="${not empty payrollHistory}">
                            <c:forEach var="payroll" items="${payrollHistory}" varStatus="status">
                                <tr class="${status.index % 2 == 0 ? 'table-row-light' : 'table-row-gray'}">
                                    <td><code class="text-primary">${payroll.emp_no}</code></td>
                                    <td><strong>${payroll.employee_name}</strong></td>
                                    <td><span class="badge bg-info text-dark">${payroll.dept_name}</span></td>
                                    <td><span class="badge bg-secondary">${payroll.position_name}</span></td>
                                    <td>
                                        <fmt:formatNumber value="${payroll.base_pay}" pattern="#,###" />원
                                    </td>
                                    <td>
                                        <fmt:formatNumber value="${payroll.overtime_pay}" pattern="#,###" />원
                                    </td>
                                    <td>
                                        <fmt:formatNumber value="${payroll.bonus}" pattern="#,###" />원
                                    </td>
                                    <td>
                                        <span class="text-danger">
                                            <fmt:formatNumber value="${payroll.total_deduction}" pattern="#,###" />원
                                        </span>
                                    </td>
                                    <td>
                                        <strong class="text-success">
                                            <fmt:formatNumber value="${payroll.net_pay}" pattern="#,###" />원
                                        </strong>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${payroll.status == 'CALCULATED'}">
                                                <span class="badge status-calculated">계산완료</span>
                                            </c:when>
                                            <c:when test="${payroll.status == 'APPROVED'}">
                                                <span class="badge status-approved">승인완료</span>
                                            </c:when>
                                            <c:when test="${payroll.status == 'PAID'}">
                                                <span class="badge status-paid">지급완료</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-secondary">${payroll.status}</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <small class="text-muted">
                                            <fmt:formatDate value="${payroll.created_date}" pattern="MM/dd HH:mm"/>
                                        </small>
                                    </td>
                                </tr>
                            </c:forEach>
                        </c:when>
                        <c:otherwise>
                            <tr>
                                <td colspan="11" class="text-center text-muted py-5">
                                    <i class="fas fa-file-invoice-dollar fa-2x mb-3 d-block"></i>
                                    해당 기간의 급여 지급 내역이 없습니다.<br>
                                    <small>급여 계산을 먼저 진행해주세요.</small>
                                </td>
                            </tr>
                        </c:otherwise>
                    </c:choose>
                </tbody>
            </table>
        </div>
    </div>
</div>

<!-- 부서별 급여 통계 -->
<c:if test="${not empty deptStatistics}">
<div class="card shadow-sm mt-4">
    <div class="card-header">
        <h6 class="mb-0"><i class="fas fa-chart-bar me-2"></i>부서별 급여 통계</h6>
    </div>
    <div class="card-body">
        <div class="table-responsive">
            <table class="table table-sm">
                <thead class="table-light">
                    <tr>
                        <th>부서</th>
                        <th>직원 수</th>
                        <th>총 기본급</th>
                        <th>총 초과근무수당</th>
                        <th>총 보너스</th>
                        <th>총 공제액</th>
                        <th>총 실수령액</th>
                        <th>평균 급여</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach var="dept" items="${deptStatistics}">
                        <tr>
                            <td><strong>${dept.dept_name}</strong></td>
                            <td>${dept.employee_count}명</td>
                            <td><fmt:formatNumber value="${dept.total_base_pay}" pattern="#,###" />원</td>
                            <td><fmt:formatNumber value="${dept.total_overtime_pay}" pattern="#,###" />원</td>
                            <td><fmt:formatNumber value="${dept.total_bonus}" pattern="#,###" />원</td>
                            <td><fmt:formatNumber value="${dept.total_deduction}" pattern="#,###" />원</td>
                            <td><strong><fmt:formatNumber value="${dept.total_net_pay}" pattern="#,###" />원</strong></td>
                            <td><fmt:formatNumber value="${dept.avg_net_pay}" pattern="#,###" />원</td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
    </div>
</div>
</c:if>

<script>
// 급여 승인 처리
function approvePayroll() {
    if (!confirm('${searchPayYear}년 ${searchPayMonth}월 급여를 승인하시겠습니까?')) {
        return;
    }
    
    var form = document.createElement('form');
    form.method = 'POST';
    form.action = '${pageContext.request.contextPath}/hr/payroll';
    
    var actionInput = document.createElement('input');
    actionInput.type = 'hidden';
    actionInput.name = 'action';
    actionInput.value = 'approve';
    form.appendChild(actionInput);
    
    var yearInput = document.createElement('input');
    yearInput.type = 'hidden';
    yearInput.name = 'payYear';
    yearInput.value = '${searchPayYear}';
    form.appendChild(yearInput);
    
    var monthInput = document.createElement('input');
    monthInput.type = 'hidden';
    monthInput.name = 'payMonth';
    monthInput.value = '${searchPayMonth}';
    form.appendChild(monthInput);
    
    document.body.appendChild(form);
    form.submit();
}

// 급여 지급 완료 처리
function markAsPaid() {
    if (!confirm('${searchPayYear}년 ${searchPayMonth}월 급여 지급을 완료 처리하시겠습니까?')) {
        return;
    }
    
    var form = document.createElement('form');
    form.method = 'POST';
    form.action = '${pageContext.request.contextPath}/hr/payroll';
    
    var actionInput = document.createElement('input');
    actionInput.type = 'hidden';
    actionInput.name = 'action';
    actionInput.value = 'markAsPaid';
    form.appendChild(actionInput);
    
    var yearInput = document.createElement('input');
    yearInput.type = 'hidden';
    yearInput.name = 'payYear';
    yearInput.value = '${searchPayYear}';
    form.appendChild(yearInput);
    
    var monthInput = document.createElement('input');
    monthInput.type = 'hidden';
    monthInput.name = 'payMonth';
    monthInput.value = '${searchPayMonth}';
    form.appendChild(monthInput);
    
    document.body.appendChild(form);
    form.submit();
}
</script>

<%@ include file="/jsp/common/footer.jsp"%>
