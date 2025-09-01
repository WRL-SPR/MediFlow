<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.mediflow.model.Supplier" %>
<%@ page import="java.text.SimpleDateFormat" %>

<%@ include file="../common/header.jsp" %>

<div class="container-fluid mt-4">
    <div class="row justify-content-center">
        <div class="col-lg-10">
            <div class="card">
                <div class="card-header">
                    <div class="d-flex justify-content-between align-items-center">
                        <h4 class="mb-0">
                            <i class="fas fa-building me-2"></i>
                            <span id="formTitle">새 공급업체 등록</span>
                        </h4>
                        <a href="${pageContext.request.contextPath}/supplier?action=list" class="btn btn-outline-secondary">
                            <i class="fas fa-arrow-left me-2"></i>목록으로
                        </a>
                    </div>
                </div>
                <div class="card-body">
                    <% Supplier supplier = (Supplier) request.getAttribute("supplier"); %>
                    <form action="${pageContext.request.contextPath}/supplier?action=save" method="post" id="supplierForm">
                        <% if (supplier != null) { %>
                            <input type="hidden" name="supplierId" value="<%= supplier.getSupplierId() %>">
                        <% } %>
                        
                        <div class="row">
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="supplierCode" class="form-label">공급업체 코드 <span class="text-danger">*</span></label>
                                    <input type="text" class="form-control" id="supplierCode" name="supplierCode" 
                                           value="<%= (supplier != null) ? supplier.getSupplierCode() : "" %>" 
                                           required placeholder="예: SUP001">
                                    <div class="form-text">고유한 공급업체 코드를 입력하세요</div>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="supplierName" class="form-label">공급업체명 <span class="text-danger">*</span></label>
                                    <input type="text" class="form-control" id="supplierName" name="supplierName" 
                                           value="<%= (supplier != null) ? supplier.getSupplierName() : "" %>" 
                                           required placeholder="공급업체명을 입력하세요">
                                </div>
                            </div>
                        </div>
                        
                        <div class="row">
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="supplierType" class="form-label">업종 분류 <span class="text-danger">*</span></label>
                                    <select class="form-select" id="supplierType" name="supplierType" required>
                                        <option value="">업종을 선택하세요</option>
                                        <option value="PHARMACEUTICAL" <%= (supplier != null && "PHARMACEUTICAL".equals(supplier.getSupplierType())) ? "selected" : "" %>>제약/의약품</option>
                                        <option value="MEDICAL_DEVICE" <%= (supplier != null && "MEDICAL_DEVICE".equals(supplier.getSupplierType())) ? "selected" : "" %>>의료기기</option>
                                        <option value="EQUIPMENT" <%= (supplier != null && "EQUIPMENT".equals(supplier.getSupplierType())) ? "selected" : "" %>>장비/장치</option>
                                    </select>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="contactPerson" class="form-label">담당자</label>
                                    <input type="text" class="form-control" id="contactPerson" name="contactPerson" 
                                           value="<%= (supplier != null) ? supplier.getContactPerson() : "" %>" 
                                           placeholder="담당자명을 입력하세요">
                                </div>
                            </div>
                        </div>
                        
                        <div class="row">
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="phoneNumber" class="form-label">연락처</label>
                                    <input type="tel" class="form-control" id="phoneNumber" name="phone" 
                                           value="<%= (supplier != null) ? supplier.getPhone() : "" %>" 
                                           placeholder="010-1234-5678">
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="email" class="form-label">이메일</label>
                                    <input type="email" class="form-control" id="email" name="email" 
                                           value="<%= (supplier != null) ? supplier.getEmail() : "" %>" 
                                           placeholder="example@company.com">
                                </div>
                            </div>
                        </div>
                        
                        <div class="mb-3">
                            <label for="address" class="form-label">주소</label>
                            <input type="text" class="form-control" id="address" name="address" 
                                   value="<%= (supplier != null) ? supplier.getAddress() : "" %>" 
                                   placeholder="상세 주소를 입력하세요">
                        </div>
                        
                        <div class="row">
                            <div class="col-md-4">
                                <div class="mb-3">
                                    <label for="creditRating" class="form-label">신용등급</label>
                                    <select class="form-select" id="creditRating" name="creditRating">
                                        <option value="A" <%= (supplier != null && "A".equals(supplier.getCreditRating())) ? "selected" : "" %>>A (우수)</option>
                                        <option value="B" <%= (supplier != null && "B".equals(supplier.getCreditRating())) ? "selected" : "" %>>B (양호)</option>
                                        <option value="C" <%= (supplier != null && "C".equals(supplier.getCreditRating())) ? "selected" : "" %>>C (보통)</option>
                                        <option value="D" <%= (supplier != null && "D".equals(supplier.getCreditRating())) ? "selected" : "" %>>D (주의)</option>
                                    </select>
                                </div>
                            </div>
                            <div class="col-md-4">
                                <div class="mb-3">
                                    <label for="paymentTerms" class="form-label">결제 조건 (일)</label>
                                    <input type="number" class="form-control" id="paymentTerms" name="paymentTerms" 
                                           value="<%= (supplier != null && supplier.getPaymentTerms() != null) ? supplier.getPaymentTerms() : 30 %>" 
                                           min="1" max="365" placeholder="30">
                                    <div class="form-text">일반적으로 30일</div>
                                </div>
                            </div>
                            <div class="col-md-4">
                                <div class="mb-3">
                                    <label for="deliveryDays" class="form-label">배송 소요일</label>
                                    <input type="number" class="form-control" id="deliveryDays" name="deliveryDays" 
                                           value="<%= (supplier != null && supplier.getDeliveryDays() != null) ? supplier.getDeliveryDays() : 7 %>" 
                                           min="1" max="30" placeholder="7">
                                    <div class="form-text">일반적으로 7일</div>
                                </div>
                            </div>
                        </div>
                        
                        <div class="row">
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="isPreferred" class="form-label">우선 공급업체</label>
                                    <select class="form-select" id="isPreferred" name="isPreferred">
                                        <option value="N" <%= (supplier != null && "N".equals(supplier.getIsPreferred())) ? "selected" : "" %>>아니오</option>
                                        <option value="Y" <%= (supplier != null && "Y".equals(supplier.getIsPreferred())) ? "selected" : "" %>>예</option>
                                    </select>
                                    <div class="form-text">우선적으로 거래하는 공급업체인 경우 선택</div>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="isActive" class="form-label">활성 상태</label>
                                    <select class="form-select" id="isActive" name="isActive">
                                        <option value="Y" <%= (supplier != null && "Y".equals(supplier.getIsActive())) ? "selected" : "" %>>활성</option>
                                        <option value="N" <%= (supplier != null && "N".equals(supplier.getIsActive())) ? "selected" : "" %>>비활성</option>
                                    </select>
                                    <div class="form-text">현재 거래 중인 공급업체인지 여부</div>
                                </div>
                            </div>
                        </div>
                        
                        <div class="mb-3">
                            <label for="notes" class="form-label">비고</label>
                            <textarea class="form-control" id="notes" name="notes" rows="3" 
                                      placeholder="공급업체에 대한 추가 정보나 특이사항을 입력하세요"><%= (supplier != null) ? supplier.getNotes() : "" %></textarea>
                        </div>
                        
                        <div class="d-flex justify-content-end gap-2">
                            <button type="button" class="btn btn-outline-secondary" onclick="resetForm()">
                                <i class="fas fa-undo me-2"></i>초기화
                            </button>
                            <button type="submit" class="btn btn-primary">
                                <i class="fas fa-save me-2"></i>저장
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
// URL 파라미터에서 편집 모드인지 확인
const urlParams = new URLSearchParams(window.location.search);
const isEditMode = urlParams.get('id') !== null;

