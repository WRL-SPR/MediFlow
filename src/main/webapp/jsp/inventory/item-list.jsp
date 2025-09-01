<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>재고관리 | MediFlow</title>
    
    <!-- Google Fonts - Inter -->
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <!-- MediFlow 통합 디자인 시스템 -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/design-system.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/components.css">
    
    <!-- MediFlow UI 유틸리티 -->
    <script src="${pageContext.request.contextPath}/js/mediflow-ui.js" defer></script>
</head>
<body>
    <!-- 네비게이션 포함 -->
    <jsp:include page="../common/navigation.jsp" />
    
    <!-- 메인 콘텐츠 -->
    <main class="main-content">
        <!-- 페이지 헤더 -->
        <div class="page-header">
            <div class="page-title">
                <h1>
                    <i class="fas fa-boxes me-2"></i>
                    재고관리
                </h1>
                <p class="page-subtitle">
                    <i class="fas fa-chart-line me-1"></i>
                    전체 품목 관리 및 재고 현황 모니터링
                </p>
            </div>
            <div class="page-actions">
                <button class="btn btn-outline" onclick="exportInventory()" aria-label="재고 내보내기">
                    <i class="fas fa-download me-1"></i>
                    내보내기
                </button>
                <a href="${pageContext.request.contextPath}/inventory?action=add" class="btn btn-primary">
                    <i class="fas fa-plus me-1"></i>
                    새 품목 등록
                </a>
            </div>
        </div>
        
        <!-- 페이지 콘텐츠 -->
        <div class="page-content">
            <!-- 통계 요약 카드 -->
            <section class="stats-section" role="region" aria-label="재고 통계">
                <div class="grid grid-cols-4">
                    <div class="stat-card success">
                        <div class="stat-header">
                            <div class="stat-icon">
                                <i class="fas fa-boxes"></i>
                            </div>
                            <div class="stat-change positive">
                                <i class="fas fa-arrow-up"></i>
                                +2.1%
                            </div>
                        </div>
                        <div class="stat-value" id="totalItems">0</div>
                        <div class="stat-label">전체 품목</div>
                    </div>
                    
                    <div class="stat-card medical">
                        <div class="stat-header">
                            <div class="stat-icon">
                                <i class="fas fa-check-circle"></i>
                            </div>
                            <div class="stat-change positive">
                                <i class="fas fa-arrow-up"></i>
                                +5.3%
                            </div>
                        </div>
                        <div class="stat-value" id="sufficientStock">0</div>
                        <div class="stat-label">충분한 재고</div>
                    </div>
                    
                    <div class="stat-card warning">
                        <div class="stat-header">
                            <div class="stat-icon">
                                <i class="fas fa-exclamation-triangle"></i>
                            </div>
                            <div class="stat-change negative">
                                <i class="fas fa-arrow-down"></i>
                                -1.2%
                            </div>
                        </div>
                        <div class="stat-value" id="lowStock">0</div>
                        <div class="stat-label">재고 부족</div>
                    </div>
                    
                    <div class="stat-card danger">
                        <div class="stat-header">
                            <div class="stat-icon">
                                <i class="fas fa-times-circle"></i>
                            </div>
                            <div class="stat-change negative">
                                <i class="fas fa-arrow-down"></i>
                                -0.8%
                            </div>
                        </div>
                        <div class="stat-value" id="outOfStock">0</div>
                        <div class="stat-label">품절</div>
                    </div>
                </div>
            </section>
            
            <!-- 검색 및 필터 -->
            <div class="card mb-6">
                <div class="card-header">
                    <h5 class="card-title">
                        <i class="fas fa-search me-2"></i>
                        검색 및 필터
                    </h5>
                </div>
                <div class="card-body">
                    <div class="grid grid-cols-4 gap-4">
                        <div class="form-group">
                            <label for="searchItem" class="form-label">품목명 검색</label>
                            <div class="input-group">
                                <span class="input-group-icon">
                                    <i class="fas fa-search"></i>
                                </span>
                                <input type="text" 
                                       class="form-control" 
                                       id="searchItem" 
                                       placeholder="품목명을 입력하세요..."
                                       onkeyup="handleSearch()">
                            </div>
                        </div>
                        
                        <div class="form-group">
                            <label for="categoryFilter" class="form-label">카테고리</label>
                            <select class="form-select" id="categoryFilter" onchange="handleFilter()">
                                <option value="">전체 카테고리</option>
                                <option value="의료용품">의료용품</option>
                                <option value="소모품">소모품</option>
                                <option value="장비">장비</option>
                                <option value="약품">약품</option>
                            </select>
                        </div>
                        
                        <div class="form-group">
                            <label for="statusFilter" class="form-label">재고 상태</label>
                            <select class="form-select" id="statusFilter" onchange="handleFilter()">
                                <option value="">전체 상태</option>
                                <option value="충분">충분</option>
                                <option value="부족">부족</option>
                                <option value="품절">품절</option>
                            </select>
                        </div>
                        
                        <div class="form-group">
                            <label class="form-label">&nbsp;</label>
                            <div class="flex gap-2">
                                <button class="btn btn-outline" onclick="clearFilters()">
                                    <i class="fas fa-times me-1"></i>
                                    초기화
                                </button>
                                <button class="btn btn-primary" onclick="applyFilters()">
                                    <i class="fas fa-search me-1"></i>
                                    검색
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
            
            <!-- 품목 목록 테이블 -->
            <div class="card">
                <div class="card-header">
                    <div class="d-flex justify-content-between align-items-center">
                        <h5 class="card-title mb-0">
                            <i class="fas fa-list me-2"></i>
                            품목 목록
                        </h5>
                        <div class="d-flex align-items-center gap-3">
                            <span class="text-muted">
                                총 <span id="totalCount" class="fw-semibold">0</span>개
                            </span>
                            <div class="btn-group btn-group-sm">
                                <button class="btn btn-outline" onclick="refreshTable()" aria-label="새로고침">
                                    <i class="fas fa-sync-alt"></i>
                                </button>
                                <button class="btn btn-outline" onclick="toggleViewMode()" aria-label="보기 모드 변경">
                                    <i class="fas fa-th-large"></i>
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="card-body">
                    <div class="table-responsive">
                        <table class="table table-hover">
                            <thead>
                                <tr>
                                    <th>
                                        <input type="checkbox" class="form-check-input" id="selectAll" onchange="toggleSelectAll()">
                                    </th>
                                    <th>품목코드</th>
                                    <th>품목명</th>
                                    <th>카테고리</th>
                                    <th>현재 재고</th>
                                    <th>안전 재고</th>
                                    <th>상태</th>
                                    <th>마지막 업데이트</th>
                                    <th>작업</th>
                                </tr>
                            </thead>
                            <tbody id="itemTableBody">
                                <!-- 동적으로 생성될 품목 목록 -->
                            </tbody>
                        </table>
                    </div>
                    
                    <!-- 페이지네이션 -->
                    <div class="pagination-wrapper mt-4">
                        <nav aria-label="품목 목록 페이지네이션">
                            <ul class="pagination justify-content-center" id="pagination">
                                <!-- 동적으로 생성될 페이지네이션 -->
                            </ul>
                        </nav>
                    </div>
                </div>
            </div>
        </div>
    </main>

    <!-- 품목 상세 모달 -->
    <div class="modal-overlay" id="itemDetailModal" aria-hidden="true">
        <div class="modal modal-lg">
            <div class="modal-header">
                <h3 class="modal-title">품목 상세 정보</h3>
                <button class="modal-close" onclick="closeItemDetail()" aria-label="닫기">
                    <i class="fas fa-times"></i>
                </button>
            </div>
            <div class="modal-body" id="itemDetailContent">
                <!-- 동적으로 생성될 품목 상세 정보 -->
            </div>
            <div class="modal-footer">
                <button class="btn btn-outline" onclick="closeItemDetail()">닫기</button>
                <a href="#" class="btn btn-primary" id="editItemBtn">
                    <i class="fas fa-edit me-1"></i>
                    편집
                </a>
            </div>
        </div>
    </div>

    <!-- 재고관리 전용 스타일 -->
    <style>
        /* 메인 콘텐츠 레이아웃 - 사이드바 겹침 방지 */
        .main-content {
            margin-left: 280px;
            padding: var(--spacing-6);
            min-height: 100vh;
            transition: margin-left 0.3s ease;
        }

        /* 모바일 반응형 - 사이드바 숨김 시 여백 제거 */
        @media (max-width: 1024px) {
            .main-content {
                margin-left: 0;
                padding-top: 60px;
            }
        }

        /* 검색 및 필터 영역 */
        .form-group {
            margin-bottom: 0;
        }

        .input-group-icon {
            position: absolute;
            left: var(--spacing-3);
            top: 50%;
            transform: translateY(-50%);
            color: var(--text-tertiary);
            z-index: 2;
        }

        .input-group .form-control {
            padding-left: calc(var(--spacing-3) + 20px);
        }

        /* 테이블 스타일 */
        .table th {
            background: var(--bg-secondary);
            border-bottom: 2px solid var(--border-color-light);
            font-weight: var(--font-weight-semibold);
            color: var(--text-primary);
        }

        .table td {
            vertical-align: middle;
            border-bottom: 1px solid var(--border-color-light);
        }

        .table tbody tr:hover {
            background: var(--bg-secondary);
        }

        /* 상태 배지 */
        .status-badge {
            padding: var(--spacing-1) var(--spacing-2);
            border-radius: var(--border-radius-full);
            font-size: var(--font-size-xs);
            font-weight: var(--font-weight-medium);
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .status-sufficient {
            background: var(--success-100);
            color: var(--success-700);
        }

        .status-low {
            background: var(--warning-100);
            color: var(--warning-700);
        }

        .status-out {
            background: var(--danger-100);
            color: var(--danger-700);
        }

        /* 액션 버튼 */
        .action-buttons {
            display: flex;
            gap: var(--spacing-2);
        }

        .btn-sm {
            padding: var(--spacing-1) var(--spacing-2);
            font-size: var(--font-size-sm);
        }

        /* 반응형 디자인 */
        @media (max-width: 1024px) {
            .grid-cols-4 {
                grid-template-columns: repeat(2, 1fr);
            }
        }

        @media (max-width: 768px) {
            .grid-cols-4 {
                grid-template-columns: 1fr;
            }
            
            .page-header {
                flex-direction: column;
                align-items: flex-start;
                gap: var(--spacing-4);
            }
            
            .page-actions {
                width: 100%;
                justify-content: flex-end;
            }
            
            .table-responsive {
                font-size: var(--font-size-sm);
            }
        }

        /* 애니메이션 */
        .fade-in {
            animation: fadeIn 0.3s ease-in;
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(10px); }
            to { opacity: 1; transform: translateY(0); }
        }
    </style>

    <!-- 재고관리 전용 스크립트 -->
    <script>
        // 전역 변수
        let currentItems = [];
        let filteredItems = [];
        let currentPage = 1;
        const itemsPerPage = 20;
        let viewMode = 'table'; // 'table' 또는 'grid'

        // 페이지 로드 시 초기화
        document.addEventListener('DOMContentLoaded', function() {
            initializeInventory();
            loadSampleData();
        });

        // 재고관리 초기화
        function initializeInventory() {
            updateStatistics();
            setupEventListeners();
        }

        // 이벤트 리스너 설정
        function setupEventListeners() {
            // 검색 입력 필드 이벤트
            document.getElementById('searchItem').addEventListener('input', debounce(handleSearch, 300));
            
            // 필터 변경 이벤트
            document.getElementById('categoryFilter').addEventListener('change', handleFilter);
            document.getElementById('statusFilter').addEventListener('change', handleFilter);
        }

        // 샘플 데이터 로드 (실제로는 서버에서 가져와야 함)
        function loadSampleData() {
            currentItems = [
                {
                    id: 1,
                    code: 'ITEM001',
                    name: '수술용 마스크',
                    category: '의료용품',
                    currentStock: 150,
                    safetyStock: 50,
                    status: '충분',
                    lastUpdate: '2025-08-29 15:30',
                    description: '3겹 구조의 수술용 마스크',
                    supplier: '메디컬서플라이',
                    unit: '개',
                    price: 2500
                },
                {
                    id: 2,
                    code: 'ITEM002',
                    name: '일회용 장갑',
                    category: '소모품',
                    currentStock: 25,
                    safetyStock: 100,
                    status: '부족',
                    lastUpdate: '2025-08-29 14:45',
                    description: '라텍스 프리 일회용 장갑',
                    supplier: '세이프티글로브',
                    unit: '박스',
                    price: 15000
                },
                {
                    id: 3,
                    code: 'ITEM003',
                    name: '혈압계',
                    category: '장비',
                    currentStock: 0,
                    safetyStock: 5,
                    status: '품절',
                    lastUpdate: '2025-08-29 12:20',
                    description: '디지털 자동 혈압계',
                    supplier: '메디테크',
                    unit: '대',
                    price: 150000
                },
                {
                    id: 4,
                    code: 'ITEM004',
                    name: '소독용 에탄올',
                    category: '소모품',
                    currentStock: 80,
                    safetyStock: 30,
                    status: '충분',
                    lastUpdate: '2025-08-29 16:10',
                    description: '99% 순수 에탄올',
                    supplier: '케미컬코리아',
                    unit: '리터',
                    price: 8000
                }
            ];
            
            filteredItems = [...currentItems];
            renderTable();
            updateStatistics();
        }

        // 테이블 렌더링
        function renderTable() {
            const tbody = document.getElementById('itemTableBody');
            const startIndex = (currentPage - 1) * itemsPerPage;
            const endIndex = startIndex + itemsPerPage;
            const pageItems = filteredItems.slice(startIndex, endIndex);
            
            tbody.innerHTML = pageItems.map(item => `
                <tr class="fade-in">
                    <td>
                        <input type="checkbox" class="form-check-input" value="${item.id}">
                    </td>
                    <td>
                        <span class="fw-semibold text-primary">${item.code}</span>
                    </td>
                    <td>
                        <div class="d-flex align-items-center">
                            <div class="me-3">
                                <i class="fas fa-box text-muted"></i>
                            </div>
                            <div>
                                <div class="fw-medium">${item.name}</div>
                                <small class="text-muted">${item.description}</small>
                            </div>
                        </div>
                    </td>
                    <td>
                        <span class="badge bg-light text-dark">${item.category}</span>
                    </td>
                    <td>
                        <div class="d-flex align-items-center">
                            <span class="fw-semibold me-2">${item.currentStock}</span>
                            <small class="text-muted">${item.unit}</small>
                        </div>
                    </td>
                    <td>
                        <small class="text-muted">${item.safetyStock} ${item.unit}</small>
                    </td>
                    <td>
                        <span class="status-badge status-${getStatusClass(item.status)}">
                            ${item.status}
                        </span>
                    </td>
                    <td>
                        <small class="text-muted">${item.lastUpdate}</small>
                    </td>
                    <td>
                        <div class="action-buttons">
                            <button class="btn btn-sm btn-outline" onclick="viewItemDetail(${item.id})" aria-label="상세보기">
                                <i class="fas fa-eye"></i>
                            </button>
                            <a href="${pageContext.request.contextPath}/inventory?action=edit&id=${item.id}" class="btn btn-sm btn-outline" aria-label="편집">
                                <i class="fas fa-edit"></i>
                            </a>
                            <button class="btn btn-sm btn-outline text-danger" onclick="deleteItem(${item.id})" aria-label="삭제">
                                <i class="fas fa-trash"></i>
                            </button>
                        </div>
                    </td>
                </tr>
            `).join('');
            
            updatePagination();
            updateTotalCount();
        }

        // 상태별 CSS 클래스 반환
        function getStatusClass(status) {
            switch(status) {
                case '충분': return 'sufficient';
                case '부족': return 'low';
                case '품절': return 'out';
                default: return 'sufficient';
            }
        }

        // 페이지네이션 업데이트
        function updatePagination() {
            const totalPages = Math.ceil(filteredItems.length / itemsPerPage);
            const pagination = document.getElementById('pagination');
            
            if (totalPages <= 1) {
                pagination.innerHTML = '';
                return;
            }
            
            let paginationHTML = '';
            
            // 이전 페이지 버튼
            paginationHTML += `
                <li class="page-item ${currentPage === 1 ? 'disabled' : ''}">
                    <a class="page-link" href="#" onclick="changePage(${currentPage - 1})" aria-label="이전 페이지">
                        <i class="fas fa-chevron-left"></i>
                    </a>
                </li>
            `;
            
            // 페이지 번호들
            for (let i = 1; i <= totalPages; i++) {
                if (i === 1 || i === totalPages || (i >= currentPage - 2 && i <= currentPage + 2)) {
                    paginationHTML += `
                        <li class="page-item ${i === currentPage ? 'active' : ''}">
                            <a class="page-link" href="#" onclick="changePage(${i})">${i}</a>
                        </li>
                    `;
                } else if (i === currentPage - 3 || i === currentPage + 3) {
                    paginationHTML += '<li class="page-item disabled"><span class="page-link">...</span></li>';
                }
            }
            
            // 다음 페이지 버튼
            paginationHTML += `
                <li class="page-item ${currentPage === totalPages ? 'disabled' : ''}">
                    <a class="page-link" href="#" onclick="changePage(${currentPage + 1})" aria-label="다음 페이지">
                        <i class="fas fa-chevron-right"></i>
                    </a>
                </li>
            `;
            
            pagination.innerHTML = paginationHTML;
        }

        // 페이지 변경
        function changePage(page) {
            const totalPages = Math.ceil(filteredItems.length / itemsPerPage);
            if (page < 1 || page > totalPages) return;
            
            currentPage = page;
            renderTable();
        }

        // 검색 처리
        function handleSearch() {
            const searchTerm = document.getElementById('searchItem').value.toLowerCase();
            applyFilters();
        }

        // 필터 처리
        function handleFilter() {
            applyFilters();
        }

        // 필터 적용
        function applyFilters() {
            const searchTerm = document.getElementById('searchItem').value.toLowerCase();
            const categoryFilter = document.getElementById('categoryFilter').value;
            const statusFilter = document.getElementById('statusFilter').value;
            
            filteredItems = currentItems.filter(item => {
                const matchesSearch = item.name.toLowerCase().includes(searchTerm) || 
                                    item.code.toLowerCase().includes(searchTerm) ||
                                    item.description.toLowerCase().includes(searchTerm);
                const matchesCategory = !categoryFilter || item.category === categoryFilter;
                const matchesStatus = !statusFilter || item.status === statusFilter;
                
                return matchesSearch && matchesCategory && matchesStatus;
            });
            
            currentPage = 1;
            renderTable();
        }

        // 필터 초기화
        function clearFilters() {
            document.getElementById('searchItem').value = '';
            document.getElementById('categoryFilter').value = '';
            document.getElementById('statusFilter').value = '';
            
            filteredItems = [...currentItems];
            currentPage = 1;
            renderTable();
        }

        // 통계 업데이트
        function updateStatistics() {
            const total = currentItems.length;
            const sufficient = currentItems.filter(item => item.status === '충분').length;
            const low = currentItems.filter(item => item.status === '부족').length;
            const out = currentItems.filter(item => item.status === '품절').length;
            
            document.getElementById('totalItems').textContent = total;
            document.getElementById('sufficientStock').textContent = sufficient;
            document.getElementById('lowStock').textContent = low;
            document.getElementById('outOfStock').textContent = out;
        }

        // 총 개수 업데이트
        function updateTotalCount() {
            document.getElementById('totalCount').textContent = filteredItems.length;
        }

        // 품목 상세보기
        function viewItemDetail(itemId) {
            const item = currentItems.find(i => i.id === itemId);
            if (!item) return;
            
            const modal = document.getElementById('itemDetailModal');
            const content = document.getElementById('itemDetailContent');
            const editBtn = document.getElementById('editItemBtn');
            
            content.innerHTML = `
                <div class="grid grid-cols-2 gap-6">
                    <div>
                        <h6 class="fw-semibold mb-3">기본 정보</h6>
                        <div class="mb-3">
                            <label class="form-label text-muted">품목코드</label>
                            <div class="fw-medium">${item.code}</div>
                        </div>
                        <div class="mb-3">
                            <label class="form-label text-muted">품목명</label>
                            <div class="fw-medium">${item.name}</div>
                        </div>
                        <div class="mb-3">
                            <label class="form-label text-muted">카테고리</label>
                            <div class="fw-medium">${item.category}</div>
                        </div>
                        <div class="mb-3">
                            <label class="form-label text-muted">설명</label>
                            <div class="fw-medium">${item.description}</div>
                        </div>
                    </div>
                    <div>
                        <h6 class="fw-semibold mb-3">재고 정보</h6>
                        <div class="mb-3">
                            <label class="form-label text-muted">현재 재고</label>
                            <div class="fw-medium">${item.currentStock} ${item.unit}</div>
                        </div>
                        <div class="mb-3">
                            <label class="form-label text-muted">안전 재고</label>
                            <div class="fw-medium">${item.safetyStock} ${item.unit}</div>
                        </div>
                        <div class="mb-3">
                            <label class="form-label text-muted">상태</label>
                            <div>
                                <span class="status-badge status-${getStatusClass(item.status)}">
                                    ${item.status}
                                </span>
                            </div>
                        </div>
                        <div class="mb-3">
                            <label class="form-label text-muted">단가</label>
                            <div class="fw-medium">${item.price.toLocaleString()}원</div>
                        </div>
                    </div>
                </div>
                <div class="mt-4">
                    <h6 class="fw-semibold mb-3">공급업체 정보</h6>
                    <div class="mb-3">
                        <label class="form-label text-muted">공급업체</label>
                        <div class="fw-medium">${item.supplier}</div>
                    </div>
                    <div class="mb-3">
                        <label class="form-label text-muted">마지막 업데이트</label>
                        <div class="fw-medium">${item.lastUpdate}</div>
                    </div>
                </div>
            `;
            
            editBtn.href = `${pageContext.request.contextPath}/inventory?action=edit&id=${item.id}`;
            modal.classList.add('active');
        }

        // 품목 상세 모달 닫기
        function closeItemDetail() {
            document.getElementById('itemDetailModal').classList.remove('active');
        }

        // 품목 삭제
        function deleteItem(itemId) {
            if (!confirm('정말로 이 품목을 삭제하시겠습니까?')) return;
            
            // 실제로는 서버에 삭제 요청을 보내야 함
            currentItems = currentItems.filter(item => item.id !== itemId);
            filteredItems = filteredItems.filter(item => item.id !== itemId);
            
            renderTable();
            updateStatistics();
            
            // 성공 메시지 표시
            showNotification('품목이 성공적으로 삭제되었습니다.', 'success');
        }

        // 전체 선택/해제
        function toggleSelectAll() {
            const selectAll = document.getElementById('selectAll');
            const checkboxes = document.querySelectorAll('#itemTableBody input[type="checkbox"]');
            
            checkboxes.forEach(checkbox => {
                checkbox.checked = selectAll.checked;
            });
        }

        // 테이블 새로고침
        function refreshTable() {
            loadSampleData();
            showNotification('테이블이 새로고침되었습니다.', 'info');
        }

        // 보기 모드 변경
        function toggleViewMode() {
            viewMode = viewMode === 'table' ? 'grid' : 'table';
            const icon = document.querySelector('[onclick="toggleViewMode()"] i');
            icon.className = viewMode === 'table' ? 'fas fa-th-large' : 'fas fa-list';
            
            // 실제로는 그리드 뷰를 구현해야 함
            showNotification(`${viewMode === 'table' ? '테이블' : '그리드'} 보기로 변경되었습니다.`, 'info');
        }

        // 재고 내보내기
        function exportInventory() {
            // 실제로는 CSV 또는 Excel 내보내기 기능을 구현해야 함
            showNotification('재고 데이터 내보내기가 준비되었습니다.', 'info');
        }

        // 알림 표시
        function showNotification(message, type = 'info') {
            // 실제로는 토스트 알림 컴포넌트를 사용해야 함
            console.log(`${type}: ${message}`);
        }

        // 디바운스 함수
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
    </script>
</body>
</html>
