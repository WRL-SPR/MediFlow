<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.util.*"%>
<%@ page import="com.mediflow.model.Employee"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ include file="/jsp/common/header.jsp"%>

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
String successMessage = (String) request.getAttribute("successMessage");
if (successMessage == null || successMessage.isEmpty()) {
    successMessage = (String) session.getAttribute("successMessage");
    if (successMessage != null) {
        session.removeAttribute("successMessage");
    }
}
if (successMessage != null && !successMessage.isEmpty()) {
%>
<div class="alert alert-success alert-dismissible fade show"
	role="alert">
	<i class="fas fa-check-circle me-2"></i><%=successMessage%>
	<button type="button" class="btn-close" data-bs-dismiss="alert"></button>
</div>
<%
}
%>

<!-- 오류 메시지 표시 -->
<%
String errorMessage = (String) request.getAttribute("errorMessage");
if (errorMessage == null || errorMessage.isEmpty()) {
    errorMessage = (String) session.getAttribute("errorMessage");
    if (errorMessage != null) {
        session.removeAttribute("errorMessage");
    }
}
if (errorMessage != null && !errorMessage.isEmpty()) {
%>
<div class="alert alert-danger alert-dismissible fade show"
	role="alert">
	<i class="fas fa-exclamation-triangle me-2"></i><%=errorMessage%>
	<button type="button" class="btn-close" data-bs-dismiss="alert"></button>
</div>
<%
}
%>

