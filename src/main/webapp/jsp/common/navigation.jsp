<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="com.mediflow.util.SessionUtil" %>
<%@ page import="com.mediflow.model.User" %>
<%
    User currentUser = SessionUtil.getLoggedInUser(request);
    String contextPath = request.getContextPath();
%>
<nav class="navbar navbar-expand-lg navbar-dark" style="background: linear-gradient(135deg, #4f46e5 0%, #7c3aed 100%); box-shadow: 0 2px 10px rgba(0,0,0,0.1);">
    <div class="container-fluid">
        <a class="navbar-brand fw-bold" href="<%= contextPath %>/dashboard">
            <i class="fas fa-heartbeat me-2"></i>MediFlow
        </a>
        
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav" 
                aria-controls="navbarNav" aria-expanded="false" aria-label="Toggle navigation">
            <span class="navbar-toggler-icon"></span>
        </button>
        
        <div class="collapse navbar-collapse" id="navbarNav">
            <ul class="navbar-nav me-auto">
                <% if (currentUser != null) { %>
                    <li class="nav-item">
                        <a class="nav-link" href="<%= contextPath %>/dashboard">
                            <i class="fas fa-tachometer-alt me-1"></i>대시보드
                        </a>
                    </li>
                    <li class="nav-item dropdown">
                        <a class="nav-link dropdown-toggle" href="#" id="navbarDropdown" role="button" 
                           data-bs-toggle="dropdown" aria-expanded="false">
                            <i class="fas fa-cogs me-1"></i>물품관리
                        </a>
                        <ul class="dropdown-menu" aria-labelledby="navbarDropdown">
                            <li><a class="dropdown-item" href="<%= contextPath %>/inventory">
                                <i class="fas fa-boxes me-2"></i>재고관리
                            </a></li>
                            <li><a class="dropdown-item" href="<%= contextPath %>/order">
                                <i class="fas fa-shopping-cart me-2"></i>주문관리
                            </a></li>
                        </ul>
                    </li>
                    <li class="nav-item dropdown">
                        <a class="nav-link dropdown-toggle" href="#" id="hrDropdown" role="button" 
                           data-bs-toggle="dropdown" aria-expanded="false">
                            <i class="fas fa-users me-1"></i>인사관리
                        </a>
                        <ul class="dropdown-menu" aria-labelledby="hrDropdown">
                            <li><a class="dropdown-item" href="<%= contextPath %>/hr/employees">
                                <i class="fas fa-user-tie me-2"></i>직원관리
                            </a></li>
                            <li><a class="dropdown-item" href="<%= contextPath %>/hr/payroll">
                                <i class="fas fa-money-bill-wave me-2"></i>급여관리
                            </a></li>
                        </ul>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="<%= contextPath %>/reports">
                            <i class="fas fa-chart-bar me-1"></i>리포트
                        </a>
                    </li>
                <% } %>
            </ul>
            
            <!-- 우측 사용자 메뉴 -->
            <ul class="navbar-nav">
                <% if (currentUser != null) { %>
                    <li class="nav-item dropdown">
                        <a class="nav-link dropdown-toggle" href="#" id="userDropdown" role="button" 
                           data-bs-toggle="dropdown" aria-expanded="false">
                            <i class="fas fa-user-circle me-1"></i>
                            <%= currentUser.getDisplayName() %>님
                        </a>
                        <ul class="dropdown-menu dropdown-menu-end" aria-labelledby="userDropdown">
                            <li><h6 class="dropdown-header">계정 관리</h6></li>
                            <li><a class="dropdown-item" href="<%= contextPath %>/profile">
                                <i class="fas fa-user me-2"></i>내 프로필
                            </a></li>
                            <li><a class="dropdown-item" href="<%= contextPath %>/settings">
                                <i class="fas fa-cog me-2"></i>설정
                            </a></li>
                            <li><hr class="dropdown-divider"></li>
                            <li><a class="dropdown-item text-danger" href="<%= contextPath %>/logout">
                                <i class="fas fa-sign-out-alt me-2"></i>로그아웃
                            </a></li>
                        </ul>
                    </li>
                <% } else { %>
                    <li class="nav-item">
                        <a class="nav-link" href="<%= contextPath %>/login?action=form">
                            <i class="fas fa-sign-in-alt me-1"></i>로그인
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="<%= contextPath %>/signup">
                            <i class="fas fa-user-plus me-1"></i>회원가입
                        </a>
                    </li>
                <% } %>
            </ul>
        </div>
    </div>
</nav>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
