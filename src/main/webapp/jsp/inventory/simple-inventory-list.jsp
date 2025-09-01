<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>재고 목록 | MediFlow</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/design-system.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/components.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
</head>
<body>
    <div class="container">
        <div class="page-header">
            <h1><i class="fas fa-boxes me-2"></i>재고 목록</h1>
        </div>

        <c:if test="${not empty error}">
            <div class="alert alert-danger">
                <i class="fas fa-exclamation-triangle me-2"></i>
                ${error}
            </div>
        </c:if>

        <div class="card">
            <div class="card-header">
                <h5 class="card-title">재고 현황</h5>
                <p class="card-subtitle">전체 재고 항목 목록</p>
            </div>
            <div class="card-body">
                <c:choose>
                    <c:when test="${not empty inventoryList and inventoryList.size() > 0}">
                        <div class="table-responsive">
                            <table class="table table-hover">
                                <thead>
                                    <tr>
                                        <th>재고 ID</th>
                                        <th>품목 ID</th>
                                        <th>품목명</th>
                                        <th>현재 재고</th>
                                        <th>예약 재고</th>
                                        <th>위치</th>
                                        <th>부서</th>
                                        <th>마지막 업데이트</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="item" items="${inventoryList}">
                                        <tr>
                                            <td>${item.inventoryId}</td>
                                            <td>${item.itemId}</td>
                                            <td>${item.itemName}</td>
                                            <td>
                                                <span class="badge ${item.currentStock > 10 ? 'bg-success' : 'bg-warning'}">
                                                    ${item.currentStock}
                                                </span>
                                            </td>
                                            <td>0</td>
                                            <td>${item.location}</td>
                                            <td>${item.updatedByName}</td>
                                            <td>
                                                <c:if test="${not empty item.lastUpdated}">
                                                    <fmt:formatDate value="${item.lastUpdated}" pattern="yyyy-MM-dd HH:mm"/>
                                                </c:if>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                        <div class="mt-3">
                            <p class="text-muted">총 ${inventoryList.size()}개의 재고 항목이 있습니다.</p>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="text-center py-5">
                            <i class="fas fa-box-open fa-3x text-muted mb-3"></i>
                            <p class="text-muted">재고 항목이 없습니다.</p>
                            <c:if test="${not empty error}">
                                <p class="text-danger small">오류: ${error}</p>
                            </c:if>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>

        <div class="mt-4">
            <a href="${pageContext.request.contextPath}/inventory" class="btn btn-outline">
                <i class="fas fa-arrow-left me-2"></i>뒤로가기
            </a>
        </div>
    </div>

    <style>
        .container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 2rem;
        }
        
        .page-header {
            margin-bottom: 2rem;
        }
        
        .page-header h1 {
            color: var(--primary-600);
            margin: 0;
        }
        
        .badge {
            font-size: 0.875rem;
            padding: 0.5rem 0.75rem;
        }
        
        .table th {
            background: var(--bg-secondary);
            font-weight: var(--font-weight-semibold);
        }
        
        .alert {
            padding: 1rem;
            border-radius: var(--border-radius-md);
            margin-bottom: 1.5rem;
        }
        
        .alert-danger {
            background: var(--danger-50);
            border: 1px solid var(--danger-200);
            color: var(--danger-700);
        }
    </style>
</body>
</html>
