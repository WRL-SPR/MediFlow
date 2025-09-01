<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<%@ include file="../common/header.jsp" %>

<div class="container-fluid mt-4">
    <div class="row">
        <div class="col-12">
            <div class="d-flex justify-content-between align-items-center mb-4">
                <h2><i class="fas fa-clock me-2 text-warning"></i>승인 대기 주문</h2>
                <div>
                    <button class="btn btn-success me-2" onclick="approveAllSelected()">
                        <i class="fas fa-check-double me-2"></i>선택 승인
                    </button>
                    <a href="${pageContext.request.contextPath}/order" class="btn btn-outline-secondary">
                        <i class="fas fa-arrow-left me-2"></i>주문관리 메인
                    </a>
                </div>
            </div>
            
            <!-- 요약 카드 -->
            <div class="row mb-4">
                <div class="col-md-3">
                    <div class="card bg-warning text-white">
                        <div class="card-body text-center">
                            <i class="fas fa-clock fa-2x mb-2"></i>
                            <h4 id="totalPending">0</h4>
                            <p class="mb-0">승인 대기</p>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="card bg-info text-white">
                        <div class="card-body text-center">
                            <i class="fas fa-calendar-day fa-2x mb-2"></i>
                            <h4 id="todayOrders">0</h4>
                            <p class="mb-0">오늘 주문</p>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="card bg-primary text-white">
                        <div class="card-body text-center">
                            <i class="fas fa-money-bill-wave fa-2x mb-2"></i>
                            <h4 id="totalAmount">0</h4>
                            <p class="mb-0">총 주문액</p>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="card bg-success text-white">
                        <div class="card-body text-center">
                            <i class="fas fa-check-circle fa-2x mb-2"></i>
                            <h4 id="approvedToday">0</h4>
                            <p class="mb-0">오늘 승인</p>
                        </div>
                    </div>
                </div>
            </div>
            
            <!-- 승인 대기 주문 목록 -->
            <div class="card">
                <div class="card-header">
                    <div class="d-flex justify-content-between align-items-center">
                        <h5 class="mb-0">승인 대기 주문 목록</h5>
                        <div class="form-check">
                            <input class="form-check-input" type="checkbox" id="selectAll" onchange="toggleSelectAll()">
                            <label class="form-check-label" for="selectAll">전체 선택</label>
                        </div>
                    </div>
                </div>
                <div class="card-body">
                    <div class="table-responsive">
                        <table class="table table-hover">
                            <thead class="table-light">
                                <tr>
                                    <th width="50">
                                        <input type="checkbox" class="form-check-input" id="headerCheckbox" onchange="toggleSelectAll()">
                                    </th>
                                    <th>주문번호</th>
                                    <th>요청자</th>
                                    <th>물품명</th>
                                    <th>수량</th>
                                    <th>단가</th>
                                    <th>총액</th>
                                    <th>요청일시</th>
                                    <th>우선순위</th>
                                    <th>작업</th>
                                </tr>
                            </thead>
                            <tbody id="pendingOrdersTableBody">
                                <!-- 동적으로 생성될 승인 대기 주문 목록 -->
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
const pendingOrders = [
    {
        id: 'ORD001',
        requester: '김간호사',
        itemName: '수술용 마스크',
        quantity: 500,
        unitPrice: 1500,
        totalAmount: 750000,
        requestTime: '2025-08-29 15:30',
        priority: '높음'
    },
    {
        id: 'ORD002',
        requester: '박의사',
        itemName: '일회용 장갑',
        quantity: 1000,
        unitPrice: 800,
        totalAmount: 800000,
        requestTime: '2025-08-29 14:45',
        priority: '중간'
    },
    {
        id: 'ORD003',
        requester: '이행정',
        itemName: '체온계',
        quantity: 5,
        unitPrice: 25000,
        totalAmount: 125000,
        requestTime: '2025-08-29 13:20',
        priority: '높음'
    },
    {
        id: 'ORD004',
        requester: '최약사',
        itemName: '소독제',
        quantity: 100,
        unitPrice: 1200,
        totalAmount: 120000,
        requestTime: '2025-08-29 12:15',
        priority: '낮음'
    }
];

