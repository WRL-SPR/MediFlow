<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<%@ include file="../common/header.jsp" %>

<div class="container-fluid mt-4">
    <div class="row justify-content-center">
        <div class="col-lg-8">
            <div class="card">
                <div class="card-header">
                    <div class="d-flex justify-content-between align-items-center">
                        <h4 class="mb-0">
                            <i class="fas fa-plus me-2"></i>
                            <span id="formTitle">새 물품 등록</span>
                        </h4>
                        <a href="${pageContext.request.contextPath}/inventory?action=list" class="btn btn-outline-secondary">
                            <i class="fas fa-arrow-left me-2"></i>목록으로
                        </a>
                    </div>
                </div>
                <div class="card-body">
                    <form id="itemForm" onsubmit="saveItem(event)">
                        <div class="row">
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="itemCode" class="form-label">물품 코드 <span class="text-danger">*</span></label>
                                    <input type="text" class="form-control" id="itemCode" name="itemCode" required>
                                    <div class="form-text">고유한 물품 코드를 입력하세요 (예: ITEM001)</div>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="itemName" class="form-label">물품명 <span class="text-danger">*</span></label>
                                    <input type="text" class="form-control" id="itemName" name="itemName" required>
                                </div>
                            </div>
                        </div>
                        
                        <div class="row">
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="category" class="form-label">카테고리 <span class="text-danger">*</span></label>
                                    <select class="form-select" id="category" name="category" required>
                                        <option value="">카테고리 선택</option>
                                        <option value="의료용품">의료용품</option>
                                        <option value="소모품">소모품</option>
                                        <option value="장비">장비</option>
                                        <option value="약품">약품</option>
                                        <option value="기타">기타</option>
                                    </select>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="unit" class="form-label">단위</label>
                                    <select class="form-select" id="unit" name="unit">
                                        <option value="개">개</option>
                                        <option value="박스">박스</option>
                                        <option value="팩">팩</option>
                                        <option value="병">병</option>
                                        <option value="통">통</option>
                                        <option value="세트">세트</option>
                                    </select>
                                </div>
                            </div>
                        </div>
                        
                        <div class="row">
                            <div class="col-md-4">
                                <div class="mb-3">
                                    <label for="currentStock" class="form-label">현재 재고</label>
                                    <input type="number" class="form-control" id="currentStock" name="currentStock" min="0" value="0">
                                </div>
                            </div>
                            <div class="col-md-4">
                                <div class="mb-3">
                                    <label for="safetyStock" class="form-label">안전 재고 <span class="text-danger">*</span></label>
                                    <input type="number" class="form-control" id="safetyStock" name="safetyStock" min="0" required>
                                    <div class="form-text">이 수량 이하로 떨어지면 알림</div>
                                </div>
                            </div>
                            <div class="col-md-4">
                                <div class="mb-3">
                                    <label for="maxStock" class="form-label">최대 재고</label>
                                    <input type="number" class="form-control" id="maxStock" name="maxStock" min="0">
                                </div>
                            </div>
                        </div>
                        
                        <div class="row">
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="supplier" class="form-label">공급업체</label>
                                    <select class="form-select" id="supplier" name="supplier">
                                        <option value="">공급업체 선택</option>
                                        <option value="공급업체A">공급업체A</option>
                                        <option value="공급업체B">공급업체B</option>
                                        <option value="공급업체C">공급업체C</option>
                                    </select>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="location" class="form-label">보관 위치</label>
                                    <input type="text" class="form-control" id="location" name="location" placeholder="예: 창고A-01">
                                </div>
                            </div>
                        </div>
                        
                        <div class="mb-3">
                            <label for="description" class="form-label">설명</label>
                            <textarea class="form-control" id="description" name="description" rows="3" placeholder="물품에 대한 상세 설명을 입력하세요"></textarea>
                        </div>
                        
                        <div class="row">
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="expiryDate" class="form-label">유통기한</label>
                                    <input type="date" class="form-control" id="expiryDate" name="expiryDate">
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="price" class="form-label">단가</label>
                                    <div class="input-group">
                                        <input type="number" class="form-control" id="price" name="price" min="0" step="0.01">
                                        <span class="input-group-text">원</span>
                                    </div>
                                </div>
                            </div>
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
const isEditMode = urlParams.get('edit') === 'true';
const itemId = urlParams.get('id');

// 페이지 로드 시 초기화
document.addEventListener('DOMContentLoaded', function() {
    if (isEditMode) {
        setEditMode();
        loadItemData(itemId);
    }
});

// 편집 모드 설정
function setEditMode() {
    document.getElementById('formTitle').textContent = '물품 정보 편집';
    document.getElementById('itemCode').readOnly = true;
    document.getElementById('itemCode').classList.add('bg-light');
}

// 물품 데이터 로드 (편집 모드)
function loadItemData(id) {
    // 실제로는 서버에서 데이터를 가져와야 함
    // 여기서는 샘플 데이터 사용
    const sampleItem = {
        code: 'ITEM001',
        name: '수술용 마스크',
        category: '의료용품',
        unit: '개',
        currentStock: 150,
        safetyStock: 50,
        maxStock: 500,
        supplier: '공급업체A',
        location: '창고A-01',
        description: '수술실에서 사용하는 일회용 마스크입니다.',
        expiryDate: '2026-12-31',
        price: 1500
    };
    
    // 폼에 데이터 채우기
    document.getElementById('itemCode').value = sampleItem.code;
    document.getElementById('itemName').value = sampleItem.name;
    document.getElementById('category').value = sampleItem.category;
    document.getElementById('unit').value = sampleItem.unit;
    document.getElementById('currentStock').value = sampleItem.currentStock;
    document.getElementById('safetyStock').value = sampleItem.safetyStock;
    document.getElementById('maxStock').value = sampleItem.maxStock;
    document.getElementById('supplier').value = sampleItem.supplier;
    document.getElementById('location').value = sampleItem.location;
    document.getElementById('description').value = sampleItem.description;
    document.getElementById('expiryDate').value = sampleItem.expiryDate;
    document.getElementById('price').value = sampleItem.price;
}

// 물품 저장
function saveItem(event) {
    event.preventDefault();
    
    // 폼 데이터 수집
    const formData = new FormData(event.target);
    const itemData = Object.fromEntries(formData.entries());
    
    // 유효성 검사
    if (!validateForm(itemData)) {
        return;
    }
    
    // 저장 처리 (실제로는 서버로 전송)
    console.log('저장할 물품 데이터:', itemData);
    
    // 성공 메시지 표시
    alert(isEditMode ? '물품 정보가 수정되었습니다.' : '새 물품이 등록되었습니다.');
    
    // 목록 페이지로 이동
    window.location.href = '${pageContext.request.contextPath}/inventory?action=list';
}

// 폼 유효성 검사
function validateForm(data) {
    if (!data.itemCode || !data.itemName || !data.category || !data.safetyStock) {
        alert('필수 항목을 모두 입력해주세요.');
        return false;
    }
    
    if (data.safetyStock < 0) {
        alert('안전 재고는 0 이상이어야 합니다.');
        return false;
    }
    
    if (data.currentStock < 0) {
        alert('현재 재고는 0 이상이어야 합니다.');
        return false;
    }
    
    return true;
}

// 폼 초기화
function resetForm() {
    if (confirm('입력한 내용을 모두 지우시겠습니까?')) {
        document.getElementById('itemForm').reset();
    }
}
</script>

<%@ include file="../common/footer.jsp" %>
