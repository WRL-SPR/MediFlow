<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
</head>
<body>
    </div> <!-- container-fluid 종료 -->
    
    <!-- Footer -->
    <footer class="bg-light border-top mt-5">
        <div class="container-fluid py-4">
            <div class="row align-items-center">
                <!-- 왼쪽: 브랜드 정보 -->
                <div class="col-md-6">
                    <div class="d-flex align-items-center">
                        <i class="fas fa-heartbeat text-primary me-2" style="font-size: 1.5rem;"></i>
                        <div>
                            <h6 class="mb-0 fw-bold">MediFlow</h6>
                            <small class="text-muted">의료 업무 흐름 관리 시스템</small>
                        </div>
                    </div>
                </div>
                
                <!-- 오른쪽: 시스템 정보 및 링크 -->
                <div class="col-md-6 text-md-end">
                    <div class="mb-2">
                        <small class="text-muted me-3">
                            <i class="fas fa-users me-1"></i>
                            현재 접속: <span class="text-primary">${sessionScope.username}님</span>
                        </small>
                        <small class="text-muted">
                            <i class="fas fa-shield-alt me-1"></i>
                            권한: <span class="badge badge-${sessionScope.userRole == 'ADMIN' ? 'danger' : sessionScope.userRole == 'MANAGER' ? 'warning' : 'info'}">${sessionScope.userRole}</span>
                        </small>
                    </div>
                    <div>
                        <small class="text-muted">
                            <i class="fas fa-code me-1"></i>
                            OpenJDK 21 + Tomcat 10.1 + Jakarta EE 9
                        </small>
                    </div>
                </div>
            </div>
            
            <!-- 구분선 -->
            <hr class="my-3">
            
            <!-- 하단 정보 -->
            <div class="row">
                <div class="col-md-8">
                    <div class="row">
                        <!-- 주요 메뉴 링크 -->
                        <div class="col-md-3">
                            <h6 class="fw-bold text-dark mb-2">물품관리</h6>
                            <ul class="list-unstyled small">
                                <li><a href="${pageContext.request.contextPath}/item?action=list" class="text-decoration-none text-muted">물품목록</a></li>
                                <li><a href="${pageContext.request.contextPath}/inventory?action=list" class="text-decoration-none text-muted">재고현황</a></li>
                            </ul>
                        </div>
                        
                        <div class="col-md-3">
                            <h6 class="fw-bold text-dark mb-2">주문관리</h6>
                            <ul class="list-unstyled small">
                                <li><a href="${pageContext.request.contextPath}/order?action=list" class="text-decoration-none text-muted">주문현황</a></li>
                                <li><a href="${pageContext.request.contextPath}/order?action=form" class="text-decoration-none text-muted">신규주문</a></li>
                            </ul>
                        </div>
                        
                        <c:if test="${sessionScope.userRole == 'ADMIN' || sessionScope.userRole == 'MANAGER'}">
                        <div class="col-md-3">
                            <h6 class="fw-bold text-dark mb-2">인사관리</h6>
                            <ul class="list-unstyled small">
                                <li><a href="${pageContext.request.contextPath}/employee?action=list" class="text-decoration-none text-muted">직원관리</a></li>
                                <li><a href="${pageContext.request.contextPath}/payroll?action=list" class="text-decoration-none text-muted">급여관리</a></li>
                            </ul>
                        </div>
                        </c:if>
                        
                        <div class="col-md-3">
                            <h6 class="fw-bold text-dark mb-2">시스템</h6>
                            <ul class="list-unstyled small">
                                <li><a href="${pageContext.request.contextPath}/dashboard" class="text-decoration-none text-muted">대시보드</a></li>
                                <li><a href="javascript:void(0)" onclick="showSystemInfo()" class="text-decoration-none text-muted">시스템 정보</a></li>
                            </ul>
                        </div>
                    </div>
                </div>
                
                <!-- 오른쪽: 빠른 통계 -->
                <div class="col-md-4">
                    <div class="card bg-light border-0">
                        <div class="card-body p-3">
                            <h6 class="card-title mb-2">
                                <i class="fas fa-chart-bar me-2"></i>오늘의 현황
                            </h6>
                            <div class="row text-center">
                                <div class="col-4">
                                    <div class="fw-bold text-primary">--</div>
                                    <small class="text-muted">신규주문</small>
                                </div>
                                <div class="col-4">
                                    <div class="fw-bold text-success">--</div>
                                    <small class="text-muted">처리완료</small>
                                </div>
                                <div class="col-4">
                                    <div class="fw-bold text-warning">--</div>
                                    <small class="text-muted">대기중</small>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
            
            <!-- 최하단: 저작권 및 추가 정보 -->
            <div class="row mt-3 pt-3 border-top">
                <div class="col-md-6">
                    <small class="text-muted">
                        &copy; 2025 MediFlow Project. All rights reserved.
                    </small>
                </div>
                <div class="col-md-6 text-md-end">
                    <small class="text-muted">
                        <span id="currentTime"></span> | 
                        <a href="javascript:void(0)" onclick="checkSystemStatus()" class="text-decoration-none">시스템 상태</a> |
                        <a href="${pageContext.request.contextPath}/login?action=logout" class="text-decoration-none text-danger">로그아웃</a>
                    </small>
                </div>
            </div>
        </div>
    </footer>
    
    <!-- 시스템 정보 모달 -->
    <div class="modal fade" id="systemInfoModal" tabindex="-1">
        <div class="modal-dialog">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">
                        <i class="fas fa-info-circle me-2"></i>시스템 정보
                    </h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <div class="row">
                        <div class="col-6">
                            <strong>시스템명:</strong><br>
                            <span class="text-muted">MediFlow</span>
                        </div>
                        <div class="col-6">
                            <strong>버전:</strong><br>
                            <span class="text-muted">v1.0.0</span>
                        </div>
                    </div>
                    <hr>
                    <div class="row">
                        <div class="col-6">
                            <strong>Java:</strong><br>
                            <span class="text-muted">OpenJDK 21.0.2</span>
                        </div>
                        <div class="col-6">
                            <strong>서버:</strong><br>
                            <span class="text-muted">Apache Tomcat 10.1</span>
                        </div>
                    </div>
                    <hr>
                    <div class="row">
                        <div class="col-6">
                            <strong>DB:</strong><br>
                            <span class="text-muted">Oracle Database</span>
                        </div>
                        <div class="col-6">
                            <strong>프레임워크:</strong><br>
                            <span class="text-muted">Jakarta EE 9</span>
                        </div>
                    </div>
                    <hr>
                    <div class="text-center">
                        <small class="text-muted">
                            <i class="fas fa-heart text-danger"></i>
                            의료진의 업무 효율성을 위해 개발되었습니다.
                        </small>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">닫기</button>
                </div>
            </div>
        </div>
    </div>
    
    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    <!-- 공통 JavaScript -->
    <script src="${pageContext.request.contextPath}/js/common.js"></script>
    
    <!-- Footer 전용 JavaScript -->
    <script>
        // 현재 시간 표시
        function updateCurrentTime() {
            const now = new Date();
            const timeString = now.toLocaleString('ko-KR', {
                year: 'numeric',
                month: '2-digit',
                day: '2-digit',
                hour: '2-digit',
                minute: '2-digit',
                second: '2-digit'
            });
            
            const timeElement = document.getElementById('currentTime');
            if (timeElement) {
                timeElement.textContent = timeString;
            }
        }
        
        // 시스템 정보 모달 표시
        function showSystemInfo() {
            const modal = new bootstrap.Modal(document.getElementById('systemInfoModal'));
            modal.show();
        }
        
        // 시스템 상태 체크
        function checkSystemStatus() {
            // DB 연결 상태 등을 체크하는 AJAX 요청
            fetch('${pageContext.request.contextPath}/system/status', {
                method: 'GET'
            })
            .then(response => response.json())
            .then(data => {
                if (data.status === 'OK') {
                    showSuccessMessage('시스템이 정상적으로 작동 중입니다.');
                } else {
                    showErrorMessage('시스템에 문제가 있습니다: ' + data.message);
                }
            })
            .catch(error => {
                showInfoMessage('시스템 상태를 확인할 수 없습니다.');
            });
        }
        
        // 오늘의 현황 업데이트 (실제로는 AJAX로 서버에서 데이터 가져오기)
        function updateTodayStats() {
            // TODO: 실제 구현에서는 서버에서 데이터를 가져와서 업데이트
            // 현재는 샘플 데이터로 표시
        }
        
        // 페이지 로드 시 초기화
        document.addEventListener('DOMContentLoaded', function() {
            // 현재 시간 업데이트 (1초마다)
            updateCurrentTime();
            setInterval(updateCurrentTime, 1000);
            
            // 오늘의 현황 업데이트
            updateTodayStats();
            
            // Footer 링크에 툴팁 추가
            const footerLinks = document.querySelectorAll('footer a[data-bs-toggle="tooltip"]');
            footerLinks.forEach(link => {
                new bootstrap.Tooltip(link);
            });
        });
        
        // 로그아웃 확인
        document.addEventListener('click', function(e) {
            if (e.target.textContent === '로그아웃' || e.target.closest('a[href*="logout"]')) {
                e.preventDefault();
                if (confirm('정말 로그아웃하시겠습니까?')) {
                    window.location.href = '${pageContext.request.contextPath}/login?action=logout';
                }
            }
        });
    </script>
</body>
</html>