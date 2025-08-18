// MediFlow 공통 JavaScript 함수들 (OpenJDK 21 + Jakarta EE 9 최적화)

// 문서 로드 완료 시 초기화
document.addEventListener('DOMContentLoaded', function() {
    // Bootstrap 툴팁 초기화
    initializeTooltips();
    
    // 자동 포커스
    initializeAutoFocus();
    
    // 알림 메시지 자동 사라짐
    initializeAutoHideAlerts();
    
    // 파일 업로드 초기화
    initializeFileUploads();
    
    // 폼 검증 초기화
    initializeFormValidation();
});

/**
 * Bootstrap 툴팁 초기화
 */
function initializeTooltips() {
    const tooltipTriggerList = [].slice.call(document.querySelectorAll('[data-bs-toggle="tooltip"]'));
    tooltipTriggerList.map(function (tooltipTriggerEl) {
        return new bootstrap.Tooltip(tooltipTriggerEl);
    });
}

/**
 * 자동 포커스 초기화
 */
function initializeAutoFocus() {
    const autoFocus = document.querySelector('[data-autofocus]');
    if (autoFocus) {
        setTimeout(() => autoFocus.focus(), 100);
    }
}

/**
 * 알림 메시지 자동 사라짐
 */
function initializeAutoHideAlerts() {
    setTimeout(function() {
        const alerts = document.querySelectorAll('.alert-success');
        alerts.forEach(function(alert) {
            const bsAlert = new bootstrap.Alert(alert);
            bsAlert.close();
        });
    }, 5000);
}

/**
 * 파일 업로드 초기화
 */
function initializeFileUploads() {
    const fileInputs = document.querySelectorAll('input[type="file"]');
    fileInputs.forEach(input => {
        input.addEventListener('change', handleFileSelect);
    });
}

/**
 * 폼 검증 초기화
 */
function initializeFormValidation() {
    const forms = document.querySelectorAll('.needs-validation');
    forms.forEach(form => {
        form.addEventListener('submit', handleFormSubmit);
    });
}

// ========================================
// 파일 업로드 관련 함수들
// ========================================

/**
 * 파일 선택 처리
 */
function handleFileSelect(event) {
    const file = event.target.files[0];
    const preview = document.getElementById(event.target.id + 'Preview');
    
    if (file) {
        // 파일 크기 체크 (5MB)
        if (file.size > 5 * 1024 * 1024) {
            showErrorMessage('파일 크기가 너무 큽니다. 최대 5MB까지 업로드 가능합니다.');
            event.target.value = '';
            return;
        }
        
        // 파일 형식 체크
        const allowedTypes = ['image/jpeg', 'image/jpg', 'image/png', 'image/gif'];
        if (!allowedTypes.includes(file.type)) {
            showErrorMessage('허용되지 않는 파일 형식입니다. (JPG, PNG, GIF만 가능)');
            event.target.value = '';
            return;
        }
        
        // 미리보기 표시
        if (preview) {
            const reader = new FileReader();
            reader.onload = function(e) {
                preview.src = e.target.result;
                preview.style.display = 'block';
            };
            reader.readAsDataURL(file);
        }
        
        // 파일 정보 표시
        showFileInfo(file, event.target.id + 'Info');
    }
}

/**
 * 파일 정보 표시
 */
function showFileInfo(file, targetId) {
    const infoElement = document.getElementById(targetId);
    if (infoElement) {
        const fileSize = (file.size / 1024 / 1024).toFixed(2);
        infoElement.innerHTML = `
            <small class="text-muted">
                <i class="fas fa-file-image me-1"></i>
                ${file.name} (${fileSize} MB)
            </small>
        `;
    }
}

/**
 * 이미지 미리보기 삭제
 */
function removeImagePreview(inputId) {
    const input = document.getElementById(inputId);
    const preview = document.getElementById(inputId + 'Preview');
    const info = document.getElementById(inputId + 'Info');
    
    if (input) input.value = '';
    if (preview) {
        preview.src = '';
        preview.style.display = 'none';
    }
    if (info) info.innerHTML = '';
}