<!-- 직원 목록 카드 -->
<div class="card shadow-sm">
	<div class="card-header d-flex justify-content-between align-items-center">
		<h5 class="mb-0">
			<i class="fas fa-user-tie me-2"></i>직원 목록
		</h5>
		<div class="btn-group">
			<!-- 신규 등록 - ADMIN, MANAGER만 가능 -->
			<c:choose>
				<c:when test="${sessionScope.user.role == 'ADMIN' || sessionScope.user.role == 'MANAGER'}">
					<a class="btn btn-primary btn-sm me-2"
						href="${pageContext.request.contextPath}/hr/employee?action=add">
						<i class="fas fa-plus me-1"></i>신규 등록
					</a>
				</c:when>
				<c:otherwise>
					<button type="button" class="btn btn-secondary btn-sm me-2"
						onclick="showPermissionMessage('신규 등록')"
						title="신규 등록 (관리자/매니저만 가능)">
						<i class="fas fa-plus me-1"></i>신규 등록
					</button>
				</c:otherwise>
			</c:choose>
			
			<a class="btn btn-info btn-sm me-2"
				href="${pageContext.request.contextPath}/hr/employee?action=payroll">
				<i class="fas fa-money-bill-wave me-1"></i>급여 관리
			</a>
			<button type="button" class="btn btn-warning btn-sm"
				onclick="exportToExcel()">
				<i class="fas fa-file-excel me-1"></i>엑셀 내보내기
			</button>
		</div>
	</div>
	
	<div class="card-body">
		<!-- 검색 필터 -->
		<div class="card mb-3">
			<div class="card-header">
				<h6 class="mb-0">
					<i class="fas fa-search me-2"></i>직원 검색
				</h6>
			</div>
			<div class="card-body">
				<form id="searchForm" method="get"
					action="${pageContext.request.contextPath}/hr/employee"
					class="row g-3">
					<input type="hidden" name="action" value="list" />

					<div class="col-md-3">
						<label for="searchKeyword" class="form-label">검색어</label>
						<input type="text" name="searchKeyword" id="searchKeyword"
							value="<%=request.getAttribute("searchKeyword") != null ? request.getAttribute("searchKeyword") : ""%>"
							class="form-control" placeholder="이름, 사번, 이메일, 전화번호">
					</div>

					<div class="col-md-2">
						<label for="searchType" class="form-label">검색 유형</label>
						<select name="searchType" id="searchType" class="form-select">
							<option value="">전체</option>
							<%
							String searchType = (String) request.getAttribute("searchType");
							%>
							<option value="name"
								<%="name".equals(searchType) ? "selected" : ""%>>이름</option>
							<option value="empNo"
								<%="empNo".equals(searchType) ? "selected" : ""%>>사번</option>
							<option value="email"
								<%="email".equals(searchType) ? "selected" : ""%>>이메일</option>
							<option value="phone"
								<%="phone".equals(searchType) ? "selected" : ""%>>전화번호</option>
						</select>
					</div>

					<div class="col-md-2">
						<label for="departmentFilter" class="form-label">부서</label>
						<select name="departmentId" id="departmentFilter" class="form-select">
							<option value="">전체 부서</option>
							<!-- 백엔드에서 전달받은 부서 목록 사용 -->
							<%
							List<com.mediflow.model.Department> departments = (List<com.mediflow.model.Department>) request.getAttribute("departments");
							String departmentId = (String) request.getAttribute("selectedDepartmentId");
							if (departments != null) {
								for (com.mediflow.model.Department dept : departments) {
									String deptIdStr = String.valueOf(dept.getDepartmentId());
									String deptName = dept.getDeptName();
									boolean isSelected = departmentId != null && departmentId.equals(deptIdStr);
							%>
							<option value="<%=deptIdStr%>" <%=isSelected ? "selected" : ""%>>
								<%=deptName%>
							</option>
							<%
							}
							}
							%>
						</select>
					</div>

					<div class="col-md-2">
						<label for="positionFilter" class="form-label">직급</label>
						<select name="positionId" id="positionFilter" class="form-select">
							<option value="">전체 직급</option>
							<!-- 백엔드에서 전달받은 직급 목록 사용 -->
							<%
							List<com.mediflow.model.Position> positions = (List<com.mediflow.model.Position>) request.getAttribute("positions");
							String positionId = (String) request.getAttribute("selectedPositionId");
							if (positions != null) {
								for (com.mediflow.model.Position pos : positions) {
									String posIdStr = String.valueOf(pos.getPositionId());
									String posName = pos.getPositionName();
									boolean isSelected = positionId != null && positionId.equals(posIdStr);
							%>
							<option value="<%=posIdStr%>" <%=isSelected ? "selected" : ""%>>
								<%=posName%>
							</option>
							<%
							}
							}
							%>
						</select>
					</div>

					<div class="col-md-2">
						<label for="statusFilter" class="form-label">상태</label>
						<select name="status" id="statusFilter" class="form-select">
							<%
							String status = (String) request.getAttribute("selectedStatus");
							// 기본값을 ACTIVE로 설정
							if (status == null || status.trim().isEmpty()) {
								status = "ACTIVE";
							}
							%>
							<option value="ACTIVE"
								<%="ACTIVE".equals(status) ? "selected" : ""%>>재직</option>
							<option value="LEAVE" <%="LEAVE".equals(status) ? "selected" : ""%>>휴직</option>
							<option value="RESIGN"
								<%="RESIGN".equals(status) ? "selected" : ""%>>퇴직</option>
							<option value=""
								<%=("".equals(status) || status == null) ? "selected" : ""%>>전체 상태</option>
						</select>
					</div>

					<div class="col-md-1">
						<label class="form-label">&nbsp;</label>
						<div class="d-grid">
							<button type="submit" class="btn btn-search">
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
		</form>
		</div>
		
		<!-- 검색 결과 개수 표시 -->
		<div class="row mb-3">
			<div class="col-md-12 text-center">
				<c:choose>
					<c:when test="${not empty employees}">
						<p class="text-muted mb-0">
							<i class="fas fa-users me-1"></i>
							총 <strong class="text-primary">${employees.size()}</strong>명의 직원이 검색되었습니다.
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

		<!-- 직원 목록 테이블 -->
		<div class="table-responsive">
			<table class="table table-hover table-striped" id="employeeTable">
				<thead class="table-dark">
					<tr>
						<th class="text-center">사번</th>
						<th class="text-center">이름</th>
						<th class="text-center">부서</th>
						<th class="text-center">직급</th>
						<th class="text-center">고용형태</th>
						<th class="text-center">연락처</th>
						<th class="text-center">이메일</th>
						<th class="text-center">상태</th>
						<th class="text-center">입사일</th>
						<th class="text-center">작업</th>
					</tr>
				</thead>
				<tbody>
					<%
					List<com.mediflow.model.Employee> employees = (List<com.mediflow.model.Employee>) request.getAttribute("employees");
					if (employees != null && !employees.isEmpty()) {
						for (int i = 0; i < employees.size(); i++) {
							com.mediflow.model.Employee e = employees.get(i);
					%>
					<tr class="<%=i % 2 == 0 ? "table-row-light" : "table-row-gray"%>">
						<td class="text-center"><code class="text-primary"><%=e.getEmpNo()%></code></td>
						<td class="text-center"><strong><%=e.getName() != null ? e.getName().trim() : ""%></strong>
						</td>
						<td class="text-center"><span class="badge bg-info text-dark"><%=e.getDepartmentName() != null ? e.getDepartmentName() : "-"%></span>
						</td>
						<td class="text-center"><span class="badge bg-secondary"><%=e.getPositionName() != null ? e.getPositionName() : "-"%></span>
						</td>
						<td class="text-center">
							<%
							String empTypeClass = "bg-info";
							String empTypeText = e.getEmploymentType();
							if ("FULL_TIME".equals(e.getEmploymentType())) {
								empTypeClass = "bg-primary";
								empTypeText = "정규직";
							} else if ("PART_TIME".equals(e.getEmploymentType())) {
								empTypeClass = "bg-warning";
								empTypeText = "파트타임";
							} else if ("CONTRACT".equals(e.getEmploymentType())) {
								empTypeClass = "bg-info";
								empTypeText = "계약직";
							}
							%> <span class="badge <%=empTypeClass%>"><%=empTypeText%></span>
						</td>
						<td class="text-center">
							<%
							if (e.getPhone() != null && !e.getPhone().isEmpty()) {
							%> <small><i class="fas fa-phone me-1"></i><%=e.getPhone()%></small>
							<%
							} else {
							%> <span class="text-muted">-</span> <%
 }
 %>
						</td>
						<td class="text-center">
							<%
							if (e.getEmail() != null && !e.getEmail().isEmpty()) {
							%> <small><i class="fas fa-envelope me-1"></i><%=e.getEmail()%></small>
							<%
							} else {
							%> <span class="text-muted">-</span> <%
 }
 %>
						</td>
						<td class="text-center">
							<%
							String statusClass = "bg-danger";
							String statusText = e.getStatus();
							if ("ACTIVE".equals(e.getStatus())) {
								statusClass = "bg-success";
								statusText = "재직";
							} else if ("LEAVE".equals(e.getStatus())) {
								statusClass = "bg-warning";
								statusText = "휴직";
							} else if ("RESIGN".equals(e.getStatus())) {
								statusClass = "bg-danger";
								statusText = "퇴직";
							}
							%> <span class="badge <%=statusClass%>"><%=statusText%></span>
						</td>
						<td class="text-center">
							<%
							if (e.getHireDate() != null) {
							%> <small><%=e.getHireDate().toString()%></small> <%
 } else {
 %> <span class="text-muted">-</span> <%
 }
 %>
						</td>
						<td class="text-center">
							<div class="btn-group btn-group-sm" role="group">
								<!-- 상세보기 - 모든 권한에서 가능 -->
								<a class="btn btn-outline-info"
									href="${pageContext.request.contextPath}/hr/employee?action=view&id=<%=e.getEmployeeId()%>"
									title="상세보기" data-bs-toggle="tooltip" 
									onclick="console.log('상세보기 클릭: 직원 ID <%=e.getEmployeeId()%>')"> <i
									class="fas fa-eye"></i>
								</a>
								
								<!-- 수정 - ADMIN, MANAGER만 가능 -->
								<c:choose>
									<c:when test="${sessionScope.user.role == 'ADMIN' || sessionScope.user.role == 'MANAGER'}">
										<a class="btn btn-outline-success"
											href="${pageContext.request.contextPath}/hr/employee?action=edit&id=<%=e.getEmployeeId()%>"
											title="수정" data-bs-toggle="tooltip"> <i class="fas fa-edit"></i>
										</a>
									</c:when>
									<c:otherwise>
										<button type="button" class="btn btn-outline-secondary"
											onclick="showPermissionMessage('수정')"
											title="수정 (관리자/매니저만 가능)" data-bs-toggle="tooltip">
											<i class="fas fa-edit"></i>
										</button>
									</c:otherwise>
								</c:choose>
								
								<!-- 삭제 - ADMIN만 가능 -->
								<c:choose>
									<c:when test="${sessionScope.user.role == 'ADMIN'}">
										<button type="button" class="btn btn-outline-danger"
											onclick="console.log('삭제 버튼 클릭됨:', <%=e.getEmployeeId()%>, '<%=e.getName()%>'); deleteEmployee(<%=e.getEmployeeId()%>, '<%=e.getName()%>')"
											title="삭제" data-bs-toggle="tooltip">
											<i class="fas fa-trash"></i>
										</button>
									</c:when>
									<c:otherwise>
										<button type="button" class="btn btn-outline-secondary"
											onclick="showPermissionMessage('삭제')"
											title="삭제 (관리자만 가능)" data-bs-toggle="tooltip">
											<i class="fas fa-trash"></i>
										</button>
									</c:otherwise>
								</c:choose>
							</div>
						</td>
					</tr>
					<%
					}
					} else {
					%>
					<tr>
						<td colspan="10" class="text-center text-muted py-4">
							<i class="fas fa-user-slash fa-2x mb-3"></i>
							<br>등록된 직원 정보가 없습니다.
						</td>
					</tr>
					<%
					}
					%>
				</tbody>
			</table>
		</div>
	</div>
