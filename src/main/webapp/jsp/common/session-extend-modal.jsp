<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<!-- 세션 연장 모달 -->
<div id="sessionExtendModal" class="modal fade" tabindex="-1" aria-labelledby="sessionExtendModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-header bg-warning text-dark">
                <h5 class="modal-title" id="sessionExtendModalLabel">
                    <i class="fas fa-clock me-2"></i>세션 만료 예정
                </h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <div class="text-center mb-3">
                    <i class="fas fa-exclamation-triangle fa-3x text-warning mb-3"></i>
                    <h6>로그인 세션이 곧 만료됩니다</h6>
                    <p class="text-muted mb-0">
                        <span id="sessionCountdown">2:00</span> 후 자동 로그아웃됩니다.<br>
                        계속 사용하시겠습니까?
                    </p>
                </div>
                
                <div class="alert alert-info">
                    <i class="fas fa-info-circle me-2"></i>
                    <small>
                        보안을 위해 일정 시간 동안 활동이 없으면 자동으로 로그아웃됩니다.
                    </small>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline-secondary" id="logoutBtn">
                    <i class="fas fa-sign-out-alt me-2"></i>로그아웃
                </button>
                <button type="button" class="btn btn-primary" id="extendSessionBtn">
                    <i class="fas fa-sync-alt me-2"></i>세션 연장
                </button>
            </div>
        </div>
    </div>
</div>

<!-- 세션 만료 알림 모달 -->
<div id="sessionExpiredModal" class="modal fade" tabindex="-1" aria-labelledby="sessionExpiredModalLabel" aria-hidden="true" data-bs-backdrop="static" data-bs-keyboard="false">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-header bg-danger text-white">
                <h5 class="modal-title" id="sessionExpiredModalLabel">
                    <i class="fas fa-times-circle me-2"></i>세션 만료
                </h5>
            </div>
            <div class="modal-body">
                <div class="text-center mb-3">
                    <i class="fas fa-user-clock fa-3x text-danger mb-3"></i>
                    <h6>로그인 세션이 만료되었습니다</h6>
                    <p class="text-muted">
                        보안을 위해 자동으로 로그아웃되었습니다.<br>
                        다시 로그인해주세요.
                    </p>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-primary" id="goToLoginBtn">
                    <i class="fas fa-sign-in-alt me-2"></i>로그인 페이지로
                </button>
            </div>
        </div>
    </div>
</div>

<style>
.modal-backdrop {
    z-index: 1040;
}

.modal {
    z-index: 1050;
}

#sessionExtendModal .modal-header {
    border-bottom: 2px solid #ffc107;
}

#sessionExpiredModal .modal-header {
    border-bottom: 2px solid #dc3545;
}

.modal-body .fa-3x {
    display: block;
    margin: 0 auto 1rem;
}

#sessionCountdown {
    font-weight: bold;
    color: #dc3545;
    font-size: 1.2em;
}

.alert-info {
    background-color: #d1ecf1;
    border-color: #bee5eb;
    color: #0c5460;
}
</style>