// 페이지 로드 시 데이터 표시
document.addEventListener('DOMContentLoaded', function() {
    displayPendingOrders(pendingOrders);
    updateSummaryCards();
});

// 승인 대기 주문 목록 표시
function displayPendingOrders(orders) {
    const tbody = document.getElementById('pendingOrdersTableBody');
    tbody.innerHTML = '';
    
    orders.forEach(order => {
        const row = document.createElement('tr');
        const priorityClass = getPriorityClass(order.priority);
        
        row.innerHTML = `
            <td>
                <input type="checkbox" class="form-check-input order-checkbox" value="${order.id}">
            </td>
            <td><strong>${order.id}</strong></td>
            <td>${order.requester}</td>
            <td>${order.itemName}</td>
            <td>${order.quantity.toLocaleString()}개</td>
            <td>${order.unitPrice.toLocaleString()}원</td>
            <td><strong>${order.totalAmount.toLocaleString()}원</strong></td>
            <td><small class="text-muted">${order.requestTime}</small></td>
            <td><span class="badge ${priorityClass}">${order.priority}</span></td>
            <td>
                <button class="btn btn-sm btn-success me-1" onclick="approveOrder('${order.id}')">
                    <i class="fas fa-check"></i> 승인
                </button>
                <button class="btn btn-sm btn-danger me-1" onclick="rejectOrder('${order.id}')">
                    <i class="fas fa-times"></i> 거절
                </button>
                <button class="btn btn-sm btn-outline-info" onclick="viewOrderDetail('${order.id}')">
                    <i class="fas fa-eye"></i>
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
    document.getElementById('totalPending').textContent = pendingOrders.length;
    document.getElementById('todayOrders').textContent = pendingOrders.length;
    
    const totalAmount = pendingOrders.reduce((sum, order) => sum + order.totalAmount, 0);
    document.getElementById('totalAmount').textContent = (totalAmount / 10000).toFixed(1) + '만원';
    
    document.getElementById('approvedToday').textContent = Math.floor(Math.random() * 5) + 1;
}

// 전체 선택/해제
function toggleSelectAll() {
    const headerCheckbox = document.getElementById('headerCheckbox');
    const orderCheckboxes = document.querySelectorAll('.order-checkbox');
    
    orderCheckboxes.forEach(checkbox => {
        checkbox.checked = headerCheckbox.checked;
    });
}

// 선택된 주문 승인
function approveAllSelected() {
    const selectedOrders = document.querySelectorAll('.order-checkbox:checked');
    
    if (selectedOrders.length === 0) {
        alert('승인할 주문을 선택해주세요.');
        return;
    }
    
    if (confirm(`선택된 ${selectedOrders.length}개 주문을 모두 승인하시겠습니까?`)) {
        selectedOrders.forEach(checkbox => {
            approveOrder(checkbox.value);
        });
    }
}

// 개별 주문 승인
function approveOrder(orderId) {
    if (confirm(`주문 ${orderId}를 승인하시겠습니까?`)) {
        alert(`주문 ${orderId}가 승인되었습니다.`);
        // 실제로는 서버에 승인 요청을 보내야 함
    }
}

// 주문 거절
function rejectOrder(orderId) {
    const reason = prompt('거절 사유를 입력하세요:');
    if (reason) {
        alert(`주문 ${orderId}가 거절되었습니다. 사유: ${reason}`);
        // 실제로는 서버에 거절 요청을 보내야 함
    }
}

// 주문 상세 보기
function viewOrderDetail(orderId) {
    alert(`주문 ${orderId}의 상세 정보를 보여줍니다.`);
}
</script>

<%@ include file="../common/footer.jsp" %>