</div>

<!-- 페이징 영역 -->
<%
Integer totalPages = (Integer) request.getAttribute("totalPages");
Integer currentPage = (Integer) request.getAttribute("currentPage");
if (totalPages != null && totalPages > 1) {
%>
<nav aria-label="Page navigation" class="mt-4">
	<ul class="pagination justify-content-center">
		<%
		if (currentPage != null && currentPage > 1) {
		%>
		<li class="page-item"><a class="page-link"
			href="?action=list&page=<%=currentPage - 1%>&searchKeyword=<%=request.getParameter("searchKeyword") != null ? request.getParameter("searchKeyword") : ""%>&searchType=<%=request.getParameter("searchType") != null ? request.getParameter("searchType") : ""%>&departmentId=<%=request.getParameter("departmentId") != null ? request.getParameter("departmentId") : ""%>&positionId=<%=request.getParameter("positionId") != null ? request.getParameter("positionId") : ""%>&status=<%=request.getParameter("status") != null ? request.getParameter("status") : ""%>">
				<i class="fas fa-chevron-left"></i>
		</a></li>
		<%
		}
		%>

		<%
		for (int i = 1; i <= totalPages; i++) {
		%>
		<li
			class="page-item <%=currentPage != null && currentPage == i ? "active" : ""%>">
			<a class="page-link"
			href="?action=list&page=<%=i%>&searchKeyword=<%=request.getParameter("searchKeyword") != null ? request.getParameter("searchKeyword") : ""%>&searchType=<%=request.getParameter("searchType") != null ? request.getParameter("searchType") : ""%>&departmentId=<%=request.getParameter("departmentId") != null ? request.getParameter("departmentId") : ""%>&positionId=<%=request.getParameter("positionId") != null ? request.getParameter("positionId") : ""%>&status=<%=request.getParameter("status") != null ? request.getParameter("status") : ""%>"><%=i%></a>
		</li>
		<%
		}
		%>

		<%
		if (currentPage != null && currentPage < totalPages) {
		%>
		<li class="page-item"><a class="page-link"
			href="?action=list&page=<%=currentPage + 1%>&searchKeyword=<%=request.getParameter("searchKeyword") != null ? request.getParameter("searchKeyword") : ""%>&searchType=<%=request.getParameter("searchType") != null ? request.getParameter("searchType") : ""%>&departmentId=<%=request.getParameter("departmentId") != null ? request.getParameter("departmentId") : ""%>&positionId=<%=request.getParameter("positionId") != null ? request.getParameter("positionId") : ""%>&status=<%=request.getParameter("status") != null ? request.getParameter("status") : ""%>">
				<i class="fas fa-chevron-right"></i>
		</a></li>
		<%
		}
		%>
	</ul>
</nav>
<%
}
%>

