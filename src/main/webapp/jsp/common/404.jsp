<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>404 - 페이지를 찾을 수 없습니다 | MediFlow</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <!-- MediFlow 통합 디자인 시스템 -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/design-system.css">
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: var(--font-family-sans);
            background: var(--bg-gradient-primary);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--text-primary);
        }
        
        .error-container {
            background: var(--white);
            border-radius: var(--border-radius-xl);
            box-shadow: var(--shadow-2xl);
            padding: var(--spacing-12);
            text-align: center;
            max-width: 500px;
            width: 90%;
        }
        
        .error-code {
            font-size: var(--font-size-6xl);
            font-weight: var(--font-weight-bold);
            color: var(--danger-500);
            margin-bottom: var(--spacing-4);
            line-height: 1;
        }
        
        .error-title {
            font-size: var(--font-size-xl);
            font-weight: var(--font-weight-semibold);
            margin-bottom: var(--spacing-4);
            color: var(--text-primary);
        }
        
        .error-message {
            color: var(--text-tertiary);
            margin-bottom: var(--spacing-8);
            line-height: var(--line-height-relaxed);
        }
        
        .error-details {
            background: var(--bg-secondary);
            padding: var(--spacing-4);
            border-radius: var(--border-radius-md);
            margin: var(--spacing-6) 0;
            font-size: var(--font-size-sm);
            color: var(--text-quaternary);
            word-break: break-all;
        }
        
        .btn {
            display: inline-block;
            background: var(--bg-gradient-primary);
            color: var(--text-inverse);
            padding: var(--spacing-3) var(--spacing-6);
            text-decoration: none;
            border-radius: var(--border-radius-md);
            font-weight: var(--font-weight-medium);
            transition: var(--transition-all);
            margin: 0 var(--spacing-2);
        }
        
        .btn:hover {
            transform: translateY(-2px);
            box-shadow: var(--shadow-lg);
        }
        
        .btn-outline {
            background: transparent;
            color: var(--primary-600);
            border: var(--border-width-normal) solid var(--primary-600);
        }
        
        .btn-outline:hover {
            background: var(--primary-600);
            color: var(--text-inverse);
        }
        
        @media (max-width: 480px) {
            .error-container {
                padding: 2rem;
            }
            
            .error-code {
                font-size: 4rem;
            }
            
            .error-title {
                font-size: 1.2rem;
            }
        }
    </style>
</head>
<body>
    <div class="error-container">
        <div class="error-code">404</div>
        <div class="error-title">페이지를 찾을 수 없습니다</div>
        <div class="error-message">
            요청하신 페이지가 존재하지 않거나 이동되었을 수 있습니다.
        </div>
        
        <div class="error-details">
            <strong>요청 경로:</strong><br>
            <%= request.getAttribute("jakarta.servlet.error.request_uri") %>
        </div>
        
        <div>
            <a href="${pageContext.request.contextPath}/dashboard" class="btn">대시보드로</a>
            <a href="${pageContext.request.contextPath}/login?action=form" class="btn btn-outline">로그인</a>
        </div>
    </div>
</body>
</html>
