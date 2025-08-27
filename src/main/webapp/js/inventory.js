/**
 * MediFlow 인벤토리 관리 JavaScript
 * 공급업체 관리, 주문 관리 등의 기능을 담당
 */

// 전역 변수
let currentSupplierId = null;
let selectedSuppliers = new Set();

/**
 * 페이지 로드 시 초기화
 */
document.addEventListener('DOMContentLoaded', function() {
    initializeInventory();
    setupEventListeners();
    loadInitialData();
});

/**
 * 인벤토리 시스템 초기화
 */
function initializeInventory() {
    console.log('🏥 MediFlow 인벤토리 시스템 초기화 중...');
    
    // 로딩 상태 표시
    showLoadingState();
    
    // 기본 설정 로드
    loadInventorySettings();
    
    // 사용자 권한 확인
    checkUserPermissions();
    
    console.log('✅ 인벤토리 시스템 초기화 완료');
}

/**
 * 이벤트 리스너 설정
 */
function setupEventListeners() {
    // 검색 폼 이벤트
    const searchForm = document.getElementById('searchForm');
    if (searchForm) {
        searchForm.addEventListener('submit', handleSearch);
    }
    
    // 실시간 검색
    const searchInput = document.getElementById('searchTerm');
    if (searchInput) {
        searchInput.addEventListener('input', debounce(handleRealTimeSearch, 300));
    }
    
    // 필터 변경 이벤트
    const filters = document.querySelectorAll('select[name="supplierType"], select[name="creditRating"], select[name="status"], select[name="isPreferred"]');
    filters.forEach(filter => {
        filter.addEventListener('change', handleFilterChange);
    });
    
    // 체크박스 이벤트
    setupCheckboxEvents();
    
    // 키보드 단축키
    setupKeyboardShortcuts();
}

/**
 * 초기 데이터 로드
 */
function loadInitialData() {
    // 공급업체 통계 로드
    loadSupplierStats();
    
    // 최근 활동 로드
    loadRecentActivity();
    
    // 알림 로드
    loadNotifications();
}

/**
 * 공급업체 통계 로드
 */
function loadSupplierStats() {
    fetch('/inventory/supplier?action=stats')
        .then(response => response.json())
        .then(data => {
            updateStatsDisplay(data);
        })
        .catch(error => {
            console.error('통계 로드 실패:', error);
            showErrorMessage('통계 정보를 불러오는데 실패했습니다.');
        });
}

/**
 * 통계 표시 업데이트
 */
function updateStatsDisplay(stats) {
    const statElements = {
        'totalCount': document.querySelector('.stat-card:nth-child(1) .stat-number'),
        'activeCount': document.querySelector('.stat-card:nth-child(2) .stat-number'),
        'preferredCount': document.querySelector('.stat-card:nth-child(3) .stat-number'),
        'orderCount': document.querySelector('.stat-card:nth-child(4) .stat-number')
    };
    
    Object.keys(statElements).forEach(key => {
        if (statElements[key] && stats[key] !== undefined) {
            statElements[key].textContent = stats[key].toLocaleString();
        }
    });
}

/**
 * 검색 처리
 */
function handleSearch(event) {
    event.preventDefault();
    
    const formData = new FormData(event.target);
    const searchParams = new URLSearchParams();
    
    for (let [key, value] of formData.entries()) {
        if (value.trim()) {
            searchParams.append(key, value.trim());
        }
    }
    
    // 검색 결과 페이지로 이동
    window.location.href = `/inventory/supplier?${searchParams.toString()}`;
}

/**
 * 실시간 검색 처리
 */
function handleRealTimeSearch(event) {
    const searchTerm = event.target.value.trim();
    
    if (searchTerm.length < 2) {
        clearSearchResults();
        return;
    }
    
    // 검색 API 호출
    fetch(`/inventory/supplier?action=search&term=${encodeURIComponent(searchTerm)}`)
        .then(response => response.json())
        .then(data => {
            displaySearchResults(data);
        })
        .catch(error => {
            console.error('실시간 검색 실패:', error);
        });
}

/**
 * 검색 결과 표시
 */
function displaySearchResults(results) {
    const searchResultsContainer = document.getElementById('searchResults');
    if (!searchResultsContainer) return;
    
    if (results.length === 0) {
        searchResultsContainer.innerHTML = '<div class="no-results">검색 결과가 없습니다.</div>';
        return;
    }
    
    const resultsHTML = results.map(supplier => `
        <div class="search-result-item" onclick="selectSupplier(${supplier.supplierId})">
            <div class="result-code">${supplier.supplierCode}</div>
            <div class="result-name">${supplier.supplierName}</div>
            <div class="result-type">${getSupplierTypeDisplay(supplier.supplierType)}</div>
        </div>
    `).join('');
    
    searchResultsContainer.innerHTML = resultsHTML;
    searchResultsContainer.style.display = 'block';
}

