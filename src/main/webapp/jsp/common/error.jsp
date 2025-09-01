<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>오류 발생 - MediFlow</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <!-- MediFlow 통합 디자인 시스템 -->
    <link href="${pageContext.request.contextPath}/css/design-system.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/common.css" rel="stylesheet">
</head>
<body>
    <div class="container mt-5">
        <div class="row justify-content-center">
            <div class="col-md-8">
                <div class="card border-danger">
                    <div class="card-header bg-danger text-white">
                        <h4><i class="fas fa-exclamation-triangle"></i> 오류가 발생했습니다</h4>
                    </div>
                    <div class="card-body text-center">
                        <div class="mb-4">
                            <i class="fas fa-bug text-danger" style="font-size: 4rem;"></i>
                        </div>
                        
                        <c:choose>
                            <c:when test="${not empty param.message}">
                                <h5 class="text-danger">${param.message}</h5>
                            </c:when>
                            <c:when test="${not empty exception}">
                                <h5 class="text-danger">${exception.message}</h5>
                            </c:when>
                            <c:otherwise>
                                <h5 class="text-danger">알 수 없는 오류가 발생했습니다.</h5>
                            </c:otherwise>
                        </c:choose>
                        
                        <p class="text-muted mt-3">
                            문제가 지속되면 시스템 관리자에게 문의하세요.
                        </p>
                        
                        <div class="mt-4">
                            <a href="javascript:history.back()" class="btn btn-secondary me-2">
                                <i class="fas fa-arrow-left"></i> 이전 페이지
                            </a>
                            <a href="${pageContext.request.contextPath}/" class="btn btn-primary">
                                <i class="fas fa-home"></i> 홈으로
                            </a>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
