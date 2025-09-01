<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="com.mediflow.util.SessionUtil" %>
<%@ page import="com.mediflow.model.User" %>
<%
    // 로그인 상태 확인 (홈 페이지는 모든 사용자가 접근 가능)
    User loggedInUser = SessionUtil.getCurrentUser(request);
%>

<%@ include file="jsp/common/header.jsp" %>

<style>
    /* ERP 시스템에 최적화된 홈페이지 스타일 */
    .main-container { 
        background: rgba(255, 255, 255, 0.95); 
        backdrop-filter: blur(10px);
        border-radius: 18px; 
        box-shadow: 0 15px 35px rgba(0,0,0,0.12); 
        padding: 3rem;
        margin-top: 3rem;
        border: 1px solid rgba(255, 255, 255, 0.2);
        max-width: 1100px;
        margin-left: auto;
        margin-right: auto;
    }
    .brand-title { 
        color: var(--primary-600); 
        font-size: var(--font-size-5xl); 
        font-weight: var(--font-weight-bold); 
        margin-bottom: var(--spacing-4);
        text-shadow: var(--shadow-sm);
    }
    .brand-subtitle { 
        color: var(--text-secondary); 
        font-size: var(--font-size-lg); 
        margin-bottom: var(--spacing-8); 
        font-weight: var(--font-weight-normal);
    }
    .action-btn { 
        padding: 14px 32px; 
        margin: 0 10px; 
        border-radius: 25px; 
        font-weight: 600;
        text-decoration: none;
        font-size: 1.1rem;
        transition: all 0.3s ease;
        box-shadow: 0 4px 15px rgba(0,0,0,0.1);
        min-width: 150px;
        display: inline-block;
        text-align: center;
    }
    .login-btn { 
        background: linear-gradient(135deg, #4f46e5 0%, #7c3aed 100%); 
        color: white; 
        border: none;
    }
    .login-btn:hover { 
        background: linear-gradient(135deg, #4338ca 0%, #6d28d9 100%); 
        color: white; 
        transform: translateY(-2px);
        box-shadow: 0 8px 25px rgba(0,0,0,0.2);
    }
    .signup-btn { 
        background: transparent; 
        color: #4f46e5; 
        border: 2px solid #4f46e5; 
    }
    .signup-btn:hover { 
        background: #4f46e5; 
        color: white; 
        transform: translateY(-2px);
        box-shadow: 0 8px 25px rgba(0,0,0,0.2);
    }
    .info-card { 
        background: linear-gradient(135deg, #f8fafc 0%, #f1f5f9 100%); 
        border-radius: 16px; 
        padding: 2.5rem; 
        margin-top: 2.5rem; 
        border: 1px solid rgba(226, 232, 240, 0.8);
        box-shadow: 0 10px 30px rgba(0,0,0,0.06);
    }
    .feature-item {
        text-align: center;
        padding: 1.5rem;
        background: rgba(255, 255, 255, 0.7);
        border-radius: 14px;
        margin: 0.5rem;
        transition: all 0.3s ease;
        min-height: 120px;
        display: flex;
        flex-direction: column;
        justify-content: center;
    }
    .feature-item:hover {
        background: rgba(255, 255, 255, 0.9);
        transform: translateY(-4px);
        box-shadow: 0 10px 25px rgba(0,0,0,0.12);
    }
    .feature-item i {
        color: #4f46e5;
        margin-bottom: 1rem;
        font-size: 2.2rem;
    }
    .feature-item h6 {
        color: #374151;
        font-weight: 600;
        margin-bottom: 0.8rem;
        font-size: 1.1rem;
    }
    .feature-item p {
        color: #6b7280;
        font-size: 0.95rem;
        margin: 0;
        line-height: 1.4;
    }
    
    /* ERP 시스템에 최적화된 반응형 디자인 - 1280x1024 & 16:9 최적화 */
    @media (max-width: 1280px) {
        .main-container {
            padding: 2.5rem;
            margin-top: 2.5rem;
            max-width: 1050px;
        }
        
        .brand-title {
            font-size: 2.5rem;
        }
        
        .action-btn {
            padding: 12px 28px;
            font-size: 1rem;
            min-width: 130px;
        }
        
        .feature-item {
            padding: 1.3rem;
            min-height: 110px;
        }
        
        .feature-item i {
            font-size: 2rem;
        }
    }
    
    @media (max-width: 1200px) {
        .main-container {
            padding: 2.2rem;
            margin-top: 2.2rem;
            max-width: 1000px;
        }
        
        .brand-title {
            font-size: 2.2rem;
        }
        
        .action-btn {
            padding: 11px 25px;
            font-size: 0.95rem;
            min-width: 120px;
        }
    }
    
    @media (max-width: 992px) {
        .main-container {
            padding: 2rem;
            margin-top: 2rem;
            max-width: 900px;
        }
        
        .brand-title {
            font-size: 2rem;
        }
        
        .brand-subtitle {
            font-size: 1.1rem;
        }
        
        .action-btn {
            padding: 10px 22px;
            font-size: 0.9rem;
            min-width: 110px;
            margin: 0 6px;
        }
        
        .feature-item {
            padding: 1.2rem;
            min-height: 100px;
        }
        
        .feature-item i {
            font-size: 1.8rem;
        }
    }
    
    @media (max-width: 768px) {
        .main-container {
            padding: 1.5rem;
            margin-top: 1.5rem;
            border-radius: 14px;
            max-width: 700px;
        }
        
        .brand-title {
            font-size: 1.6rem;
        }
        
        .brand-subtitle {
            font-size: 1rem;
        }
        
        .action-btn {
            display: block;
            margin: 0.8rem auto;
            max-width: 180px;
        }
        
        .feature-item {
            margin: 0.4rem 0;
            min-height: 90px;
        }
    }
</style>

<div class="container-fluid">
    <div class="row justify-content-center">
        <div class="col-lg-8 col-md-10">
            <div class="main-container text-center">
                <h1 class="brand-title">
                    <i class="fas fa-heartbeat me-3"></i>MediFlow
                </h1>
                <p class="brand-subtitle">
                    의료 업무 흐름을 효율적으로 관리하는 현대적인 시스템
                </p>
                
                <div class="action-buttons">
                    <% if (loggedInUser != null) { %>
                        <a href="${pageContext.request.contextPath}/dashboard" class="btn action-btn login-btn">
                            <i class="fas fa-tachometer-alt me-2"></i>대시보드로 이동
                        </a>
                        <p class="mt-3 text-muted">
                            <i class="fas fa-user me-2"></i>
                            <strong>${sessionScope.username}</strong>님으로 로그인되어 있습니다.
                        </p>
                    <% } else { %>
                        <a href="${pageContext.request.contextPath}/login" class="btn action-btn login-btn">
                            <i class="fas fa-sign-in-alt me-2"></i>로그인
                        </a>
                        <a href="${pageContext.request.contextPath}/signup" class="btn action-btn signup-btn">
                            <i class="fas fa-user-plus me-2"></i>회원가입
                        </a>
                        <p class="mt-3 text-muted">
                            <i class="fas fa-info-circle me-2"></i>
                            서비스를 이용하려면 로그인이 필요합니다.
                        </p>
                    <% } %>
                </div>
                
                <div class="info-card">
                    <h4 class="mb-4">
                        <i class="fas fa-star text-warning me-2"></i>주요 기능
                    </h4>
                    <div class="row">
                        <div class="col-md-4 mb-3">
                            <div class="feature-item">
                                <i class="fas fa-boxes fa-2x text-primary mb-3"></i>
                                <h6>재고 관리</h6>
                                <p class="text-muted">의료 물품의 효율적인 재고 관리</p>
                            </div>
                        </div>
                        <div class="col-md-4 mb-3">
                            <div class="feature-item">
                                <i class="fas fa-shopping-cart fa-2x text-success mb-3"></i>
                                <h6>주문 관리</h6>
                                <p class="text-muted">체계적인 주문 및 공급 관리</p>
                            </div>
                        </div>
                        <div class="col-md-4 mb-3">
                            <div class="feature-item">
                                <i class="fas fa-users fa-2x text-info mb-3"></i>
                                <h6>직원 관리</h6>
                                <p class="text-muted">인사 및 급여 관리 시스템</p>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<%@ include file="jsp/common/footer.jsp" %>
