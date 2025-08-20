<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <title>회원가입 | MediFlow</title>
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <!-- 공용 -->
  <link rel="stylesheet" href="<c:url value='/css/common.css'/>">
  <!-- 팀원A 전용 -->
  <link rel="stylesheet" href="<c:url value='/css/auth.css'/>">
</head>
<body class="auth-page">
<jsp:include page="/jsp/common/header.jsp"/>

<div class="container">
  <div class="auth-wrap">
    <div class="card auth-card">
      <div class="card-header">
        <h3 class="auth-head">회원가입</h3>
      </div>

      <div class="card-body max-720">

        <!-- 메시지 -->
        <c:if test="${not empty success}">
          <div class="alert alert-success"><c:out value="${success}"/></div>
        </c:if>
        <c:if test="${not empty error}">
          <div class="alert alert-error"><c:out value="${error}"/></div>
        </c:if>

        <form class="auth-form" method="post" action="<c:url value='/signup'/>" novalidate>
          <input type="hidden" name="csrf" value="${requestScope.CSRF_TOKEN}"/>

          <!-- 섹션: 기본 정보 -->
          <h6 class="section-title">기본 정보</h6>
          <div class="form-grid">
            <div class="form-group">
              <label for="name">이름 <span class="req">*</span></label>
              <input id="name" name="name" type="text"
                     placeholder="이름을 입력하세요"
                     value="<c:out value='${name}'/>" required>
            </div>

            <div class="form-group">
              <label for="birth">생년월일 <span class="req">*</span></label>
              <input id="birth" name="birth" type="date"
                     value="<c:out value='${birth}'/>" required>
            </div>

            <div class="form-group">
              <label for="email">이메일 <span class="req">*</span></label>
              <input id="email" name="email" type="email"
                     placeholder="user@mediflow.com"
                     value="<c:out value='${email}'/>" required>
              <span class="help">업무용 이메일 사용을 권장합니다.</span>
            </div>

            <div class="form-group">
              <label for="phone">휴대전화번호 <span class="req">*</span></label>
              <input id="phone" name="phone" type="text"
                     placeholder="010-1234-5678"
                     value="<c:out value='${phone}'/>" required>
            </div>
          </div>

          <!-- 섹션: 계정 정보 -->
          <h6 class="section-title">계정 정보</h6>
          <div class="form-grid">
            <div class="form-group">
              <label for="department">부서 <span class="req">*</span></label>
              <select id="department" name="department" required>
                <option value="" ${empty department ? 'selected' : ''}>선택</option>
                <option value="관리부" ${department == '관리부' ? 'selected' : ''}>관리부</option>
                <option value="내과"   ${department == '내과'   ? 'selected' : ''}>내과</option>
                <option value="외과"   ${department == '외과'   ? 'selected' : ''}>외과</option>
                <option value="약국"   ${department == '약국'   ? 'selected' : ''}>약국</option>
              </select>
            </div>

            <div class="form-group">
              <label for="position">직급 <span class="req">*</span></label>
              <select id="position" name="position" required>
                <option value="" ${empty position ? 'selected' : ''}>선택</option>
                <option value="인턴" ${position == '인턴' ? 'selected' : ''}>인턴</option>
                <option value="사원" ${position == '사원' ? 'selected' : ''}>사원</option>
                <option value="대리" ${position == '대리' ? 'selected' : ''}>대리</option>
                <option value="과장" ${position == '과장' ? 'selected' : ''}>과장</option>
                <option value="부장" ${position == '부장' ? 'selected' : ''}>부장</option>
              </select>
            </div>

            <div class="form-group">
              <label for="username">아이디 <span class="req">*</span></label>
              <input id="username" name="username" type="text"
                     placeholder="아이디를 입력하세요"
                     value="<c:out value='${username}'/>" required>
            </div>

            <div class="form-group">
              <label for="password">비밀번호 <span class="req">*</span></label>
              <input id="password" name="password" type="password"
                     placeholder="영문 대소문자/숫자/특수문자 조합 8자 이상" required>
            </div>

            <div class="form-group col-span-2">
              <label for="confirm">비밀번호 확인 <span class="req">*</span></label>
              <input id="confirm" name="confirm" type="password"
                     placeholder="비밀번호를 다시 입력하세요" required>
            </div>
          </div>

          <div class="form-actions">
            <button type="submit" class="btn btn-primary">가입하기</button>
            <a href="<c:url value='/login'/>" class="btn btn-outline">로그인</a>
          </div>
        </form>

      </div>
    </div>
  </div>
</div>

<jsp:include page="/jsp/common/footer.jsp"/>
</body>
</html>
