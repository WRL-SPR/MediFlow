<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>MediFlow - 의료 업무 흐름 관리 시스템</title>
    
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome -->
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" rel="stylesheet">
    <!-- 커스텀 CSS -->
    <link href="${pageContext.request.contextPath}/css/common.css" rel="stylesheet">
    
    <style>
        .hero-section {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 100px 0;
            text-align: center;
            position: relative;
            overflow: hidden;
        }
        .hero-section::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0; bottom: 0;
            background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1000 100" fill="rgba(255,255,255,0.1)"><polygon points="0,100 1000,0 1000,100"/></svg>') no-repeat bottom center;
            background-size: cover;
        }
        .hero-content { position: relative; z-index: 1; }
        .feature-card { transition: all 0.3s ease; height: 100%; border: none; box-shadow: 0 4px 15px rgba(0,0,0,0.1); }
        .feature-card:hover { transform: translateY(-10px) scale(1.02); box-shadow: 0 8px 30px rgba(0,0,0,0.15); }
        .feature-icon {
            font-size: 3.5rem; margin-bottom: 20px;
            background: linear-gradient(135deg, #007bff, #0056b3);
            -webkit-background-clip: text; -webkit-text-fill-color: transparent; background-clip: text;
        }
        .system-info { background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%); padding: 80px 0; }
        .tech-badge {
            background: white; padding: 15px 25px; border-radius: 50px; margin: 8px; display: inline-block;
            box-shadow: 0 4px 15px rgba(0,0,0,0.1); transition: all 0.3s ease;
        }
        .tech-badge:hover { transform: translateY(-3px); box-shadow: 0 6px 20px rgba(0,0,0,0.15); }
        .stats-section { background: #fff; padding: 60px 0; }
        .stat-card { text-align: center; padding: 30px 20px; background: linear-gradient(135deg, #fff 0%, #f8f9fa 100%); border-radius: 15px; box-shadow: 0 4px 15px rgba(0,0,0,0.1); transition: all 0.3s ease; }
        .stat-card:hover { transform: translateY(-5px); }
        .stat-number {
            font-size: 2.5rem; font-weight: 700;
            background: linear-gradient(135deg, #007bff, #0056b3);
            -webkit-background-clip: text; -webkit-text-fill-color: transparent; background-clip: text;
        }
        .floating-elements { position: absolute; width: 100%; height: 100%; overflow: hidden; }
        .floating-element { position: absolute; opacity: 0.1; animation: float 6s ease-in-out infinite; }
        @keyframes float { 0%, 100% { transform: translateY(0) rotate(0deg); } 50% { transform: translateY(-20px) rotate(180deg); } }
        .cta-section { background: linear-gradient(135deg, #28a745 0%, #20c997 100%); color: white; padding: 80px 0; text-align: center; }
    </style>
</head>
<body>

    <!-- 로그인 상태 플래그 (한 번만 계산해서 곳곳에 사용) -->
    <c:set var="isLoggedIn" value="${not empty sessionScope.username}" />

    <!-- 상단 네비게이션: 로그인/로그아웃 자동 전환 -->
    <nav class="navbar navbar-expand-lg ${isLoggedIn ? 'navbar-dark bg-primary' : 'navbar-light bg-light'}">
      <div class="container">
        <a class="navbar-brand" href="${pageContext.request.contextPath}/">
          <i class="fas fa-heartbeat me-2"></i>MediFlow
        </a>

        <div class="ms-auto d-flex align-items-center gap-3">
          <c:choose>
            <c:when test="${isLoggedIn}">
              <span class="navbar-text">
                <i class="fas fa-user me-1"></i>${sessionScope.username}님
                <c:if test="${not empty sessionScope.userRole}">
                  <small class="ms-2 badge bg-warning text-dark">${sessionScope.userRole}</small>
                </c:if>
              </span>

              <a class="btn btn-outline-light" href="${pageContext.request.contextPath}/dashboard">
                <i class="fas fa-tachometer-alt me-1"></i>대시보드
              </a>

              <!-- GET 로그아웃 (LoginServlet?action=logout과 호환) -->
              <a class="btn btn-light" href="${pageContext.request.contextPath}/login?action=logout">
                <i class="fas fa-sign-out-alt me-1"></i>로그아웃
              </a>
              <%-- 보안상 POST 로그아웃으로 바꿀 경우:
              <form method="post" action="${pageContext.request.contextPath}/auth/logout" class="d-inline">
                <button class="btn btn-light" type="submit">
                  <i class="fas fa-sign-out-alt me-1"></i>로그아웃
                </button>
              </form>
              --%>
            </c:when>

            <c:otherwise>
              <a class="btn btn-primary" href="${pageContext.request.contextPath}/login?action=form">
                <i class="fas fa-sign-in-alt me-1"></i>로그인
              </a>
            </c:otherwise>
          </c:choose>
        </div>
      </div>
    </nav>

    <!-- Hero Section -->
    <section class="hero-section">
        <div class="floating-elements">
            <i class="fas fa-heartbeat floating-element" style="top: 10%; left: 10%; font-size: 3rem;"></i>
            <i class="fas fa-user-md floating-element" style="top: 20%; right: 15%; font-size: 2rem; animation-delay: -2s;"></i>
            <i class="fas fa-hospital floating-element" style="bottom: 20%; left: 20%; font-size: 2.5rem; animation-delay: -4s;"></i>
            <i class="fas fa-stethoscope floating-element" style="bottom: 30%; right: 10%; font-size: 2rem; animation-delay: -1s;"></i>
        </div>
        
        <div class="container hero-content">
            <div class="row justify-content-center">
                <div class="col-lg-8 text-center">
                    <div class="mb-4" data-aos="fade-up">
                        <i class="fas fa-heartbeat" style="font-size: 6rem; margin-bottom: 30px; animation: pulse 2s infinite;"></i>
                    </div>
                    
                    <h1 class="display-2 fw-bold mb-4" data-aos="fade-up" data-aos-delay="200">
                        Medi<span style="color: #ffc107;">Flow</span>
                    </h1>
                    
                    <p class="lead mb-4" data-aos="fade-up" data-aos-delay="400">
                        <strong>의료 업무 흐름 관리 시스템</strong>
                    </p>
                    
                    <p class="mb-5" data-aos="fade-up" data-aos-delay="600">
                        효율적인 물자관리와 인적자원관리를 통해<br>
                        의료진의 업무 효율성을 극대화하는 차세대 통합 ERP 시스템입니다.<br>
                        <small class="text-light">
                            <i class="fas fa-code me-1"></i>
                            OpenJDK 21 + Tomcat 10.1 + Jakarta EE 9 기반
                        </small>
                    </p>
                    
                    <!-- Hero 버튼: 로그인/로그아웃 전환 -->
                    <div class="d-flex justify-content-center gap-3 flex-wrap" data-aos="fade-up" data-aos-delay="800">
                        <c:choose>
                            <c:when test="${isLoggedIn}">
                                <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-light btn-lg">
                                    <i class="fas fa-tachometer-alt me-2"></i>대시보드로 이동
                                </a>
                                <a href="${pageContext.request.contextPath}/login?action=logout" class="btn btn-outline-light btn-lg">
                                    <i class="fas fa-sign-out-alt me-2"></i>로그아웃
                                </a>
                            </c:when>
                            <c:otherwise>
                                <a href="${pageContext.request.contextPath}/login?action=form" class="btn btn-light btn-lg">
                                    <i class="fas fa-sign-in-alt me-2"></i>시스템 로그인
                                </a>
                                <a href="${pageContext.request.contextPath}/test" class="btn btn-outline-light btn-lg">
                                    <i class="fas fa-cog me-2"></i>시스템 테스트
                                </a>
                            </c:otherwise>
                        </c:choose>
                        <a href="#features" class="btn btn-outline-light btn-lg">
                            <i class="fas fa-info-circle me-2"></i>기능 소개
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- 메시지 표시 -->
    <c:if test="${not empty param.message}">
        <div class="container mt-3">
            <div class="alert alert-info alert-dismissible fade show" role="alert">
                <i class="fas fa-info-circle me-2"></i>
                ${param.message}
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </div>
    </c:if>

    <c:if test="${not empty param.error}">
        <div class="container mt-3">
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                <i class="fas fa-exclamation-triangle me-2"></i>
                ${param.error}
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </div>
    </c:if>

    <!-- 빠른 접근 (로그인 사용자만) -->
    <c:if test="${isLoggedIn}">
        <section class="py-4 bg-primary">
            <div class="container">
                <div class="row text-center">
                    <div class="col-12">
                        <h5 class="text-white mb-3">
                            <i class="fas fa-rocket me-2"></i>빠른 접근
                        </h5>
                        <div class="d-flex justify-content-center gap-2 flex-wrap">
                            <a href="${pageContext.request.contextPath}/item?action=list" class="btn btn-light btn-sm">
                                <i class="fas fa-boxes me-1"></i>물품목록
                            </a>
                            <a href="${pageContext.request.contextPath}/inventory?action=list" class="btn btn-light btn-sm">
                                <i class="fas fa-warehouse me-1"></i>재고현황
                            </a>
                            <a href="${pageContext.request.contextPath}/order?action=list" class="btn btn-light btn-sm">
                                <i class="fas fa-shopping-cart me-1"></i>주문현황
                            </a>
                            <c:if test="${sessionScope.userRole == 'ADMIN' || sessionScope.userRole == 'MANAGER'}">
                                <a href="${pageContext.request.contextPath}/employee?action=list" class="btn btn-light btn-sm">
                                    <i class="fas fa-users me-1"></i>직원관리
                                </a>
                            </c:if>
                        </div>
                    </div>
                </div>
            </div>
        </section>
    </c:if>

    <!-- 시스템 상태 영역(footer에 표시) -->
    <div class="col-md-6 text-md-end">
        <div class="mb-2">
            <small id="system-status" class="text-muted">
                <i class="fas fa-spinner fa-spin me-1"></i>상태 확인중...
            </small>
        </div>
    </div>

    <!-- DEV 모드 디버그 박스 -->
    <c:if test="${pageContext.request.serverName == 'localhost'}">
        <div class="position-fixed bottom-0 end-0 p-3" style="z-index: 1050;">
            <div class="bg-dark text-white p-2 rounded small">
                <strong>🔧 DEV MODE</strong><br>
                Session: ${sessionScope.username}<br>
                Role: ${sessionScope.userRole}<br>
                Context: ${pageContext.request.contextPath}
            </div>
        </div>
    </c:if>

    <!-- Stats Section -->
    <section class="stats-section">
        <div class="container">
            <div class="row g-4">
                <div class="col-lg-3 col-md-6">
                    <div class="stat-card">
                        <i class="fas fa-hospital text-primary mb-3" style="font-size: 3rem;"></i>
                        <div class="stat-number">100+</div>
                        <p class="text-muted mb-0">지원 병원</p>
                    </div>
                </div>
                <div class="col-lg-3 col-md-6">
                    <div class="stat-card">
                        <i class="fas fa-users text-success mb-3" style="font-size: 3rem;"></i>
                        <div class="stat-number">5,000+</div>
                        <p class="text-muted mb-0">사용자</p>
                    </div>
                </div>
                <div class="col-lg-3 col-md-6">
                    <div class="stat-card">
                        <i class="fas fa-boxes text-warning mb-3" style="font-size: 3rem;"></i>
                        <div class="stat-number">50,000+</div>
                        <p class="text-muted mb-0">관리 물품</p>
                    </div>
                </div>
                <div class="col-lg-3 col-md-6">
                    <div class="stat-card">
                        <i class="fas fa-chart-line text-info mb-3" style="font-size: 3rem;"></i>
                        <div class="stat-number">99.9%</div>
                        <p class="text-muted mb-0">가동률</p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Features Section -->
    <section id="features" class="py-5 bg-light">
        <div class="container">
            <div class="row text-center mb-5">
                <div class="col-lg-8 mx-auto">
                    <h2 class="display-5 fw-bold mb-3">핵심 기능</h2>
                    <p class="lead text-muted">MediFlow가 제공하는 강력하고 직관적인 기능들</p>
                </div>
            </div>
            
            <div class="row g-4">
                <div class="col-lg-3 col-md-6">
                    <div class="card feature-card h-100 text-center p-4">
                        <div class="card-body">
                            <i class="fas fa-boxes feature-icon"></i>
                            <h5 class="card-title fw-bold">스마트 물품관리</h5>
                            <p class="card-text text-muted">
                                AI 기반 재고 예측과<br>
                                실시간 물품 추적으로<br>
                                효율적인 의료용품 관리
                            </p>
                            <div class="mt-auto">
                                <small class="text-primary">
                                    <i class="fas fa-check me-1"></i>재고 자동 알림
                                </small>
                            </div>
                        </div>
                    </div>
                </div>
                
                <div class="col-lg-3 col-md-6">
                    <div class="card feature-card h-100 text-center p-4">
                        <div class="card-body">
                            <i class="fas fa-shopping-cart feature-icon"></i>
                            <h5 class="card-title fw-bold">원클릭 주문시스템</h5>
                            <p class="card-text text-muted">
                                간편한 주문 프로세스와<br>
                                자동 승인 워크플로우로<br>
                                구매 업무 완전 자동화
                            </p>
                            <div class="mt-auto">
                                <small class="text-success">
                                    <i class="fas fa-check me-1"></i>모바일 지원
                                </small>
                            </div>
                        </div>
                    </div>
                </div>
                
                <div class="col-lg-3 col-md-6">
                    <div class="card feature-card h-100 text-center p-4">
                        <div class="card-body">
                            <i class="fas fa-users feature-icon"></i>
                            <h5 class="card-title fw-bold">통합 인사시스템</h5>
                            <p class="card-text text-muted">
                                직원 정보부터 급여까지<br>
                                모든 인사 업무를<br>
                                하나의 플랫폼에서 관리
                            </p>
                            <div class="mt-auto">
                                <small class="text-warning">
                                    <i class="fas fa-check me-1"></i>클라우드 동기화
                                </small>
                            </div>
                        </div>
                    </div>
                </div>
                
                <div class="col-lg-3 col-md-6">
                    <div class="card feature-card h-100 text-center p-4">
                        <div class="card-body">
                            <i class="fas fa-chart-line feature-icon"></i>
                            <h5 class="card-title fw-bold">실시간 대시보드</h5>
                            <p class="card-text text-muted">
                                직관적인 데이터 시각화와<br>
                                실시간 현황 모니터링으로<br>
                                신속한 의사결정 지원
                            </p>
                            <div class="mt-auto">
                                <small class="text-info">
                                    <i class="fas fa-check me-1"></i>실시간 업데이트
                                </small>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- System Info Section -->
    <section class="system-info">
        <div class="container">
            <div class="row text-center mb-5">
                <div class="col-lg-8 mx-auto">
                    <h3 class="fw-bold mb-3">
                        <i class="fas fa-rocket me-2"></i>최신 기술 스택
                    </h3>
                    <p class="text-muted">안정성과 확장성을 보장하는 엔터프라이즈급 기술로 구축</p>
                </div>
            </div>
            
            <div class="row justify-content-center">
                <div class="col-lg-10">
                    <div class="text-center">
                        <div class="tech-badge">
                            <i class="fab fa-java me-2 text-warning"></i>
                            <strong>OpenJDK 21</strong>
                            <br><small class="text-muted">최신 LTS 버전</small>
                        </div>
                        <div class="tech-badge">
                            <i class="fas fa-server me-2 text-danger"></i>
                            <strong>Apache Tomcat 10.1</strong>
                            <br><small class="text-muted">Jakarta EE 9</small>
                        </div>
                        <div class="tech-badge">
                            <i class="fas fa-database me-2 text-primary"></i>
                            <strong>Oracle Database</strong>
                            <br><small class="text-muted">엔터프라이즈 DB</small>
                        </div>
                        <div class="tech-badge">
                            <i class="fab fa-bootstrap me-2 text-info"></i>
                            <strong>Bootstrap 5.3</strong>
                            <br><small class="text-muted">반응형 UI</small>
                        </div>
                        <div class="tech-badge">
                            <i class="fab fa-js-square me-2 text-warning"></i>
                            <strong>JavaScript ES2023</strong>
                            <br><small class="text-muted">모던 JS</small>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- CTA Section -->
    <section class="cta-section">
        <div class="container">
            <div class="row justify-content-center">
                <div class="col-lg-8 text-center">
                    <h2 class="display-4 fw-bold mb-4">
                        <i class="fas fa-rocket me-3"></i>지금 시작하세요!
                    </h2>
                    <p class="lead mb-5">
                        MediFlow와 함께 병원 업무의 디지털 혁신을 경험해보세요.
                    </p>
                    
                    <c:choose>
                        <c:when test="${isLoggedIn}">
                            <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-light btn-lg me-3">
                                <i class="fas fa-tachometer-alt me-2"></i>대시보드로 이동
                            </a>
                            <a href="${pageContext.request.contextPath}/login?action=logout" class="btn btn-outline-light btn-lg">
                                <i class="fas fa-sign-out-alt me-2"></i>로그아웃
                            </a>
                        </c:when>
                        <c:otherwise>
                            <a href="${pageContext.request.contextPath}/login?action=form" class="btn btn-light btn-lg me-3">
                                <i class="fas fa-sign-in-alt me-2"></i>무료로 시작하기
                            </a>
                        </c:otherwise>
                    </c:choose>
                    
                    <a href="${pageContext.request.contextPath}/test" class="btn btn-outline-light btn-lg">
                        <i class="fas fa-cog me-2"></i>시스템 테스트
                    </a>
                </div>
            </div>
        </div>
    </section>

    <!-- Footer -->
    <footer class="bg-dark text-light py-5">
        <div class="container">
            <div class="row align-items-center">
                <div class="col-md-6">
                    <h4>
                        <i class="fas fa-heartbeat me-2 text-danger"></i>MediFlow
                    </h4>
                    <p class="mb-2 text-light-emphasis">의료 업무 흐름 관리 시스템</p>
                    <p class="mb-0 text-muted">
                        <small>
                            <i class="fas fa-shield-alt me-1"></i>
                            보안 인증 완료 | 
                            <i class="fas fa-award me-1"></i>
                            ISO 27001 준수
                        </small>
                    </p>
                </div>
                <div class="col-md-6 text-md-end">
                    <div class="mb-3">
                        <a href="${pageContext.request.contextPath}/test" class="btn btn-outline-light btn-sm me-2">
                            <i class="fas fa-cog me-1"></i>시스템 테스트
                        </a>
                        <a href="#" class="btn btn-outline-light btn-sm">
                            <i class="fas fa-question-circle me-1"></i>도움말
                        </a>
                    </div>
                    <small class="text-muted">
                        <i class="fas fa-code me-1"></i>
                        Powered by OpenJDK 21 + Tomcat 10.1 + Jakarta EE 9<br>
                        &copy; 2025 MediFlow Project. All rights reserved.
                    </small>
                    <div>
                        <small class="footer-time text-muted"></small>
                    </div>
                </div>
            </div>
        </div>
    </footer>

    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    
    <!-- AOS Animation -->
    <link href="https://unpkg.com/aos@2.3.1/dist/aos.css" rel="stylesheet">
    <script src="https://unpkg.com/aos@2.3.1/dist/aos.js"></script>
    
    <script>
        // 시스템 상태 체크
        async function checkSystemStatus() {
            try {
                const response = await fetch('${pageContext.request.contextPath}/system/status');
                const data = await response.json();
                const statusElement = document.querySelector('#system-status');
                if (statusElement) {
                    if (data.status === 'OK') {
                        statusElement.innerHTML = `
                            <i class="fas fa-check-circle text-success me-1"></i>
                            시스템 정상 운영중
                        `;
                    } else {
                        statusElement.innerHTML = `
                            <i class="fas fa-exclamation-triangle text-warning me-1"></i>
                            시스템 점검중
                        `;
                    }
                }
            } catch (error) {
                console.log('시스템 상태 확인 실패:', error);
            }
        }

        // AOS 초기화
        AOS.init({ duration: 1000, once: true });

        // 부드러운 스크롤
        document.querySelectorAll('a[href^="#"]').forEach(anchor => {
            anchor.addEventListener('click', function (e) {
                e.preventDefault();
                const target = document.querySelector(this.getAttribute('href'));
                if (target) target.scrollIntoView({ behavior: 'smooth', block: 'start' });
            });
        });

        // 동적 통계 애니메이션
        function animateNumbers() {
            const numbers = document.querySelectorAll('.stat-number');
            numbers.forEach(num => {
                const finalText = num.textContent;
                const finalDigits = parseInt(finalText.replace(/[^0-9]/g, ''), 10);
                if (isNaN(finalDigits)) return; // %, + 등 텍스트가 섞인 카드 방지
                let currentNumber = 0;
                const increment = Math.ceil(finalDigits / 50);
                const timer = setInterval(() => {
                    currentNumber += increment;
                    if (currentNumber >= finalDigits) {
                        num.textContent = finalText; // 원래 표기 복원(+, % 포함)
                        clearInterval(timer);
                    } else {
                        num.textContent = currentNumber.toLocaleString();
                    }
                }, 50);
            });
        }

        // Intersection Observer로 통계 애니메이션 트리거
        const observer = new IntersectionObserver((entries) => {
            entries.forEach(entry => {
                if (entry.isIntersecting) {
                    animateNumbers();
                    observer.unobserve(entry.target);
                }
            });
        });
        const statsSection = document.querySelector('.stats-section');
        if (statsSection) observer.observe(statsSection);

        // 실시간 시계 (footer)
        function updateTime() {
            const now = new Date();
            const timeString = now.toLocaleTimeString('ko-KR');
            const footerTime = document.querySelector('.footer-time');
            if (footerTime) footerTime.textContent = timeString;
        }
        setInterval(updateTime, 1000);

        // 페이지 로드시
        document.addEventListener('DOMContentLoaded', function() {
            console.log('🚀 MediFlow 시스템이 로드되었습니다!');
            console.log('📊 시스템 정보: OpenJDK 21 + Tomcat 10.1 + Jakarta EE 9');
            checkSystemStatus();
            setInterval(checkSystemStatus, 30000);
        });
    </script>
</body>
</html>
