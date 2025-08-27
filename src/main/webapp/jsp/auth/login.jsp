<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="com.mediflow.util.SessionUtil" %>
<%@ page import="com.mediflow.model.User" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%
    // 이미 로그인된 사용자는 대시보드로 리다이렉트
    User loggedInUser = SessionUtil.getLoggedInUser(request);
    if (loggedInUser != null) {
        response.sendRedirect(request.getContextPath() + "/dashboard");
        return;
    }
    
    // 파라미터 받기
    String action = request.getParameter("action");
    String message = request.getParameter("message");
    String error = request.getParameter("error");
    boolean isLoginForm = "form".equals(action);
    
    // 제목 설정
    String pageTitle = isLoginForm ? "로그인" : "MediFlow 접근";
%>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title><%= pageTitle %> | MediFlow</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <style>
        * { font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif; }
        
        body {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0;
            padding: 20px;
        }
        
        .login-container {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            border-radius: 20px;
            box-shadow: 0 20px 40px rgba(0, 0, 0, 0.1);
            padding: 0;
            width: 100%;
            max-width: 440px;
            overflow: hidden;
            animation: slideUp 0.6s ease-out;
        }
        
        @keyframes slideUp {
            from {
                opacity: 0;
                transform: translateY(30px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        
        .login-header {
            background: linear-gradient(135deg, #4f46e5 0%, #7c3aed 100%);
            color: white;
            text-align: center;
            padding: 2rem;
            margin-bottom: 0;
        }
        
        .login-header .brand-icon {
            font-size: 3rem;
            margin-bottom: 1rem;
            display: block;
            opacity: 0.9;
        }
        
        .login-header h1 {
            font-size: 1.75rem;
            font-weight: 600;
            margin-bottom: 0.5rem;
        }
        
        .login-header p {
            opacity: 0.9;
            margin: 0;
            font-weight: 300;
        }
        
        .login-form {
            padding: 2.5rem 2rem;
        }
        
        .form-floating {
            margin-bottom: 1.5rem;
        }
        
        .form-floating > .form-control {
            border: 2px solid #e5e7eb;
            border-radius: 12px;
            height: 56px;
            font-size: 0.95rem;
            transition: all 0.3s ease;
            background-color: #fafafa;
        }
        
        .form-floating > .form-control:focus {
            border-color: #4f46e5;
            box-shadow: 0 0 0 3px rgba(79, 70, 229, 0.1);
            background-color: #ffffff;
        }
        
        .form-floating > label {
            color: #6b7280;
            font-weight: 400;
        }
        
        .btn-login {
            background: linear-gradient(135deg, #4f46e5 0%, #7c3aed 100%);
            border: none;
            border-radius: 12px;
            height: 56px;
            font-weight: 600;
            font-size: 1rem;
            color: white;
            width: 100%;
            margin-bottom: 1.5rem;
            transition: all 0.3s ease;
            position: relative;
            overflow: hidden;
        }
        
        .btn-login:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(79, 70, 229, 0.3);
            color: white;
        }
        
        .btn-login:active {
            transform: translateY(0);
        }
        
        .btn-demo {
            background: transparent;
            border: 2px solid #e5e7eb;
            border-radius: 12px;
            height: 48px;
            font-weight: 500;
            color: #6b7280;
            width: 100%;
            margin-bottom: 1rem;
            transition: all 0.3s ease;
        }
        
        .btn-demo:hover {
            border-color: #4f46e5;
            color: #4f46e5;
            background-color: rgba(79, 70, 229, 0.05);
        }
        
        .divider {
            display: flex;
            align-items: center;
            margin: 2rem 0 1.5rem 0;
            color: #9ca3af;
            font-size: 0.875rem;
        }
        
        .divider::before,
        .divider::after {
            content: '';
            flex: 1;
            height: 1px;
            background: #e5e7eb;
        }
        
        .divider span {
            padding: 0 1rem;
        }
        
        .alert {
            border-radius: 12px;
            border: none;
            margin-bottom: 1.5rem;
            padding: 1rem 1.25rem;
            font-weight: 500;
        }
        
        .alert-success {
            background-color: rgba(34, 197, 94, 0.1);
            color: #16a34a;
        }
        
        .alert-danger {
            background-color: rgba(239, 68, 68, 0.1);
            color: #dc2626;
        }
        
        .footer-links {
            text-align: center;
            padding-top: 1.5rem;
            border-top: 1px solid #e5e7eb;
        }
        
        .footer-links a {
            color: #6b7280;
            text-decoration: none;
            font-weight: 500;
            transition: color 0.3s ease;
        }
        
        .footer-links a:hover {
            color: #4f46e5;
        }
        
        .demo-info {
            background: rgba(79, 70, 229, 0.05);
            border-radius: 12px;
            padding: 1rem;
            margin-top: 1rem;
            font-size: 0.875rem;
            color: #4f46e5;
            text-align: center;
        }
        
        .back-to-home {
            position: fixed;
            top: 20px;
            left: 20px;
            background: linear-gradient(135deg, #4f46e5 0%, #7c3aed 100%);
            color: white;
            padding: 12px 20px;
            border-radius: 25px;
            text-decoration: none;
            font-weight: 600;
            font-size: 1rem;
            box-shadow: 0 4px 15px rgba(79, 70, 229, 0.3);
            z-index: 1000;
            transition: all 0.3s ease;
            border: 2px solid rgba(255,255,255,0.2);
            cursor: pointer;
        }
        
        .back-to-home:hover {
            background: linear-gradient(135deg, #4338ca 0%, #6d28d9 100%);
            color: white;
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(79, 70, 229, 0.4);
            border-color: rgba(255,255,255,0.3);
        }
        
        @media (max-width: 576px) {
            .login-container {
                margin: 10px;
                border-radius: 16px;
            }
            
            .login-form {
                padding: 2rem 1.5rem;
            }
        }
    </style>
</head>
<body>
    <!-- 홈으로 돌아가기 링크 -->
    <a href="javascript:void(0)" onclick="goHome()" class="back-to-home">
        <i class="fas fa-home me-1"></i>홈으로
    </a>

    <div class="login-container">
        <!-- 헤더 -->
        <div class="login-header">
            <i class="fas fa-heartbeat brand-icon"></i>
            <h1>MediFlow</h1>
            <p>의료 업무 흐름 관리 시스템</p>
        </div>
        
        <!-- 로그인 폼 -->
        <div class="login-form">
            <!-- 로그인 폼 위에 성공 메시지 표시 -->
            <c:if test="${not empty success}">
                <div class="alert alert-success alert-dismissible fade show" role="alert">
                    <i class="fas fa-check-circle me-2"></i>
                    <c:out value="${success}"/>
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            </c:if>
            
            <% if (request.getAttribute("message") != null && !request.getAttribute("message").toString().isEmpty()) { %>
                <div class="alert alert-success">
                    <i class="fas fa-check-circle me-2"></i><%= request.getAttribute("message") %>
                </div>
            <% } %>
            
            <% if (request.getParameter("success") != null && !request.getParameter("success").isEmpty()) { %>
                <div class="alert alert-success">
                    <i class="fas fa-check-circle me-2"></i><%= request.getParameter("success") %>
                </div>
            <% } %>
            
            <% if (request.getAttribute("error") != null && !request.getAttribute("error").toString().isEmpty()) { %>
                <div class="alert alert-danger">
                    <i class="fas fa-exclamation-triangle me-2"></i><%= request.getAttribute("error") %>
                </div>
            <% } %>
            
            <% if (request.getParameter("error") != null && !request.getParameter("error").isEmpty()) { %>
                <div class="alert alert-danger">
                    <i class="fas fa-exclamation-triangle me-2"></i><%= request.getParameter("error") %>
                </div>
            <% } %>
            
            <form action="<%= request.getContextPath() %>/login" method="post">
                <input type="hidden" name="action" value="login">
                <input type="hidden" name="csrf" value="${requestScope.CSRF_TOKEN}">
                
                <div class="form-floating">
                    <input type="text" class="form-control" id="username" name="username" 
                           placeholder="아이디를 입력하세요" required>
                    <label for="username">아이디</label>
                </div>
                
                <div class="form-floating">
                    <input type="password" class="form-control" id="password" name="password" 
                           placeholder="비밀번호를 입력하세요" required>
                    <label for="password">비밀번호</label>
                </div>
                
                <button type="submit" class="btn btn-login">
                    <i class="fas fa-sign-in-alt me-2"></i>로그인
                </button>
            </form>
            

            
            <!-- 하단 링크 -->
            <div class="footer-links">
                아직 계정이 없으신가요? 
                <a href="<%= request.getContextPath() %>/signup">회원가입</a>
                <span class="mx-2">|</span>
                비밀번호를 잊으셨나요? 
                <a href="<%= request.getContextPath() %>/login?action=forgot">도움말</a>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // 홈으로 이동하는 함수 (강화된 버전)
        function goHome() {
            console.log('홈으로 이동 시도...');
            console.log('현재 URL:', window.location.href);
            
            // 여러 방법으로 홈 페이지로 이동 시도
            try {
                // 방법 1: 직접 이동
                window.location.href = 'http://localhost:8080/MediFlow/index.jsp';
            } catch (e) {
                console.error('방법 1 실패:', e);
                try {
                    // 방법 2: replace 사용
                    window.location.replace('http://localhost:8080/MediFlow/index.jsp');
                } catch (e2) {
                    console.error('방법 2 실패:', e2);
                    // 방법 3: 폼 제출
                    const form = document.createElement('form');
                    form.method = 'GET';
                    form.action = 'http://localhost:8080/MediFlow/index.jsp';
                    document.body.appendChild(form);
                    form.submit();
                }
            }
        }
        
        // 폼 제출 시 로딩 효과
        document.querySelector('form').addEventListener('submit', function(e) {
            const button = this.querySelector('.btn-login');
            button.innerHTML = '<i class="fas fa-spinner fa-spin me-2"></i>로그인 중...';
            button.disabled = true;
        });
        
        // 아이디 입력 시 자동 포커스
        document.addEventListener('DOMContentLoaded', function() {
            console.log('=== 로그인 페이지 로드 완료 ===');
            console.log('현재 페이지 URL:', window.location.href);
            console.log('페이지 제목:', document.title);
            console.log('홈 버튼 요소:', document.querySelector('.back-to-home'));
            
            // 홈 버튼에 추가 이벤트 리스너
            const homeButton = document.querySelector('.back-to-home');
            if (homeButton) {
                console.log('홈 버튼 이벤트 리스너 추가됨');
                homeButton.addEventListener('click', function(e) {
                    e.preventDefault();
                    console.log('홈 버튼 클릭됨!');
                    goHome();
                });
            }
            
            document.getElementById('username').focus();
        });
        
        // Enter 키로 폼 제출
        document.addEventListener('keypress', function(e) {
            if (e.key === 'Enter') {
                document.querySelector('form').submit();
            }
        });
        

    </script>
</body>
</html>
