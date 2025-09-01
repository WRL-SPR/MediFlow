<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.mediflow.model.Supplier" %>
<%@ page import="java.util.List" %>

<%@ include file="../common/header.jsp" %>

<div class="container-fluid mt-4">
    <div class="row">
        <div class="col-12">
            <div class="d-flex justify-content-between align-items-center mb-4">
                <h2><i class="fas fa-building me-2"></i>공급업체 관리</h2>
                <a href="${pageContext.request.contextPath}/supplier?action=form" class="btn btn-primary">
                    <i class="fas fa-plus me-2"></i>새 공급업체 등록
                </a>
            </div>
            
            <!-- 검색 및 필터 -->
            <div class="card mb-4">
                <div class="card-body">
                    <div class="row">
                        <div class="col-md-4">
                            <input type="text" class="form-control" placeholder="공급업체명 검색..." id="searchSupplier">
                        </div>
                        <div class="col-md-3">
                            <select class="form-select" id="typeFilter">
                                <option value="">전체 업종</option>
                                <option value="PHARMACEUTICAL">제약/의약품</option>
                                <option value="MEDICAL_DEVICE">의료기기</option>
                                <option value="EQUIPMENT">장비/장치</option>
                            </select>
                        </div>
                        <div class="col-md-3">
                            <select class="form-select" id="statusFilter">
                                <option value="">전체 상태</option>
                                <option value="Y">활성</option>
                                <option value="N">비활성</option>
                            </select>
                        </div>
                        <div class="col-md-2">
                            <button class="btn btn-outline-secondary w-100" onclick="applyFilters()">
                                <i class="fas fa-search me-1"></i>검색
                            </button>
                        </div>
                    </div>
                </div>
            </div>
            
            <!-- 공급업체 목록 테이블 -->
            <div class="card">
                <div class="card-header">
                    <h5 class="mb-0">공급업체 목록 (총 <span id="totalCount">0</span>개)</h5>
                </div>
                <div class="card-body">
                    <div class="table-responsive">
                        <table class="table table-hover">
                            <thead class="table-light">
                                <tr>
                                    <th>공급업체 코드</th>
                                    <th>공급업체명</th>
                                    <th>업종 분류</th>
                                    <th>담당자</th>
                                    <th>연락처</th>
                                    <th>이메일</th>
                                    <th>신용등급</th>
                                    <th>상태</th>
                                    <th>작업</th>
                                </tr>
                            </thead>
                            <tbody id="supplierTableBody">
                                <%
                                    List<Supplier> suppliers = (List<Supplier>) request.getAttribute("suppliers");
                                    if (suppliers != null) {
                                        for (Supplier supplier : suppliers) {
                                %>
                                    <tr data-supplier-id="<%= supplier.getSupplierId() %>">
                                        <td><strong><%= supplier.getSupplierCode() %></strong></td>
                                        <td><%= supplier.getSupplierName() %></td>
                                        <td>
                                            <span class="badge bg-secondary">
                                                <% 
                                                    String type = supplier.getSupplierType();
                                                    switch(type) {
                                                        case "PHARMACEUTICAL":
                                                            out.print("제약/의약품");
                                                            break;
                                                        case "MEDICAL_DEVICE":
                                                            out.print("의료기기");
                                                            break;
                                                        case "EQUIPMENT":
                                                            out.print("장비/장치");
                                                            break;
                                                        default:
                                                            out.print(type);
                                                    }
                                                %>
                                            </span>
                                        </td>
                                        <td><%= supplier.getContactPerson() != null ? supplier.getContactPerson() : "-" %></td>
                                        <td><%= supplier.getPhone() != null ? supplier.getPhone() : "-" %></td>
                                        <td><%= supplier.getEmail() != null ? supplier.getEmail() : "-" %></td>
                                        <td>
                                            <span class="badge bg-<%= 
                                                supplier.getCreditRating().equals("A") ? "success" : 
                                                supplier.getCreditRating().equals("B") ? "info" : 
                                                supplier.getCreditRating().equals("C") ? "warning" : "danger" 
                                            %>">
                                                <%= supplier.getCreditRating() %>
                                            </span>
                                        </td>
                                        <td>
                                            <span class="badge bg-<%= supplier.getIsActive().equals("Y") ? "success" : "danger" %>">
                                                <%= supplier.getIsActive().equals("Y") ? "활성" : "비활성" %>
                                            </span>
                                        </td>
                                        <td>
                                            <div class="btn-group" role="group">
                                                <a href="${pageContext.request.contextPath}/supplier?action=view&id=<%= supplier.getSupplierId() %>" 
                                                   class="btn btn-sm btn-outline-info" title="상세보기">
                                                    <i class="fas fa-eye"></i>
                                                </a>
                                                <a href="${pageContext.request.contextPath}/supplier?action=form&id=<%= supplier.getSupplierId() %>" 
                                                   class="btn btn-sm btn-outline-primary" title="편집">
                                                    <i class="fas fa-edit"></i>
                                                </a>
                                                <button type="button" class="btn btn-sm btn-outline-danger" 
                                                        onclick="confirmDelete(<%= supplier.getSupplierId() %>, '<%= supplier.getSupplierName() %>')" 
                                                        title="삭제">
                                                    <i class="fas fa-trash"></i>
                                                </button>
                                            </div>
                                        </td>
                                    </tr>
                                <%
                                        }
                                    }
                                %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
