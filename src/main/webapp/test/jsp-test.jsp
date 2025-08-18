<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<c:set var="pageTitle" value="JSP/JSTL 테스트" scope="request"/>
<jsp:include page="../jsp/common/header.jsp"/>

<div class="row">
    <div class="col-12">
        <div class="card shadow-lg">
            <div class="card-header bg-primary">
                <h4><i class="fas fa-code me-2"></i>JSP/JSTL 전문 테스트 페이지</h4>
                <small><i class="fas fa-shield-check me-1"></i>의료 시스템 전용 | <i class="fas fa-cog me-1"></i>Jakarta EE 9 기반</small>
            </div>
            <div class="card-body">
                
                <!-- 개선된 실시간 카운터 -->
                <div class="test-counter">
                    <div class="row">
                        <div class="col-md-3 col-6">
                            <h3><i class="fas fa-eye me-2"></i><c:out value="${sessionScope.pageViews + 1}" default="1"/></h3>
                            <small>페이지 조회수</small>
                        </div>
                        <div class="col-md-3 col-6">
                            <h3><i class="fas fa-clock me-2"></i><fmt:formatDate value="${currentTime}" pattern="HH:mm:ss"/></h3>
                            <small>현재 시간</small>
                        </div>
                        <div class="col-md-3 col-6">
                            <h3><i class="fas fa-dice me-2"></i>${randomNumber}</h3>
                            <small>테스트 숫자</small>
                        </div>
                        <div class="col-md-3 col-6">
                            <h3><i class="fas fa-database me-2"></i>${fn:length(testList)}</h3>
                            <small>데이터 항목</small>
                        </div>
                    </div>
                </div>
                
                <!-- JSTL Core 태그 테스트 -->
                <div class="card test-section">
                    <div class="card-header">
                        <h5><i class="fas fa-check-circle me-2"></i>JSTL Core 태그 검증</h5>
                    </div>
                    <div class="card-body">
                        <div class="row">
                            <div class="col-lg-6">
                                <div class="alert alert-medical">
                                    <h6><i class="fas fa-info-circle me-2 text-primary"></i>기본 정보</h6>
                                    <p><strong>테스트 메시지:</strong> <code>&lt;c:out&gt;</code><br>
                                       <span class="text-muted">Jakarta JSTL이 정상적으로 작동합니다!</span></p>
                                    <p><strong>포맷된 현재 시간:</strong> <code>&lt;fmt:formatDate&gt;</code><br>
                                       <span class="text-success"><fmt:formatDate value="${currentTime}" pattern="yyyy년 MM월 dd일 HH:mm:ss"/></span></p>
                                    <p><strong>숫자 포맷:</strong> <code>&lt;fmt:formatNumber&gt;</code><br>
                                       <span class="text-info"><fmt:formatNumber value="${randomNumber}" pattern="###,###"/></span></p>
                                </div>
                            </div>
                            <div class="col-lg-6">
                                <div class="alert alert-medical-warning">
                                    <h6><i class="fas fa-functions me-2 text-warning"></i>Functions 태그 테스트</h6>
                                    <p><strong>문자열 길이:</strong> <code>&lt;fn:length&gt;</code><br>
                                       <span class="text-muted">"Jakarta JSTL"의 길이는 ${fn:length("Jakarta JSTL")}자</span></p>
                                    <p><strong>대문자 변환:</strong> <code>&lt;fn:toUpperCase&gt;</code><br>
                                       <span class="text-primary">${fn:toUpperCase("mediflow")}</span></p>
                                    <p><strong>부분 문자열:</strong> <code>&lt;fn:substring&gt;</code><br>
                                       <span class="text-success">${fn:substring("MediFlow System", 0, 8)}...</span></p>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                
                <!-- 고급 조건문 테스트 -->
                <div class="card test-section">
                    <div class="card-header">
                        <h5><i class="fas fa-code-branch me-2"></i>조건문 및 분기 처리</h5>
                    </div>
                    <div class="card-body">
                        <div class="row">
                            <div class="col-lg-8">
                                <!-- 기본 조건 확인 -->
                                <c:if test="${randomNumber > 500}">
                                    <div class="alert alert-medical-success">
                                        <span class="status-indicator active"></span>
                                        <strong>조건 충족:</strong> 테스트 숫자 ${randomNumber}이(가) 기준값 500을 초과합니다
                                        <br><small class="text-muted">조건식: <code>${randomNumber} &gt; 500</code></small>
                                    </div>
                                </c:if>
                                
                                <!-- 의료 시스템용 5단계 분류 -->
                                <div class="mb-3">
                                    <h6><i class="fas fa-thermometer-half me-2"></i>의료용 수치 분류 시스템</h6>
                                    <div class="d-flex align-items-center gap-3 flex-wrap">
                                        <c:choose>
                                            <c:when test="${randomNumber < 200}">
                                                <span class="badge badge-medical badge-level-1">
                                                    <i class="fas fa-exclamation-triangle me-1"></i>위험 (${randomNumber})
                                                </span>
                                                <small class="text-danger">즉시 조치 필요 범위: 0-199</small>
                                            </c:when>
                                            <c:when test="${randomNumber < 400}">
                                                <span class="badge badge-medical badge-level-2">
                                                    <i class="fas fa-exclamation me-1"></i>주의 (${randomNumber})
                                                </span>
                                                <small class="text-warning">모니터링 필요 범위: 200-399</small>
                                            </c:when>
                                            <c:when test="${randomNumber < 600}">
                                                <span class="badge badge-medical badge-level-3">
                                                    <i class="fas fa-check me-1"></i>정상 (${randomNumber})
                                                </span>
                                                <small class="text-info">표준 범위: 400-599</small>
                                            </c:when>
                                            <c:when test="${randomNumber < 800}">
                                                <span class="badge badge-medical badge-level-4">
                                                    <i class="fas fa-thumbs-up me-1"></i>양호 (${randomNumber})
                                                </span>
                                                <small class="text-success">권장 범위: 600-799</small>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge badge-medical badge-level-5">
                                                    <i class="fas fa-crown me-1"></i>최우수 (${randomNumber})
                                                </span>
                                                <small class="text-dark">최적 범위: 800-999</small>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>
                            </div>
                            <div class="col-lg-4">
                                <div class="card bg-light">
                                    <div class="card-body text-center">
                                        <h6><i class="fas fa-chart-line me-2"></i>수치 시각화</h6>
                                        <div class="progress progress-medical mb-2" style="height: 12px;">
                                            <div class="progress-bar" style="width: ${randomNumber/10}%" role="progressbar">
                                                ${randomNumber/10}%
                                            </div>
                                        </div>
                                        <small class="text-muted">최대값 1000 기준</small>
                                        <div class="mt-3">
                                            <div class="text-primary" style="font-size: 2rem; font-weight: 700;">
                                                ${randomNumber}
                                            </div>
                                            <small>현재 측정값</small>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                
                <!-- 반복문 및 데이터 처리 테스트 -->
                <div class="card test-section">
                    <div class="card-header">
                        <h5><i class="fas fa-repeat me-2"></i>반복문 및 데이터 처리</h5>
                    </div>
                    <div class="card-body">
                        <div class="table-responsive">
                            <table class="table table-medical">
                                <thead>
                                    <tr>
                                        <th width="8%"><i class="fas fa-hashtag me-1"></i>순번</th>
                                        <th width="12%"><i class="fas fa-id-badge me-1"></i>ID</th>
                                        <th width="25%"><i class="fas fa-tag me-1"></i>항목명</th>
                                        <th width="15%"><i class="fas fa-toggle-on me-1"></i>상태</th>
                                        <th width="20%"><i class="fas fa-info-circle me-1"></i>반복 정보</th>
                                        <th width="20%"><i class="fas fa-flag me-1"></i>조건부 표시</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="item" items="${testList}" varStatus="status">
                                        <tr>
                                            <td>
                                                <span class="badge badge-medical ${status.first ? 'badge-level-4' : status.last ? 'badge-level-1' : 'badge-level-3'}">
                                                    ${status.count}
                                                </span>
                                            </td>
                                            <td>
                                                <code style="font-weight: 600;">${item.id}</code>
                                            </td>
                                            <td>
                                                <strong>${item.name}</strong>
                                                <c:if test="${fn:contains(fn:toLowerCase(item.name), '1')}">
                                                    <i class="fas fa-star text-warning ms-1" title="특별 항목"></i>
                                                </c:if>
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${item.status == 'ACTIVE'}">
                                                        <span class="status-indicator active"></span>
                                                        <span class="badge badge-medical badge-level-4">활성</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="status-indicator inactive"></span>
                                                        <span class="badge badge-medical badge-level-5">비활성</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
                                                <small class="text-muted">
                                                    <i class="fas fa-sort-numeric-up me-1"></i><strong>인덱스:</strong> ${status.index}<br>
                                                    <i class="fas fa-list-ol me-1"></i><strong>진행률:</strong> ${status.count}/${fn:length(testList)}
                                                </small>
                                            </td>
                                            <td>
                                                <div class="d-flex gap-1 flex-wrap">
                                                    <c:if test="${status.first}">
                                                        <span class="badge badge-medical badge-level-4">시작</span>
                                                    </c:if>
                                                    <c:if test="${status.last}">
                                                        <span class="badge badge-medical badge-level-1">끝</span>
                                                    </c:if>
                                                    <c:if test="${status.index % 2 == 0}">
                                                        <span class="badge badge-medical badge-level-3">짝수</span>
                                                    </c:if>
                                                </div>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                        
                        <!-- 통계 정보 -->
                        <div class="row mt-4">
                            <div class="col-md-6">
                                <div class="alert alert-medical-info">
                                    <h6><i class="fas fa-chart-bar me-2"></i>데이터 통계</h6>
                                    <c:set var="activeCount" value="0"/>
                                    <c:forEach var="item" items="${testList}">
                                        <c:if test="${item.status == 'ACTIVE'}">
                                            <c:set var="activeCount" value="${activeCount + 1}"/>
                                        </c:if>
                                    </c:forEach>
                                    <div class="row text-center">
                                        <div class="col-4">
                                            <div class="text-primary" style="font-size: 1.5rem; font-weight: 700;">${fn:length(testList)}</div>
                                            <small>전체 항목</small>
                                        </div>
                                        <div class="col-4">
                                            <div class="text-success" style="font-size: 1.5rem; font-weight: 700;">${activeCount}</div>
                                            <small>활성 항목</small>
                                        </div>
                                        <div class="col-4">
                                            <div class="text-secondary" style="font-size: 1.5rem; font-weight: 700;">${fn:length(testList) - activeCount}</div>
                                            <small>비활성 항목</small>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="alert alert-medical-success">
                                    <h6><i class="fas fa-code me-2"></i>사용된 JSTL 태그</h6>
                                    <div class="d-flex flex-wrap gap-2">
                                        <code>&lt;c:forEach&gt;</code>
                                        <code>&lt;c:if&gt;</code>
                                        <code>&lt;c:choose&gt;</code>
                                        <code>&lt;c:set&gt;</code>
                                        <code>&lt;fn:length&gt;</code>
                                        <code>&lt;fn:contains&gt;</code>
                                        <code>&lt;fmt:formatDate&gt;</code>
                                        <code>&lt;fmt:formatNumber&gt;</code>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                
                <!-- 세션 및 시스템 정보 -->
                <div class="card test-section">
                    <div class="card-header">
                        <h5><i class="fas fa-server me-2"></i>세션 및 시스템 환경</h5>
                    </div>
                    <div class="card-body">
                        <div class="row">
                            <div class="col-lg-6">
                                <div class="card h-100 border-primary">
                                    <div class="card-header bg-light">
                                        <h6><i class="fas fa-user-shield me-2 text-primary"></i>세션 상태</h6>
                                    </div>
                                    <div class="card-body">
                                        <c:choose>
                                            <c:when test="${not empty sessionScope.username}">
                                                <div class="alert alert-medical-success">
                                                    <span class="status-indicator active"></span>
                                                    <strong>인증된 사용자</strong><br>
                                                    <table class="table table-sm table-borderless mt-2">
                                                        <tr>
                                                            <td><strong>사용자명:</strong></td>
                                                            <td><span class="badge badge-medical badge-level-4">${sessionScope.username}</span></td>
                                                        </tr>
                                                        <tr>
                                                            <td><strong>권한 레벨:</strong></td>
                                                            <td><span class="badge badge-medical badge-level-3">${sessionScope.userRole}</span></td>
                                                        </tr>
                                                        <tr>
                                                            <td><strong>세션 ID:</strong></td>
                                                            <td><code style="font-size: 0.8rem;">${fn:substring(pageContext.session.id, 0, 12)}...</code></td>
                                                        </tr>
                                                    </table>
                                                </div>
                                            </c:when>
                                            <c:otherwise>
                                                <div class="alert alert-medical-warning">
                                                    <span class="status-indicator inactive"></span>
                                                    <strong>게스트 세션</strong><br>
                                                    <small class="text-muted">익명 사용자: <code>${fn:substring(pageContext.session.id, 0, 8)}...</code></small>
                                                </div>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>
                            </div>
                            <div class="col-lg-6">
                                <div class="card h-100 border-info">
                                    <div class="card-header bg-light">
                                        <h6><i class="fas fa-cog me-2 text-info"></i>시스템 환경</h6>
                                    </div>
                                    <div class="card-body">
                                        <table class="table table-sm">
                                            <tr>
                                                <td><i class="fas fa-folder me-1 text-primary"></i><strong>컨텍스트:</strong></td>
                                                <td><code>${pageContext.request.contextPath}</code></td>
                                            </tr>
                                            <tr>
                                                <td><i class="fas fa-server me-1 text-success"></i><strong>서버 정보:</strong></td>
                                                <td><small>${pageContext.servletContext.serverInfo}</small></td>
                                            </tr>
                                            <tr>
                                                <td><i class="fas fa-link me-1 text-info"></i><strong>요청 URI:</strong></td>
                                                <td><small>${pageContext.request.requestURI}</small></td>
                                            </tr>
                                            <tr>
                                                <td><i class="fas fa-method me-1 text-warning"></i><strong>HTTP 메서드:</strong></td>
                                                <td><span class="badge badge-medical badge-level-2">${pageContext.request.method}</span></td>
                                            </tr>
                                        </table>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                
                <!-- 액션 버튼들 -->
                <div class="d-flex gap-2 flex-wrap justify-content-between">
                    <div>
                        <a href="${pageContext.request.contextPath}/test" class="btn btn-medical btn-medical-outline">
                            <i class="fas fa-arrow-left me-1"></i>시스템 테스트
                        </a>
                        <a href="${pageContext.request.contextPath}/" class="btn btn-medical btn-medical-outline">
                            <i class="fas fa-home me-1"></i>메인 페이지
                        </a>
                    </div>
                    <div>
                        <button onclick="location.reload()" class="btn btn-medical btn-medical-primary">
                            <i class="fas fa-redo me-1"></i>새로고침
                        </button>
                        <button onclick="printPage()" class="btn btn-medical btn-medical-outline">
                            <i class="fas fa-print me-1"></i>출력
                        </button>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- 추가 JavaScript -->
