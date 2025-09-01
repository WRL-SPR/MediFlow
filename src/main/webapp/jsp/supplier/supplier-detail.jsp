<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.mediflow.model.Supplier" %>

<%@ include file="../common/header.jsp" %>

<div class="container-fluid mt-4">
    <div class="row justify-content-center">
        <div class="col-lg-8">
            <div class="card">
                <div class="card-header">
                    <div class="d-flex justify-content-between align-items-center">
                        <h4 class="mb-0">
                            <i class="fas fa-building me-2"></i>공급업체 상세 정보
                        </h4>
                        <div>
                            <a href="${pageContext.request.contextPath}/supplier?action=form&id=${supplier.supplierId}" class="btn btn-primary me-2">
                                <i class="fas fa-edit me-2"></i>편집
                            </a>
                            <a href="${pageContext.request.contextPath}/supplier?action=list" class="btn btn-outline-secondary">
                                <i class="fas fa-arrow-left me-2"></i>목록으로
                            </a>
                        </div>
                    </div>
                </div>
                <div class="card-body">
                    <% Supplier supplier = (Supplier) request.getAttribute("supplier"); %>
                    <% if (supplier != null) { %>
                        <div class="row">
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label class="form-label fw-bold">공급업체 코드</label>
                                    <p class="form-control-plaintext">${supplier.supplierCode}</p>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label class="form-label fw-bold">공급업체명</label>
                                    <p class="form-control-plaintext">${supplier.supplierName}</p>
                                </div>
                            </div>
                        </div>
                        
                        <div class="row">
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label class="form-label fw-bold">업종 분류</label>
                                    <p class="form-control-plaintext">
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
                                    </p>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label class="form-label fw-bold">담당자</label>
                                    <p class="form-control-plaintext">${supplier.contactPerson}</p>
                                </div>
                            </div>
                        </div>
                        
                        <div class="row">
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label class="form-label fw-bold">연락처</label>
                                    <p class="form-control-plaintext">${supplier.phone}</p>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label class="form-label fw-bold">이메일</label>
                                    <p class="form-control-plaintext">${supplier.email}</p>
                                </div>
                            </div>
                        </div>
                        
                        <div class="mb-3">
                            <label class="form-label fw-bold">주소</label>
                            <p class="form-control-plaintext">${supplier.address}</p>
                        </div>
                        
                        <div class="row">
                            <div class="col-md-4">
                                <div class="mb-3">
                                    <label class="form-label fw-bold">신용등급</label>
                                    <p class="form-control-plaintext">
                                        <span class="badge bg-<%= 
                                            supplier.getCreditRating().equals("A") ? "success" : 
                                            supplier.getCreditRating().equals("B") ? "info" : 
                                            supplier.getCreditRating().equals("C") ? "warning" : "danger" 
                                        %>">
                                            ${supplier.creditRating}
                                        </span>
                                    </p>
                                </div>
                            </div>
                            <div class="col-md-4">
                                <div class="mb-3">
                                    <label class="form-label fw-bold">결제 조건</label>
                                    <p class="form-control-plaintext">${supplier.paymentTerms}일</p>
                                </div>
                            </div>
                            <div class="col-md-4">
                                <div class="mb-3">
                                    <label class="form-label fw-bold">배송 소요일</label>
                                    <p class="form-control-plaintext">${supplier.deliveryDays}일</p>
                                </div>
                            </div>
                        </div>
                        
                        <div class="row">
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label class="form-label fw-bold">우선 공급업체</label>
                                    <p class="form-control-plaintext">
                                        <span class="badge bg-<%= supplier.getIsPreferred().equals("Y") ? "success" : "secondary" %>">
                                            <%= supplier.getIsPreferred().equals("Y") ? "예" : "아니오" %>
                                        </span>
                                    </p>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label class="form-label fw-bold">활성 상태</label>
                                    <p class="form-control-plaintext">
                                        <span class="badge bg-<%= supplier.getIsActive().equals("Y") ? "success" : "danger" %>">
                                            <%= supplier.getIsActive().equals("Y") ? "활성" : "비활성" %>
                                        </span>
                                    </p>
                                </div>
                            </div>
                        </div>
                        
                        <% if (supplier.getNotes() != null && !supplier.getNotes().isEmpty()) { %>
                            <div class="mb-3">
                                <label class="form-label fw-bold">비고</label>
                                <p class="form-control-plaintext">${supplier.notes}</p>
                            </div>
                        <% } %>
                        
                        <div class="row">
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label class="form-label fw-bold">등록일</label>
                                    <p class="form-control-plaintext">${supplier.createdAt}</p>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label class="form-label fw-bold">최종 수정일</label>
                                    <p class="form-control-plaintext">${supplier.updatedAt}</p>
                                </div>
                            </div>
                        </div>
                    <% } else { %>
                        <div class="alert alert-warning">
                            <i class="fas fa-exclamation-triangle me-2"></i>
                            공급업체 정보를 찾을 수 없습니다.
                        </div>
                    <% } %>
                </div>
            </div>
        </div>
    </div>
</div>

<%@ include file="../common/footer.jsp" %>
