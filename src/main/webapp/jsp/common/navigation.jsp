<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<!-- 사이드바 네비게이션 -->
<nav class="sidebar-nav" id="sidebarNav">
    <!-- 헤더 -->
    <div class="sidebar-header">
        <div class="logo">
            <i class="fas fa-heartbeat"></i>
            <span>MediFlow</span>
        </div>
        <button class="sidebar-toggle" id="sidebarToggle">
            <i class="fas fa-bars"></i>
        </button>
    </div>

    <!-- 사용자 정보 -->
    <div class="sidebar-user">
        <div class="user-avatar">
            <i class="fas fa-user"></i>
        </div>
        <div class="user-info">
            <div class="user-name">${sessionScope.userName}</div>
            <div class="user-role">${sessionScope.userRole}</div>
        </div>
    </div>

    <!-- 네비게이션 메뉴 -->
    <div class="sidebar-menu">
        <ul class="nav-menu">
            <!-- 대시보드 -->
            <li class="nav-item">
                <a href="${pageContext.request.contextPath}/dashboard" class="nav-link ${fn:contains(pageContext.request.requestURI, 'dashboard') ? 'active' : ''}">
                    <i class="fas fa-tachometer-alt"></i>
                    <span class="nav-text">대시보드</span>
                </a>
            </li>

            <!-- 물품관리 (재고관리) -->
            <li class="nav-item has-submenu">
                <a href="#" class="nav-link ${fn:contains(pageContext.request.requestURI, 'inventory') || fn:contains(pageContext.request.requestURI, 'supplier') ? 'active' : ''}">
                    <i class="fas fa-boxes"></i>
                    <span class="nav-text">물품관리</span>
                    <i class="fas fa-chevron-down submenu-arrow"></i>
                </a>
                <ul class="submenu">
                    <li><a href="${pageContext.request.contextPath}/inventory" class="submenu-link">
                        <i class="fas fa-home"></i>재고관리 메인
                    </a></li>
                    <li><a href="${pageContext.request.contextPath}/inventory?action=list" class="submenu-link">
                        <i class="fas fa-list"></i>물품 목록
                    </a></li>
                    <li><a href="${pageContext.request.contextPath}/inventory?action=low" class="submenu-link">
                        <i class="fas fa-exclamation-triangle"></i>재고 부족
                    </a></li>
                    <li><a href="${pageContext.request.contextPath}/inventory?action=add" class="submenu-link">
                        <i class="fas fa-plus"></i>새 물품 등록
                    </a></li>
                    <li><a href="${pageContext.request.contextPath}/supplier?action=list" class="submenu-link">
                        <i class="fas fa-building"></i>공급업체 관리
                    </a></li>
                </ul>
            </li>

            <!-- 주문관리 -->
            <li class="nav-item has-submenu">
                <a href="#" class="nav-link ${fn:contains(pageContext.request.requestURI, 'order') ? 'active' : ''}">
                    <i class="fas fa-shopping-cart"></i>
                    <span class="nav-text">주문관리</span>
                    <i class="fas fa-chevron-down submenu-arrow"></i>
                </a>
                <ul class="submenu">
                    <li><a href="${pageContext.request.contextPath}/order" class="submenu-link">
                        <i class="fas fa-home"></i>주문관리 메인
                    </a></li>
                    <li><a href="${pageContext.request.contextPath}/order?action=list" class="submenu-link">
                        <i class="fas fa-list"></i>주문 목록
                    </a></li>
                    <li><a href="${pageContext.request.contextPath}/order?action=pending" class="submenu-link">
                        <i class="fas fa-clock"></i>승인 대기
                    </a></li>
                    <li><a href="${pageContext.request.contextPath}/order?action=create" class="submenu-link">
                        <i class="fas fa-plus"></i>새 주문
                    </a></li>
                </ul>
            </li>

            <!-- 직원관리 (HR) -->
            <li class="nav-item has-submenu">
                <a href="#" class="nav-link ${fn:contains(pageContext.request.requestURI, 'hr') ? 'active' : ''}">
                    <i class="fas fa-users"></i>
                    <span class="nav-text">직원관리</span>
                    <i class="fas fa-chevron-down submenu-arrow"></i>
                </a>
                <ul class="submenu">
                    <li><a href="${pageContext.request.contextPath}/hr" class="submenu-link">
                        <i class="fas fa-home"></i>HR 메인
                    </a></li>
                    <li><a href="${pageContext.request.contextPath}/hr?action=list" class="submenu-link">
                        <i class="fas fa-list"></i>직원 목록
                    </a></li>
                    <li><a href="${pageContext.request.contextPath}/hr?action=add" class="submenu-link">
                        <i class="fas fa-user-plus"></i>직원 등록
                    </a></li>
                    <li><a href="${pageContext.request.contextPath}/hr?action=payroll" class="submenu-link">
                        <i class="fas fa-money-bill-wave"></i>급여 관리
                    </a></li>
                    <li><a href="${pageContext.request.contextPath}/jsp/hr/department-list.jsp" class="submenu-link">
                        <i class="fas fa-sitemap"></i>부서 관리
                    </a></li>
                    <li><a href="${pageContext.request.contextPath}/jsp/hr/position-list.jsp" class="submenu-link">
                        <i class="fas fa-id-badge"></i>직급 관리
                    </a></li>
                </ul>
            </li>

            <!-- 리포트 -->
            <li class="nav-item">
                <a href="${pageContext.request.contextPath}/reports" class="nav-link ${fn:contains(pageContext.request.requestURI, 'reports') ? 'active' : ''}">
                    <i class="fas fa-chart-bar"></i>
                    <span class="nav-text">리포트</span>
                </a>
            </li>

            <!-- 관리자 메뉴 -->
            <c:if test="${sessionScope.userRole == 'ADMIN'}">
            <li class="nav-item has-submenu">
                <a href="#" class="nav-link">
                    <i class="fas fa-cog"></i>
                    <span class="nav-text">관리자</span>
                    <i class="fas fa-chevron-down submenu-arrow"></i>
                </a>
                <ul class="submenu">
                    <li><a href="${pageContext.request.contextPath}/admin/users" class="submenu-link">
                        <i class="fas fa-users-cog"></i>사용자 관리
                    </a></li>
                    <li><a href="${pageContext.request.contextPath}/admin/settings" class="submenu-link">
                        <i class="fas fa-cogs"></i>시스템 설정
                    </a></li>
                    <li><a href="${pageContext.request.contextPath}/admin/logs" class="submenu-link">
                        <i class="fas fa-file-alt"></i>시스템 로그
                    </a></li>
                </ul>
            </li>
            </c:if>
        </ul>
    </div>

    <!-- 사이드바 푸터 -->
    <div class="sidebar-footer">
        <div class="footer-links">
            <a href="${pageContext.request.contextPath}/help" class="footer-link">
                <i class="fas fa-question-circle"></i>
                <span>도움말</span>
            </a>
            <a href="${pageContext.request.contextPath}/about" class="footer-link">
                <i class="fas fa-info-circle"></i>
                <span>정보</span>
            </a>
        </div>
        <div class="footer-version">
            <span>v2.0.0</span>
        </div>
    </div>