// 페이지 로드 시 총 개수 업데이트
document.addEventListener('DOMContentLoaded', function() {
    updateTotalCount();
});

// 총 개수 업데이트
function updateTotalCount() {
    const rowCount = document.querySelectorAll('#supplierTableBody tr').length;
    document.getElementById('totalCount').textContent = rowCount;
}

// 필터 적용
function applyFilters() {
    const searchTerm = document.getElementById('searchSupplier').value.toLowerCase();
    const typeFilter = document.getElementById('typeFilter').value;
    const statusFilter = document.getElementById('statusFilter').value;
    
    const rows = document.querySelectorAll('#supplierTableBody tr');
    let visibleCount = 0;
    
    rows.forEach(row => {
        const supplierName = row.cells[1].textContent.toLowerCase();
        const supplierType = row.cells[2].textContent;
        const status = row.cells[7].textContent.includes('활성') ? 'Y' : 'N';
        
        const matchesSearch = supplierName.includes(searchTerm);
        const matchesType = !typeFilter || supplierType.includes(typeFilter === 'PHARMACEUTICAL' ? '제약' : 
                                                              typeFilter === 'MEDICAL_DEVICE' ? '의료기기' : 
                                                              typeFilter === 'EQUIPMENT' ? '장비' : '');
        const matchesStatus = !statusFilter || status === statusFilter;
        
        if (matchesSearch && matchesType && matchesStatus) {
            row.style.display = '';
            visibleCount++;
        } else {
            row.style.display = 'none';
        }
    });
    
    document.getElementById('totalCount').textContent = visibleCount;
}

// 삭제 확인
function confirmDelete(supplierId, supplierName) {
    try {
        const displayName = supplierName || '알 수 없는 공급업체';
        
        if (confirm("정말로 '" + displayName + "' 공급업체를 삭제하시겠습니까?\n\n삭제된 데이터는 복구할 수 없습니다.")) {
            const deleteUrl = "${pageContext.request.contextPath}/supplier?action=delete&id=" + supplierId;
            window.location.href = deleteUrl;
        }
    } catch (error) {
        console.error('삭제 확인 중 오류 발생:', error);
        alert('삭제 처리 중 오류가 발생했습니다.');
    }
}

// 성공/에러 메시지 표시
<%
    String successMessage = request.getParameter("successMessage");
    String errorMessage = request.getParameter("errorMessage");
    
    if (successMessage != null && !successMessage.isEmpty()) {
%>
    document.addEventListener('DOMContentLoaded', function() {
        showAlert('success', '<%= successMessage %>');
    });
<%
    }
    if (errorMessage != null && !errorMessage.isEmpty()) {
%>
    document.addEventListener('DOMContentLoaded', function() {
        showAlert('danger', '<%= errorMessage %>');
    });
<%
    }
%>

// 알림 표시 함수
function showAlert(type, message) {
    const alertDiv = document.createElement('div');
    alertDiv.className = `alert alert-${type} alert-dismissible fade show`;
    alertDiv.innerHTML = `
        ${message}
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    `;
    
    const container = document.querySelector('.container-fluid');
    container.insertBefore(alertDiv, container.firstChild);
    
    // 5초 후 자동으로 사라지게 설정
    setTimeout(() => {
        if (alertDiv.parentNode) {
            alertDiv.remove();
        }
    }, 5000);
}
</script>

<%@ include file="../common/footer.jsp" %>