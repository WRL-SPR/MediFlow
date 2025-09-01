<%@ page contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MediFlow - 의료 업무 흐름 관리 시스템</title>
    <style>
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            margin: 0;
            padding: 0;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .container {
            background: white;
            padding: 40px;
            border-radius: 20px;
            box-shadow: 0 20px 40px rgba(0,0,0,0.1);
            text-align: center;
            max-width: 600px;
            width: 90%;
        }
        .logo {
            font-size: 3em;
            color: #667eea;
            margin-bottom: 20px;
            font-weight: bold;
        }
        .subtitle {
            color: #666;
            margin-bottom: 30px;
            font-size: 1.2em;
        }
        .status-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin: 30px 0;
        }
        .status-card {
            background: #f8f9fa;
            padding: 20px;
            border-radius: 10px;
            border-left: 4px solid #667eea;
        }
        .status-card h3 {
            margin: 0 0 10px 0;
            color: #333;
        }
        .status-card p {
            margin: 0;
            color: #666;
        }
        .btn {
            display: inline-block;
            padding: 12px 24px;
            margin: 10px;
            background: #667eea;
            color: white;
            text-decoration: none;
            border-radius: 25px;
            transition: all 0.3s ease;
            border: none;
            cursor: pointer;
            font-size: 1em;
        }
        .btn:hover {
            background: #5a6fd8;
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(0,0,0,0.2);
        }
        .btn-secondary {
            background: #6c757d;
        }
        .btn-secondary:hover {
            background: #5a6268;
        }
        .btn-success {
            background: #28a745;
        }
        .btn-success:hover {
            background: #218838;
        }
        .btn-warning {
            background: #ffc107;
            color: #212529;
        }
        .btn-warning:hover {
            background: #e0a800;
        }
        .system-info {
            background: #e9ecef;
            padding: 20px;
            border-radius: 10px;
            margin: 20px 0;
            text-align: left;
        }
        .system-info h4 {
            margin: 0 0 15px 0;
            color: #495057;
        }
        .system-info ul {
            margin: 0;
            padding-left: 20px;
            color: #6c757d;
        }
        .system-info li {
            margin: 5px 0;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="logo">🏥 MediFlow</div>
        <div class="subtitle">의료 업무 흐름 관리 시스템</div>
        
        <div class="status-grid">
            <div class="status-card">
                <h3>🔌 데이터베이스</h3>
                <p>연결 상태 확인</p>
            </div>
            <div class="status-card">
                <h3>🚀 애플리케이션</h3>
                <p>정상 실행 중</p>
            </div>
            <div class="status-card">
                <h3>⚙️ 서버</h3>
                <p>Tomcat 10.1</p>
            </div>
        </div>
        
        <div class="system-info">
            <h4>📋 시스템 정보</h4>
            <ul>
                <li><strong>Java:</strong> OpenJDK 21</li>
                <li><strong>서버:</strong> Apache Tomcat 10.1</li>
                <li><strong>데이터베이스:</strong> Oracle 19c</li>
                <li><strong>프레임워크:</strong> Jakarta EE 10</li>
            </ul>
        </div>
        
        <div>
            <a href="db-connection-test.jsp" class="btn btn-warning">🔧 DB 연결 진단</a>
            <a href="db-test.jsp" class="btn btn-secondary">📊 DB 테스트</a>
            <a href="jsp/auth/login.jsp" class="btn btn-success">🚪 로그인</a>
        </div>
        
        <div style="margin-top: 30px; color: #666; font-size: 0.9em;">
            <p>💡 <strong>문제 해결:</strong> 데이터베이스 연결이 안 되나요? 위의 "DB 연결 진단" 버튼을 클릭하여 상세한 진단을 받아보세요.</p>
        </div>
    </div>
</body>
</html>
