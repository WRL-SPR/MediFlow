<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="com.mediflow.util.DBUtil" %>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MediFlow DB 연결 테스트</title>
    <style>
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            margin: 20px;
            background: #f5f5f5;
        }
        .container {
            max-width: 800px;
            margin: 0 auto;
            background: white;
            padding: 20px;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        .test-section {
            margin: 20px 0;
            padding: 15px;
            border: 1px solid #ddd;
            border-radius: 5px;
        }
        .success { border-color: #28a745; background: #d4edda; }
        .error { border-color: #dc3545; background: #f8d7da; }
        .info { border-color: #17a2b8; background: #d1ecf1; }
        .code {
            background: #f8f9fa;
            padding: 10px;
            border-radius: 3px;
            font-family: monospace;
            margin: 10px 0;
        }
        button {
            background: #007bff;
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: 5px;
            cursor: pointer;
            margin: 5px;
        }
        button:hover { background: #0056b3; }
        .result {
            margin: 10px 0;
            padding: 10px;
            border-radius: 3px;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>🔧 MediFlow DB 연결 테스트</h1>
        
        <div class="test-section info">
            <h3>📋 테스트 항목</h3>
            <ul>
                <li>JDBC 드라이버 로드</li>
                <li>데이터베이스 연결</li>
                <li>테이블 존재 여부 확인</li>
                <li>기본 쿼리 실행</li>
            </ul>
        </div>
        
        <div class="test-section">
            <h3>🚀 테스트 실행</h3>
            <button onclick="testConnection()">연결 테스트</button>
            <button onclick="testTables()">테이블 테스트</button>
            <button onclick="testQueries()">쿼리 테스트</button>
            <button onclick="clearResults()">결과 지우기</button>
        </div>
        
        <div id="results"></div>
    </div>

    <script>
        function testConnection() {
            fetch('db-test?action=connection')
                .then(response => response.text())
                .then(data => {
                    document.getElementById('results').innerHTML = data;
                })
                .catch(error => {
                    document.getElementById('results').innerHTML = 
                        '<div class="result error">연결 테스트 실패: ' + error + '</div>';
                });
        }
        
        function testTables() {
            fetch('db-test?action=tables')
                .then(response => response.text())
                .then(data => {
                    document.getElementById('results').innerHTML = data;
                })
                .catch(error => {
                    document.getElementById('results').innerHTML = 
                        '<div class="result error">테이블 테스트 실패: ' + error + '</div>';
                });
        }
        
        function testQueries() {
            fetch('db-test?action=queries')
                .then(response => response.text())
                .then(data => {
                    document.getElementById('results').innerHTML = data;
                })
                .catch(error => {
                    document.getElementById('results').innerHTML = 
                        '<div class="result error">쿼리 테스트 실패: ' + error + '</div>';
                });
        }
        
        function clearResults() {
            document.getElementById('results').innerHTML = '';
        }
    </script>
</body>
</html>
