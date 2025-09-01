<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>로그인 | MediFlow</title>
    
    <!-- Google Fonts - Inter -->
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <!-- MediFlow 통합 디자인 시스템 -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/design-system.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/components.css">
</head>
<body class="auth-body">
    <!-- 배경 패턴 -->
    <div class="auth-background">
        <div class="pattern-grid"></div>
        <div class="floating-shapes">
            <div class="shape shape-1"></div>
            <div class="shape shape-2"></div>
            <div class="shape shape-3"></div>
        </div>
    </div>

    <!-- 메인 콘텐츠 -->
    <div class="auth-container">
        <!-- 로고와 폼을 가로로 배치하는 컨테이너 -->
        <div class="auth-content-wrapper">
            <!-- 로고 섹션 -->
            <div class="auth-logo">
                <div class="logo-icon">
                    <i class="fas fa-heartbeat"></i>
                </div>
                <h1 class="logo-text">MediFlow</h1>
                <p class="logo-subtitle">의료용품 ERP 시스템</p>
            </div>

            <!-- 로그인 폼 -->
            <div class="auth-form-container">
            <div class="auth-form-header">
                <h2>로그인</h2>
                <p>MediFlow 시스템에 접속하세요</p>
            </div>

            <!-- 오류 메시지 -->
            <c:if test="${param.error != null}">
                <div class="alert alert-danger">
                    <i class="fas fa-exclamation-circle"></i>
                    <span>
                        <c:choose>
                            <c:when test="${param.error == 'invalid'}">아이디 또는 비밀번호가 올바르지 않습니다.</c:when>
                            <c:when test="${param.error == 'locked'}">계정이 잠겼습니다. 관리자에게 문의하세요.</c:when>
                            <c:when test="${param.error == 'expired'}">세션이 만료되었습니다. 다시 로그인해주세요.</c:when>
                            <c:otherwise>로그인 중 오류가 발생했습니다.</c:otherwise>
                        </c:choose>
                    </span>
                </div>
            </c:if>

            <!-- 성공 메시지 -->
            <c:if test="${param.success != null}">
                <div class="alert alert-success">
                    <i class="fas fa-check-circle"></i>
                    <span>
                        <c:choose>
                            <c:when test="${param.success == 'logout'}">로그아웃되었습니다.</c:when>
                            <c:when test="${param.success == 'registered'}">회원가입이 완료되었습니다. 로그인해주세요.</c:when>
                            <c:otherwise>작업이 완료되었습니다.</c:otherwise>
                        </c:choose>
                    </span>
                </div>
            </c:if>

            <form class="auth-form" method="post" action="${pageContext.request.contextPath}/login" id="loginForm">
                <!-- CSRF 토큰 -->
                <input type="hidden" name="csrf" value="${sessionScope['CSRF_TOKEN']}">
                
                <!-- 아이디 입력 -->
                <div class="form-group">
                    <label for="username" class="form-label">아이디</label>
                    <div class="input-group">
                        <div class="input-icon">
                            <i class="fas fa-user"></i>
                        </div>
                        <input type="text" 
                               id="username" 
                               name="username" 
                               class="form-control" 
                               placeholder="아이디를 입력하세요"
                               required
                               autocomplete="username">
                    </div>
                </div>

                <!-- 비밀번호 입력 -->
                <div class="form-group">
                    <label for="password" class="form-label">비밀번호</label>
                    <div class="input-group">
                        <div class="input-icon">
                            <i class="fas fa-lock"></i>
                        </div>
                        <input type="password" 
                               id="password" 
                               name="password" 
                               class="form-control" 
                               placeholder="비밀번호를 입력하세요"
                               required
                               autocomplete="current-password">
                        <button type="button" class="password-toggle" id="passwordToggle" aria-label="비밀번호 표시/숨김">
                            <i class="fas fa-eye"></i>
                        </button>
                    </div>
                </div>

                <!-- 추가 옵션 -->
                <div class="form-options">
                    <label class="checkbox-label">
                        <input type="checkbox" name="remember" id="remember">
                        <span class="checkmark"></span>
                        로그인 상태 유지
                    </label>
                    <a href="${pageContext.request.contextPath}/auth/forgot-password" class="forgot-link">비밀번호 찾기</a>
                </div>

                <!-- 로그인 버튼 -->
                <button type="submit" class="btn btn-primary btn-lg auth-submit" id="loginButton">
                    <span class="btn-text">로그인</span>
                    <span class="btn-loading" style="display: none;">
                        <i class="fas fa-spinner fa-spin"></i>
                        로그인 중...
                    </span>
                </button>
            </form>

            <!-- 추가 링크 -->
            <div class="auth-links">
                <p>계정이 없으신가요? 
                    <a href="${pageContext.request.contextPath}/auth/signup" class="link-primary">회원가입</a>
                </p>
            </div>

            <!-- 개발자 접근 (개발 환경에서만) -->
            <c:if test="${pageContext.request.serverName == 'localhost' || pageContext.request.serverName == '127.0.0.1'}">
            <div class="dev-access">
                <details>
                    <summary>개발자 접근</summary>
                    <div class="dev-buttons">
                                        <a href="${pageContext.request.contextPath}/dev?role=ADMIN" class="btn btn-sm btn-outline">관리자 로그인</a>
                <a href="${pageContext.request.contextPath}/dev?role=USER" class="btn btn-sm btn-outline">일반 사용자 로그인</a>
                    </div>
                </details>
            </div>
            </c:if>
        </div>
        </div>

        <!-- 푸터 -->
        <div class="auth-footer">
            <p>&copy; 2024 MediFlow. All rights reserved.</p>
            <p>의료용품 ERP 시스템</p>
        </div>
    </div>

    <!-- 로그인 페이지 전용 스타일 -->
    <style>
    /* 인증 페이지 배경 */
    .auth-body {
        min-height: 100vh;
        background: linear-gradient(135deg, var(--primary-50) 0%, var(--medical-50) 100%);
        display: flex;
        align-items: center;
        justify-content: center;
        padding: var(--spacing-6);
        position: relative;
        overflow: hidden;
    }

    /* 배경 패턴 */
    .auth-background {
        position: absolute;
        top: 0;
        left: 0;
        right: 0;
        bottom: 0;
        z-index: 0;
    }

    .pattern-grid {
        position: absolute;
        top: 0;
        left: 0;
        right: 0;
        bottom: 0;
        background-image: 
            linear-gradient(rgba(14, 165, 233, 0.05) 1px, transparent 1px),
            linear-gradient(90deg, rgba(14, 165, 233, 0.05) 1px, transparent 1px);
        background-size: 20px 20px;
    }

    .floating-shapes {
        position: absolute;
        top: 0;
        left: 0;
        right: 0;
        bottom: 0;
    }

    .shape {
        position: absolute;
        border-radius: 50%;
        background: linear-gradient(135deg, var(--primary-100), var(--medical-100));
        opacity: 0.1;
        animation: float 6s ease-in-out infinite;
    }

    .shape-1 {
        width: 100px;
        height: 100px;
        top: 20%;
        left: 10%;
        animation-delay: 0s;
    }

    .shape-2 {
        width: 150px;
        height: 150px;
        top: 60%;
        right: 15%;
        animation-delay: 2s;
    }

    .shape-3 {
        width: 80px;
        height: 80px;
        bottom: 20%;
        left: 20%;
        animation-delay: 4s;
    }

    @keyframes float {
        0%, 100% { transform: translateY(0px) rotate(0deg); }
        50% { transform: translateY(-20px) rotate(180deg); }
    }

    /* 인증 컨테이너 */
    .auth-container {
        position: relative;
        z-index: 1;
        width: 100%;
        max-width: 1200px;
        display: flex;
        flex-direction: column;
        align-items: center;
        gap: var(--spacing-8);
        padding: var(--spacing-8) 0;
    }

    /* 로고와 폼을 가로로 배치하는 내부 컨테이너 */
    .auth-content-wrapper {
        display: grid;
        grid-template-columns: 1fr 1fr;
        gap: var(--spacing-16);
        align-items: center;
        width: 100%;
        max-width: 1000px;
    }

    /* 로고 섹션 */
    .auth-logo {
        text-align: center;
        color: var(--text-primary);
    }

    .logo-icon {
        width: 120px;
        height: 120px;
        margin: 0 auto var(--spacing-6);
        background: var(--bg-gradient-primary);
        border-radius: 50%;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: var(--font-size-5xl);
        color: var(--text-inverse);
        box-shadow: var(--shadow-2xl);
    }

    .logo-text {
        font-size: var(--font-size-5xl);
        font-weight: var(--font-weight-bold);
        margin: 0 0 var(--spacing-2) 0;
        background: var(--bg-gradient-primary);
        -webkit-background-clip: text;
        -webkit-text-fill-color: transparent;
        background-clip: text;
    }

    .logo-subtitle {
        font-size: var(--font-size-xl);
        color: var(--text-secondary);
        margin: 0;
    }

    /* 인증 폼 컨테이너 */
    .auth-form-container {
        background: var(--bg-primary);
        padding: var(--spacing-8);
        border-radius: var(--border-radius-2xl);
        box-shadow: var(--shadow-2xl);
        border: 1px solid var(--border-color-light);
    }

    .auth-form-header {
        text-align: center;
        margin-bottom: var(--spacing-8);
    }

    .auth-form-header h2 {
        font-size: var(--font-size-3xl);
        font-weight: var(--font-weight-bold);
        margin: 0 0 var(--spacing-2) 0;
        color: var(--text-primary);
    }

    .auth-form-header p {
        font-size: var(--font-size-lg);
        color: var(--text-tertiary);
        margin: 0;
    }

    /* 인증 폼 */
    .auth-form {
        display: flex;
        flex-direction: column;
        gap: var(--spacing-6);
    }

    /* 입력 그룹 */
    .input-group {
        position: relative;
        display: flex;
        align-items: center;
    }

    .input-icon {
        position: absolute;
        left: var(--spacing-4);
        color: var(--text-tertiary);
        z-index: 1;
    }

    .input-group .form-control {
        padding-left: calc(var(--spacing-4) + 20px);
    }

    .password-toggle {
        position: absolute;
        right: var(--spacing-4);
        background: none;
        border: none;
        color: var(--text-tertiary);
        cursor: pointer;
        padding: var(--spacing-2);
        border-radius: var(--border-radius-md);
        transition: var(--transition-colors);
    }

    .password-toggle:hover {
        color: var(--text-primary);
        background: var(--bg-secondary);
    }

    /* 폼 옵션 */
    .form-options {
        display: flex;
        align-items: center;
        justify-content: space-between;
        margin-top: var(--spacing-2);
    }

    .checkbox-label {
        display: flex;
        align-items: center;
        gap: var(--spacing-2);
        cursor: pointer;
        font-size: var(--font-size-sm);
        color: var(--text-secondary);
    }

    .checkbox-label input[type="checkbox"] {
        display: none;
    }

    .checkmark {
        width: 18px;
        height: 18px;
        border: 2px solid var(--border-color-medium);
        border-radius: var(--border-radius-sm);
        display: flex;
        align-items: center;
        justify-content: center;
        transition: var(--transition-colors);
    }

    .checkbox-label input[type="checkbox"]:checked + .checkmark {
        background: var(--primary-600);
        border-color: var(--primary-600);
        color: var(--text-inverse);
    }

    .checkbox-label input[type="checkbox"]:checked + .checkmark::after {
        content: '✓';
        font-size: var(--font-size-xs);
        font-weight: var(--font-weight-bold);
    }

    .forgot-link {
        color: var(--text-link);
        text-decoration: none;
        font-size: var(--font-size-sm);
        transition: var(--transition-colors);
    }

    .forgot-link:hover {
        color: var(--text-link-hover);
    }

    /* 로그인 버튼 */
    .auth-submit {
        width: 100%;
        padding: var(--spacing-4);
        font-size: var(--font-size-lg);
        font-weight: var(--font-weight-semibold);
        margin-top: var(--spacing-4);
    }

    .btn-loading {
        display: none;
    }

    .btn-loading.show {
        display: inline-flex;
        align-items: center;
        gap: var(--spacing-2);
    }

    /* 추가 링크 */
    .auth-links {
        text-align: center;
        margin-top: var(--spacing-6);
        padding-top: var(--spacing-6);
        border-top: 1px solid var(--border-color-light);
    }

    .auth-links p {
        margin: 0;
        color: var(--text-secondary);
    }

    .link-primary {
        color: var(--text-link);
        text-decoration: none;
        font-weight: var(--font-weight-medium);
        transition: var(--transition-colors);
    }

    .link-primary:hover {
        color: var(--text-link-hover);
    }

    /* 개발자 접근 */
    .dev-access {
        margin-top: var(--spacing-6);
        padding-top: var(--spacing-6);
        border-top: 1px solid var(--border-color-light);
    }

    .dev-access summary {
        cursor: pointer;
        color: var(--text-tertiary);
        font-size: var(--font-size-sm);
        text-align: center;
        margin-bottom: var(--spacing-3);
    }

    .dev-buttons {
        display: flex;
        gap: var(--spacing-3);
        justify-content: center;
    }

    /* 푸터 */
    .auth-footer {
        position: relative;
        margin-top: var(--spacing-8);
        text-align: center;
        color: var(--text-tertiary);
        font-size: var(--font-size-sm);
        z-index: 2;
    }

    .auth-footer p {
        margin: var(--spacing-1) 0;
    }

    /* 반응형 */
    @media (max-width: 1024px) {
        .auth-content-wrapper {
            grid-template-columns: 1fr;
            gap: var(--spacing-8);
        }
        
        .auth-logo {
            order: 1;
        }
        
        .auth-form-container {
            order: 2;
        }
    }

    @media (max-width: 640px) {
        .auth-body {
            padding: var(--spacing-4);
        }
        
        .auth-form-container {
            padding: var(--spacing-6);
        }
        
        .logo-icon {
            width: 80px;
            height: 80px;
            font-size: var(--font-size-4xl);
        }
        
        .logo-text {
            font-size: var(--font-size-4xl);
        }
        
        .form-options {
            flex-direction: column;
            align-items: flex-start;
            gap: var(--spacing-3);
        }
    }
    </style>

    <!-- 로그인 페이지 JavaScript -->
    <script>
    // 전역 변수로 이벤트 등록 상태 관리
    let isFormSubmitted = false;
    let isEventHandlersRegistered = false;
    
    // 이벤트 핸들러 등록 (한 번만 실행되도록 보장)
    function initializeLoginForm() {
        if (isEventHandlersRegistered) {
            console.log('이벤트 핸들러가 이미 등록되어 있습니다.');
            return;
        }
        
        const loginForm = document.getElementById('loginForm');
        const loginButton = document.getElementById('loginButton');
        const passwordToggle = document.getElementById('passwordToggle');
        const passwordInput = document.getElementById('password');
        const rememberCheckbox = document.getElementById('remember');

        if (!loginForm || !loginButton) {
            console.error('필수 요소를 찾을 수 없습니다.');
            return;
        }

        // 비밀번호 표시/숨김 토글
        passwordToggle.addEventListener('click', function(e) {
            e.preventDefault();
            e.stopPropagation();
            
            const type = passwordInput.getAttribute('type') === 'password' ? 'text' : 'password';
            passwordInput.setAttribute('type', type);
            
            const icon = this.querySelector('i');
            icon.className = type === 'password' ? 'fas fa-eye' : 'fas fa-eye-slash';
        });

        // 폼 제출 처리 (CSRF 토큰 문제 해결)
        loginForm.addEventListener('submit', function(e) {
            // 이미 제출 중이면 무시
            if (isFormSubmitted) {
                console.log('이미 로그인 요청이 진행 중입니다.');
                e.preventDefault();
                return false;
            }
            
            // 폼 유효성 검사
            if (!validateForm()) {
                e.preventDefault();
                return false;
            }
            
            // 제출 상태 설정
            isFormSubmitted = true;
            
            // 로딩 상태 표시
            const btnText = loginButton.querySelector('.btn-text');
            const btnLoading = loginButton.querySelector('.btn-loading');
            
            if (btnText && btnLoading) {
                btnText.style.display = 'none';
                btnLoading.style.display = 'inline-flex';
            }
            
            loginButton.disabled = true;
            
            console.log('로그인 폼 제출 시작 - CSRF 토큰:', document.querySelector('input[name="csrf"]').value);
            
            // 폼 제출 허용 (기존 HTML 폼 제출 방식 사용)
            // CSRF 토큰이 자동으로 전달됨
            
            // 로딩 상태 관리를 위한 타이머 설정
            setTimeout(() => {
                // 10초 후에도 페이지가 변경되지 않으면 로딩 상태 해제
                if (isFormSubmitted) {
                    console.log('로그인 응답 대기 시간 초과');
                    resetLoginForm();
                }
            }, 10000);
        });

        // 엔터 키로 로그인 (중복 방지)
        document.addEventListener('keydown', function(e) {
            if (e.key === 'Enter' && !loginButton.disabled && !isFormSubmitted) {
                // 폼 제출 트리거
                loginForm.requestSubmit();
            }
        });

        // 자동완성 방지
        const inputs = loginForm.querySelectorAll('input');
        inputs.forEach(input => {
            input.setAttribute('autocomplete', 'off');
        });

        // 비밀번호 필드는 current-password로 설정
        passwordInput.setAttribute('autocomplete', 'current-password');
        
        // 실시간 유효성 검사
        inputs.forEach(input => {
            input.addEventListener('input', function(e) {
                if (this.validationTimer) {
                    clearTimeout(this.validationTimer);
                }
                
                this.validationTimer = setTimeout(() => {
                    validateField(this);
                }, 300);
            });
        });
        
        // 이벤트 핸들러 등록 완료 표시
        isEventHandlersRegistered = true;
        console.log('로그인 폼 이벤트 핸들러 등록 완료');
    }
    
    // 폼 상태 초기화
    function resetLoginForm() {
        const loginButton = document.getElementById('loginButton');
        const btnText = loginButton.querySelector('.btn-text');
        const btnLoading = loginButton.querySelector('.btn-loading');
        
        if (btnText && btnLoading) {
            btnText.style.display = 'inline';
            btnLoading.style.display = 'none';
        }
        
        loginButton.disabled = false;
        isFormSubmitted = false;
    }
    
    // 폼 전체 유효성 검사
    function validateForm() {
        const username = document.getElementById('username').value.trim();
        const password = document.getElementById('password').value.trim();
        
        // 기존 에러 메시지 제거
        clearAllErrors();
        
        let isValid = true;
        
        if (username.length < 3) {
            showFieldError('username', '아이디는 3자 이상이어야 합니다.');
            isValid = false;
        }
        
        if (password.length < 6) {
            showFieldError('password', '비밀번호는 6자 이상이어야 합니다.');
            isValid = false;
        }
        
        return isValid;
    }
    
    // 필드별 유효성 검사
    function validateField(field) {
        const value = field.value.trim();
        let isValid = true;
        let errorMessage = '';
        
        if (field.id === 'username') {
            if (value.length < 3) {
                isValid = false;
                errorMessage = '아이디는 3자 이상이어야 합니다.';
            }
        } else if (field.id === 'password') {
            if (value.length < 6) {
                isValid = false;
                errorMessage = '비밀번호는 6자 이상이어야 합니다.';
            }
        }
        
        if (!isValid) {
            showFieldError(field.id, errorMessage);
        } else {
            clearFieldError(field.id);
        }
        
        return isValid;
    }
    
    // 필드 에러 표시
    function showFieldError(fieldId, message) {
        const field = document.getElementById(fieldId);
        if (!field) return;
        
        // 기존 에러 제거
        clearFieldError(fieldId);
        
        const error = document.createElement('div');
        error.className = 'field-error text-danger mt-1';
        error.id = `error-${fieldId}`;
        error.textContent = message;
        
        field.parentNode.appendChild(error);
    }
    
    // 필드 에러 제거
    function clearFieldError(fieldId) {
        const error = document.getElementById(`error-${fieldId}`);
        if (error) {
            error.remove();
        }
    }
    
    // 모든 에러 제거
    function clearAllErrors() {
        const errors = document.querySelectorAll('.field-error');
        errors.forEach(error => error.remove());
    }
    
    // 페이지 로드 시 초기화 (한 번만 실행)
    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', initializeLoginForm);
    } else {
        // DOM이 이미 로드된 경우
        initializeLoginForm();
    }
    </script>
</body>
</html>
