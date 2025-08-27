<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MediFlow - 공급업체 관리 테스트</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/common.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/inventory.css">
    <style>
        .test-section {
            background: white;
            padding: 20px;
            margin: 20px 0;
            border-radius: 10px;
            border: 1px solid #e9ecef;
            box-shadow: 0 3px 10px rgba(0,0,0,0.05);
        }
        .test-links {
            display: flex;
            gap: 15px;
            flex-wrap: wrap;
            margin: 20px 0;
        }
        .test-link {
            display: inline-block;
            padding: 12px 20px;
            background: #667eea;
            color: white;
            text-decoration: none;
            border-radius: 8px;
            font-weight: 500;
            transition: all 0.3s ease;
        }
        .test-link:hover {
            background: #5a67d8;
            transform: translateY(-2px);
        }
        .status-success {
            color: #059669;
            font-weight: bold;
        }
        .status-error {
            color: #dc2626;
            font-weight: bold;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="main-content">
            <div class="page-header">
                <h1>🧪 공급업체 관리 기능 테스트</h1>
                <p>공급업체 관리 시스템의 모든 기능을 테스트할 수 있습니다.</p>
            </div>

            <!-- 테스트 링크들 -->
            <div class="test-section">
                <h3>📋 공급업체 관리 페이지 테스트</h3>
                <div class="test-links">
                    <a href="${pageContext.request.contextPath}/jsp/inventory/supplier/list.jsp" class="test-link">
                        📋 공급업체 목록
                    </a>
                    <a href="${pageContext.request.contextPath}/jsp/inventory/supplier/add.jsp" class="test-link">
                        ➕ 공급업체 등록
                    </a>
                    <a href="${pageContext.request.contextPath}/jsp/inventory/supplier/edit.jsp" class="test-link">
                        ✏️ 공급업체 수정
                    </a>
                    <a href="${pageContext.request.contextPath}/jsp/inventory/supplier/view.jsp" class="test-link">
                        👁️ 공급업체 상세보기
                    </a>
                </div>
            </div>

            <!-- 서블릿 테스트 -->
            <div class="test-section">
                <h3>🔧 서블릿 기능 테스트</h3>
                <div class="test-links">
                    <a href="${pageContext.request.contextPath}/inventory/supplier" class="test-link">
                        🏢 공급업체 관리 서블릿
                    </a>
                    <a href="${pageContext.request.contextPath}/inventory/supplier?action=stats" class="test-link">
                        📊 공급업체 통계
                    </a>
                </div>
            </div>

            <!-- DAO 테스트 -->
            <div class="test-section">
                <h3>💾 데이터베이스 테스트</h3>
                <div class="test-links">
                    <a href="${pageContext.request.contextPath}/test-dao.jsp" class="test-link">
                        🗄️ DAO 테스트
                    </a>
                    <a href="${pageContext.request.contextPath}/test-supplier.jsp" class="test-link">
                        🧪 공급업체 DAO 테스트
                    </a>
                </div>
            </div>

            <!-- CSS/JS 테스트 -->
            <div class="test-section">
                <h3>🎨 UI/UX 테스트</h3>
                <div class="test-links">
                    <a href="${pageContext.request.contextPath}/test-static.html" class="test-link">
                        🎨 정적 리소스 테스트
                    </a>
                    <a href="${pageContext.request.contextPath}/css/inventory.css" class="test-link">
                        🎨 인벤토리 CSS
                    </a>
                    <a href="${pageContext.request.contextPath}/js/inventory.js" class="test-link">
                        ⚡ 인벤토리 JavaScript
                    </a>
                </div>
            </div>

            <!-- 테스트 결과 -->
            <div class="test-section">
                <h3>📊 테스트 결과</h3>
                <div id="testResults">
                    <p>테스트를 실행하면 결과가 여기에 표시됩니다.</p>
                </div>
            </div>

            <!-- 문제 해결 가이드 -->
            <div class="test-section">
                <h3>🔧 문제 해결 가이드</h3>
                <div class="info-grid">
                    <div class="info-section">
                        <h4>JSP Include 오류</h4>
                        <p><strong>증상:</strong> "Fragment was not found" 오류</p>
                        <p><strong>해결:</strong> include 경로를 상대 경로로 수정</p>
                        <p><strong>예시:</strong> <code>../../common/header.jsp</code></p>
                    </div>
                    <div class="info-section">
                        <h4>CSS/JS 로딩 실패</h4>
                        <p><strong>증상:</strong> 스타일이 적용되지 않음</p>
                        <p><strong>해결:</strong> 경로 확인 및 파일 존재 여부 확인</p>
                    </div>
                    <div class="info-section">
                        <h4>데이터베이스 연결 오류</h4>
                        <p><strong>증상:</strong> "부적합한 열 이름" 오류</p>
                        <p><strong>해결:</strong> DAO 클래스의 SQL 쿼리 수정</p>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script>
        // 테스트 결과 표시
        function showTestResult(message, isSuccess = true) {
            const resultsDiv = document.getElementById('testResults');
            const statusClass = isSuccess ? 'status-success' : 'status-error';
            const statusIcon = isSuccess ? '✅' : '❌';
            
            resultsDiv.innerHTML = `
                <div class="${statusClass}">
                    ${statusIcon} ${message}
                </div>
            `;
        }

        // 페이지 로드 시 테스트 상태 확인
        document.addEventListener('DOMContentLoaded', function() {
            // CSS 로딩 확인
            const inventoryCSS = document.querySelector('link[href*="inventory.css"]');
            if (inventoryCSS) {
                showTestResult('인벤토리 CSS 로딩 성공', true);
            } else {
                showTestResult('인벤토리 CSS 로딩 실패', false);
            }
        });

        // 링크 클릭 시 테스트 결과 업데이트
        document.querySelectorAll('.test-link').forEach(link => {
            link.addEventListener('click', function(e) {
                const linkText = this.textContent.trim();
                showTestResult(`${linkText} 페이지로 이동 중...`, true);
            });
        });
    </script>
</body>
</html> 