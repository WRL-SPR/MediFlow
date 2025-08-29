<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="com.mediflow.model.Employee"%>
<%@ include file="/jsp/common/header.jsp"%>

<%
Employee employee = (Employee) request.getAttribute("employee");
boolean isEdit = (employee != null && employee.getEmployeeId() != null);
String errorMessage = (String) request.getAttribute("errorMessage");

System.out.println("=== JSP 디버깅 ===");
System.out.println("employee: " + (employee != null ? "존재" : "null"));
System.out.println("employeeId: " + (employee != null ? employee.getEmployeeId() : "N/A"));
System.out.println("isEdit: " + isEdit);
System.out.println("================");
%>

<style>
/* 기존 Bootstrap 스타일 유지하면서 추가 개선 */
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

.required-field {
	color: #dc3545;
	font-weight: bold;
}

.form-control, .form-select {
	border: 2px solid #e9ecef;
	border-radius: 6px;
	transition: border-color 0.3s ease;
}

.form-control:focus, .form-select:focus {
	border-color: #0d6efd;
	box-shadow: 0 0 0 0.2rem rgba(13, 110, 253, 0.1);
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

.alert-enhanced {
	border: none;
	border-radius: 8px;
	padding: 15px 20px;
	border-left: 4px solid;
}

.alert-danger-enhanced {
	background: #f8d7da;
	border-left-color: #dc3545;
	color: #721c24;
}

.alert-info-enhanced {
	background: #cce8f4;
	border-left-color: #0dcaf0;
	color: #055160;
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
</style>

<%
if (errorMessage != null) {
%>
<div class="alert alert-danger-enhanced alert-dismissible fade show"
	role="alert">
	<i class="fas fa-exclamation-triangle me-2"></i> <strong>오류:</strong>
	<%=errorMessage%>
	<button type="button" class="btn-close" data-bs-dismiss="alert"></button>
</div>
<%
}
%>

<div class="card card-enhanced shadow-sm">
	<div
		class="card-header-enhanced d-flex justify-content-between align-items-center">
		<div>
			<h5 class="mb-1">
				<i class="fas fa-user-plus me-2"></i>
				<%=isEdit ? "직원 정보 수정" : "신규 직원 등록"%>
			</h5>
			<small class="opacity-75"> <%=isEdit ? "기존 직원의 정보를 수정합니다" : "새로운 직원의 정보를 등록합니다"%>
			</small>
		</div>
		<a class="btn btn-outline-secondary btn-sm"
			href="${pageContext.request.contextPath}/hr/employee"> <i
			class="fas fa-list me-1"></i>직원 목록
		</a>
	</div>

	<div class="card-body" style="padding: 0;">
		<div class="debug-info" style="margin: 20px 25px 0 25px;">
			<i class="fas fa-bug me-1"></i> <strong>현재 모드:</strong>
			<%=isEdit ? "수정" : "등록"%>
			| <strong>직원 객체:</strong>
			<%=employee != null ? "존재" : "없음"%>
			<%
			if (isEdit && employee != null) {
			%>
			| <strong>직원 ID:</strong>
			<%=employee.getEmployeeId()%>
			<%
			}
			%>
		</div>

		<form method="post"
			action="${pageContext.request.contextPath}/hr/employee-management"
			style="margin: 20px;">
			<input type="hidden" name="action"
				value="<%=isEdit ? "update" : "create"%>" />

			<%
			if (isEdit && employee != null && employee.getEmployeeId() != null) {
			%>
			<input type="hidden" name="id" value="<%=employee.getEmployeeId()%>" />
			<%
			}
			%>

			<div class="form-section">
				<h6 class="section-title">
					<i class="fas fa-id-card me-2"></i>기본 정보
				</h6>
				<div class="section-content">
					<div class="row">
						<div class="col-md-6">
							<div class="mb-3">
								<label for="empNo" class="form-label"> <i
									class="fas fa-hashtag text-primary me-1"></i> 사번 <span
									class="required-field">*</span>
								</label> <input type="text" id="empNo" name="empNo" class="form-control"
									value="<%=isEdit ? employee.getEmpNo() : ""%>"
									placeholder="예: EMP0001" pattern="EMP\d{4}" maxlength="7"
									required>
								<div class="form-text">
									<i class="fas fa-info-circle"></i> EMP로 시작하여 4자리 숫자를 입력하세요 (예:
									EMP0001)
								</div>
							</div>
						</div>
						<div class="col-md-6">
							<div class="mb-3">
								<label for="name" class="form-label"> <i
									class="fas fa-user text-success me-1"></i> 성명 <span
									class="required-field">*</span>
								</label> <input type="text" id="name" name="name" class="form-control"
									value="<%=isEdit ? employee.getName() : ""%>"
									placeholder="직원의 이름을 입력하세요" required>
								<div class="form-text">
									<i class="fas fa-info-circle"></i> 한글 또는 영문으로 입력 가능합니다
								</div>
							</div>
						</div>
					</div>
				</div>
			</div>

			<div class="form-section">
				<h6 class="section-title">
					<i class="fas fa-address-book me-2"></i>연락처 정보
				</h6>
				<div class="section-content">
					<div class="row">
						<div class="col-md-6">
							<div class="mb-3">
								<label for="email" class="form-label"> <i
									class="fas fa-envelope text-info me-1"></i> 이메일 주소 <span
									class="text-muted">(선택사항)</span>
								</label>
								<div class="input-group">
									<span class="input-group-addon"> <i
										class="fas fa-at text-muted"></i>
									</span> <input type="email" id="email" name="email"
										class="form-control with-addon"
										value="<%=isEdit && employee.getEmail() != null ? employee.getEmail() : ""%>"
										placeholder="example@company.com">
								</div>
								<div class="form-text">
									<i class="fas fa-info-circle"></i> 업무용 이메일 주소를 입력하세요
								</div>
							</div>
						</div>
						<div class="col-md-6">
							<div class="mb-3">
								<label for="phone" class="form-label"> <i
									class="fas fa-phone text-warning me-1"></i> 전화번호 <span
									class="text-muted">(선택사항)</span>
								</label>
								<div class="input-group">
									<span class="input-group-addon"> <i
										class="fas fa-phone text-muted"></i>
									</span> <input type="text" id="phone" name="phone"
										class="form-control with-addon"
										value="<%=isEdit && employee.getPhone() != null ? employee.getPhone() : ""%>"
										placeholder="010-1234-5678">
								</div>
								<div class="form-text">
									<i class="fas fa-info-circle"></i> 하이픈(-)을 포함하여 입력하세요 (자동 포맷팅
									지원)
								</div>
							</div>
						</div>
					</div>
				</div>
			</div>

			<div class="form-section">
    <h6 class="section-title">
        <i class="fas fa-briefcase me-2"></i>근무 정보
    </h6>
    <div class="section-content">
        <div class="row">
            <div class="col-md-6">
                <div class="mb-3">
                    <label for="departmentId" class="form-label"> <i
                        class="fas fa-building text-primary me-1"></i> 소속 부서 <span
                        class="required-field">*</span>
                    </label> <select id="departmentId" name="departmentId"
                        class="form-select" required>
                        <option value="">-- 부서를 선택해주세요 --</option>
                        <%
                        java.util.List<java.util.Map<String, Object>> departments = (java.util.List<java.util.Map<String, Object>>) request
                                .getAttribute("departments");
                        if (departments != null) {
                            for (java.util.Map<String, Object> dept : departments) {
                                // ✅ 실제 컬럼명 사용
                                Long deptId = null;
                                String deptName = null;
                                Object deptIdObj = dept.get("department_id");
                                Object deptNameObj = dept.get("dept_name");
                                if (deptIdObj instanceof Number) {
                                    deptId = ((Number) deptIdObj).longValue();
                                }
                                if (deptNameObj != null) {
                                    deptName = deptNameObj.toString();
                                }
                                if (deptId != null && deptName != null) {
                                    boolean selected = isEdit && employee.getDepartmentId() != null && employee.getDepartmentId().equals(deptId);
                        %>
                        <option value="<%=deptId%>" <%=selected ? "selected" : ""%>>
                            <%=deptName%>
                        </option>
                        <%
                                }
                            }
                        }
                        %>
                    </select>
                    <div class="form-text">
                        <i class="fas fa-info-circle"></i> 직원이 소속될 부서를 선택하세요
                    </div>
                </div>
            </div>
            <div class="col-md-6">
                <div class="mb-3">
                    <label for="positionId" class="form-label"> <i
                        class="fas fa-user-tie text-success me-1"></i> 직급/직책 <span
                        class="required-field">*</span>
                    </label> <select id="positionId" name="positionId" class="form-select"
                        required>
                        <option value="">-- 직급을 선택해주세요 --</option>
                        <%
                        java.util.List<java.util.Map<String, Object>> positions = (java.util.List<java.util.Map<String, Object>>) request
                                .getAttribute("positions");
                        if (positions != null) {
                            for (java.util.Map<String, Object> pos : positions) {
                                String posId = null;
                                String posName = null;
                                Object posIdObj = pos.get("position_id");
                                Object posNameObj = pos.get("position_name");
                                if (posIdObj != null) {
                                    posId = posIdObj.toString();
                                }
                                if (posNameObj != null) {
                                    posName = posNameObj.toString();
                                }
                                if (posId != null && posName != null) {
                                    boolean selected = isEdit && employee.getPositionId() != null && employee.getPositionId().equals(posId);
                        %>
                        <option value="<%=posId%>" <%=selected ? "selected" : ""%>>
                            <%=posName%>
                        </option>
                        <%
                                }
                            }
                        }
                        %>
                    </select>
                    <div class="form-text">
                        <i class="fas fa-info-circle"></i> 직원의 직급/직책을 선택하세요
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

			<div class="form-section">
				<h6 class="section-title">
					<i class="fas fa-handshake me-2"></i>고용 조건
				</h6>
				<div class="section-content">
					<div class="row">
						<div class="col-md-3">
							<div class="mb-3">
								<label for="hireDate" class="form-label"> <i
									class="fas fa-calendar-alt text-info me-1"></i> 입사일 <span
									class="required-field">*</span>
								</label> <input type="date" id="hireDate" name="hireDate"
									class="form-control"
									value="<%=isEdit && employee.getHireDate() != null
		? employee.getHireDate().toString()
		: java.time.LocalDate.now().toString()%>"
									required>
								<div class="form-text">
									<i class="fas fa-info-circle"></i> 실제 입사 예정일을 선택하세요
								</div>
							</div>
						</div>
						<div class="col-md-3">
							<div class="mb-3">
								<label for="baseSalary" class="form-label"> <i
									class="fas fa-won-sign text-success me-1"></i> 기본급 <span
									class="required-field">*</span>
								</label>
								<div class="input-group">
									<span class="input-group-addon"> <i
										class="fas fa-won-sign text-muted"></i>
									</span> <input type="text" id="baseSalary" name="baseSalary"
										class="form-control with-addon"
										value="<%=isEdit && employee.getBaseSalary() != null ? String.format("%,d", employee.getBaseSalary().longValue()) : ""%>"
										placeholder="3,000,000" required>
								</div>
								<div class="form-text">
									<i class="fas fa-info-circle"></i> 월 기본급 (천단위 콤마 자동입력)
								</div>
							</div>
						</div>
						<div class="col-md-3">
							<div class="mb-3">
								<label for="employmentType" class="form-label"> <i
									class="fas fa-briefcase text-warning me-1"></i> 고용 형태 <span
									class="required-field">*</span>
								</label> <select id="employmentType" name="employmentType"
									class="form-select" required>
									<option value="">-- 고용형태를 선택해주세요 --</option>
									<option value="FULL_TIME"
										<%=isEdit && "FULL_TIME".equals(employee.getEmploymentType()) ? "selected" : ""%>>
										정규직 (풀타임)</option>
									<option value="PART_TIME"
										<%=isEdit && "PART_TIME".equals(employee.getEmploymentType()) ? "selected" : ""%>>
										파트타임</option>
									<option value="CONTRACT"
										<%=isEdit && "CONTRACT".equals(employee.getEmploymentType()) ? "selected" : ""%>>
										계약직</option>
								</select>
								<div class="form-text">
									<i class="fas fa-info-circle"></i> 고용 형태를 선택하세요
								</div>
							</div>
						</div>
						<div class="col-md-3">
							<div class="mb-3">
								<label for="statusField" class="form-label"> <i
									class="fas fa-user-check text-primary me-1"></i> 재직 상태 <span
									class="required-field">*</span>
								</label> <select id="statusField" name="status" class="form-select"
									required>
									<%
									if (isEdit) {
									%>
									<option value="ACTIVE"
										<%="ACTIVE".equals(employee.getStatus()) ? "selected" : ""%>>
										재직 중</option>
									<option value="LEAVE"
										<%="LEAVE".equals(employee.getStatus()) ? "selected" : ""%>>
										휴직 중</option>
									<option value="RESIGN"
										<%="RESIGN".equals(employee.getStatus()) ? "selected" : ""%>>
										퇴직</option>
									<%
									} else {
									%>
									<option value="" selected>-- 재직상태를 선택해주세요 --</option>
									<option value="ACTIVE">재직 중 (신규입사)</option>
									<option value="LEAVE">휴직 중</option>
									<option value="RESIGN">퇴직</option>
									<%
									}
									%>
								</select>
								<div class="form-text">
									<i class="fas fa-info-circle"></i> 현재 근무 상태를 선택하세요
								</div>
							</div>
						</div>
					</div>
				</div>
			</div>

			<div class="d-flex justify-content-end gap-3 mt-4"
				style="padding: 20px; background: #f8f9fa; border-radius: 0 0 10px 10px;">
				<a href="${pageContext.request.contextPath}/hr/employee"
					class="btn btn-outline-secondary btn-enhanced"> <i
					class="fas fa-times me-2"></i>취소
				</a>
				<button type="submit" class="btn btn-primary btn-enhanced">
					<i class="fas fa-save me-2"></i>
					<%=isEdit ? "정보 수정" : "직원 등록"%>
				</button>
			</div>
		</form>
	</div>
</div>

<script>
// 기존 스크립트 유지하면서 개선된 기능 추가

// 사번 자동 포맷팅 (4자리로 수정)
document.getElementById('empNo').addEventListener('input', function(e) {
    let value = e.target.value.toUpperCase();
    if (!value.startsWith('EMP')) {
        if (value.length > 0 && !'EMP'.startsWith(value)) {
            value = 'EMP' + value.replace(/\D/g, '');
        }
    }
    const numPart = value.substring(3).replace(/\D/g, '');
    if (numPart.length > 4) {
        value = 'EMP' + numPart.substring(0, 4);
    } else {
        value = 'EMP' + numPart;
    }
    e.target.value = value;
});

// 급여 천단위 콤마 (기존 유지)
document.getElementById('baseSalary').addEventListener('input', function(e) {
    let value = e.target.value.replace(/[^\d]/g, '');
    if (value) {
        e.target.value = parseInt(value).toLocaleString();
    }
});

// 전화번호 자동 포맷팅 (새로 추가)
document.getElementById('phone').addEventListener('input', function(e) {
    let value = e.target.value.replace(/[^\d]/g, '');
    if (value.length >= 3 && value.length <= 7) {
        value = value.replace(/(\d{3})(\d{0,4})/, '$1-$2');
    } else if (value.length >= 8) {
        value = value.replace(/(\d{3})(\d{4})(\d{0,4})/, '$1-$2-$3');
    }
    e.target.value = value;
});

// 폼 제출 시 디버깅 (기존 유지)
document.querySelector('form').addEventListener('submit', function(e) {
    const formData = new FormData(e.target);
    console.log('=== 폼 제출 데이터 ===');
    for (let [key, value] of formData.entries()) {
        console.log(key + ': ' + value);
    }
    console.log('==================');
});
</script>

<%@ include file="/jsp/common/footer.jsp"%>