<script>
// 검색 초기화
function resetSearch() {
	document.getElementById('searchKeyword').value = '';
	document.getElementById('searchType').value = '';
	document.getElementById('departmentFilter').value = '';
	document.getElementById('positionFilter').value = '';
	document.getElementById('statusFilter').value = 'ACTIVE'; // 기본값을 ACTIVE로 설정
	
	// 폼 제출
	document.getElementById('searchForm').submit();
}

// 엔터키로 검색
document.addEventListener('DOMContentLoaded', function() {
	console.log('DOMContentLoaded 이벤트 발생');
	
	document.getElementById('searchKeyword').addEventListener('keypress', function(e) {
		if (e.key === 'Enter') {
			e.preventDefault();
			document.getElementById('searchForm').submit();
		}
	});
	
	// 툴팁 초기화
	var tooltipTriggerList = [].slice.call(document.querySelectorAll('[data-bs-toggle="tooltip"]'));
	var tooltipList = tooltipTriggerList.map(function (tooltipTriggerEl) {
		return new bootstrap.Tooltip(tooltipTriggerEl);
	});
	
	// 비밀번호 확인 모달의 삭제 버튼 이벤트 리스너
	const confirmDeleteBtn = document.getElementById('confirmDeleteBtn');
	if (confirmDeleteBtn) {
		confirmDeleteBtn.addEventListener('click', executeDelete);
		console.log('confirmDeleteBtn 이벤트 리스너 등록됨');
	} else {
		console.error('confirmDeleteBtn 요소를 찾을 수 없습니다.');
	}
	
	// 비밀번호 입력 필드에서 Enter 키 처리
	const confirmPassword = document.getElementById('confirmPassword');
	if (confirmPassword) {
		confirmPassword.addEventListener('keypress', function(e) {
			if (e.key === 'Enter') {
				e.preventDefault();
				executeDelete();
			}
		});
		console.log('confirmPassword 이벤트 리스너 등록됨');
	} else {
		console.error('confirmPassword 요소를 찾을 수 없습니다.');
	}
	
	// 모달 요소 존재 확인
	const modalElement = document.getElementById('passwordConfirmModal');
	if (modalElement) {
		console.log('passwordConfirmModal 요소 존재함');
	} else {
		console.error('passwordConfirmModal 요소를 찾을 수 없습니다.');
	}
});

