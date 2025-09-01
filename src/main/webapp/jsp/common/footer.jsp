<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

    </div> <!-- container-fluid 종료 -->
    
    <!-- Footer -->
    <footer class="modern-footer mt-5">
        <div class="container-fluid py-5">
            <div class="row">
                <!-- 브랜드 정보 -->
                <div class="col-lg-4 col-md-6 mb-4">
                    <div class="footer-brand">
                        <div class="brand-logo mb-3">
                            <i class="fas fa-heartbeat"></i>
                            <span class="brand-text">MediFlow</span>
                        </div>
                        <p class="brand-description">
                            의료 업무 흐름을 효율적으로 관리하는 현대적인 시스템입니다. 
                            직원들의 업무 효율성을 높이고 환자 서비스 품질을 향상시킵니다.
                        </p>
                        <div class="social-links">
                            <a href="#" class="social-link" title="Facebook"><i class="fab fa-facebook-f"></i></a>
                            <a href="#" class="social-link" title="Twitter"><i class="fab fa-twitter"></i></a>
                            <a href="#" class="social-link" title="LinkedIn"><i class="fab fa-linkedin-in"></i></a>
                            <a href="#" class="social-link" title="Instagram"><i class="fab fa-instagram"></i></a>
                        </div>
                    </div>
                </div>
                
                <!-- 빠른 링크 -->
                <div class="col-lg-2 col-md-6 mb-4">
                    <div class="footer-section">
                        <h6 class="footer-title">빠른 링크</h6>
                        <ul class="footer-links">
                            <li><a href="${pageContext.request.contextPath}/dashboard">대시보드</a></li>
                            <li><a href="${pageContext.request.contextPath}/inventory">재고관리</a></li>
                            <li><a href="${pageContext.request.contextPath}/order">주문관리</a></li>
                            <li><a href="${pageContext.request.contextPath}/employee">직원관리</a></li>
                        </ul>
                    </div>
                </div>
                
                <!-- 지원 -->
                <div class="col-lg-2 col-md-6 mb-4">
                    <div class="footer-section">
                        <h6 class="footer-title">지원</h6>
                        <ul class="footer-links">
                            <li><a href="#">도움말</a></li>
                            <li><a href="#">문의하기</a></li>
                            <li><a href="#">FAQ</a></li>
                            <li><a href="#">개발자 가이드</a></li>
                        </ul>
                    </div>
                </div>
                
                <!-- 시스템 정보 -->
                <div class="col-lg-4 col-md-6 mb-4">
                    <div class="footer-section">
                        <h6 class="footer-title">시스템 정보</h6>
                        <div class="system-info">
                            <div class="info-item">
                                <i class="fas fa-code"></i>
                                <span>OpenJDK 21 + Tomcat 10.1 + Jakarta EE 10</span>
                            </div>
                            <div class="info-item">
                                <i class="fas fa-database"></i>
                                <span>Oracle Database</span>
                            </div>
                            <div class="info-item">
                                <i class="fas fa-users"></i>
                                <span>현재 접속: 
                                    <c:choose>
                                        <c:when test="${not empty sessionScope.username}">
                                            <strong>${sessionScope.username}님</strong>
                                        </c:when>
                                        <c:otherwise>
                                            <strong class="guest-text">로그인하지 않음</strong>
                                        </c:otherwise>
                                    </c:choose>
                                </span>
                            </div>
                            <div class="info-item">
                                <i class="fas fa-shield-alt"></i>
                                <span>권한: 
                                    <c:choose>
                                        <c:when test="${not empty sessionScope.role}">
                                            <strong class="role-badge">${sessionScope.role}</strong>
                                        </c:when>
                                        <c:otherwise>
                                            <strong class="guest-text">게스트</strong>
                                        </c:otherwise>
                                    </c:choose>
                                </span>
                            </div>
                            
                            <!-- 디버깅 정보 (개발 중에만 표시) -->
                            <c:if test="${not empty sessionScope.userId}">
                                <div class="info-item" style="font-size: 0.8rem; color: #95a5a6;">
                                    <i class="fas fa-bug"></i>
                                    <span>세션 정보: userId=${sessionScope.userId}, role=${sessionScope.role}</span>
                                </div>
                            </c:if>
                        </div>
                    </div>
                </div>
            </div>
            
            <!-- 구분선 -->
            <div class="footer-divider"></div>
            
            <!-- 하단 정보 -->
            <div class="row align-items-center">
                <div class="col-md-6">
                    <p class="copyright mb-0">
                        &copy; 2025 MediFlow Project. All rights reserved.
                    </p>
                </div>
                <div class="col-md-6 text-md-end">
                    <div class="footer-bottom-links">
                        <span id="currentTime" class="me-3"></span>
                        <a href="javascript:void(0)" onclick="checkSystemStatus()">시스템 상태</a>
                        <a href="${pageContext.request.contextPath}/login?action=logout" class="logout-link">로그아웃</a>
                    </div>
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
    
    <style>
        /* ERP 시스템에 최적화된 푸터 스타일 */
        .modern-footer {
            background: linear-gradient(135deg, #2c3e50 0%, #34495e 100%);
            color: #ecf0f1;
            position: relative;
            overflow: hidden;
            margin-top: 3rem;
        }
        
        .modern-footer::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 1px;
            background: linear-gradient(90deg, transparent, #3498db, transparent);
        }
        
        .footer-brand {
            position: relative;
            z-index: 1;
        }
        
        .brand-logo {
            display: flex;
            align-items: center;
            font-size: 2rem;
            color: #3498db;
        }
        
        .brand-logo i {
            margin-right: 0.8rem;
            animation: heartbeat 2s ease-in-out infinite;
        }
        
        @keyframes heartbeat {
            0%, 100% { transform: scale(1); }
            50% { transform: scale(1.1); }
        }
        
        .brand-text {
            font-size: 1.8rem;
            font-weight: 700;
            color: #3498db;
        }
        
        .brand-description {
            color: #bdc3c7;
            line-height: 1.6;
            margin-bottom: 1.5rem;
            font-size: 0.95rem;
        }
        
        .footer-title {
            color: #ecf0f1;
            font-weight: 600;
            margin-bottom: 1rem;
            font-size: 1.1rem;
            position: relative;
        }
        
        .footer-title::after {
            content: '';
            position: absolute;
            bottom: -5px;
            left: 0;
            width: 30px;
            height: 2px;
            background: #3498db;
            border-radius: 1px;
        }
        
        .footer-links {
            list-style: none;
            padding: 0;
            margin: 0;
        }
        
        .footer-links li {
            margin-bottom: 0.5rem;
        }
        
        .footer-links a {
            color: #bdc3c7;
            text-decoration: none;
            transition: all 0.3s ease;
            display: inline-block;
            padding: 0.2rem 0;
            font-size: 0.9rem;
        }
        
        .footer-links a:hover {
            color: #3498db;
            transform: translateX(5px);
        }
        
        .social-links {
            display: flex;
            gap: 1rem;
        }
        
        .social-link {
            width: 40px;
            height: 40px;
            background: rgba(52, 152, 219, 0.2);
            border: 1px solid rgba(52, 152, 219, 0.3);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: #3498db;
            text-decoration: none;
            transition: all 0.3s ease;
        }
        
        .social-link:hover {
            background: #3498db;
            color: #ffffff;
            transform: translateY(-1px);
            box-shadow: 0 3px 8px rgba(52, 152, 219, 0.4);
        }
        
        .system-info {
            margin-top: 0.6rem;
        }
        
        .info-item {
            display: flex;
            align-items: center;
            margin-bottom: 0.4rem;
            color: #bdc3c7;
            font-size: 0.7rem;
        }
        
        .info-item i {
            color: #3498db;
            margin-right: 0.4rem;
            width: 15px;
            text-align: center;
        }
        
        .role-badge {
            background: linear-gradient(135deg, #e74c3c, #c0392b);
            color: #ffffff;
            padding: 0.1rem 0.4rem;
            border-radius: 8px;
            font-size: 0.6rem;
            font-weight: 600;
        }
        
        .guest-text {
            color: #95a5a6;
            font-style: italic;
            font-size: 0.7rem;
        }
        
        .footer-divider {
            height: 1px;
            background: linear-gradient(90deg, transparent, #34495e, transparent);
            margin: 1rem 0;
        }
        
        .copyright {
            color: #95a5a6;
            font-size: 0.7rem;
        }
        
        .footer-bottom-links {
            display: flex;
            gap: 1rem;
            justify-content: flex-end;
            align-items: center;
        }
        
        .footer-bottom-links a {
            color: #95a5a6;
            text-decoration: none;
            font-size: 0.7rem;
            transition: color 0.3s ease;
        }
        
        .footer-bottom-links a:hover {
            color: #3498db;
        }
        
        .logout-link {
            color: #e74c3c !important;
            font-weight: 600;
        }
        
        .logout-link:hover {
            color: #c0392b !important;
        }
        
        /* ERP 시스템에 최적화된 반응형 디자인 - 1280x1024 & 16:9 최적화 */
        @media (max-width: 1280px) {
            .footer-bottom-links {
                gap: 1rem;
            }
            
            .brand-logo {
                font-size: 1.5rem;
            }
            
            .brand-text {
                font-size: 1.4rem;
            }
            
            .brand-description {
                font-size: 0.8rem;
                margin-bottom: 1rem;
            }
            
            .footer-title {
                font-size: 0.95rem;
            }
            
            .footer-links a {
                font-size: 0.75rem;
            }
            
            .info-item {
                font-size: 0.75rem;
                margin-bottom: 0.5rem;
            }
        }
        
        @media (max-width: 1200px) {
            .footer-bottom-links {
                gap: 1rem;
            }
            
            .brand-logo {
                font-size: 1.4rem;
            }
            
            .brand-text {
                font-size: 1.3rem;
            }
            
            .modern-footer {
                margin-top: 1.5rem;
            }
        }
        
        /* 애니메이션 효과 */
        .footer-section {
            animation: fadeInUp 0.8s ease forwards;
            opacity: 0;
        }
        
        .footer-section:nth-child(1) { animation-delay: 0.1s; }
        .footer-section:nth-child(2) { animation-delay: 0.2s; }
        .footer-section:nth-child(3) { animation-delay: 0.3s; }
        .footer-section:nth-child(4) { animation-delay: 0.4s; }
        
        @keyframes fadeInUp {
            from {
                opacity: 0;
                transform: translateY(30px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
    </style>
    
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