</nav>

<!-- 모바일 오버레이 -->
<div class="sidebar-overlay" id="sidebarOverlay"></div>

<!-- 모바일 상단 헤더 -->
<header class="top-header" id="topHeader">
    <div class="top-header-content">
        <button class="mobile-menu-toggle" id="mobileMenuToggle">
            <i class="fas fa-bars"></i>
        </button>
        <div class="mobile-logo">
            <i class="fas fa-heartbeat"></i>
            <span>MediFlow</span>
        </div>
        <div class="mobile-user">
            <i class="fas fa-user"></i>
        </div>
    </div>
</header>

<!-- 스타일 -->
<style>
/* 사이드바 네비게이션 */
.sidebar-nav {
    position: fixed;
    top: 0;
    left: 0;
    width: 280px;
    height: 100vh;
    background: var(--surface-primary);
    border-right: 1px solid var(--border-subtle);
    z-index: 1000;
    transition: transform 0.3s ease;
    overflow-y: auto;
    box-shadow: var(--shadow-lg);
}

.sidebar-nav.mobile-open {
    transform: translateX(0);
}

/* 사이드바 헤더 */
.sidebar-header {
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: var(--spacing-6);
    border-bottom: 1px solid var(--border-subtle);
    background: var(--surface-secondary);
}

