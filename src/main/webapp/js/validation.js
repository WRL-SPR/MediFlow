/**
 * MediFlow 클라이언트사이드 검증 유틸리티
 */

const MediFlowValidation = {
    
    // 이메일 검증
    validateEmail: function(email) {
        const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
        return emailRegex.test(email);
    },
    
    // 전화번호 검증 (한국 형식)
    validatePhone: function(phone) {
        const phoneRegex = /^01[016789]-?\d{3,4}-?\d{4}$/;
        return phoneRegex.test(phone.replace(/\s/g, ''));
    },
    
    // 사업자등록번호 검증
    validateBusinessNumber: function(businessNumber) {
        const cleanNumber = businessNumber.replace(/[^0-9]/g, '');
        if (cleanNumber.length !== 10) return false;
        
        const checkArray = [1, 3, 7, 1, 3, 7, 1, 3, 5];
        let sum = 0;
        
        for (let i = 0; i < 9; i++) {
            sum += parseInt(cleanNumber.charAt(i)) * checkArray[i];
        }
        
        sum += parseInt((parseInt(cleanNumber.charAt(8)) * 5) / 10);
        const remainder = sum % 10;
        const checkDigit = remainder === 0 ? 0 : 10 - remainder;
        
        return checkDigit === parseInt(cleanNumber.charAt(9));
    },
    
    // 직원번호 검증 (4자리 통일)
    validateEmployeeNumber: function(empNumber) {
        const empRegex = /^EMP\d{4}$/;
        return empRegex.test(empNumber);
    },
    
    // 품목코드 검증
    validateItemCode: function(itemCode) {
        const itemRegex = /^ITM\d{6}$/;
        return itemRegex.test(itemCode);
    },
    
    // 날짜 범위 검증
    validateDateRange: function(startDate, endDate) {
        const start = new Date(startDate);
        const end = new Date(endDate);
        return start <= end;
    },
    
    // 숫자만 입력 허용
    numbersOnly: function(event) {
        const char = String.fromCharCode(event.which);
        if (!/[0-9]/.test(char)) {
            event.preventDefault();
        }
    },
    
    // 금액 형식 검증
    validateAmount: function(amount) {
        const amountRegex = /^\d{1,12}(\.\d{1,2})?$/;
        return amountRegex.test(amount) && parseFloat(amount) >= 0;
    },
    
    // 폼 전체 검증
    validateForm: function(formId) {
        const form = document.getElementById(formId);
        const inputs = form.querySelectorAll('input[required], select[required], textarea[required]');
        let isValid = true;
        
        inputs.forEach(input => {
            if (!input.value.trim()) {
                input.classList.add('is-invalid');
                isValid = false;
            } else {
                input.classList.remove('is-invalid');
                input.classList.add('is-valid');
            }
        });
        
        return isValid;
    },
    
    // 실시간 검증 이벤트 바인딩
    bindValidationEvents: function() {
        // 이메일 필드
        document.querySelectorAll('input[type="email"]').forEach(input => {
            input.addEventListener('blur', function() {
                if (this.value && !MediFlowValidation.validateEmail(this.value)) {
                    this.classList.add('is-invalid');
                    this.nextElementSibling.textContent = '올바른 이메일 형식이 아닙니다.';
                } else {
                    this.classList.remove('is-invalid');
                }
            });
        });
        
        // 전화번호 필드
        document.querySelectorAll('input[data-type="phone"]').forEach(input => {
            input.addEventListener('blur', function() {
                if (this.value && !MediFlowValidation.validatePhone(this.value)) {
                    this.classList.add('is-invalid');
                } else {
                    this.classList.remove('is-invalid');
                }
            });
        });
        
        // 숫자만 입력 필드
        document.querySelectorAll('input[data-type="numbers-only"]').forEach(input => {
            input.addEventListener('keypress', MediFlowValidation.numbersOnly);
        });
    }
};

// DOM 로드 완료 시 이벤트 바인딩
document.addEventListener('DOMContentLoaded', function() {
    MediFlowValidation.bindValidationEvents();
});
