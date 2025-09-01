<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>HR/Payroll 테스트 | MediFlow</title>
    
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <style>
        .test-container {
            max-width: 800px;
            margin: 50px auto;
            padding: 2rem;
        }
        
        .test-section {
            background: #f8f9fa;
            border: 1px solid #dee2e6;
            border-radius: 8px;
            padding: 1.5rem;
            margin: 1rem 0;
        }
        
        .test-button {
            margin: 0.5rem;
        }
        
        .result-box {
            background: #e3f2fd;
            border: 1px solid #2196f3;
            border-radius: 8px;
            padding: 1rem;
            margin: 1rem 0;
            min-height: 100px;
        }
    </style>
</head>
<body>
    <div class="test-container">
        <div class="text-center mb-4">
            <h1><i class="fas fa-users me-2"></i>HR/Payroll 시스템 테스트</h1>
            <p class="text-muted">급여관리 시스템의 기본 기능을 테스트합니다.</p>
        </div>
        
        <div class="row">
            <div class="col-md-6">
                <div class="test-section">
                    <h5><i class="fas fa-link me-2"></i>URL 연결 테스트</h5>
                    <p>다음 링크들이 제대로 작동하는지 확인합니다:</p>
                    
                    <div class="d-grid gap-2">
                        <a href="${pageContext.request.contextPath}/hr?action=payroll" 
                           class="btn btn-primary test-button" target="_blank">
                            <i class="fas fa-external-link-alt me-2"></i>급여관리 메인
                        </a>
                        
                        <a href="${pageContext.request.contextPath}/hr?action=list" 
                           class="btn btn-info test-button" target="_blank">
                            <i class="fas fa-list me-2"></i>급여 목록
                        </a>
                        
                        <a href="${pageContext.request.contextPath}/hr?action=form" 
                           class="btn btn-success test-button" target="_blank">
                            <i class="fas fa-plus me-2"></i>급여 등록
                        </a>
                    </div>
                </div>
            </div>
            
            <div class="col-md-6">
                <div class="test-section">
                    <h5><i class="fas fa-cogs me-2"></i>기능 테스트</h5>
                    <p>AJAX 요청을 통해 백엔드 기능을 테스트합니다:</p>
                    
                    <div class="d-grid gap-2">
                        <button class="btn btn-warning test-button" onclick="testPayrollCalculation()">
                            <i class="fas fa-calculator me-2"></i>급여 계산 테스트
                        </button>
                        
                        <button class="btn btn-secondary test-button" onclick="testWorkingDays()">
                            <i class="fas fa-calendar me-2"></i>근무일수 계산
                        </button>
                        
                        <button class="btn btn-dark test-button" onclick="testPayrollList()">
                            <i class="fas fa-database me-2"></i>급여 목록 조회
                        </button>
                    </div>
                </div>
            </div>
        </div>
        
        <div class="test-section">
            <h5><i class="fas fa-clipboard me-2"></i>테스트 결과</h5>
            <div id="resultBox" class="result-box">
                <p class="text-muted">테스트를 실행하면 결과가 여기에 표시됩니다.</p>
            </div>
        </div>
        
        <div class="text-center mt-4">
            <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-outline-primary">
                <i class="fas fa-arrow-left me-2"></i>대시보드로 돌아가기
            </a>
        </div>
    </div>
    
    <!-- Bootstrap JavaScript -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    
    <script>
        // 급여 계산 테스트
        async function testPayrollCalculation() {
            const resultBox = document.getElementById('resultBox');
            resultBox.innerHTML = '<p><i class="fas fa-spinner fa-spin me-2"></i>급여 계산 테스트 중...</p>';
            
            try {
                const response = await fetch('${pageContext.request.contextPath}/hr?action=calculate', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded',
                    },
                    body: 'employeeId=1&payYear=2024&payMonth=12&workingDays=22&overtimeHours=0&bonus=0&allowances=0'
                });
                
                if (response.ok) {
                    const result = await response.json();
                    resultBox.innerHTML = `
                        <h6 class="text-success"><i class="fas fa-check me-2"></i>급여 계산 테스트 성공</h6>
                        <pre>${JSON.stringify(result, null, 2)}</pre>
                    `;
                } else {
                    throw new Error(`HTTP ${response.status}: ${response.statusText}`);
                }
            } catch (error) {
                resultBox.innerHTML = `
                    <h6 class="text-danger"><i class="fas fa-times me-2"></i>급여 계산 테스트 실패</h6>
                    <p>오류: ${error.message}</p>
                `;
            }
        }
        
        // 근무일수 계산 테스트
        async function testWorkingDays() {
            const resultBox = document.getElementById('resultBox');
            resultBox.innerHTML = '<p><i class="fas fa-spinner fa-spin me-2"></i>근무일수 계산 테스트 중...</p>';
            
            try {
                const response = await fetch('${pageContext.request.contextPath}/hr?action=calculateWorkingDays', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded',
                    },
                    body: 'employeeId=1&payYear=2024&payMonth=12'
                });
                
                if (response.ok) {
                    const result = await response.json();
                    resultBox.innerHTML = `
                        <h6 class="text-success"><i class="fas fa-check me-2"></i>근무일수 계산 테스트 성공</h6>
                        <pre>${JSON.stringify(result, null, 2)}</pre>
                    `;
                } else {
                    throw new Error(`HTTP ${response.status}: ${response.statusText}`);
                }
            } catch (error) {
                resultBox.innerHTML = `
                    <h6 class="text-danger"><i class="fas fa-times me-2"></i>근무일수 계산 테스트 실패</h6>
                    <p>오류: ${error.message}</p>
                `;
            }
        }
        
        // 급여 목록 조회 테스트
        async function testPayrollList() {
            const resultBox = document.getElementById('resultBox');
            resultBox.innerHTML = '<p><i class="fas fa-spinner fa-spin me-2"></i>급여 목록 조회 테스트 중...</p>';
            
            try {
                const response = await fetch('${pageContext.request.contextPath}/hr?action=list');
                
                if (response.ok) {
                    const html = await response.text();
                    resultBox.innerHTML = `
                        <h6 class="text-success"><i class="fas fa-check me-2"></i>급여 목록 조회 테스트 성공</h6>
                        <p>응답 길이: ${html.length} 문자</p>
                        <details>
                            <summary>응답 내용 보기</summary>
                            <div style="max-height: 200px; overflow-y: auto; background: white; padding: 10px; border: 1px solid #ccc;">
                                ${html.substring(0, 1000)}${html.length > 1000 ? '...' : ''}
                            </div>
                        </details>
                    `;
                } else {
                    throw new Error(`HTTP ${response.status}: ${response.statusText}`);
                }
            } catch (error) {
                resultBox.innerHTML = `
                    <h6 class="text-danger"><i class="fas fa-times me-2"></i>급여 목록 조회 테스트 실패</h6>
                    <p>오류: ${error.message}</p>
                `;
            }
        }
    </script>
</body>
</html>
