<%@ page contentType="text/html; charset=UTF-8" %>
<%-- 부트스트랩 모달 마크업만 사용 (추가 CSS 없음) --%>
<div class="modal fade" id="sessionExtendModal" tabindex="-1" aria-labelledby="sessionExtendTitle" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content">
      <div class="modal-header bg-primary text-white">
        <h1 class="modal-title fs-5" id="sessionExtendTitle">세션 연장</h1>
        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="닫기"></button>
      </div>
      <div class="modal-body text-center">
        일정 시간 동안 활동이 없어 세션이 곧 만료됩니다.<br>
        계속 이용하시겠습니까?
      </div>
      <div class="modal-footer justify-content-center">
        <button type="button" class="btn btn-primary" id="btnSessionExtendYes">
          예, 연장
        </button>
        <button type="button" class="btn btn-outline-danger" id="btnSessionExtendNo">
          아니오, 로그아웃
        </button>
      </div>
    </div>
  </div>
</div>
