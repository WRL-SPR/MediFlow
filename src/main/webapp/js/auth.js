/* /webapp/js/auth.js */

document.addEventListener('DOMContentLoaded', function() {
    initializeFormValidation();
    initializePasswordStrength();
    initializeLoadingStates();
});

function initializeFormValidation() {
    // 비밀번호 확인 실시간 검증
    const password = document.getElementById('password');
    const confirm = document.getElementById('confirm');
    
    if (confirm && password) {
        confirm.addEventListener('input', function() {
            if (this.value && password.value !== this.value) {
                this.setCustomValidity('비밀번호가 일치하지 않습니다.');
                this.style.borderColor = '#e74c3c';
            } else {
                this.setCustomValidity('');
                this.style.borderColor = '#e1e8ed';
            }
        });
    }

    // 이메일 실시간 검증
    const email = document.getElementById('email');
    if (email) {
        email.addEventListener('blur', function() {
            const emailPattern = /^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$/;
            if (this.value && !emailPattern.test(this.value)) {
                this.style.borderColor = '#e74c3c';
                showFieldError(this, '올바른 이메일 형식을 입력해주세요.');
            } else {
                this.style.borderColor = '#e1e8ed';
                hideFieldError(this);
            }
        });
    }

    // 휴대폰 번호 자동 포맷팅
    const phone = document.getElementById('phone');
    if (phone) {
        phone.addEventListener('input', function() {
            let value = this.value.replace(/[^\d]/g, '');
            if (value.length >= 3 && value.length <= 7) {
                value = value.replace(/(\d{3})(\d{1,4})/, '$1-$2');
            } else if (value.length > 7) {
                value = value.replace(/(\d{3})(\d{4})(\d{1,4})/, '$1-$2-$3');
            }
            this.value = value.substring(0, 13); // 010-1234-5678
        });
    }
}

function initializePasswordStrength() {
    const password = document.getElementById('password');
    if (!password) return;

    // 비밀번호 강도 표시 요소 생성
    const strengthIndicator = document.createElement('div');
    strengthIndicator.className = 'password-strength';
    strengthIndicator.innerHTML = `
        <div class="strength-bar">
            <div class="strength-fill" data-strength="0"></div>
        </div>
        <span class="strength-text">보안 강도: 없음</span>
    `;

    password.parentNode.appendChild(strengthIndicator);

    password.addEventListener('input', function() {
        const strength = calculatePasswordStrength(this.value);
        updatePasswordStrength(strengthIndicator, strength);
    });
}

function calculatePasswordStrength(password) {
    let score = 0;
    
    if (password.length >= 8) score += 1;
    if (password.length >= 12) score += 1;
    if (/[a-z]/.test(password)) score += 1;
    if (/[A-Z]/.test(password)) score += 1;
    if (/[0-9]/.test(password)) score += 1;
    if (/[^A-Za-z0-9]/.test(password)) score += 1;

    return Math.min(score, 5);
}

function updatePasswordStrength(indicator, strength) {
    const fill = indicator.querySelector('.strength-fill');
    const text = indicator.querySelector('.strength-text');
    
    const levels = ['없음', '매우 약함', '약함', '보통', '강함', '매우 강함'];
    const colors = ['#ccc', '#e74c3c', '#e67e22', '#f39c12', '#27ae60', '#2ecc71'];
    
    fill.style.width = (strength * 20) + '%';
    fill.style.backgroundColor = colors[strength];
    text.textContent = '보안 강도: ' + levels[strength];
    
    fill.setAttribute('data-strength', strength);
}

function initializeLoadingStates() {
    // 폼 제출 시 로딩 상태
    document.querySelectorAll('form').forEach(form => {
        form.addEventListener('submit', function(e) {
            const submitBtn = form.querySelector('button[type="submit"]');
            if (submitBtn && !submitBtn.disabled) {
                submitBtn.disabled = true;
                submitBtn.dataset.originalText = submitBtn.textContent;
                
                if (submitBtn.classList.contains('btn-primary')) {
                    if (form.id === 'loginForm' || submitBtn.textContent.includes('로그인')) {
                        submitBtn.textContent = '로그인 중...';
                    } else {
                        submitBtn.textContent = '처리 중...';
                    }
                }
                
                // 5초 후 자동 복구 (네트워크 오류 대비)
                setTimeout(() => {
                    if (submitBtn.dataset.originalText) {
                        submitBtn.textContent = submitBtn.dataset.originalText;
                        submitBtn.disabled = false;
                    }
                }, 5000);
            }
        });
    });
}

function showFieldError(field, message) {
    hideFieldError(field); // 기존 에러 제거
    
    const error = document.createElement('div');
    error.className = 'field-error';
    error.textContent = message;
    error.style.color = '#e74c3c';
    error.style.fontSize = '0.8rem';
    error.style.marginTop = '0.25rem';
    
    field.parentNode.appendChild(error);
}

function hideFieldError(field) {
    const existingError = field.parentNode.querySelector('.field-error');
    if (existingError) {
        existingError.remove();
    }
}

// CSS for password strength (추가)
const style = document.createElement('style');
style.textContent = `
    .password-strength {
        margin-top: 0.5rem;
    }
    
    .strength-bar {
        width: 100%;
        height: 4px;
        background: #e1e8ed;
        border-radius: 2px;
        overflow: hidden;
        margin-bottom: 0.25rem;
    }
    
    .strength-fill {
        height: 100%;
        width: 0%;
        transition: all 0.3s ease;
        border-radius: 2px;
    }
    
    .strength-text {
        font-size: 0.8rem;
        color: #666;
    }
`;
document.head.appendChild(style);
