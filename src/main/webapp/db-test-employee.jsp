<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*"%>
<%@ page import="com.mediflow.dao.*"%>
<%@ page import="com.mediflow.model.*"%>
<%@ page import="com.mediflow.util.*"%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>직원 목록 DB 연결 테스트</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        .container { max-width: 1200px; margin: 0 auto; }
        .test-section { margin: 20px 0; padding: 15px; border: 1px solid #ddd; border-radius: 5px; }
        .success { background-color: #d4edda; border-color: #c3e6cb; }
        .error { background-color: #f8d7da; border-color: #f5c6cb; }
        .info { background-color: #d1ecf1; border-color: #bee5eb; }
        table { width: 100%; border-collapse: collapse; margin: 10px 0; }
        th, td { border: 1px solid #ddd; padding: 8px; text-align: left; }
        th { background-color: #f2f2f2; }
        .btn { padding: 10px 20px; margin: 5px; border: none; border-radius: 5px; cursor: pointer; }
        .btn-primary { background-color: #007bff; color: white; }
        .btn-success { background-color: #28a745; color: white; }
        .btn-danger { background-color: #dc3545; color: white; }
    </style>
</head>
<body>
    <div class="container">
        <h1>🔍 직원 목록 DB 연결 테스트</h1>
        
        <div class="test-section info">
            <h3>📋 테스트 목적</h3>
            <p>직원 목록이 데이터베이스와 제대로 연동되는지 확인합니다.</p>
        </div>

        <div class="test-section">
            <h3>🔌 DB 연결 테스트</h3>
            <button class="btn btn-primary" onclick="testDBConnection()">DB 연결 테스트</button>
            <div id="dbConnectionResult"></div>
        </div>

        <div class="test-section">
            <h3>👥 직원 목록 조회 테스트</h3>
            <button class="btn btn-success" onclick="testEmployeeList()">직원 목록 조회</button>
            <div id="employeeListResult"></div>
        </div>

        <div class="test-section">
            <h3>📊 테이블 구조 확인</h3>
            <button class="btn btn-primary" onclick="checkTableStructure()">테이블 구조 확인</button>
            <div id="tableStructureResult"></div>
        </div>

        <div class="test-section">
            <h3>🔄 페이지 새로고침</h3>
            <button class="btn btn-danger" onclick="location.reload()">페이지 새로고침</button>
        </div>
    </div>

    <script>
        function testDBConnection() {
            const resultDiv = document.getElementById('dbConnectionResult');
            resultDiv.innerHTML = '<p>🔄 DB 연결 테스트 중...</p>';
            
            fetch('db-connection-test.jsp')
                .then(response => response.text())
                .then(data => {
                    if (data.includes('성공') || data.includes('success')) {
                        resultDiv.innerHTML = '<div class="success"><p>✅ DB 연결 성공!</p></div>';
                    } else {
                        resultDiv.innerHTML = '<div class="error"><p>❌ DB 연결 실패</p><pre>' + data + '</pre></div>';
                    }
                })
                .catch(error => {
                    resultDiv.innerHTML = '<div class="error"><p>❌ DB 연결 테스트 오류: ' + error.message + '</p></div>';
                });
        }

        function testEmployeeList() {
            const resultDiv = document.getElementById('employeeListResult');
            resultDiv.innerHTML = '<p>🔄 직원 목록 조회 중...</p>';
            
            fetch('hr/employees/')
                .then(response => {
                    if (response.ok) {
                        return response.text();
                    } else {
                        throw new Error('HTTP ' + response.status);
                    }
                })
                .then(data => {
                    if (data.includes('직원') || data.includes('employee')) {
                        resultDiv.innerHTML = '<div class="success"><p>✅ 직원 목록 페이지 로드 성공!</p></div>';
                    } else {
                        resultDiv.innerHTML = '<div class="error"><p>❌ 직원 목록 데이터 없음</p><pre>' + data.substring(0, 500) + '</pre></div>';
                    }
                })
                .catch(error => {
                    resultDiv.innerHTML = '<div class="error"><p>❌ 직원 목록 조회 오류: ' + error.message + '</p></div>';
                });
        }

        function checkTableStructure() {
            const resultDiv = document.getElementById('tableStructureResult');
            resultDiv.innerHTML = '<p>🔄 테이블 구조 확인 중...</p>';
            
            // 간단한 테이블 구조 정보 표시
            const tableInfo = `
                <div class="info">
                    <h4>📋 예상 테이블 구조:</h4>
                    <ul>
                        <li><strong>employees</strong>: 직원 기본 정보</li>
                        <li><strong>departments</strong>: 부서 정보</li>
                        <li><strong>positions</strong>: 직책 정보</li>
                    </ul>
                    <p>실제 테이블 구조는 DB에서 직접 확인해야 합니다.</p>
                </div>
            `;
            
            resultDiv.innerHTML = tableInfo;
        }
    </script>
</body>
</html>