// 페이지 로드 시 초기화
document.addEventListener('DOMContentLoaded', function() {
    if (isEditMode) {
        setEditMode();
    }
});

// 편집 모드 설정
function setEditMode() {
    document.getElementById('formTitle').textContent = '공급업체 정보 편집';
    document.getElementById('supplierCode').readOnly = true;
    document.getElementById('supplierCode').classList.add('bg-light');
}

// 폼 초기화
function resetForm() {
    if (confirm('입력한 내용을 모두 지우시겠습니까?')) {
        document.getElementById('supplierForm').reset();
    }
}

// 폼 제출 전 유효성 검사
document.getElementById('supplierForm').addEventListener('submit', function(event) {
    const supplierCode = document.getElementById('supplierCode').value.trim();
    const supplierName = document.getElementById('supplierName').value.trim();
    const supplierType = document.getElementById('supplierType').value;
    
    if (!supplierCode || !supplierName || !supplierType) {
        event.preventDefault();
        alert('필수 항목을 모두 입력해주세요.');
        return false;
    }
    
    if (supplierCode.length < 3) {
        event.preventDefault();
        alert('공급업체 코드는 최소 3자 이상이어야 합니다.');
        return false;
    }
    
    return true;
});
</script>

<%@ include file="../common/footer.jsp" %>