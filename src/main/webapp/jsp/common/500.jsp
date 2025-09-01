<%@ page contentType="text/html; charset=UTF-8" isErrorPage="true" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>500 - 서버 오류 | MediFlow</title>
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
            background: linear-gradient(135deg, var(--danger-500) 0%, var(--danger-700) 100%);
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
            max-width: 600px;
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
            padding: var(--spacing-6);
            border-radius: var(--border-radius-md);
            margin: var(--spacing-6) 0;
            border-left: var(--border-width-thick) solid var(--danger-500);
            text-align: left;
        }
        
        .error-details strong {
            color: var(--danger-500);
            display: block;
            margin-bottom: var(--spacing-2);
        }
        
        .error-details code {
            font-family: var(--font-family-mono);
            font-size: var(--font-size-sm);
            color: var(--text-quaternary);
            background: var(--white);
            padding: var(--spacing-2);
            border-radius: var(--border-radius-sm);
            display: block;
            margin-top: var(--spacing-2);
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
        <div class="error-code">500</div>
        <div class="error-title">서버 내부 오류가 발생했습니다</div>
        <div class="error-message">
            일시적인 서버 오류가 발생했습니다. 잠시 후 다시 시도해주세요.<br>
            문제가 지속되면 시스템 관리자에게 문의하세요.
        </div>
        
        <% if (exception != null) { %>
        <div class="error-details">
            <strong>오류 정보:</strong>
            <div><%= exception.getClass().getSimpleName() %></div>
            <% if (exception.getMessage() != null) { %>
            <code><%= exception.getMessage() %></code>
            <% } %>
        </div>
        <% } %>
        
        <div>
            <a href="${pageContext.request.contextPath}/dashboard" class="btn">대시보드로</a>
        </div>
    </div>
</body>
</html>