// ========================================
// 폼 처리 관련 함수들
// ========================================

/**
 * 폼 제출 처리
 */
function handleFormSubmit(event) {
    const form = event.target;
    
    if (!form.checkValidity()) {
        event.preventDefault();
        event.stopPropagation();
        showErrorMessage('필수 항목을 모두 입력해주세요.');
    }
    
    form.classList.add('was-validated');
}

/**
 * 폼 데이터 검증
 */
function validateForm(formId) {
    const form = document.getElementById(formId);
    if (!form) return false;
    
    let isValid = true;
    const errors = [];
    
    // 필수 입력 필드 체크
    const requiredFields = form.querySelectorAll('[required]');
    requiredFields.forEach(field => {
        if (!field.value.trim()) {
            field.classList.add('is-invalid');
            isValid = false;
            errors.push(`${getFieldLabel(field)}은(는) 필수 입력 항목입니다.`);
        } else {
            field.classList.remove('is-invalid');
            field.classList.add('is-valid');
        }
    });
    
    // 이메일 형식 체크
    const emailFields = form.querySelectorAll('input[type="email"]');
    emailFields.forEach(field => {
        if (field.value && !isValidEmail(field.value)) {
            field.classList.add('is-invalid');
            isValid = false;
            errors.push('올바른 이메일 형식을 입력해주세요.');
        }
    });
    
    // 전화번호 형식 체크
    const phoneFields = form.querySelectorAll('input[data-type="phone"]');
    phoneFields.forEach(field => {
        if (field.value && !isValidPhone(field.value)) {
            field.classList.add('is-invalid');
            isValid = false;
            errors.push('올바른 전화번호 형식을 입력해주세요. (예: 02-1234-5678)');
        }
    });
    
    if (!isValid && errors.length > 0) {
        showErrorMessage(errors[0]);
    }
    
    return isValid;
}

/**
 * 필드 라벨 가져오기
 */
function getFieldLabel(field) {
    const label = document.querySelector(`label[for="${field.id}"]`);
    return label ? label.textContent.replace('*', '').trim() : field.name;
}

// ========================================
// 유효성 검사 함수들
// ========================================

/**
 * 이메일 형식 검증
 */
function isValidEmail(email) {
    const emailPattern = /^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$/;
    return emailPattern.test(email);
}

/**
 * 전화번호 형식 검증
 */
function isValidPhone(phone) {
    const phonePattern = /^\d{2,3}-\d{3,4}-\d{4}$/;
    return phonePattern.test(phone);
}

/**
 * 사번 형식 검증
 */
function isValidEmpNo(empNo) {
    const empNoPattern = /^EMP\d{3,6}$/;
    return empNoPattern.test(empNo);
}

// ========================================
// UI 상호작용 함수들
// ========================================

/**
 * 확인 대화상자
 */
function confirmAction(message, callback) {
    if (confirm(message || '정말 실행하시겠습니까?')) {
        if (callback && typeof callback === 'function') {
            callback();
        }
        return true;
    }
    return false;
}

/**
 * 삭제 확인
 */
function confirmDelete(message, callback) {
    const msg = message || '정말 삭제하시겠습니까?\n삭제된 데이터는 복구할 수 없습니다.';
    return confirmAction(msg, callback);
}

/**
 * 로딩 스피너 표시
 */
function showLoading(button) {
    if (!button) return;
    
    const originalText = button.innerHTML;
    button.innerHTML = '<span class="spinner-border spinner-border-sm me-2"></span>처리중...';
    button.disabled = true;
    button.setAttribute('data-original-text', originalText);
}

/**
 * 로딩 스피너 숨김
 */
function hideLoading(button) {
    if (!button) return;
    
    const originalText = button.getAttribute('data-original-text');
    if (originalText) {
        button.innerHTML = originalText;
        button.disabled = false;
        button.removeAttribute('data-original-text');
    }
}

/**
 * 성공 알림 표시
 */
function showSuccessMessage(message) {
    showAlert(message, 'success');
}

