<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="관리자 계정 생성" scope="request"/>
<jsp:include page="/jsp/common/auth-header.jsp"/>

<!-- 추가 CSS -->
<link rel="stylesheet" href="<c:url value='/css/auth.css'/>">

<div class="container">
  <div class="auth-wrap">
    <div class="card auth-card">
      <div class="card-header">
        <h3 class="auth-head">관리자 계정 생성</h3>
        <p class="text-muted">시스템 관리자 계정을 생성합니다.</p>
      </div>

      <div class="card-body max-720">

        <!-- 메시지 -->
        <c:if test="${not empty success}">
          <div class="alert alert-success"><c:out value="${success}"/></div>
        </c:if>
        <c:if test="${not empty error}">
          <div class="alert alert-error"><c:out value="${error}"/></div>
        </c:if>

        <form class="auth-form" method="post" action="<c:url value='/admin-create'/>" novalidate>
          <input type="hidden" name="csrf" value="${requestScope.CSRF_TOKEN}"/>
          <input type="hidden" name="key" value="MediFlow2024Admin"/>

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
                     placeholder="admin@mediflow.com"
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

          <!-- 섹션: 직무 정보 -->
          <h6 class="section-title">직무 정보</h6>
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
                <option value="과장" ${position == '과장' ? 'selected' : ''}>과장</option>
                <option value="부장" ${position == '부장' ? 'selected' : ''}>부장</option>
                <option value="원장" ${position == '원장' ? 'selected' : ''}>원장</option>
              </select>
            </div>
          </div>

          <!-- 섹션: 계정 정보 -->
          <h6 class="section-title">계정 정보</h6>
          <div class="form-grid">
            <div class="form-group">
              <label for="username">아이디 <span class="req">*</span></label>
              <input id="username" name="username" type="text"
                     placeholder="관리자 아이디를 입력하세요"
                     value="<c:out value='${username}'/>" required>
              <span class="help">관리자 계정용 아이디를 입력하세요.</span>
            </div>

            <div class="form-group">
              <label for="password">비밀번호 <span class="req">*</span></label>
              <input id="password" name="password" type="password"
                     placeholder="영문 대소문자/숫자/특수문자 조합 8자 이상" required>
            </div>

            <div class="form-group">
              <label for="confirm">비밀번호 확인 <span class="req">*</span></label>
              <input id="confirm" name="confirm" type="password"
                     placeholder="비밀번호를 다시 입력하세요" required>
            </div>
          </div>

          <!-- 경고 메시지 -->
          <div class="alert alert-warning">
            <i class="fas fa-exclamation-triangle me-2"></i>
            <strong>주의:</strong> 이 페이지는 시스템 관리자 계정을 생성하는 페이지입니다. 
            신중하게 사용하시기 바랍니다.
          </div>

          <!-- 제출 버튼 -->
          <div class="form-actions">
            <button type="submit" class="btn btn-primary btn-lg">
              <i class="fas fa-user-shield me-2"></i>관리자 계정 생성
            </button>
          </div>
        </form>

        <!-- 하단 링크 -->
        <div class="footer-links text-center mt-4">
          <a href="<c:url value='/login?action=form'/>">로그인으로 돌아가기</a>
        </div>
      </div>
    </div>
  </div>
</div>

<script src="<c:url value='/js/auth.js'/>"></script>
<script>
  // 폼 제출 시 로딩 효과
  document.querySelector('form').addEventListener('submit', function(e) {
    const button = this.querySelector('.btn-primary');
    button.innerHTML = '<i class="fas fa-spinner fa-spin me-2"></i>생성 중...';
    button.disabled = true;
  });
  
  // 아이디 입력 시 자동 포커스
  document.addEventListener('DOMContentLoaded', function() {
    document.getElementById('name').focus();
  });
</script> 