/**
 * 검색 결과 초기화
 */
function clearSearchResults() {
    const searchResultsContainer = document.getElementById('searchResults');
    if (searchResultsContainer) {
        searchResultsContainer.style.display = 'none';
        searchResultsContainer.innerHTML = '';
    }
}

/**
 * 필터 변경 처리
 */
function handleFilterChange() {
    const form = document.getElementById('searchForm');
    if (form) {
        form.submit();
    }
}

/**
 * 체크박스 이벤트 설정
 */
function setupCheckboxEvents() {
    // 전체 선택 체크박스
    const selectAllCheckbox = document.getElementById('selectAll');
    if (selectAllCheckbox) {
        selectAllCheckbox.addEventListener('change', function() {
            const checkboxes = document.querySelectorAll('.supplier-checkbox');
            checkboxes.forEach(checkbox => {
                checkbox.checked = this.checked;
                if (this.checked) {
                    selectedSuppliers.add(checkbox.value);
                } else {
                    selectedSuppliers.delete(checkbox.value);
                }
            });
            updateSelectedCount();
        });
    }
    
    // 개별 체크박스
    const supplierCheckboxes = document.querySelectorAll('.supplier-checkbox');
    supplierCheckboxes.forEach(checkbox => {
        checkbox.addEventListener('change', function() {
            if (this.checked) {
                selectedSuppliers.add(this.value);
            } else {
                selectedSuppliers.delete(this.value);
            }
            updateSelectedCount();
            updateSelectAllState();
        });
    });
}

/**
 * 선택된 항목 수 업데이트
 */
function updateSelectedCount() {
    const selectedCountElement = document.getElementById('selectedCount');
    if (selectedCountElement) {
        selectedCountElement.textContent = selectedSuppliers.size;
    }
    
    // 일괄 작업 버튼 활성화/비활성화
    const bulkButtons = document.querySelectorAll('.bulk-actions button');
    bulkButtons.forEach(button => {
        button.disabled = selectedSuppliers.size === 0;
    });
}

/**
 * 전체 선택 상태 업데이트
 */
function updateSelectAllState() {
    const selectAllCheckbox = document.getElementById('selectAll');
    const supplierCheckboxes = document.querySelectorAll('.supplier-checkbox');
    
    if (selectAllCheckbox && supplierCheckboxes.length > 0) {
        const checkedCount = document.querySelectorAll('.supplier-checkbox:checked').length;
        selectAllCheckbox.checked = checkedCount === supplierCheckboxes.length;
        selectAllCheckbox.indeterminate = checkedCount > 0 && checkedCount < supplierCheckboxes.length;
    }
}

/**
 * 공급업체 선택
 */
function selectSupplier(supplierId) {
    currentSupplierId = supplierId;
    
    // 선택된 공급업체 정보 로드
    loadSupplierDetails(supplierId);
    
    // 검색 결과 숨기기
    clearSearchResults();
}

/**
 * 공급업체 상세 정보 로드
 */
function loadSupplierDetails(supplierId) {
    fetch(`/inventory/supplier?action=view&id=${supplierId}`)
        .then(response => response.json())
        .then(data => {
            displaySupplierDetails(data);
        })
        .catch(error => {
            console.error('공급업체 정보 로드 실패:', error);
            showErrorMessage('공급업체 정보를 불러오는데 실패했습니다.');
        });
}

/**
 * 공급업체 상세 정보 표시
 */
function displaySupplierDetails(supplier) {
    // 모달 또는 사이드바에 정보 표시
    const detailsContainer = document.getElementById('supplierDetails');
    if (detailsContainer) {
        detailsContainer.innerHTML = `
            <div class="supplier-details">
                <h3>${supplier.supplierName}</h3>
                <div class="detail-item">
                    <label>코드:</label>
                    <span>${supplier.supplierCode}</span>
                </div>
                <div class="detail-item">
                    <label>유형:</label>
                    <span>${getSupplierTypeDisplay(supplier.supplierType)}</span>
                </div>
                <div class="detail-item">
                    <label>연락처:</label>
                    <span>${supplier.phone || '-'}</span>
                </div>
                <div class="detail-item">
                    <label>이메일:</label>
                    <span>${supplier.email || '-'}</span>
                </div>
                <div class="detail-actions">
                    <button onclick="editSupplier(${supplier.supplierId})" class="btn btn-primary">수정</button>
                    <button onclick="viewSupplier(${supplier.supplierId})" class="btn btn-secondary">상세보기</button>
                </div>
            </div>
        `;
        detailsContainer.style.display = 'block';
    }
}