/**
 * 에러 알림 표시
 */
function showErrorMessage(message) {
    showAlert(message, 'danger');
}

/**
 * 정보 알림 표시
 */
function showInfoMessage(message) {
    showAlert(message, 'info');
}

/**
 * 알림 메시지 표시
 */
function showAlert(message, type) {
    // 기존 알림 제거
    const existingAlerts = document.querySelectorAll('.dynamic-alert');
    existingAlerts.forEach(alert => alert.remove());
    
    const alertDiv = document.createElement('div');
    alertDiv.className = `alert alert-${type} alert-dismissible fade show dynamic-alert`;
    alertDiv.style.position = 'fixed';
    alertDiv.style.top = '20px';
    alertDiv.style.right = '20px';
    alertDiv.style.zIndex = '9999';
    alertDiv.style.minWidth = '300px';
    
    const icon = type === 'success' ? 'check-circle' : 
                 type === 'danger' ? 'exclamation-triangle' : 
                 type === 'info' ? 'info-circle' : 'bell';
    
    alertDiv.innerHTML = `
        <i class="fas fa-${icon} me-2"></i>${message}
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    `;
    
    document.body.appendChild(alertDiv);
    
    // 5초 후 자동 제거
    setTimeout(() => {
        if (alertDiv && alertDiv.parentNode) {
            alertDiv.parentNode.removeChild(alertDiv);
        }
    }, 5000);
}

// ========================================
// 데이터 처리 함수들
// ========================================

/**
 * 숫자 콤마 포맷팅
 */
function numberWithCommas(x) {
    if (x === null || x === undefined || x === '') return '';
    return x.toString().replace(/\B(?=(\d{3})+(?!\d))/g, ",");
}

/**
 * 콤마 제거한 숫자 반환
 */
function removeCommas(str) {
    return str.replace(/,/g, '');
}

/**
 * 날짜 포맷팅 (YYYY-MM-DD)
 */
function formatDate(date) {
    if (!date) return '';
    if (typeof date === 'string') {
        date = new Date(date);
    }
    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, '0');
    const day = String(date.getDate()).padStart(2, '0');
    return `${year}-${month}-${day}`;
}

/**
 * 전화번호 자동 포맷팅
 */
function formatPhoneNumber(input) {
    let phone = input.value.replace(/[^0-9]/g, '');
    
    if (phone.length === 11) {
        phone = phone.replace(/(\d{3})(\d{4})(\d{4})/, '$1-$2-$3');
    } else if (phone.length === 10) {
        phone = phone.replace(/(\d{3})(\d{3})(\d{4})/, '$1-$2-$3');
    } else if (phone.length === 9) {
        phone = phone.replace(/(\d{2})(\d{3})(\d{4})/, '$1-$2-$3');
    }
    
    input.value = phone;
}

/**
 * 숫자만 입력 허용
 */
function onlyNumbers(event) {
    const charCode = event.which ? event.which : event.keyCode;
    if (charCode > 31 && (charCode < 48 || charCode > 57)) {
        return false;
    }
    return true;
}

/**
 * 가격 입력 필드 포맷팅
 */
function formatPriceInput(input) {
    let value = input.value.replace(/[^0-9]/g, '');
    if (value) {
        value = numberWithCommas(value);
    }
    input.value = value;
}

// ========================================
// 테이블 관련 함수들
// ========================================

/**
 * 테이블 행 선택/해제
 */
function toggleRowSelection(checkbox) {
    const row = checkbox.closest('tr');
    if (checkbox.checked) {
        row.classList.add('table-active');
    } else {
        row.classList.remove('table-active');
    }
}

/**
 * 전체 선택/해제
 */
function toggleAllRows(masterCheckbox) {
    const checkboxes = document.querySelectorAll('tbody input[type="checkbox"][name="selectedIds"]');
    checkboxes.forEach(checkbox => {
        checkbox.checked = masterCheckbox.checked;
        toggleRowSelection(checkbox);
    });
}

/**
 * 선택된 행들의 ID 가져오기
 */
