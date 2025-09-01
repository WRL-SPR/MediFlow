<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>세션 연장 테스트 | MediFlow</title>
    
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
        
        .activity-indicator {
            background: #f8f9fa;
            border: 1px solid #dee2e6;
            border-radius: 8px;
            padding: 1rem;
            margin: 1rem 0;
        }
        
        .session-info {
            background: #e3f2fd;
            border: 1px solid #2196f3;
            border-radius: 8px;
            padding: 1rem;
            margin: 1rem 0;
        }
        
        .test-buttons {
            display: flex;
            gap: 1rem;
            flex-wrap: wrap;
            margin: 1rem 0;
        }
        
        .countdown-display {
            font-size: 2rem;
            font-weight: bold;
            color: #dc3545;
            text-align: center;
            margin: 1rem 0;
        }
    </style>
</head>
<body>
    <div class="test-container">
        <div class="text-center mb-4">
            <h1><i class="fas fa-clock me-2"></i>세션 연장 테스트</h1>
            <p class="text-muted">2분 동안 아무 동작이 없으면 세션 연장 모달이 표시됩니다.</p>
        </div>
        
        <div class="row">
            <div class="col-md-6">
                <div class="card">
                    <div class="card-header">
                        <h5><i class="fas fa-info-circle me-2"></i>세션 정보</h5>
                    </div>
                    <div class="card-body">
                        <div class="session-info">
                            <p><strong>현재 시간:</strong> <span id="currentTime"></span></p>
                            <p><strong>마지막 활동:</strong> <span id="lastActivity"></span></p>
                            <p><strong>세션 상태:</strong> <span id="sessionStatus" class="badge bg-success">활성</span></p>
                        </div>
                        
                        <div class="countdown-display" id="countdownDisplay" style="display: none;">
                            <div>세션 만료까지</div>
                            <div id="countdown">2:00</div>
                        </div>
                    </div>
                </div>
            </div>
            
            <div class="col-md-6">
                <div class="card">
                    <div class="card-header">
                        <h5><i class="fas fa-mouse me-2"></i>활동 테스트</h5>
                    </div>
                    <div class="card-body">
                        <div class="activity-indicator">
                            <p><strong>활동 감지:</strong> <span id="activityStatus" class="text-success">정상</span></p>
                            <p><small class="text-muted">마우스, 키보드, 터치 등의 활동을 감지합니다.</small></p>
                        </div>
                        
                        <div class="test-buttons">
                            <button class="btn btn-primary" onclick="simulateActivity()">
                                <i class="fas fa-hand-pointer me-2"></i>활동 시뮬레이션
                            </button>
                            <button class="btn btn-warning" onclick="showSessionInfo()">
                                <i class="fas fa-info me-2"></i>세션 정보
                            </button>
                            <button class="btn btn-danger" onclick="forceExpire()">
                                <i class="fas fa-times me-2"></i>강제 만료
                            </button>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        
        <div class="card mt-4">
            <div class="card-header">
                <h5><i class="fas fa-cogs me-2"></i>설정</h5>
            </div>
            <div class="card-body">
                <div class="row">
                    <div class="col-md-4">
                        <label for="sessionTimeout" class="form-label">세션 타임아웃 (분)</label>
                        <input type="number" class="form-control" id="sessionTimeout" value="2" min="1" max="60">
                    </div>
                    <div class="col-md-4">
                        <label for="warningTime" class="form-label">경고 시간 (초)</label>
                        <input type="number" class="form-control" id="warningTime" value="30" min="10" max="300">
                    </div>
                    <div class="col-md-4">
                        <label class="form-label">&nbsp;</label>
                        <button class="btn btn-primary d-block w-100" onclick="updateSettings()">
                            <i class="fas fa-save me-2"></i>설정 적용
                        </button>
                    </div>
                </div>
            </div>
        </div>
        
        <div class="text-center mt-4">
            <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-outline-primary">
                <i class="fas fa-arrow-left me-2"></i>대시보드로 돌아가기
            </a>
        </div>
    </div>
    
    <!-- 세션 연장 모달 포함 -->
    <%@ include file="jsp/common/session-extend-modal.jsp" %>
    
    <!-- Bootstrap JavaScript -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    
    <!-- 세션 관리 JavaScript -->
    <script src="${pageContext.request.contextPath}/js/session-manager.js"></script>
    
    <script>
        // 현재 시간 업데이트
        function updateCurrentTime() {
            const now = new Date();
            document.getElementById('currentTime').textContent = now.toLocaleTimeString('ko-KR');
        }
        
        // 마지막 활동 시간 업데이트
        function updateLastActivity() {
            if (window.sessionManager) {
                const info = window.sessionManager.getSessionInfo();
                const lastActivity = new Date(info.lastActivity);
                document.getElementById('lastActivity').textContent = lastActivity.toLocaleTimeString('ko-KR');
            }
        }
        
        // 활동 시뮬레이션
        function simulateActivity() {
            // 가상의 마우스 이벤트 생성
            const event = new MouseEvent('mousemove', {
                view: window,
                bubbles: true,
                cancelable: true
            });
            document.dispatchEvent(event);
            
            // 상태 업데이트
            document.getElementById('activityStatus').textContent = '활동 감지됨';
            document.getElementById('activityStatus').className = 'text-success';
            
            setTimeout(() => {
                document.getElementById('activityStatus').textContent = '정상';
            }, 2000);
        }
        
        // 세션 정보 표시
        function showSessionInfo() {
            if (window.sessionManager) {
                const info = window.sessionManager.getSessionInfo();
                alert(`세션 정보:\n` +
                      `마지막 활동: ${new Date(info.lastActivity).toLocaleString('ko-KR')}\n` +
                      `경과 시간: ${Math.floor(info.timeSinceLastActivity / 1000)}초\n` +
                      `세션 타임아웃: ${info.sessionTimeout / 1000}초\n` +
                      `경고 표시: ${info.warningShown}\n` +
                      `세션 만료: ${info.sessionExpired}`);
            } else {
                alert('세션 매니저가 초기화되지 않았습니다.');
            }
        }
        
        // 강제 만료
        function forceExpire() {
            if (confirm('세션을 강제로 만료시키시겠습니까?')) {
                if (window.sessionManager) {
                    window.sessionManager.expireSession();
                }
            }
        }
        
        // 설정 업데이트
        function updateSettings() {
            const timeout = parseInt(document.getElementById('sessionTimeout').value);
            const warning = parseInt(document.getElementById('warningTime').value);
            
            if (window.sessionManager) {
                window.sessionManager.sessionTimeout = timeout * 60 * 1000;
                window.sessionManager.warningTime = warning * 1000;
                window.sessionManager.startSessionTimer();
                
                alert(`설정이 업데이트되었습니다:\n세션 타임아웃: ${timeout}분\n경고 시간: ${warning}초`);
            }
        }
        
        // 1초마다 시간 업데이트
        setInterval(updateCurrentTime, 1000);
        setInterval(updateLastActivity, 5000);
        
        // 초기 실행
        updateCurrentTime();
        updateLastActivity();
        
        // 페이지 로드 후 세션 매니저 확인
        setTimeout(() => {
            if (window.sessionManager) {
                console.log('세션 매니저가 정상적으로 초기화되었습니다.');
                document.getElementById('sessionStatus').textContent = '활성';
                document.getElementById('sessionStatus').className = 'badge bg-success';
            } else {
                console.error('세션 매니저 초기화 실패');
                document.getElementById('sessionStatus').textContent = '비활성';
                document.getElementById('sessionStatus').className = 'badge bg-danger';
            }
        }, 1000);
    </script>
</body>
</html>