/**
 * 공급업체 수정
 */
function editSupplier(supplierId) {
    window.location.href = `/inventory/supplier?action=edit&id=${supplierId}`;
}

/**
 * 공급업체 상세보기
 */
function viewSupplier(supplierId) {
    window.location.href = `/inventory/supplier?action=view&id=${supplierId}`;
}

/**
 * 공급업체 삭제
 */
function deleteSupplier(supplierId) {
    if (!confirm('정말로 이 공급업체를 삭제하시겠습니까?\n\n삭제된 공급업체는 복구할 수 없습니다.')) {
        return;
    }
    
    fetch('/inventory/supplier', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: `action=delete&id=${supplierId}`
    })
    .then(response => response.text())
    .then(data => {
        if (data.includes('success')) {
            showSuccessMessage('공급업체가 성공적으로 삭제되었습니다.');
            setTimeout(() => location.reload(), 1500);
        } else {
            showErrorMessage('공급업체 삭제에 실패했습니다.');
        }
    })
    .catch(error => {
        console.error('삭제 실패:', error);
        showErrorMessage('공급업체 삭제 중 오류가 발생했습니다.');
    });
}

/**
 * 일괄 작업 - 활성화
 */
function bulkActivate() {
    if (selectedSuppliers.size === 0) {
        showWarningMessage('활성화할 공급업체를 선택해주세요.');
        return;
    }
    
    if (!confirm(`선택된 ${selectedSuppliers.size}개 공급업체를 활성화하시겠습니까?`)) {
        return;
    }
    
    executeBulkAction('activate', Array.from(selectedSuppliers));
}

/**
 * 일괄 작업 - 비활성화
 */
function bulkDeactivate() {
    if (selectedSuppliers.size === 0) {
        showWarningMessage('비활성화할 공급업체를 선택해주세요.');
        return;
    }
    
    if (!confirm(`선택된 ${selectedSuppliers.size}개 공급업체를 비활성화하시겠습니까?`)) {
        return;
    }
    
    executeBulkAction('deactivate', Array.from(selectedSuppliers));
}

/**
 * 일괄 작업 - 삭제
 */
function bulkDelete() {
    if (selectedSuppliers.size === 0) {
        showWarningMessage('삭제할 공급업체를 선택해주세요.');
        return;
    }
    
    if (!confirm(`선택된 ${selectedSuppliers.size}개 공급업체를 삭제하시겠습니까?\n\n삭제된 공급업체는 복구할 수 없습니다.`)) {
        return;
    }
    
    executeBulkAction('delete', Array.from(selectedSuppliers));
}

/**
 * 일괄 작업 실행
 */
function executeBulkAction(action, supplierIds) {
    const formData = new FormData();
    formData.append('action', action);
    supplierIds.forEach(id => formData.append('ids', id));
    
    fetch('/inventory/supplier', {
        method: 'POST',
        body: formData
    })
    .then(response => response.text())
    .then(data => {
        if (data.includes('success')) {
            const actionText = {
                'activate': '활성화',
                'deactivate': '비활성화',
                'delete': '삭제'
            }[action];
            
            showSuccessMessage(`일괄 ${actionText}가 완료되었습니다.`);
            setTimeout(() => location.reload(), 1500);
        } else {
            showErrorMessage(`일괄 ${action}에 실패했습니다.`);
        }
    })
    .catch(error => {
        console.error('일괄 작업 실패:', error);
        showErrorMessage(`일괄 ${action} 중 오류가 발생했습니다.`);
    });
}

/**
 * 공급업체 내보내기
 */
function exportSuppliers() {
    const searchParams = new URLSearchParams(window.location.search);
    searchParams.append('action', 'export');
    
    // 새 창에서 내보내기 실행
    window.open(`/inventory/supplier?${searchParams.toString()}`, '_blank');
}

/**
 * 키보드 단축키 설정
 */
