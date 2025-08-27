<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c"  uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>로그인 | MediFlow</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <!-- 공용 스타일 (팀장) -->
    <link rel="stylesheet" href="<c:url value='/css/common.css'/>">
    <!-- 팀원A 전용: 로그인/회원가입 UI 강화 -->
    <link rel="stylesheet" href="<c:url value='/css/auth.css'/>">
</head>
<body class="auth-page">
<jsp:include page="/jsp/common/header.jsp"/>

<div class="container">
    <div class="auth-wrap" role="main" aria-labelledby="loginHeading">
        <div class="card auth-card">
            <div class="card-header">
                <h1 id="loginHeading" class="auth-head">로그인</h1>
            </div>
            <div class="card-body max-480 center">

                <!-- ✅ 회원가입 후 성공 메시지 -->
                <c:if test="${not empty success}">
                    <div class="alert alert-success" role="alert">
                        <c:out value="${success}"/>
                    </div>
                </c:if>

                <!-- ✅ CSRF 토큰 미지급 안내 (직접 JSP 접근 방지) -->
                <c:if test="${empty CSRF_TOKEN}">
                    <div class="alert alert-error" role="alert">
                        보안 토큰이 없습니다.
                        <a href="<c:url value='/login'/>">여기를 눌러 로그인 페이지를 다시 여세요</a>.
                    </div>
                </c:if>

                <form class="auth-form" method="post" action="<c:url value='/login'/>" novalidate autocomplete="on">
                    <!-- CSRF -->
                    <input type="hidden" name="csrf" value="${requestScope.CSRF_TOKEN}"/>

                    <label for="username">아이디</label>
                    <input id="username"
                           type="text"
                           name="username"
                           required
                           autofocus
                           inputmode="email"
                           autocomplete="username"
                           placeholder="아이디를 입력하세요"
                           value="<c:out value='${username}'/>">

                    <label for="password">비밀번호</label>
                    <input id="password"
                           type="password"
                           name="password"
                           required
                           autocomplete="current-password"
                           placeholder="비밀번호를 입력하세요"
                           minlength="4" />

                    <div class="form-actions">
                        <button type="submit" class="btn btn-primary">로그인</button>
                        <a href="<c:url value='/'/>" class="btn btn-outline">메인으로</a>
                    </div>
                </form>

                <!-- 오류 메시지 -->
                <c:if test="${not empty error}">
                    <div class="alert alert-error mt-3" role="alert">
                        <c:out value="${error}"/>
                    </div>
                </c:if>

                <!-- 보조 링크 -->
                <div class="mt-3 auth-help">
                    <span class="badge badge-gray" aria-hidden="true">도움</span>
                    <div class="mt-1">
                        아직 계정이 없으신가요? <a href="<c:url value='/signup'/>">회원가입</a>
                        <span class="sep">·</span>
                        비밀번호를 잊으셨나요? <a href="<c:url value='/auth/help'/>">도움말</a>
                    </div>
                </div>

            </div>
        </div>
    </div>
</div>

<noscript>
    <div class="container">
        <div class="alert alert-warning mt-3" role="alert">
            원활한 사용을 위해 브라우저의 JavaScript를 활성화해 주세요.
        </div>
    </div>
</noscript>

<jsp:include page="/jsp/common/footer.jsp"/>
</body>
</html>