.sidebar-header .logo {
    display: flex;
    align-items: center;
    gap: var(--spacing-3);
    font-size: var(--font-size-lg);
    font-weight: var(--font-weight-bold);
    color: var(--text-primary);
}

.sidebar-header .logo i {
    font-size: var(--font-size-xl);
    color: var(--primary-500);
}

.sidebar-toggle {
    display: none;
    background: none;
    border: none;
    color: var(--text-secondary);
    cursor: pointer;
    padding: var(--spacing-2);
    border-radius: var(--border-radius-sm);
    transition: all 0.2s ease;
}

.sidebar-toggle:hover {
    background: var(--surface-hover);
    color: var(--text-primary);
}

/* 사용자 정보 */
.sidebar-user {
    display: flex;
    align-items: center;
    gap: var(--spacing-4);
    padding: var(--spacing-6);
    border-bottom: 1px solid var(--border-subtle);
    background: var(--surface-secondary);
}

.user-avatar {
    width: 48px;
    height: 48px;
    border-radius: 50%;
    background: var(--primary-100);
    display: flex;
    align-items: center;
    justify-content: center;
    color: var(--primary-600);
    font-size: var(--font-size-lg);
}

.user-info {
    flex: 1;
}

.user-name {
    font-weight: var(--font-weight-semibold);
    color: var(--text-primary);
    margin-bottom: var(--spacing-1);
}

.user-role {
    font-size: var(--font-size-sm);
    color: var(--text-tertiary);
    text-transform: capitalize;
}

/* 네비게이션 메뉴 */
.sidebar-menu {
    flex: 1;
    padding: var(--spacing-4) 0;
}

.nav-menu {
    list-style: none;
    margin: 0;
    padding: 0;
}

.nav-item {
    margin: 0;
}

.nav-link {
    display: flex;
    align-items: center;
    gap: var(--spacing-3);
    padding: var(--spacing-4) var(--spacing-6);
    color: var(--text-secondary);
    text-decoration: none;
    transition: all 0.2s ease;
    border-radius: 0;
    position: relative;
}

.nav-link:hover {
    background: var(--surface-hover);
    color: var(--text-primary);
}

.nav-link.active {
    background: var(--primary-50);
    color: var(--primary-600);
    border-right: 3px solid var(--primary-500);
}

.nav-link.active::before {
    content: '';
    position: absolute;
    left: 0;
    top: 0;
    bottom: 0;
    width: 3px;
    background: var(--primary-500);
}

.nav-text {
    flex: 1;
    font-weight: var(--font-weight-medium);
}

.nav-link i {
    width: 20px;
    text-align: center;
}

/* 서브메뉴 */
.has-submenu .nav-link {
    justify-content: space-between;
}

.submenu-arrow {
    transition: transform 0.2s ease;
}

.has-submenu.active .submenu-arrow {
    transform: rotate(180deg);
}

.submenu {
    list-style: none;
    margin: 0;
    padding: 0;
    background: var(--surface-secondary);
    border-top: 1px solid var(--border-subtle);
    display: none;
}

.has-submenu.active .submenu {
    display: block;
}

.submenu-link {
    display: flex;
    align-items: center;
    gap: var(--spacing-3);
    padding: var(--spacing-3) var(--spacing-6) var(--spacing-3) var(--spacing-12);
    color: var(--text-tertiary);
    text-decoration: none;
    font-size: var(--font-size-sm);
    transition: all 0.2s ease;
}

