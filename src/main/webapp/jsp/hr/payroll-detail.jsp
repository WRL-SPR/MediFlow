<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ include file="/jsp/common/header.jsp" %>

<%
// 모델 데이터 가져오기
@SuppressWarnings("unchecked")
java.util.Map<String, Object> payroll = (java.util.Map<String, Object>) request.getAttribute("payroll");
String errorMessage = (String) request.getAttribute("errorMessage");
%>

<!-- 에러 메시지 -->
<c:if test="${not empty errorMessage}">
<div class="alert alert-danger alert-dismissible fade show" role="alert">
    <i class="fas fa-exclamation-triangle me-2"></i>${errorMessage}
    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
</div>
</c:if>

<!-- 급여 상세 정보 -->
<div class="card shadow-sm">
    <div class="card-header d-flex justify-content-between align-items-center">
        <h5 class="mb-0">
            <i class="fas fa-file-invoice me-2"></i>급여 상세 정보
        </h5>
        <div class="btn-group">
            <a class="btn btn-outline-secondary btn-sm" href="${pageContext.request.contextPath}/hr/payroll">
                <i class="fas fa-arrow-left me-1"></i>목록으로
            </a>
            <c:if test="${not empty payroll}">
                <!-- 수정 - ADMIN, MANAGER만 가능 -->
                <c:choose>
                    <c:when test="${sessionScope.user.role == 'ADMIN' || sessionScope.user.role == 'MANAGER'}">
                        <a class="btn btn-outline-warning btn-sm" 
                           href="${pageContext.request.contextPath}/hr/payroll?action=edit&payrollId=${payroll.payroll_id}">
                            <i class="fas fa-edit me-1"></i>수정
                        </a>
                    </c:when>
                    <c:otherwise>
                        <button type="button" class="btn btn-outline-secondary btn-sm"
                                onclick="showManagerOnlyMessage('수정')"
                                title="수정 (관리자/매니저만 가능)">
                            <i class="fas fa-edit me-1"></i>수정
                        </button>
                    </c:otherwise>
                </c:choose>
                <button type="button" class="btn btn-outline-info btn-sm" onclick="printPayroll()">
                    <i class="fas fa-print me-1"></i>인쇄
                </button>
            </c:if>
        </div>
    </div>
    <div class="card-body">
        <c:choose>
            <c:when test="${empty payroll}">
                <!-- 급여 정보가 없는 경우 -->
                <div class="text-center py-5">
                    <i class="fas fa-file-invoice fa-3x text-muted mb-3"></i>
                    <h5 class="text-muted">급여 정보를 찾을 수 없습니다.</h5>
                    <p class="text-muted">급여 목록에서 확인할 급여를 선택해주세요.</p>
                    <a href="${pageContext.request.contextPath}/hr/payroll" class="btn btn-primary">
                        <i class="fas fa-list me-1"></i>급여 목록
                    </a>
                </div>
            </c:when>
            <c:otherwise>
                <!-- 급여 상세 정보 -->
                <div class="row">
                    <!-- 직원 정보 -->
                    <div class="col-md-6">
                        <div class="card bg-light">
                            <div class="card-header">
                                <h6 class="mb-0"><i class="fas fa-user me-2"></i>직원 정보</h6>
                            </div>
                            <div class="card-body">
                                <div class="row">
                                    <div class="col-6">
                                        <label class="form-label fw-bold">사번</label>
                                        <p class="form-control-plaintext">
                                            <code class="text-primary">${payroll.emp_no}</code>
                                        </p>
                                    </div>
                                    <div class="col-6">
                                        <label class="form-label fw-bold">이름</label>
                                        <p class="form-control-plaintext">
                                            <strong>${payroll.employee_name}</strong>
                                        </p>
                                    </div>
                                    <div class="col-6">
                                        <label class="form-label fw-bold">부서</label>
                                        <p class="form-control-plaintext">${payroll.dept_name}</p>
                                    </div>
                                    <div class="col-6">
                                        <label class="form-label fw-bold">직책</label>
                                        <p class="form-control-plaintext">${payroll.position_name}</p>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                    
                    <!-- 급여 기간 정보 -->
                    <div class="col-md-6">
                        <div class="card bg-light">
                            <div class="card-header">
                                <h6 class="mb-0"><i class="fas fa-calendar me-2"></i>급여 기간</h6>
                            </div>
                            <div class="card-body">
                                <div class="row">
                                    <div class="col-6">
                                        <label class="form-label fw-bold">급여 년도</label>
                                        <p class="form-control-plaintext">${payroll.pay_year}년</p>
                                    </div>
                                    <div class="col-6">
                                        <label class="form-label fw-bold">급여 월</label>
                                        <p class="form-control-plaintext">${payroll.pay_month}월</p>
                                    </div>
                                    <div class="col-6">
                                        <label class="form-label fw-bold">생성일</label>
                                        <p class="form-control-plaintext">
                                            <fmt:formatDate value="${payroll.created_date}" pattern="yyyy-MM-dd HH:mm"/>
                                        </p>
                                    </div>
                                    <div class="col-6">
                                        <label class="form-label fw-bold">현재 상태</label>
                                        <p class="form-control-plaintext">
                                            <c:choose>
                                                <c:when test="${payroll.status == 'CALCULATED'}">
                                                    <span class="badge bg-info">계산완료</span>
                                                </c:when>
                                                <c:when test="${payroll.status == 'APPROVED'}">
                                                    <span class="badge bg-success">승인완료</span>
                                                </c:when>
                                                <c:when test="${payroll.status == 'PAID'}">
                                                    <span class="badge bg-secondary">지급완료</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge bg-secondary">${payroll.status}</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </p>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                
                <!-- 급여 상세 내역 -->
                <div class="row mt-4">
                    <div class="col-md-12">
                        <div class="card">
                            <div class="card-header">
                                <h6 class="mb-0"><i class="fas fa-receipt me-2"></i>급여 상세 내역</h6>
                            </div>
                            <div class="card-body">
                                <div class="table-responsive">
                                    <table class="table table-bordered">
                                        <tbody>
                                            <tr class="table-light">
                                                <th width="30%" class="text-center">기본급</th>
                                                <td class="text-center">
                                                    <strong class="text-primary">
                                                        <fmt:formatNumber value="${payroll.base_pay}" pattern="#,###" />원
                                                    </strong>
                                                </td>
                                            </tr>
                                            <tr>
                                                <th class="text-center">초과근무수당</th>
                                                <td class="text-center">
                                                    <fmt:formatNumber value="${payroll.overtime_pay}" pattern="#,###" />원
                                                </td>
                                            </tr>
                                            <tr>
                                                <th class="text-center">상여금</th>
                                                <td class="text-center">
                                                    <fmt:formatNumber value="${payroll.bonus}" pattern="#,###" />원
                                                </td>
                                            </tr>
                                            <tr class="table-primary">
                                                <th class="text-center"><strong>총 지급액</strong></th>
                                                <td class="text-center">
                                                    <strong>
                                                        <fmt:formatNumber value="${payroll.base_pay + payroll.overtime_pay + payroll.bonus}" pattern="#,###" />원
                                                    </strong>
                                                </td>
                                            </tr>
                                            <tr class="table-warning">
                                                <th class="text-center">총 공제액</th>
                                                <td class="text-center text-danger">
                                                    <strong>
                                                        <fmt:formatNumber value="${payroll.total_deduction}" pattern="#,###" />원
                                                    </strong>
                                                </td>
                                            </tr>
                                            <tr class="table-success">
                                                <th class="text-center"><strong>실수령액</strong></th>
                                                <td class="text-center">
                                                    <strong class="text-success fs-5">
                                                        <fmt:formatNumber value="${payroll.net_pay}" pattern="#,###" />원
                                                    </strong>
                                                </td>
                                            </tr>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                
                <!-- 처리 이력 -->
                <div class="row mt-4">
                    <div class="col-md-12">
                        <div class="card">
                            <div class="card-header">
                                <h6 class="mb-0"><i class="fas fa-history me-2"></i>처리 이력</h6>
                            </div>
                            <div class="card-body">
                                <div class="row">
                                    <div class="col-md-3">
                                        <label class="form-label fw-bold">생성자</label>
                                        <p class="form-control-plaintext">${payroll.created_by}</p>
                                    </div>
                                    <div class="col-md-3">
                                        <label class="form-label fw-bold">생성일시</label>
                                        <p class="form-control-plaintext">
                                            <fmt:formatDate value="${payroll.created_date}" pattern="yyyy-MM-dd HH:mm:ss"/>
                                        </p>
                                    </div>
                                    <div class="col-md-3">
                                        <label class="form-label fw-bold">수정자</label>
                                        <p class="form-control-plaintext">
                                            <c:if test="${not empty payroll.updated_by}">
                                                ${payroll.updated_by}
                                            </c:if>
                                            <c:if test="${empty payroll.updated_by}">
                                                -
                                            </c:if>
                                        </p>
                                    </div>
                                    <div class="col-md-3">
                                        <label class="form-label fw-bold">수정일시</label>
                                        <p class="form-control-plaintext">
                                            <c:if test="${not empty payroll.updated_date}">
                                                <fmt:formatDate value="${payroll.updated_date}" pattern="yyyy-MM-dd HH:mm:ss"/>
                                            </c:if>
                                            <c:if test="${empty payroll.updated_date}">
                                                -
                                            </c:if>
                                        </p>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                
                                 <!-- 액션 버튼 -->
                 <div class="row mt-4">
                     <div class="col-md-12 text-center">
                         <c:if test="${payroll.status == 'CALCULATED' && sessionScope.user.role == 'ADMIN'}">
                             <button type="button" class="btn btn-success me-2" onclick="approvePayroll()">
                                 <i class="fas fa-check me-1"></i>승인
                             </button>
                         </c:if>
                         <c:if test="${payroll.status == 'APPROVED' && sessionScope.user.role == 'ADMIN'}">
                             <button type="button" class="btn btn-info me-2" onclick="markAsPaid()">
                                 <i class="fas fa-money-bill-wave me-1"></i>지급완료
                             </button>
                         </c:if>
                         <!-- 삭제 - ADMIN만 가능 -->
                         <c:choose>
                             <c:when test="${sessionScope.user.role == 'ADMIN'}">
                                 <button type="button" class="btn btn-danger" onclick="deletePayroll()">
                                     <i class="fas fa-trash me-1"></i>삭제
                                 </button>
                             </c:when>
                             <c:otherwise>
                                 <button type="button" class="btn btn-secondary"
                                         onclick="showAdminOnlyMessage()"
                                         title="삭제 (관리자만 가능)">
                                     <i class="fas fa-trash me-1"></i>삭제
                                 </button>
                             </c:otherwise>
                         </c:choose>
                     </div>
                 </div>
            </c:otherwise>
        </c:choose>
    </div>