// 전역 변수로 삭제할 직원 정보 저장
let employeeToDelete = {
    id: null,
    name: null
};

// 직원 삭제 확인 (비밀번호 확인 모달 표시)
function deleteEmployee(employeeId, employeeName) {
    console.log('deleteEmployee 호출됨:', employeeId, employeeName);
    
    try {
        // 삭제할 직원 정보 저장
        employeeToDelete.id = employeeId;
        employeeToDelete.name = employeeName;
        console.log('직원 정보 저장됨:', employeeToDelete);
        
        // 모달에 직원 이름 표시
        const nameElement = document.getElementById('employeeNameToDelete');
        if (nameElement) {
            nameElement.textContent = employeeName;
            console.log('직원 이름 표시됨:', employeeName);
        } else {
            console.error('employeeNameToDelete 요소를 찾을 수 없습니다.');
        }
        
        // 비밀번호 입력 필드 초기화
        const passwordElement = document.getElementById('confirmPassword');
        if (passwordElement) {
            passwordElement.value = '';
            console.log('비밀번호 필드 초기화됨');
        } else {
            console.error('confirmPassword 요소를 찾을 수 없습니다.');
        }
        
        // 모달 표시
        const modalElement = document.getElementById('passwordConfirmModal');
        if (modalElement) {
            const modal = new bootstrap.Modal(modalElement);
            modal.show();
            console.log('모달 표시됨');
        } else {
            console.error('passwordConfirmModal 요소를 찾을 수 없습니다.');
        }
    } catch (error) {
        console.error('deleteEmployee 함수에서 오류 발생:', error);
    }
}

