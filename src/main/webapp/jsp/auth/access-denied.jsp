<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%
    // 접근 거부 응답 코드 명시 (서버/로그/캐시 정책에 유리)
    response.setStatus(403);
    // 안전을 위해 캐시 방지 (뒤로가기 노출 최소화)
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate"); // HTTP/1.1
    response.setHeader("Pragma", "no-cache"); // HTTP/1.0
    response.setDateHeader("Expires", 0);     // Proxies
%>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>접근 권한 없음 | MediFlow</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link rel="stylesheet" href="<c:url value='/css/common.css'/>">
</head>
<body>
<jsp:include page="/jsp/common/header.jsp"/>

<div class="container">
    <div class="auth-wrap">
        <div class="card">
            <div class="card-header">
                <h3>접근 권한 없음</h3>
            </div>
            <div class="card-body">
                <div class="alert alert-error">
                    요청하신 페이지에 접근할 권한이 없습니다. (HTTP 403)
                </div>

                <p class="mb-3">
                    아래 중 하나를 확인해 주세요.
                </p>
                <ul class="mb-3">
                    <li>로그인 여부를 확인하세요.</li>
                    <li>사용자 권한(역할 Role)이 필요한 메뉴인지 확인하세요.</li>
                    <li>문제가 계속되면 시스템 관리자에게 문의하세요.</li>
                </ul>

                <div class="form-actions">
                    <a class="btn btn-primary" href="<c:url value='/login'/>">로그인 페이지로 이동</a>
                    <a class="btn btn-outline" href="<c:url value='/'/>">메인으로</a>
                </div>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/jsp/common/footer.jsp"/>
</body>
</html>
