<%@ page contentType="text/html; charset=UTF-8" isErrorPage="true" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>500 - 서버 오류 | MediFlow</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, Cantarell, sans-serif;
            background: linear-gradient(135deg, #e74c3c 0%, #c0392b 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            color: #333;
        }
        
        .error-container {
            background: white;
            border-radius: 12px;
            box-shadow: 0 20px 40px rgba(0,0,0,0.2);
            padding: 3rem;
            text-align: center;
            max-width: 600px;
            width: 90%;
        }
        
        .error-code {
            font-size: 6rem;
            font-weight: 700;
            color: #e74c3c;
            margin-bottom: 1rem;
            line-height: 1;
        }
        
        .error-title {
            font-size: 1.5rem;
            font-weight: 600;
            margin-bottom: 1rem;
            color: #2c3e50;
        }
        
        .error-message {
            color: #7f8c8d;
            margin-bottom: 2rem;
            line-height: 1.6;
        }
        
        .error-details {
            background: #f8f9fa;
            padding: 1.5rem;
            border-radius: 6px;
            margin: 1.5rem 0;
            border-left: 4px solid #e74c3c;
            text-align: left;
        }
        
        .error-details strong {
            color: #e74c3c;
            display: block;
            margin-bottom: 0.5rem;
        }
        
        .error-details code {
            font-family: 'Courier New', monospace;
            font-size: 0.9rem;
            color: #6c757d;
            background: #fff;
            padding: 0.5rem;
            border-radius: 3px;
            display: block;
            margin-top: 0.5rem;
            word-break: break-all;
        }
        
        .btn {
            display: inline-block;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 12px 24px;
            text-decoration: none;
            border-radius: 6px;
            font-weight: 500;
            transition: all 0.3s ease;
            margin: 0 0.5rem;
        }
        
        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(102, 126, 234, 0.3);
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