function setupKeyboardShortcuts() {
    document.addEventListener('keydown', function(event) {
        // Ctrl/Cmd + F: 검색 포커스
        if ((event.ctrlKey || event.metaKey) && event.key === 'f') {
            event.preventDefault();
            const searchInput = document.getElementById('searchTerm');
            if (searchInput) {
                searchInput.focus();
            }
        }
        
        // Ctrl/Cmd + A: 전체 선택
        if ((event.ctrlKey || event.metaKey) && event.key === 'a') {
            event.preventDefault();
            const selectAllCheckbox = document.getElementById('selectAll');
            if (selectAllCheckbox) {
                selectAllCheckbox.checked = !selectAllCheckbox.checked;
                selectAllCheckbox.dispatchEvent(new Event('change'));
            }
        }
        
        // Delete: 선택된 항목 삭제
        if (event.key === 'Delete' && selectedSuppliers.size > 0) {
            event.preventDefault();
            bulkDelete();
        }
    });
}

/**
 * 공급업체 유형 표시 텍스트 변환
 */
function getSupplierTypeDisplay(type) {
    const typeMap = {
        'MEDICINE': '의약품',
        'MEDICAL_DEVICE': '의료기기',
        'CONSUMABLE': '소모품',
        'EQUIPMENT': '장비',
        'REAGENT': '시약',
        'SERVICE': '서비스',
        'OTHER': '기타'
    };
    
    return typeMap[type] || type || '-';
}

/**
 * 디바운스 함수
 */
function debounce(func, wait) {
    let timeout;
    return function executedFunction(...args) {
        const later = () => {
            clearTimeout(timeout);
            func(...args);
        };
        clearTimeout(timeout);
        timeout = setTimeout(later, wait);
    };
}

/**
 * 로딩 상태 표시
 */
function showLoadingState() {
    const loadingElement = document.createElement('div');
    loadingElement.id = 'loading';
    loadingElement.className = 'loading-overlay';
    loadingElement.innerHTML = `
        <div class="loading-spinner">
            <div class="spinner"></div>
            <p>로딩 중...</p>
        </div>
    `;
    document.body.appendChild(loadingElement);
}

/**
 * 로딩 상태 숨기기
 */
function hideLoadingState() {
    const loadingElement = document.getElementById('loading');
    if (loadingElement) {
        loadingElement.remove();
    }
}

/**
 * 성공 메시지 표시
 */
function showSuccessMessage(message) {
    showMessage(message, 'success');
}

/**
 * 오류 메시지 표시
 */
function showErrorMessage(message) {
    showMessage(message, 'error');
}

/**
 * 경고 메시지 표시
 */
function showWarningMessage(message) {
    showMessage(message, 'warning');
}

/**
 * 메시지 표시
 */
function showMessage(message, type = 'info') {
    const messageElement = document.createElement('div');
    messageElement.className = `message message-${type}`;
    messageElement.innerHTML = `
        <div class="message-content">
            <span class="message-icon">${getMessageIcon(type)}</span>
            <span class="message-text">${message}</span>
            <button class="message-close" onclick="this.parentElement.parentElement.remove()">×</button>
        </div>
    `;
    
    document.body.appendChild(messageElement);
    
    // 자동 제거
    setTimeout(() => {
        if (messageElement.parentElement) {
            messageElement.remove();
        }
    }, 5000);
}

/**
 * 메시지 아이콘 가져오기
 */
function getMessageIcon(type) {
    const icons = {
        'success': '✅',
        'error': '❌',
        'warning': '⚠️',
        'info': 'ℹ️'
    };
    
    return icons[type] || icons.info;
}

/**
 * 사용자 권한 확인
 */
function checkUserPermissions() {
    // 사용자 권한 확인 로직
    // 실제 구현에서는 서버에서 권한 정보를 가져와야 함
    console.log('사용자 권한 확인 중...');
}

/**
 * 인벤토리 설정 로드
 */
function loadInventorySettings() {
    // 사용자별 인벤토리 설정 로드
    // 예: 페이지 크기, 기본 필터, 테마 등
    console.log('인벤토리 설정 로드 중...');
}

/**
 * 최근 활동 로드
 */
function loadRecentActivity() {
    // 최근 공급업체 활동 로드
    console.log('최근 활동 로드 중...');
}

/**
 * 알림 로드
 */
function loadNotifications() {
    // 공급업체 관련 알림 로드
    console.log('알림 로드 중...');
}

// 전역 함수로 노출
window.inventory = {
    selectSupplier,
    editSupplier,
    viewSupplier,
    deleteSupplier,
    bulkActivate,
    bulkDeactivate,
    bulkDelete,
    exportSuppliers
}; 