</div>

<script>
// 급여 승인
function approvePayroll() {
    if (!confirm('이 급여를 승인하시겠습니까?')) return;
    
    fetch('/MediFlow/hr/payroll?action=approve&payrollId=${payroll.payroll_id}')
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
function markAsPaid() {
    if (!confirm('이 급여를 지급완료로 처리하시겠습니까?')) return;
    
    fetch('/MediFlow/hr/payroll?action=markAsPaid&payrollId=${payroll.payroll_id}')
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

// 급여 삭제
function deletePayroll() {
    if (!confirm('이 급여를 삭제하시겠습니까?')) return;
    
    fetch('/MediFlow/hr/payroll?action=delete&payrollId=${payroll.payroll_id}')
        .then(response => response.json())
        .then(data => {
            if (data.success) {
                alert('급여가 삭제되었습니다.');
                window.location.href = '/MediFlow/hr/payroll';
            } else {
                alert('급여 삭제에 실패했습니다: ' + data.message);
            }
        })
        .catch(error => {
            console.error('급여 삭제 실패:', error);
            alert('급여 삭제에 실패했습니다.');
        });
}

// 급여 인쇄
function printPayroll() {
    window.print();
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

// 관리자 전용 기능 메시지 표시
function showAdminOnlyMessage() {
    alert('관리자권한으로만 승인 가능합니다.');
}
</script>

<style>
@media print {
    .btn-group, .btn {
        display: none !important;
    }
    
    .card {
        border: none !important;
        box-shadow: none !important;
    }
    
    .card-header {
        background-color: #f8f9fa !important;
        border-bottom: 1px solid #dee2e6 !important;
    }
}
</style>