// 실제 삭제 실행 함수
function executeDelete() {
    const password = document.getElementById('confirmPassword').value.trim();
    
    if (!password) {
        alert('비밀번호를 입력해주세요.');
        return;
    }
    
    // 비밀번호 확인을 위한 AJAX 요청
    fetch('${pageContext.request.contextPath}/hr/employee', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: 'action=verifyPassword&password=' + encodeURIComponent(password)
    })
    .then(response => response.json())
    .then(data => {
        if (data.success) {
            // 비밀번호 확인 성공 - 실제 삭제 실행
            const form = document.createElement('form');
            form.method = 'post';
            form.action = '${pageContext.request.contextPath}/hr/employee';
            
            const actionInput = document.createElement('input');
            actionInput.type = 'hidden';
            actionInput.name = 'action';
            actionInput.value = 'delete';
            
            const idInput = document.createElement('input');
            idInput.type = 'hidden';
            idInput.name = 'id';
            idInput.value = employeeToDelete.id;
            
            form.appendChild(actionInput);
            form.appendChild(idInput);
            document.body.appendChild(form);
            form.submit();
        } else {
            alert('비밀번호가 올바르지 않습니다.');
        }
    })
    .catch(error => {
        console.error('Error:', error);
        alert('비밀번호 확인 중 오류가 발생했습니다.');
    });
}

// 엑셀 내보내기 기능
function exportToExcel() {
	const params = new URLSearchParams(window.location.search);
	params.set('action', 'export');
	window.location.href = '${pageContext.request.contextPath}/hr/employee?' + params.toString();
}

// 권한 부족 메시지 표시
function showPermissionMessage(action) {
	let message = '';
	switch(action) {
		case '신규 등록':
			message = '직원 신규 등록은 관리자 또는 매니저 권한이 필요합니다.';
			break;
		case '수정':
			message = '직원 정보 수정은 관리자 또는 매니저 권한이 필요합니다.';
			break;
		case '삭제':
			message = '직원 삭제는 관리자 권한이 필요합니다.';
			break;
		default:
			message = '이 기능을 사용하려면 적절한 권한이 필요합니다.';
	}
	alert(message);
}
</script>

<!-- 비밀번호 확인 모달 -->
<div class="modal fade" id="passwordConfirmModal" tabindex="-1" aria-labelledby="passwordConfirmModalLabel" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header bg-danger text-white">
                <h5 class="modal-title" id="passwordConfirmModalLabel">
                    <i class="fas fa-shield-alt me-2"></i>삭제 확인
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <div class="alert alert-warning">
                    <i class="fas fa-exclamation-triangle me-2"></i>
                    <strong>경고:</strong> 이 작업은 되돌릴 수 없습니다!
                </div>
                <p>직원 '<span id="employeeNameToDelete"></span>'을(를) 삭제하려면 현재 비밀번호를 입력하세요.</p>
                
                <form id="passwordConfirmForm">
                    <div class="mb-3">
                        <label for="confirmPassword" class="form-label">
                            <i class="fas fa-lock me-1"></i>현재 비밀번호
                        </label>
                        <input type="password" class="form-control" id="confirmPassword" 
                               placeholder="비밀번호를 입력하세요" required>
                        <div class="form-text">
                            <i class="fas fa-info-circle me-1"></i>
                            보안을 위해 현재 로그인한 계정의 비밀번호를 입력해주세요.
                        </div>
                    </div>
                </form>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                    <i class="fas fa-times me-1"></i>취소
                </button>
                <button type="button" class="btn btn-danger" id="confirmDeleteBtn">
                    <i class="fas fa-trash me-1"></i>삭제 실행
                </button>
            </div>
        </div>
    </div>
</div>

<%@ include file="/jsp/common/footer.jsp"%>