<script>
// 페이지뷰 카운터 업데이트 (세션에 저장)
<c:if test="${empty sessionScope.pageViews}">
    <c:set var="newPageViews" value="1" scope="session"/>
</c:if>
<c:if test="${not empty sessionScope.pageViews}">
    <c:set var="newPageViews" value="${sessionScope.pageViews + 1}" scope="session"/>
</c:if>

// 출력 기능
function printPage() {
    const originalTitle = document.title;
    document.title = 'MediFlow JSP JSTL 테스트 결과';
    window.print();
    document.title = originalTitle;
}

// 실시간 시간 업데이트
function updateCurrentTime() {
    const timeElements = document.querySelectorAll('.current-time-live');
    if (timeElements.length > 0) {
        const now = new Date();
        const timeString = now.toLocaleTimeString('ko-KR');
        timeElements.forEach(el => el.textContent = timeString);
    }
}

// 페이지 로드 완료 시 초기화
document.addEventListener('DOMContentLoaded', function() {
    console.log('🏥 MediFlow JSP/JSTL 테스트 페이지 로드 완료');
    console.log('✅ 테스트된 JSTL 태그: c:if, c:choose, c:forEach, c:set, fn:*, fmt:*');
    console.log('🎨 적용된 디자인: 의료 시스템 전용 색상 팔레트');
    
    // 통계 애니메이션
    const statNumbers = document.querySelectorAll('[style*="font-size: 1.5rem"]');
    statNumbers.forEach((stat, index) => {
        stat.style.opacity = '0';
        stat.style.transform = 'translateY(20px)';
        
        setTimeout(() => {
            stat.style.transition = 'all 0.6s ease';
            stat.style.opacity = '1';
            stat.style.transform = 'translateY(0)';
        }, index * 200);
    });
});
</script>

<jsp:include page="../jsp/common/footer.jsp"/>
