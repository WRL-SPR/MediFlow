<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MediFlow DB 연결 진단</title>
    <style>
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            margin: 20px;
            background: #f5f5f5;
            line-height: 1.6;
        }
        .container {
            max-width: 1000px;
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
        .warning { border-color: #ffc107; background: #fff3cd; }
        
        .code {
            background: #f8f9fa;
            padding: 10px;
            border-radius: 3px;
            font-family: monospace;
            margin: 10px 0;
            border-left: 4px solid #007bff;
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
        
        table {
            width: 100%;
            border-collapse: collapse;
            margin: 10px 0;
        }
        th, td {
            border: 1px solid #ddd;
            padding: 8px;
            text-align: left;
        }
        th {
            background-color: #f2f2f2;
        }
        
        .status-indicator {
            display: inline-block;
            width: 12px;
            height: 12px;
            border-radius: 50%;
            margin-right: 8px;
        }
        .status-success { background: #28a745; }
        .status-error { background: #dc3545; }
        .status-warning { background: #ffc107; }
    </style>
</head>
<body>
    <div class="container">
        <h1>🔧 MediFlow DB 연결 진단 도구</h1>
        
        <div class="test-section info">
            <h3>📋 진단 항목</h3>
            <ul>
                <li>JDBC 드라이버 로드 상태</li>
                <li>데이터베이스 연결 시도</li>
                <li>테이블 존재 여부 확인</li>
                <li>기본 쿼리 실행 테스트</li>
                <li>연결 풀 상태 확인</li>
            </ul>
        </div>
        
        <div class="test-section">
            <h3>🚀 진단 실행</h3>
            <button onclick="runFullDiagnostic()">전체 진단 실행</button>
            <button onclick="testDriver()">드라이버 테스트</button>
            <button onclick="testConnection()">연결 테스트</button>
            <button onclick="testTables()">테이블 테스트</button>
            <button onclick="testQueries()">쿼리 테스트</button>
            <button onclick="clearResults()">결과 지우기</button>
        </div>
        
        <div id="results"></div>
    </div>

    <script>
        function runFullDiagnostic() {
            clearResults();
            testDriver();
            setTimeout(() => testConnection(), 1000);
            setTimeout(() => testTables(), 2000);
            setTimeout(() => testQueries(), 3000);
        }
        
        function testDriver() {
            const resultsDiv = document.getElementById('results');
            resultsDiv.innerHTML += '<h3>🔌 JDBC 드라이버 테스트</h3>';
            
            // AJAX로 드라이버 테스트 요청
            fetch('db-test?action=driver')
                .then(response => response.text())
                .then(data => {
                    resultsDiv.innerHTML += data;
                })
                .catch(error => {
                    resultsDiv.innerHTML += '<div class="result error">드라이버 테스트 실패: ' + error + '</div>';
                });
        }
        
        function testConnection() {
            const resultsDiv = document.getElementById('results');
            resultsDiv.innerHTML += '<h3>🌐 데이터베이스 연결 테스트</h3>';
            
            fetch('db-test?action=connection')
                .then(response => response.text())
                .then(data => {
                    resultsDiv.innerHTML += data;
                })
                .catch(error => {
                    resultsDiv.innerHTML += '<div class="result error">연결 테스트 실패: ' + error + '</div>';
                });
        }
        
        function testTables() {
            const resultsDiv = document.getElementById('results');
            resultsDiv.innerHTML += '<h3>📊 테이블 존재 여부 테스트</h3>';
            
            fetch('db-test?action=tables')
                .then(response => response.text())
                .then(data => {
                    resultsDiv.innerHTML += data;
                })
                .catch(error => {
                    resultsDiv.innerHTML += '<div class="result error">테이블 테스트 실패: ' + error + '</div>';
                });
        }
        
        function testQueries() {
            const resultsDiv = document.getElementById('results');
            resultsDiv.innerHTML += '<h3>🔍 기본 쿼리 실행 테스트</h3>';
            
            fetch('db-test?action=queries')
                .then(response => response.text())
                .then(data => {
                    resultsDiv.innerHTML += data;
                })
                .catch(error => {
                    resultsDiv.innerHTML += '<div class="result error">쿼리 테스트 실패: ' + error + '</div>';
                });
        }
        
        function clearResults() {
            document.getElementById('results').innerHTML = '';
        }
        
        // 페이지 로드 시 자동으로 전체 진단 실행
        window.addEventListener('load', function() {
            setTimeout(() => {
                runFullDiagnostic();
            }, 500);
        });
    </script>
</body>
</html>
