<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>품목 등록 | MediFlow</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/design-system.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/components.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
</head>
<body>
    <div class="container">
        <div class="page-header">
            <h1><i class="fas fa-plus me-2"></i>새 품목 등록</h1>
        </div>

        <c:if test="${not empty error}">
            <div class="alert alert-danger">
                <i class="fas fa-exclamation-triangle me-2"></i>
                ${error}
            </div>
        </c:if>

        <div class="card">
            <div class="card-header">
                <h5 class="card-title">품목 정보 입력</h5>
                <p class="card-subtitle">새로운 품목을 등록합니다</p>
            </div>
            <div class="card-body">
                <form id="itemForm" method="POST" action="${pageContext.request.contextPath}/inventory?action=add">
                    <div class="row">
                        <div class="col-md-6">
                            <div class="form-group mb-3">
                                <label for="itemCode" class="form-label">품목 코드 *</label>
                                <input type="text" class="form-control" id="itemCode" name="itemCode" 
                                       required placeholder="예: MED001">
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="form-group mb-3">
                                <label for="itemName" class="form-label">품목명 *</label>
                                <input type="text" class="form-control" id="itemName" name="itemName" 
                                       required placeholder="예: 아스피린">
                            </div>
                        </div>
                    </div>

                    <div class="row">
                        <div class="col-md-6">
                            <div class="form-group mb-3">
                                <label for="category" class="form-label">카테고리 *</label>
                                <input type="text" class="form-control" id="category" name="category" 
                                       required placeholder="예: 의약품">
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="form-group mb-3">
                                <label for="unit" class="form-label">단위</label>
                                <input type="text" class="form-control" id="unit" name="unit" 
                                       placeholder="예: TAB, EA">
                            </div>
                        </div>
                    </div>

                    <div class="form-group mb-3">
                        <label for="description" class="form-label">설명</label>
                        <textarea class="form-control" id="description" name="description" 
                                  rows="3" placeholder="품목에 대한 상세 설명"></textarea>
                    </div>

                    <div class="row">
                        <div class="col-md-4">
                            <div class="form-group mb-3">
                                <label for="unitCost" class="form-label">단가</label>
                                <input type="number" class="form-control" id="unitCost" name="unitCost" 
                                       step="0.01" min="0" placeholder="0.00">
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="form-group mb-3">
                                <label for="safetyStock" class="form-label">안전 재고</label>
                                <input type="number" class="form-control" id="safetyStock" name="safetyStock" 
                                       min="0" placeholder="10">
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="form-group mb-3">
                                <label for="currentStock" class="form-label">현재 재고</label>
                                <input type="number" class="form-control" id="currentStock" name="currentStock" 
                                       min="0" placeholder="0">
                            </div>
                        </div>
                    </div>

                    <div class="form-group mb-3">
                        <label for="location" class="form-label">보관 위치</label>
                        <input type="text" class="form-control" id="location" name="location" 
                               placeholder="예: A-01-01">
                    </div>

                    <div class="form-actions">
                        <button type="submit" class="btn btn-primary">
                            <i class="fas fa-save me-2"></i>등록
                        </button>
                        <a href="${pageContext.request.contextPath}/inventory?action=list" class="btn btn-outline ms-2">
                            <i class="fas fa-times me-2"></i>취소
                        </a>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <style>
        .container {
            max-width: 800px;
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
        
        .form-label {
            font-weight: var(--font-weight-medium);
            color: var(--text-primary);
        }
        
        .form-control {
            border: 1px solid var(--border-color-light);
            border-radius: var(--border-radius-md);
            padding: var(--spacing-3);
            transition: var(--transition-colors);
        }
        
        .form-control:focus {
            border-color: var(--primary-400);
            box-shadow: 0 0 0 3px var(--primary-100);
        }
        
        .form-actions {
            padding-top: var(--spacing-4);
            border-top: 1px solid var(--border-color-light);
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

    <script>
        // 폼 제출 시 유효성 검사
        document.getElementById('itemForm').addEventListener('submit', function(event) {
            const itemCode = document.getElementById('itemCode').value.trim();
            const itemName = document.getElementById('itemName').value.trim();
            const category = document.getElementById('category').value.trim();
            
            if (!itemCode || !itemName || !category) {
                event.preventDefault();
                alert('필수 항목을 모두 입력해주세요.');
                return false;
            }
            
            // 품목 코드 중복 확인 (간단한 형식 검사)
            if (!/^[A-Z0-9]{3,10}$/.test(itemCode)) {
                event.preventDefault();
                alert('품목 코드는 3-10자의 영문 대문자와 숫자만 사용 가능합니다.');
                return false;
            }
        });
    </script>
</body>
</html>