.submenu-link:hover {
    background: var(--surface-hover);
    color: var(--text-primary);
}

.submenu-link i {
    width: 16px;
    text-align: center;
    font-size: var(--font-size-sm);
}

/* 사이드바 푸터 */
.sidebar-footer {
    padding: var(--spacing-6);
    border-top: 1px solid var(--border-subtle);
    background: var(--surface-secondary);
}

.footer-links {
    display: flex;
    gap: var(--spacing-4);
    margin-bottom: var(--spacing-4);
}

.footer-link {
    display: flex;
    align-items: center;
    gap: var(--spacing-2);
    color: var(--text-tertiary);
    text-decoration: none;
    font-size: var(--font-size-sm);
    transition: color 0.2s ease;
}

.footer-link:hover {
    color: var(--text-secondary);
}

.footer-version {
    text-align: center;
    font-size: var(--font-size-xs);
    color: var(--text-tertiary);
    padding: var(--spacing-2);
    background: var(--surface-tertiary);
    border-radius: var(--border-radius-sm);
}

/* 모바일 오버레이 */
.sidebar-overlay {
    position: fixed;
    top: 0;
    left: 0;
    width: 100%;
    height: 100%;
    background: rgba(0, 0, 0, 0.5);
    z-index: 999;
    opacity: 0;
    visibility: hidden;
    transition: all 0.3s ease;
}

.sidebar-overlay.active {
    opacity: 1;
    visibility: visible;
}

/* 모바일 상단 헤더 */
.top-header {
    display: none;
    position: fixed;
    top: 0;
    left: 0;
    right: 0;
    height: 60px;
    background: var(--surface-primary);
    border-bottom: 1px solid var(--border-subtle);
    z-index: 998;
    box-shadow: var(--shadow-sm);
}

.top-header-content {
    display: flex;
    align-items: center;
    justify-content: space-between;
    height: 100%;
    padding: 0 var(--spacing-4);
}

.mobile-menu-toggle {
    background: none;
    border: none;
    color: var(--text-secondary);
    cursor: pointer;
    padding: var(--spacing-2);
    border-radius: var(--border-radius-sm);
    transition: all 0.2s ease;
}

.mobile-menu-toggle:hover {
    background: var(--surface-hover);
    color: var(--text-primary);
}

.mobile-logo {
    display: flex;
    align-items: center;
    gap: var(--spacing-2);
    font-weight: var(--font-weight-bold);
    color: var(--text-primary);
}

.mobile-logo i {
    color: var(--primary-500);
}

.mobile-user {
    width: 40px;
    height: 40px;
    border-radius: 50%;
    background: var(--primary-100);
    display: flex;
    align-items: center;
    justify-content: center;
    color: var(--primary-600);
}

/* 반응형 */
@media (max-width: 1024px) {
    .sidebar-nav {
        transform: translateX(-100%);
    }
    
    .top-header {
        display: block;
    }
    
    .sidebar-toggle {
        display: block;
    }
}

/* 스크롤바 스타일 */
.sidebar-nav::-webkit-scrollbar {
    width: 6px;
}

.sidebar-nav::-webkit-scrollbar-track {
    background: var(--surface-tertiary);
}

.sidebar-nav::-webkit-scrollbar-thumb {
    background: var(--border-subtle);
    border-radius: 3px;
}

.sidebar-nav::-webkit-scrollbar-thumb:hover {
    background: var(--border-default);
}

/* 애니메이션 */
.nav-item {
    opacity: 0;
    transform: translateX(-20px);
    animation: slideInLeft 0.3s ease forwards;
}

.nav-item:nth-child(1) { animation-delay: 0.1s; }
.nav-item:nth-child(2) { animation-delay: 0.2s; }
.nav-item:nth-child(3) { animation-delay: 0.3s; }
.nav-item:nth-child(4) { animation-delay: 0.4s; }
.nav-item:nth-child(5) { animation-delay: 0.5s; }
.nav-item:nth-child(6) { animation-delay: 0.6s; }

