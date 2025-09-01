<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<%@ include file="../common/header.jsp" %>

<div class="container-fluid mt-4">
    <div class="row">
        <div class="col-12">
            <div class="d-flex justify-content-between align-items-center mb-4">
                <h2><i class="fas fa-exclamation-triangle me-2 text-warning"></i>재고 부족 물품</h2>
                <div>
                    <button class="btn btn-warning me-2" onclick="exportLowStockList()">
                        <i class="fas fa-download me-2"></i>목록 내보내기
                    </button>
                    <a href="${pageContext.request.contextPath}/inventory" class="btn btn-outline-secondary">
                        <i class="fas fa-arrow-left me-2"></i>재고관리 메인
                    </a>
                </div>
            </div>
            
            <!-- 요약 카드 -->
            <div class="row mb-4">
                <div class="col-md-3">
                    <div class="card bg-warning text-white">
                        <div class="card-body text-center">
                            <i class="fas fa-exclamation-triangle fa-2x mb-2"></i>
                            <h4 id="totalLowStock">0</h4>
                            <p class="mb-0">재고 부족 물품</p>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="card bg-danger text-white">
                        <div class="card-body text-center">
                            <i class="fas fa-times-circle fa-2x mb-2"></i>
                            <h4 id="totalOutOfStock">0</h4>
                            <p class="mb-0">품절 물품</p>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="card bg-info text-white">
                        <div class="card-body text-center">
                            <i class="fas fa-clock fa-2x mb-2"></i>
                            <h4 id="totalPendingOrders">0</h4>
                            <p class="mb-0">대기 주문</p>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="card bg-success text-white">
                        <div class="card-body text-center">
                            <i class="fas fa-check-circle fa-2x mb-2"></i>
                            <h4 id="totalResolved">0</h4>
                            <p class="mb-0">해결 완료</p>
                        </div>
                    </div>
                </div>
            </div>
            
            <!-- 재고 부족 물품 목록 -->
            <div class="card">
                <div class="card-header">
                    <h5 class="mb-0">재고 부족 물품 목록</h5>
                </div>
                <div class="card-body">
                    <div class="table-responsive">
                        <table class="table table-hover">
                            <thead class="table-light">
                                <tr>
                                    <th>물품코드</th>
                                    <th>물품명</th>
                                    <th>카테고리</th>
                                    <th>현재 재고</th>
                                    <th>안전 재고</th>
                                    <th>부족량</th>
                                    <th>우선순위</th>
                                    <th>마지막 알림</th>
                                    <th>작업</th>
                                </tr>
                            </thead>
                            <tbody id="lowStockTableBody">
                                <!-- 동적으로 생성될 재고 부족 물품 목록 -->
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
// 샘플 데이터 (실제로는 서버에서 가져와야 함)
const lowStockItems = [
    {
        code: 'ITEM002',
        name: '일회용 장갑',
        category: '소모품',
        currentStock: 25,
        safetyStock: 100,
        shortage: 75,
        priority: '높음',
        lastAlert: '2025-08-29 15:30'
    },
    {
        code: 'ITEM003',
        name: '체온계',
        category: '장비',
        currentStock: 8,
        safetyStock: 10,
        shortage: 2,
        priority: '중간',
        lastAlert: '2025-08-29 14:45'
    },
    {
        code: 'ITEM004',
        name: '수술용 마스크',
        category: '의료용품',
        currentStock: 0,
        safetyStock: 50,
        shortage: 50,
        priority: '높음',
        lastAlert: '2025-08-29 13:20'
    },
    {
        code: 'ITEM005',
        name: '일회용 주사기',
        category: '소모품',
        currentStock: 15,
        safetyStock: 80,
        shortage: 65,
        priority: '높음',
        lastAlert: '2025-08-29 12:15'
    }
];

// 페이지 로드 시 데이터 표시
document.addEventListener('DOMContentLoaded', function() {
    displayLowStockItems(lowStockItems);
    updateSummaryCards();
});

// 재고 부족 물품 목록 표시
function displayLowStockItems(items) {
    const tbody = document.getElementById('lowStockTableBody');
    tbody.innerHTML = '';
    
    items.forEach(item => {
        const row = document.createElement('tr');
        const priorityClass = getPriorityClass(item.priority);
        const stockStatus = item.currentStock === 0 ? '품절' : '부족';
        const stockClass = item.currentStock === 0 ? 'bg-danger' : 'bg-warning';
        
        row.innerHTML = `
            <td><strong>${item.code}</strong></td>
            <td>${item.name}</td>
            <td><span class="badge bg-secondary">${item.category}</span></td>
            <td>
                <span class="badge ${stockClass}">${item.currentStock}개</span>
            </td>
            <td>${item.safetyStock}개</td>
            <td><span class="text-danger fw-bold">${item.shortage}개</span></td>
            <td><span class="badge ${priorityClass}">${item.priority}</span></td>
            <td><small class="text-muted">${item.lastAlert}</small></td>
            <td>
                <button class="btn btn-sm btn-primary me-1" onclick="orderItem('${item.code}')">
                    <i class="fas fa-shopping-cart"></i> 주문
                </button>
                <button class="btn btn-sm btn-outline-info me-1" onclick="viewHistory('${item.code}')">
                    <i class="fas fa-history"></i>
                </button>
                <button class="btn btn-sm btn-outline-warning" onclick="adjustStock('${item.code}')">
                    <i class="fas fa-plus-minus"></i>
                </button>
            </td>
        `;
        tbody.appendChild(row);
    });
}

// 우선순위에 따른 배지 클래스 반환
function getPriorityClass(priority) {
    switch(priority) {
        case '높음':
            return 'bg-danger';
        case '중간':
            return 'bg-warning';
        case '낮음':
            return 'bg-info';
        default:
            return 'bg-secondary';
    }
}

// 요약 카드 업데이트
function updateSummaryCards() {
    const lowStockCount = lowStockItems.filter(item => item.currentStock > 0 && item.currentStock < item.safetyStock).length;
    const outOfStockCount = lowStockItems.filter(item => item.currentStock === 0).length;
    const pendingOrdersCount = Math.floor(Math.random() * 10) + 5; // 샘플 데이터
    const resolvedCount = Math.floor(Math.random() * 20) + 10; // 샘플 데이터
    
    document.getElementById('totalLowStock').textContent = lowStockCount;
    document.getElementById('totalOutOfStock').textContent = outOfStockCount;
    document.getElementById('totalPendingOrders').textContent = pendingOrdersCount;
    document.getElementById('totalResolved').textContent = resolvedCount;
}

// 물품 주문
function orderItem(code) {
    alert(`물품 ${code}를 주문합니다.`);
}

// 입출고 내역 보기
function viewHistory(code) {
    alert(`물품 ${code}의 입출고 내역을 보여줍니다.`);
}

// 재고 조정
function adjustStock(code) {
    alert(`물품 ${code}의 재고를 조정합니다.`);
}

// 목록 내보내기
function exportLowStockList() {
    alert('재고 부족 물품 목록을 엑셀로 내보냅니다.');
}
</script>

<%@ include file="../common/footer.jsp" %>
