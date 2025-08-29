(function () {
  function init() {
    var body = document.body;
    var CTX = body.getAttribute('data-context-path') || '';
    var WARNING_MIN = parseInt(body.getAttribute('data-warning-min') || '25', 10);
    var WARNING_MS = WARNING_MIN * 60 * 1000;
    var LOGOUT_GRACE_SEC = parseInt(body.getAttribute('data-logout-grace-sec') || '30', 10);

    var modalEl = document.getElementById('sessionExtendModal');
    var yesBtn  = document.getElementById('btnSessionExtendYes');
    var noBtn   = document.getElementById('btnSessionExtendNo');
    var remainingEl = document.getElementById('sessionRemaining');

    // 로그인 안했거나 include 안된 페이지면 종료
    if (!modalEl || !yesBtn || !noBtn) { return; }

    // Bootstrap 모달 준비
    var modal = new window.bootstrap.Modal(modalEl, { backdrop: 'static', keyboard: false });
    var countdownTimer = null;
    var autoLogoutTimer = null;
    var warnTimer = null;
    var countdownSpan = null;

    function startCountdown() {
      // 모달 본문에 카운트다운 영역 생성/재사용
      if (!countdownSpan) {
        var bodyEl = modalEl.querySelector('.modal-body');
        countdownSpan = document.createElement('div');
        countdownSpan.style.marginTop = '8px';
        countdownSpan.id = 'sessionCountdown';
        bodyEl && bodyEl.appendChild(countdownSpan);
      }

      var remain = LOGOUT_GRACE_SEC;
      function render() {
        if (countdownSpan) {
          countdownSpan.textContent = '응답이 없으면 ' + remain + '초 후 자동 로그아웃됩니다.';
        }
      }
      render();

      clearInterval(countdownTimer);
      clearTimeout(autoLogoutTimer);
      countdownTimer = setInterval(function () {
        remain -= 1;
        if (remain <= 0) {
          clearInterval(countdownTimer);
          clearTimeout(autoLogoutTimer);
          window.location.href = CTX + '/logout';
          return;
        }
        render();
      }, 1000);

      // 하드 타임아웃(보이는 카운트다운과 별개로 보장)
      autoLogoutTimer = setTimeout(function () {
        clearInterval(countdownTimer);
        window.location.href = CTX + '/logout';
      }, LOGOUT_GRACE_SEC * 1000);
    }

    function stopCountdown() {
      clearInterval(countdownTimer);
      countdownTimer = null;
      clearTimeout(autoLogoutTimer);
      autoLogoutTimer = null;
    }

    function showModal() {
      modal.show();
      startCountdown();
    }
    function hideModal() {
      stopCountdown();
      modal.hide();
    }

    // 세션 연장 AJAX (ES5 XHR)
    function keepAlive(cb) {
      try {
        var xhr = new XMLHttpRequest();
        xhr.open('POST', CTX + '/auth/keepalive', true);
        xhr.setRequestHeader('X-Requested-With', 'XMLHttpRequest');
        xhr.onreadystatechange = function () {
          if (xhr.readyState === 4) {
            if (xhr.status === 200) { cb && cb(null); }
            else if (xhr.status === 401) {
              window.location.href = CTX + '/login?error=' +
                encodeURIComponent('세션이 만료되었습니다. 다시 로그인하세요.');
            } else {
              cb && cb(new Error('HTTP ' + xhr.status));
            }
          }
        };
        xhr.send(null);
      } catch (e) { cb && cb(e); }
    }

    // 경고 타이머 + 잔여 시간 표시(모달 표시 전까지 카운트다운)
    var remainingMs = WARNING_MS;
    function renderRemaining() {
      if (!remainingEl) return;
      var sec = Math.max(0, Math.floor(remainingMs / 1000));
      var mm = Math.floor(sec / 60);
      var ss = sec % 60;
      remainingEl.textContent = '세션 연장 알림까지: ' + mm + '분 ' + (ss < 10 ? '0' + ss : ss) + '초';
    }
    renderRemaining();

    var preCountdownTimer = setInterval(function () {
      remainingMs -= 1000;
      if (remainingMs <= 0) {
        clearInterval(preCountdownTimer);
        renderRemaining();
        showModal();
      } else {
        renderRemaining();
      }
    }, 1000);

    function restartPreCountdown() {
      clearInterval(preCountdownTimer);
      remainingMs = WARNING_MS;
      renderRemaining();
      preCountdownTimer = setInterval(function () {
        remainingMs -= 1000;
        if (remainingMs <= 0) {
          clearInterval(preCountdownTimer);
          renderRemaining();
          showModal();
        } else {
          renderRemaining();
        }
      }, 1000);
    }

    // [예, 연장]
    yesBtn.addEventListener('click', function () {
      keepAlive(function (err) {
        if (err) { alert('세션 연장에 실패했습니다. 다시 시도해 주세요.'); return; }
        hideModal();
        clearTimeout(warnTimer);
        restartPreCountdown();
      });
    });

    // 모달이 수동으로 닫힌 경우(ESC는 막지만 닫기 버튼 등)도 카운트다운 정리
    modalEl.addEventListener('hidden.bs.modal', function () {
      stopCountdown();
    });

    // [아니오, 로그아웃]
    noBtn.addEventListener('click', function () {
      window.location.href = CTX + '/logout';
    });
  }

  // 부트스트랩이 로드됐는지 확인 후 초기화
  function waitForBootstrapAndInit() {
    if (window.bootstrap && window.bootstrap.Modal) {
      init();
    } else {
      // Bootstrap JS 로딩을 기다림 (최대 약 5초)
      var tries = 0;
      var timer = setInterval(function () {
        tries++;
        if (window.bootstrap && window.bootstrap.Modal) {
          clearInterval(timer);
          init();
        } else if (tries > 25) { // 25 * 200ms = 5s
          clearInterval(timer);
          // 부트스트랩이 없으면 동작하지 않음(조용히 종료)
        }
      }, 200);
    }
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', waitForBootstrapAndInit);
  } else {
    waitForBootstrapAndInit();
  }
})();
