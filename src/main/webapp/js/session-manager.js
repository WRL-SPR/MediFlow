/**
 * 세션 관리 JavaScript
 * 사용자 활동을 모니터링하고 세션 연장 기능을 제공합니다.
 */

class SessionManager {
    constructor() {
        this.sessionTimeout = 2 * 60 * 1000; // 2분 (밀리초)
        this.warningTime = 30 * 1000; // 30초 전 경고
        this.lastActivity = Date.now();
        this.warningShown = false;
        this.sessionExpired = false;
        this.countdownInterval = null;
        this.warningTimeout = null;
        this.expireTimeout = null;
        
        this.init();
    }
    
    init() {
        // 사용자 활동 이벤트 리스너 등록
        this.bindActivityEvents();
        
        // 세션 만료 타이머 시작
        this.startSessionTimer();
        
        // 주기적으로 세션 상태 확인
        setInterval(() => this.checkSessionStatus(), 10000); // 10초마다 확인
    }
    
    bindActivityEvents() {
        const events = ['mousedown', 'keypress', 'scroll', 'touchstart', 'click'];
        
        events.forEach(event => {
            document.addEventListener(event, () => this.resetActivity(), { passive: true });
        });
        
        // 폼 입력 이벤트
        document.addEventListener('input', () => this.resetActivity(), { passive: true });
        document.addEventListener('change', () => this.resetActivity(), { passive: true });
        
        // 페이지 가시성 변경 감지
        document.addEventListener('visibilitychange', () => {
            if (!document.hidden) {
                this.resetActivity();
            }
        });
    }
    
    resetActivity() {
        if (this.sessionExpired) return;
        
        this.lastActivity = Date.now();
        
        // 경고 모달이 표시되어 있다면 숨기지 않음 - 사용자가 직접 선택할 때까지 유지
        // 마우스 움직임으로는 모달이 사라지지 않음
        
        // 타이머 재시작
        this.startSessionTimer();
    }
    
    startSessionTimer() {
        // 기존 타이머 정리
        this.clearTimers();
        
        // 경고 타이머 설정
        this.warningTimeout = setTimeout(() => {
            this.showWarningModal();
        }, this.sessionTimeout - this.warningTime);
        
        // 세션 만료 타이머 설정
        this.expireTimeout = setTimeout(() => {
            this.expireSession();
        }, this.sessionTimeout);
    }
    
    clearTimers() {
        if (this.warningTimeout) {
            clearTimeout(this.warningTimeout);
            this.warningTimeout = null;
        }
        if (this.expireTimeout) {
            clearTimeout(this.expireTimeout);
            this.expireTimeout = null;
        }
        if (this.countdownInterval) {
            clearInterval(this.countdownInterval);
            this.countdownInterval = null;
        }
    }
    
    showWarningModal() {
        if (this.warningShown || this.sessionExpired) return;
        
        this.warningShown = true;
        const modal = new bootstrap.Modal(document.getElementById('sessionExtendModal'));
        modal.show();
        
        // 카운트다운 시작
        this.startCountdown();
        
        // 이벤트 리스너 등록
        this.bindModalEvents();
    }
    
    hideWarningModal() {
        this.warningShown = false;
        const modal = bootstrap.Modal.getInstance(document.getElementById('sessionExtendModal'));
        if (modal) {
            modal.hide();
        }
        
        if (this.countdownInterval) {
            clearInterval(this.countdownInterval);
            this.countdownInterval = null;
        }
    }
    
    startCountdown() {
        let timeLeft = Math.ceil(this.warningTime / 1000);
        const countdownElement = document.getElementById('sessionCountdown');
        
        this.countdownInterval = setInterval(() => {
            timeLeft--;
            const minutes = Math.floor(timeLeft / 60);
            const seconds = timeLeft % 60;
            
            countdownElement.textContent = `${minutes}:${seconds.toString().padStart(2, '0')}`;
            
            if (timeLeft <= 0) {
                clearInterval(this.countdownInterval);
                this.countdownInterval = null;
                this.expireSession();
            }
        }, 1000);
    }
    
    bindModalEvents() {
        // 세션 연장 버튼
        const extendBtn = document.getElementById('extendSessionBtn');
        if (extendBtn) {
            extendBtn.onclick = () => this.extendSession();
        }
        
        // 로그아웃 버튼
        const logoutBtn = document.getElementById('logoutBtn');
        if (logoutBtn) {
            logoutBtn.onclick = () => this.logout();
        }
        
        // 모달이 닫힐 때
        const modal = document.getElementById('sessionExtendModal');
        if (modal) {
            modal.addEventListener('hidden.bs.modal', () => {
                this.hideWarningModal();
            });
        }
    }
    
