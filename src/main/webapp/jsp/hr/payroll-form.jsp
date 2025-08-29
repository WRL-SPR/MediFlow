<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ include file="/jsp/common/header.jsp" %>

<%
// 모델 데이터 가져오기
@SuppressWarnings("unchecked")
java.util.Map<String, Object> payroll = (java.util.Map<String, Object>) request.getAttribute("payroll");
Boolean isEdit = (Boolean) request.getAttribute("isEdit");

if (isEdit == null) isEdit = false;
%>

<!-- 에러 메시지 -->
<c:if test="${not empty errorMessage}">
<div class="alert alert-danger alert-dismissible fade show" role="alert">
    <i class="fas fa-exclamation-triangle me-2"></i>${errorMessage}
    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
</div>
</c:if>

<!-- 급여 입력/수정 폼 -->
<div class="card shadow-sm">
    <div class="card-header d-flex justify-content-between align-items-center">
        <h5 class="mb-0">
            <i class="fas fa-money-bill-wave me-2"></i>
            ${isEdit ? '급여 정보 수정' : '급여 정보 입력'}
        </h5>
        <div class="btn-group">
            <a class="btn btn-outline-secondary btn-sm" href="${pageContext.request.contextPath}/hr/payroll">
                <i class="fas fa-arrow-left me-1"></i>목록으로
            </a>
        </div>
    </div>
    <div class="card-body">
        <c:choose>
            <c:when test="${empty payroll}">
                <!-- 급여 정보가 없는 경우 -->
                <div class="text-center py-5">
                    <i class="fas fa-file-invoice fa-3x text-muted mb-3"></i>
                    <h5 class="text-muted">급여 정보를 찾을 수 없습니다.</h5>
                    <p class="text-muted">급여 목록에서 수정할 급여를 선택해주세요.</p>
                    <a href="${pageContext.request.contextPath}/hr/payroll" class="btn btn-primary">
                        <i class="fas fa-list me-1"></i>급여 목록
                    </a>
                </div>
            </c:when>
            <c:otherwise>
                <!-- 급여 수정 폼 -->
                <form id="payrollForm" method="post" action="${pageContext.request.contextPath}/hr/payroll">
                    <!-- Hidden Fields -->
                    <input type="hidden" name="action" value="update" />
                    <input type="hidden" name="payrollId" value="${payroll.payroll_id}" />
                    
                    <div class="row">
                        <!-- 직원 정보 (읽기 전용) -->
                        <div class="col-md-6">
                            <div class="card bg-light">
                                <div class="card-header">
                                    <h6 class="mb-0"><i class="fas fa-user me-2"></i>직원 정보</h6>
                                </div>
                                <div class="card-body">
                                    <div class="row">
                                        <div class="col-6">
                                            <label class="form-label">사번</label>
                                            <p class="form-control-plaintext">${payroll.emp_no}</p>
                                        </div>
                                        <div class="col-6">
                                            <label class="form-label">이름</label>
                                            <p class="form-control-plaintext">${payroll.employee_name}</p>
                                        </div>
                                        <div class="col-6">
                                            <label class="form-label">부서</label>
                                            <p class="form-control-plaintext">${payroll.dept_name}</p>
                                        </div>
                                        <div class="col-6">
                                            <label class="form-label">직책</label>
                                            <p class="form-control-plaintext">${payroll.position_name}</p>
                                        </div>
                                        <div class="col-6">
                                            <label class="form-label">급여 년도</label>
                                            <p class="form-control-plaintext">${payroll.pay_year}년</p>
                                        </div>
                                        <div class="col-6">
                                            <label class="form-label">급여 월</label>
                                            <p class="form-control-plaintext">${payroll.pay_month}월</p>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                        
                        <!-- 급여 정보 입력 -->
                        <div class="col-md-6">
                            <div class="card">
                                <div class="card-header">
                                    <h6 class="mb-0"><i class="fas fa-calculator me-2"></i>급여 정보</h6>
                                </div>
                                <div class="card-body">
                                    <div class="row">
                                        <div class="col-md-6">
                                            <div class="mb-3">
                                                <label for="basePay" class="form-label">기본급</label>
                                                <input type="number" class="form-control" id="basePay" name="basePay" 
                                                       value="${payroll.base_pay}" min="0" required>
                                            </div>
                                        </div>
                                        <div class="col-md-6">
                                            <div class="mb-3">
                                                <label for="overtimePay" class="form-label">초과근무수당</label>
                                                <input type="number" class="form-control" id="overtimePay" name="overtimePay" 
                                                       value="${payroll.overtime_pay}" min="0">
                                            </div>
                                        </div>
                                        <div class="col-md-6">
                                            <div class="mb-3">
                                                <label for="bonus" class="form-label">상여금</label>
                                                <input type="number" class="form-control" id="bonus" name="bonus" 
                                                       value="${payroll.bonus}" min="0">
                                            </div>
                                        </div>
                                        <div class="col-md-6">
                                            <div class="mb-3">
                                                <label for="totalDeduction" class="form-label">총 공제액</label>
                                                <input type="number" class="form-control" id="totalDeduction" name="totalDeduction" 
                                                       value="${payroll.total_deduction}" min="0">
                                            </div>
                                        </div>
                                        <div class="col-md-12">
                                            <div class="mb-3">
                                                <label for="netPay" class="form-label">실수령액</label>
                                                <input type="number" class="form-control fw-bold text-success" id="netPay" name="netPay" 
                                                       value="${payroll.net_pay}" min="0" required>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                    
                    <!-- 상태 정보 -->
                    <div class="row mt-3">
                        <div class="col-md-12">
                            <div class="card">
                                <div class="card-header">
                                    <h6 class="mb-0"><i class="fas fa-info-circle me-2"></i>상태 정보</h6>
                                </div>
                                <div class="card-body">
                                    <div class="row">
                                        <div class="col-md-3">
                                            <label class="form-label">현재 상태</label>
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
                                        <div class="col-md-3">
                                            <label class="form-label">생성일</label>
                                            <p class="form-control-plaintext">
                                                <fmt:formatDate value="${payroll.created_date}" pattern="yyyy-MM-dd HH:mm"/>
                                            </p>
                                        </div>
                                        <div class="col-md-3">
                                            <label class="form-label">생성자</label>
                                            <p class="form-control-plaintext">${payroll.created_by}</p>
                                        </div>
                                        <div class="col-md-3">
                                            <label class="form-label">수정일</label>
                                            <p class="form-control-plaintext">
                                                <c:if test="${not empty payroll.updated_date}">
                                                    <fmt:formatDate value="${payroll.updated_date}" pattern="yyyy-MM-dd HH:mm"/>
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
                    
                    <!-- 버튼 영역 -->
                    <div class="row mt-4">
                        <div class="col-md-12 text-center">
                            <button type="submit" class="btn btn-primary me-2">
                                <i class="fas fa-save me-1"></i>저장
                            </button>
                            <a href="${pageContext.request.contextPath}/hr/payroll" class="btn btn-secondary me-2">
                                <i class="fas fa-times me-1"></i>취소
                            </a>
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
                </form>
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

// 실수령액 자동 계산
document.addEventListener('DOMContentLoaded', function() {
    const basePay = document.getElementById('basePay');
    const overtimePay = document.getElementById('overtimePay');
    const bonus = document.getElementById('bonus');
    const totalDeduction = document.getElementById('totalDeduction');
    const netPay = document.getElementById('netPay');
    
    function calculateNetPay() {
        const base = parseFloat(basePay.value) || 0;
        const overtime = parseFloat(overtimePay.value) || 0;
        const bonusAmount = parseFloat(bonus.value) || 0;
        const deduction = parseFloat(totalDeduction.value) || 0;
        
        const grossPay = base + overtime + bonusAmount;
        const net = grossPay - deduction;
        
        netPay.value = Math.max(0, net);
    }
    
    basePay.addEventListener('input', calculateNetPay);
    overtimePay.addEventListener('input', calculateNetPay);
    bonus.addEventListener('input', calculateNetPay);
    totalDeduction.addEventListener('input', calculateNetPay);
});

// 관리자 전용 기능 메시지 표시
function showAdminOnlyMessage() {
    alert('관리자권한으로만 승인 가능합니다.');
}
</script>

<%@ include file="/jsp/common/footer.jsp" %>