function getSelectedIds() {
    const checkboxes = document.querySelectorAll('input[name="selectedIds"]:checked');
    return Array.from(checkboxes).map(checkbox => checkbox.value);
}

/**
 * 선택된 행 개수 확인
 */
function getSelectedCount() {
    return getSelectedIds().length;
}

// ========================================
// 페이지네이션 함수들
// ========================================

/**
 * 페이지 이동
 */
function goToPage(page) {
    const form = document.getElementById('searchForm');
    if (form) {
        let pageInput = form.querySelector('input[name="page"]');
        if (!pageInput) {
            pageInput = document.createElement('input');
            pageInput.type = 'hidden';
            pageInput.name = 'page';
            form.appendChild(pageInput);
        }
        pageInput.value = page;
        form.submit();
    } else {
        const url = new URL(window.location.href);
        url.searchParams.set('page', page);
        window.location.href = url.toString();
    }
}

/**
 * 검색 폼 초기화
 */
function resetSearchForm() {
    const form = document.getElementById('searchForm');
    if (form) {
        // hidden input 제외하고 모든 입력 필드 초기화
        const inputs = form.querySelectorAll('input:not([type="hidden"]), select, textarea');
        inputs.forEach(input => {
            if (input.type === 'checkbox' || input.type === 'radio') {
                input.checked = false;
            } else {
                input.value = '';
            }
            input.classList.remove('is-valid', 'is-invalid');
        });
        
        // 검색 실행
        form.submit();
    }
}

// ========================================
// AJAX 관련 함수들
// ========================================

/**
 * AJAX GET 요청
 */
function sendGetRequest(url, successCallback, errorCallback) {
    fetch(url, {
        method: 'GET',
        headers: {
            'Content-Type': 'application/json',
        }
    })
    .then(response => response.json())
    .then(data => {
        if (successCallback) successCallback(data);
    })
    .catch(error => {
        console.error('GET 요청 실패:', error);
        if (errorCallback) errorCallback(error);
        else showErrorMessage('서버 요청 중 오류가 발생했습니다.');
    });
}

/**
 * AJAX POST 요청
 */
function sendPostRequest(url, data, successCallback, errorCallback) {
    const formData = new FormData();
    
    // 데이터를 FormData에 추가
    if (data) {
        Object.keys(data).forEach(key => {
            formData.append(key, data[key]);
        });
    }
    
    fetch(url, {
        method: 'POST',
        body: formData
    })
    .then(response => response.json())
    .then(data => {
        if (successCallback) successCallback(data);
    })
    .catch(error => {
        console.error('POST 요청 실패:', error);
        if (errorCallback) errorCallback(error);
        else showErrorMessage('서버 요청 중 오류가 발생했습니다.');
    });
}

// ========================================
// 기타 유틸리티 함수들
// ========================================

/**
 * 브라우저 뒤로가기 시 새로고침 방지
 */
window.addEventListener('pageshow', function(event) {
    if (event.persisted) {
        window.location.reload();
    }
});

/**
 * 전역 오류 처리
 */
window.addEventListener('error', function(event) {
    console.error('JavaScript Error:', event.error);
});

/**
 * 사번 자동 생성
 */
function generateEmpNo() {
    const timestamp = Date.now().toString().slice(-6);
    return 'EMP' + timestamp;
}

/**
 * Enter 키 이벤트 처리
 */
function handleEnterKey(event, callback) {
    if (event.key === 'Enter') {
        event.preventDefault();
        if (callback && typeof callback === 'function') {
            callback();
        }
    }
}

/**
 * 모달 창 열기
 */
function openModal(modalId) {
    const modal = document.getElementById(modalId);
    if (modal) {
        const bsModal = new bootstrap.Modal(modal);
        bsModal.show();
    }
}

/**
 * 모달 창 닫기
 */
function closeModal(modalId) {
    const modal = document.getElementById(modalId);
    if (modal) {
        const bsModal = bootstrap.Modal.getInstance(modal);
        if (bsModal) {
            bsModal.hide();
        }
    }
}
