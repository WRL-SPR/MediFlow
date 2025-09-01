<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${param.pageTitle != null ? param.pageTitle : 'MediFlow'} | MediFlow</title>
    
    <!-- Google Fonts - Inter -->
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <!-- MediFlow 통합 디자인 시스템 -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/design-system.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/components.css">
    
    <!-- 페이지별 추가 CSS -->
    <c:if test="${param.additionalCSS != null}">
        <link rel="stylesheet" href="${pageContext.request.contextPath}${param.additionalCSS}">
    </c:if>
    
    <!-- 페이지별 추가 JavaScript -->
    <c:if test="${param.additionalJS != null}">
        <script src="${pageContext.request.contextPath}${param.additionalJS}" defer></script>
    </c:if>
</head>
<body>
    <!-- 네비게이션 포함 -->
    <jsp:include page="navigation.jsp" />
    
    <!-- 메인 콘텐츠 -->
    <main class="main-content">
        <!-- 페이지 헤더 -->
        <c:if test="${param.showHeader != 'false'}">
        <div class="page-header">
            <div class="page-title">
                <h1>${param.pageTitle != null ? param.pageTitle : '페이지'}</h1>
                <c:if test="${param.pageSubtitle != null}">
                    <p class="page-subtitle">${param.pageSubtitle}</p>
                </c:if>
            </div>
            <div class="page-actions">
                <c:if test="${param.showBackButton != 'false'}">
                    <button class="btn btn-outline" onclick="history.back()">
                        <i class="fas fa-arrow-left"></i>
                        뒤로가기
                    </button>
                </c:if>
                <c:if test="${param.pageActions != null}">
                    ${param.pageActions}
                </c:if>
            </div>
        </div>
        </c:if>
        
        <!-- 페이지 콘텐츠 -->
        <div class="page-content">
            <jsp:doBody/>
        </div>
    </main>

    <!-- 페이지별 추가 스타일 -->
    <c:if test="${param.additionalStyles != null}">
        <style>
            ${param.additionalStyles}
        </style>
    </c:if>

    <!-- 페이지별 추가 스크립트 -->
    <c:if test="${param.additionalScripts != null}">
        <script>
            ${param.additionalScripts}
        </script>
    </c:if>

    <!-- 공통 스타일 -->
    <style>
    /* 페이지 헤더 */
    .page-header {
        display: flex;
        align-items: center;
        justify-content: space-between;
        margin-bottom: var(--spacing-8);
        padding-bottom: var(--spacing-6);
        border-bottom: 1px solid var(--border-color-light);
    }

    .page-title h1 {
        margin: 0 0 var(--spacing-2) 0;
        color: var(--text-primary);
    }

    .page-subtitle {
        margin: 0;
        color: var(--text-tertiary);
        font-size: var(--font-size-lg);
    }

    .page-actions {
        display: flex;
        gap: var(--spacing-3);
        align-items: center;
    }

    /* 페이지 콘텐츠 */
    .page-content {
        min-height: calc(100vh - 200px);
    }

    /* 반응형 */
    @media (max-width: 768px) {
        .page-header {
            flex-direction: column;
            align-items: flex-start;
            gap: var(--spacing-4);
        }
        
        .page-actions {
            width: 100%;
            justify-content: flex-end;
        }
    }
    </style>
</body>
</html>
