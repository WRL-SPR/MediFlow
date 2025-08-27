<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MediFlow - 공급업체 수정</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/common.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/inventory.css">
</head>
<body>
    <div class="container">
        <!-- 헤더 -->
        <jsp:include page="../../common/header.jsp" />
        
        <div class="main-content">
            <div class="page-header">
                <h1>✏️ 공급업체 수정</h1>
                <nav class="breadcrumb">
                    <a href="${pageContext.request.contextPath}/dashboard">대시보드</a>
                    <span class="separator">/</span>
                    <a href="${pageContext.request.contextPath}/inventory/supplier">공급업체 관리</a>
                    <span class="separator">/</span>
                    <span class="current">공급업체 수정</span>
                </nav>
            </div>

            <div class="content-card">
                <c:if test="${not empty supplier}">
                    <form id="supplierForm" action="${pageContext.request.contextPath}/inventory/supplier" method="post" class="form-large">
                        <input type="hidden" name="action" value="update">
                        <input type="hidden" name="supplierId" value="${supplier.supplierId}">
                        
                        <!-- 기본 정보 -->
                        <div class="form-section">
                            <h3>📋 기본 정보</h3>
                            <div class="form-row">
                                <div class="form-group">
                                    <label for="supplierCode">공급업체 코드 *</label>
                                    <input type="text" id="supplierCode" name="supplierCode" required 
                                           value="${supplier.supplierCode}" maxlength="20">
                                </div>
                                <div class="form-group">
                                    <label for="supplierName">공급업체명 *</label>
                                    <input type="text" id="supplierName" name="supplierName" required 
                                           value="${supplier.supplierName}" maxlength="100">
                                </div>
                            </div>
                            
                            <div class="form-row">
                                <div class="form-group">
                                    <label for="supplierType">공급업체 유형</label>
                                    <select id="supplierType" name="supplierType">
                                        <option value="">유형 선택</option>
                                        <option value="MEDICINE" ${supplier.supplierType == 'MEDICINE' ? 'selected' : ''}>의약품</option>
                                        <option value="MEDICAL_DEVICE" ${supplier.supplierType == 'MEDICAL_DEVICE' ? 'selected' : ''}>의료기기</option>
                                        <option value="CONSUMABLE" ${supplier.supplierType == 'CONSUMABLE' ? 'selected' : ''}>소모품</option>
                                        <option value="EQUIPMENT" ${supplier.supplierType == 'EQUIPMENT' ? 'selected' : ''}>장비</option>
                                        <option value="REAGENT" ${supplier.supplierType == 'REAGENT' ? 'selected' : ''}>시약</option>
                                        <option value="SERVICE" ${supplier.supplierType == 'SERVICE' ? 'selected' : ''}>서비스</option>
                                        <option value="OTHER" ${supplier.supplierType == 'OTHER' ? 'selected' : ''}>기타</option>
                                    </select>
                                </div>
                                <div class="form-group">
                                    <label for="businessNumber">사업자등록번호</label>
                                    <input type="text" id="businessNumber" name="businessNumber" 
                                           value="${supplier.businessNumber}" placeholder="123-45-67890" maxlength="12">
                                </div>
                            </div>
                        </div>

                        <!-- 연락처 정보 -->
                        <div class="form-section">
                            <h3>📞 연락처 정보</h3>
                            <div class="form-row">
                                <div class="form-group">
                                    <label for="phone">전화번호</label>
                                    <input type="tel" id="phone" name="phone" 
                                           value="${supplier.phone}" placeholder="02-1234-5678" maxlength="20">
                                </div>
                                <div class="form-group">
                                    <label for="email">이메일</label>
                                    <input type="email" id="email" name="email" 
                                           value="${supplier.email}" placeholder="contact@supplier.com" maxlength="100">
                                </div>
                            </div>
                            
                            <div class="form-row">
                                <div class="form-group">
                                    <label for="fax">팩스</label>
                                    <input type="tel" id="fax" name="fax" 
                                           value="${supplier.fax}" placeholder="02-1234-5679" maxlength="20">
                                </div>
                                <div class="form-group">
                                    <label for="website">웹사이트</label>
                                    <input type="url" id="website" name="website" 
                                           value="${supplier.website}" placeholder="https://www.supplier.com" maxlength="200">
                                </div>
                            </div>
                        </div>

                        <!-- 주소 정보 -->
                        <div class="form-section">
                            <h3>📍 주소 정보</h3>
                            <div class="form-group full-width">
                                <label for="address">주소</label>
                                <textarea id="address" name="address" rows="3" 
                                          placeholder="상세 주소를 입력하세요" maxlength="500">${supplier.address}</textarea>
                            </div>
                        </div>

                        <!-- 비즈니스 정보 -->
                        <div class="form-section">
                            <h3>💼 비즈니스 정보</h3>
                            <div class="form-row">
                                <div class="form-group">
                                    <label for="creditRating">신용등급</label>
                                    <select id="creditRating" name="creditRating">
                                        <option value="">등급 선택</option>
                                        <option value="A" ${supplier.creditRating == 'A' ? 'selected' : ''}>A (우수)</option>
                                        <option value="B" ${supplier.creditRating == 'B' ? 'selected' : ''}>B (양호)</option>
                                        <option value="C" ${supplier.creditRating == 'C' ? 'selected' : ''}>C (보통)</option>
                                        <option value="D" ${supplier.creditRating == 'D' ? 'selected' : ''}>D (주의)</option>
                                        <option value="E" ${supplier.creditRating == 'E' ? 'selected' : ''}>E (위험)</option>
                                    </select>
                                </div>
                                <div class="form-group">
                                    <label for="paymentTerms">결제조건 (일)</label>
                                    <input type="number" id="paymentTerms" name="paymentTerms" 
                                           value="${supplier.paymentTerms}" placeholder="30" min="0" max="365">
                                </div>
                            </div>
                            
                            <div class="form-row">
                                <div class="form-group">
                                    <label for="minimumOrderAmount">최소주문금액</label>
                                    <input type="number" id="minimumOrderAmount" name="minimumOrderAmount" 
                                           value="${supplier.minimumOrderAmount}" placeholder="10000" min="0" step="1000">
                                </div>
                                <div class="form-group">
                                    <label for="discountRate">할인율 (%)</label>
                                    <input type="number" id="discountRate" name="discountRate" 
                                           value="${supplier.discountRate}" placeholder="5" min="0" max="100" step="0.1">
                                </div>
                            </div>
                        </div>

                        <!-- 계좌 정보 -->
                        <div class="form-section">
                            <h3>🏦 계좌 정보</h3>
                            <div class="form-row">
                                <div class="form-group">
                                    <label for="bankAccount">은행계좌</label>
                                    <input type="text" id="bankAccount" name="bankAccount" 
                                           value="${supplier.bankAccount}" placeholder="123-456789-01-234" maxlength="50">
                                </div>
                                <div class="form-group">
                                    <label for="taxNumber">세금계산서 번호</label>
                                    <input type="text" id="taxNumber" name="taxNumber" 
                                           value="${supplier.taxNumber}" placeholder="세금계산서 번호" maxlength="50">
                                </div>
                            </div>
                        </div>

                        <!-- 기타 설정 -->
                        <div class="form-section">
                            <h3>⚙️ 기타 설정</h3>
                            <div class="form-row">
                                <div class="form-group checkbox-group">
                                    <label class="checkbox-label">
                                        <input type="checkbox" id="isPreferred" name="isPreferred" value="Y" 
                                               ${supplier.isPreferred == 'Y' ? 'checked' : ''}>
                                        <span class="checkmark"></span>
                                        선호 공급업체로 설정
                                    </label>
                                </div>
                                <div class="form-group checkbox-group">
                                    <label class="checkbox-label">
                                        <input type="checkbox" id="isActive" name="isActive" value="Y" 
                                               ${supplier.isActive == 'Y' ? 'checked' : ''}>
                                        <span class="checkmark"></span>
                                        활성 상태
                                    </label>
                                </div>
                            </div>
                            
                            <div class="form-group full-width">
                                <label for="notes">비고</label>
                                <textarea id="notes" name="notes" rows="4" 
                                          placeholder="추가 정보나 특이사항을 입력하세요" maxlength="1000">${supplier.notes}</textarea>
                            </div>
                        </div>

                        <!-- 버튼 영역 -->
                        <div class="form-actions">
                            <button type="submit" class="btn btn-primary">
                                <i class="icon">💾</i> 수정 완료
                            </button>
                            <button type="button" class="btn btn-secondary" onclick="history.back()">
                                <i class="icon">↩️</i> 취소
                            </button>
                            <button type="button" class="btn btn-outline" onclick="resetForm()">
                                <i class="icon">🔄</i> 원래대로
                            </button>
                        </div>
                    </form>
                </c:if>

                <c:if test="${empty supplier}">
                    <div class="error-message">
                        <h3>❌ 공급업체 정보를 찾을 수 없습니다</h3>
                        <p>요청하신 공급업체 정보가 존재하지 않거나 삭제되었습니다.</p>
                        <div class="action-buttons">
                            <a href="${pageContext.request.contextPath}/inventory/supplier" class="btn btn-primary">
                                공급업체 목록으로 돌아가기
                            </a>
                        </div>
                    </div>
                </c:if>
            </div>
        </div>

        <!-- 푸터 -->
        <jsp:include page="../../common/footer.jsp" />
    </div>

    <script src="${pageContext.request.contextPath}/js/inventory.js"></script>
    <script>
        // 폼 초기화 (원래 값으로 복원)
        function resetForm() {
            if (confirm('입력한 모든 내용을 원래 값으로 되돌리시겠습니까?')) {
                location.reload();
            }
        }

        // 폼 제출 전 유효성 검사
        document.getElementById('supplierForm').addEventListener('submit', function(e) {
            const supplierCode = document.getElementById('supplierCode').value.trim();
            const supplierName = document.getElementById('supplierName').value.trim();
            
            if (!supplierCode) {
                alert('공급업체 코드를 입력해주세요.');
                e.preventDefault();
                return;
            }
            
            if (!supplierName) {
                alert('공급업체명을 입력해주세요.');
                e.preventDefault();
                return;
            }
            
            // 전화번호 형식 검사
            const phone = document.getElementById('phone').value.trim();
            if (phone && !/^[\d-]+$/.test(phone)) {
                alert('올바른 전화번호 형식을 입력해주세요.');
                e.preventDefault();
                return;
            }
            
            // 이메일 형식 검사
            const email = document.getElementById('email').value.trim();
            if (email && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
                alert('올바른 이메일 형식을 입력해주세요.');
                e.preventDefault();
                return;
            }
        });

        // 사업자등록번호 자동 포맷팅
        document.getElementById('businessNumber').addEventListener('input', function(e) {
            let value = e.target.value.replace(/[^0-9]/g, '');
            if (value.length >= 3) {
                value = value.slice(0, 3) + '-' + value.slice(3);
            }
            if (value.length >= 6) {
                value = value.slice(0, 6) + '-' + value.slice(6);
            }
            e.target.value = value.slice(0, 12);
        });

        // 전화번호 자동 포맷팅
        document.getElementById('phone').addEventListener('input', function(e) {
            let value = e.target.value.replace(/[^0-9]/g, '');
            if (value.length >= 2) {
                value = value.slice(0, 2) + '-' + value.slice(2);
            }
            if (value.length >= 7) {
                value = value.slice(0, 7) + '-' + value.slice(7);
            }
            e.target.value = value.slice(0, 13);
        });
    </script>
</body>
</html> 