    async extendSession() {
        try {
            const response = await fetch('/MediFlow/session?action=extend', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                    'X-Requested-With': 'XMLHttpRequest'
                }
            });
            
            if (response.ok) {
                // 세션 연장 성공
                this.hideWarningModal();
                this.resetActivity();
                
                // 성공 메시지 표시
                this.showToast('세션이 연장되었습니다.', 'success');
                
            } else {
                throw new Error('세션 연장 실패');
            }
            
        } catch (error) {
            console.error('세션 연장 오류:', error);
            this.showToast('세션 연장에 실패했습니다. 다시 로그인해주세요.', 'error');
            this.logout();
        }
    }
    
    expireSession() {
        this.sessionExpired = true;
        this.clearTimers();
        
        // 경고 모달 숨기기
        this.hideWarningModal();
        
        // 세션 만료 모달 표시
        const expiredModal = new bootstrap.Modal(document.getElementById('sessionExpiredModal'));
        expiredModal.show();
        
        // 로그인 페이지로 이동 버튼 이벤트
        const goToLoginBtn = document.getElementById('goToLoginBtn');
        if (goToLoginBtn) {
            goToLoginBtn.onclick = () => this.logout();
        }
    }
    
    logout() {
        // CSRF 토큰 가져오기
        const csrfToken = this.getCSRFToken();
        
        // 로그아웃 요청
        fetch('/MediFlow/auth?action=logout', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'X-Requested-With': 'XMLHttpRequest',
                'X-CSRF-Token': csrfToken
            }
        }).finally(() => {
            // 로그인 페이지로 리다이렉트
            window.location.href = '/MediFlow/auth?action=login';
        });
    }
    
    getCSRFToken() {
        // 메타 태그에서 CSRF 토큰 가져오기
        const metaTag = document.querySelector('meta[name="_csrf"]');
        return metaTag ? metaTag.getAttribute('content') : '';
    }
    
    checkSessionStatus() {
        if (this.sessionExpired) return;
        
        const timeSinceLastActivity = Date.now() - this.lastActivity;
        
        if (timeSinceLastActivity >= this.sessionTimeout) {
            this.expireSession();
        } else if (timeSinceLastActivity >= (this.sessionTimeout - this.warningTime) && !this.warningShown) {
            this.showWarningModal();
        }
    }
    
    showToast(message, type = 'info') {
        // 간단한 토스트 메시지 표시
        const toast = document.createElement('div');
        toast.className = `toast toast-${type}`;
        toast.style.cssText = `
            position: fixed;
            top: 20px;
            right: 20px;
            z-index: 9999;
            background: ${type === 'success' ? '#d4edda' : '#f8d7da'};
            color: ${type === 'success' ? '#155724' : '#721c24'};
            border: 1px solid ${type === 'success' ? '#c3e6cb' : '#f5c6cb'};
            border-radius: 4px;
            padding: 12px 20px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            font-size: 14px;
        `;
        toast.textContent = message;
        
        document.body.appendChild(toast);
        
        // 3초 후 자동 제거
        setTimeout(() => {
            if (toast.parentNode) {
                toast.parentNode.removeChild(toast);
            }
        }, 3000);
    }
    
    // 세션 상태 정보 반환 (디버깅용)
    getSessionInfo() {
        return {
            lastActivity: this.lastActivity,
            timeSinceLastActivity: Date.now() - this.lastActivity,
            sessionTimeout: this.sessionTimeout,
            warningShown: this.warningShown,
            sessionExpired: this.sessionExpired
        };
    }
}

// 페이지 로드 시 세션 매니저 초기화
document.addEventListener('DOMContentLoaded', () => {
    // 로그인된 사용자인 경우에만 세션 매니저 시작
    if (document.body.classList.contains('logged-in') || 
        document.querySelector('[data-user-id]') ||
        document.querySelector('.user-dropdown-card')) {
        
        window.sessionManager = new SessionManager();
        console.log('세션 매니저가 초기화되었습니다.');
    }
});

// 개발자 도구에서 세션 상태 확인용 (개발 환경에서만)
if (window.location.hostname === 'localhost' || window.location.hostname === '127.0.0.1') {
    window.getSessionInfo = () => {
        return window.sessionManager ? window.sessionManager.getSessionInfo() : '세션 매니저가 초기화되지 않았습니다.';
    };
}