@keyframes slideInLeft {
    to {
        opacity: 1;
        transform: translateX(0);
    }
}

/* 다크 모드 */
@media (prefers-color-scheme: dark) {
    .sidebar-nav {
        background: var(--surface-primary-dark);
        border-right-color: var(--border-subtle-dark);
    }
    
    .sidebar-header,
    .sidebar-user,
    .submenu,
    .sidebar-footer {
        background: var(--surface-secondary-dark);
        border-color: var(--border-subtle-dark);
    }
    
    .nav-link:hover {
        background: var(--surface-hover-dark);
    }
    
    .nav-link.active {
        background: var(--primary-900);
        color: var(--primary-200);
    }
}
</style>

<!-- 스크립트 -->
<script>
document.addEventListener('DOMContentLoaded', function() {
    const sidebarNav = document.getElementById('sidebarNav');
    const sidebarToggle = document.getElementById('sidebarToggle');
    const sidebarOverlay = document.getElementById('sidebarOverlay');
    const mobileMenuToggle = document.getElementById('mobileMenuToggle');
    const topHeader = document.getElementById('topHeader');
    
    // 서브메뉴 토글
    const submenuItems = document.querySelectorAll('.has-submenu');
    submenuItems.forEach(item => {
        const link = item.querySelector('.nav-link');
        link.addEventListener('click', function(e) {
            e.preventDefault();
            item.classList.toggle('active');
        });
    });
    
    // 모바일 메뉴 토글
    function toggleMobileMenu() {
        sidebarNav.classList.toggle('mobile-open');
        sidebarOverlay.classList.toggle('active');
        document.body.style.overflow = sidebarNav.classList.contains('mobile-open') ? 'hidden' : '';
    }
    
    if (sidebarToggle) {
        sidebarToggle.addEventListener('click', toggleMobileMenu);
    }
    
    if (mobileMenuToggle) {
        mobileMenuToggle.addEventListener('click', toggleMobileMenu);
    }
    
    // 오버레이 클릭 시 메뉴 닫기
    if (sidebarOverlay) {
        sidebarOverlay.addEventListener('click', toggleMobileMenu);
    }
    
    // 윈도우 리사이즈 시 모바일 메뉴 상태 조정
    window.addEventListener('resize', function() {
        if (window.innerWidth > 1024) {
            sidebarNav.classList.remove('mobile-open');
            sidebarOverlay.classList.remove('active');
            document.body.style.overflow = '';
        }
    });
    
    // ESC 키로 모바일 메뉴 닫기
    document.addEventListener('keydown', function(e) {
        if (e.key === 'Escape' && sidebarNav.classList.contains('mobile-open')) {
            toggleMobileMenu();
        }
    });
    
    // 현재 페이지에 따른 활성 메뉴 표시
    const currentPath = window.location.pathname;
    const navLinks = document.querySelectorAll('.nav-link');
    
    navLinks.forEach(link => {
        const href = link.getAttribute('href');
        if (href && href !== '#' && currentPath.includes(href.split('/').pop())) {
            link.classList.add('active');
            
            // 부모 서브메뉴가 있다면 열기
            const parentSubmenu = link.closest('.has-submenu');
            if (parentSubmenu) {
                parentSubmenu.classList.add('active');
            }
        }
    });
    
    // 스크롤 시 상단 헤더 숨기기/표시
    let lastScrollTop = 0;
    window.addEventListener('scroll', function() {
        const scrollTop = window.pageYOffset || document.documentElement.scrollTop;
        
        if (scrollTop > lastScrollTop && scrollTop > 60) {
            // 아래로 스크롤
            topHeader.style.transform = 'translateY(-100%)';
        } else {
            // 위로 스크롤
            topHeader.style.transform = 'translateY(0)';
        }
        
        lastScrollTop = scrollTop;
    });
});
</script>

