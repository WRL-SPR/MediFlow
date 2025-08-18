/**
 * MediFlow 공통 유틸리티 함수들
 */

const MediFlowUtils = {
    
    // 숫자를 통화 형식으로 포맷
    formatCurrency: function(amount) {
        return new Intl.NumberFormat('ko-KR', {
            style: 'currency',
            currency: 'KRW'
        }).format(amount);
    },
    
    // 숫자를 천단위 콤마 형식으로 포맷
    formatNumber: function(number) {
        return new Intl.NumberFormat('ko-KR').format(number);
    },
    
    // 날짜를 한국 형식으로 포맷
    formatDate: function(date) {
        return new Intl.DateTimeFormat('ko-KR').format(new Date(date));
    },
    
    // 날짜시간을 한국 형식으로 포맷
    formatDateTime: function(datetime) {
        return new Intl.DateTimeFormat('ko-KR', {
            year: 'numeric',
            month: '2-digit',
            day: '2-digit',
            hour: '2-digit',
            minute: '2-digit'
        }).format(new Date(datetime));
    },
    
    // 로딩 스피너 표시
    showLoading: function(elementId) {
        const element = document.getElementById(elementId);
        if (element) {
            element.innerHTML = '<div class="text-center"><i class="fas fa-spinner fa-spin"></i> 로딩 중...</div>';
        }
    },
    
    // 확인 대화상자
    confirmAction: function(message, callback) {
        if (confirm(message)) {
            callback();
        }
    },
    
    // 성공 메시지 표시
    showSuccess: function(message) {
        this.showAlert(message, 'success');
    },
    
    // 오류 메시지 표시
    showError: function(message) {
        this.showAlert(message, 'danger');
    },
    
    // 경고 메시지 표시
    showWarning: function(message) {
        this.showAlert(message, 'warning');
    },
    
    // 알림 메시지 표시
    showAlert: function(message, type) {
        const alertDiv = document.createElement('div');
        alertDiv.className = `alert alert-${type} alert-dismissible fade show`;
        alertDiv.innerHTML = `
            ${message}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        `;
        
        const container = document.querySelector('.container, .container-fluid');
        if (container) {
            container.insertBefore(alertDiv, container.firstChild);
            
            // 5초 후 자동 제거
            setTimeout(() => {
                if (alertDiv.parentNode) {
                    alertDiv.remove();
                }
            }, 5000);
        }
    },
    
    // AJAX 요청 래퍼
    ajaxRequest: function(url, method, data, successCallback, errorCallback) {
        fetch(url, {
            method: method,
            headers: {
                'Content-Type': 'application/json',
            },
            body: data ? JSON.stringify(data) : null
        })
        .then(response => {
            if (!response.ok) {
                throw new Error('Network response was not ok');
            }
            return response.json();
        })
        .then(data => {
            if (successCallback) successCallback(data);
        })
        .catch(error => {
            console.error('Error:', error);
            if (errorCallback) {
                errorCallback(error);
            } else {
                this.showError('요청 처리 중 오류가 발생했습니다.');
            }
        });
    },
    
    // 테이블 행 클릭 이벤트
    bindTableRowClick: function(tableId, callback) {
        const table = document.getElementById(tableId);
        if (table) {
            table.addEventListener('click', function(e) {
                const row = e.target.closest('tr');
                if (row && row.dataset.id) {
                    callback(row.dataset.id, row);
                }
            });
        }
    },
    
    // 페이지 새로고침
    refreshPage: function() {
        location.reload();
    },
    
    // 페이지 이동
    navigateTo: function(url) {
        window.location.href = url;
    }
};

// 전역에서 사용할 수 있도록 설정
window.MediFlowUtils = MediFlowUtils;
