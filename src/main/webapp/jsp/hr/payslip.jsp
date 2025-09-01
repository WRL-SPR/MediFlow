<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>급여명세서</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <!-- MediFlow 통합 디자인 시스템 -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/design-system.css">
    
    <style>
        @media print {
            .no-print { display: none !important; }
            .payslip-container { 
                margin: 0 !important; 
                padding: 0 !important; 
                box-shadow: none !important;
            }
            body { 
                background: white !important; 
                font-size: 12px !important;
            }
        }
        
        .payslip-container {
            max-width: 800px;
            margin: var(--spacing-5) auto;
            background: var(--white);
            box-shadow: var(--shadow-xl);
            border-radius: var(--border-radius-lg);
            overflow: hidden;
        }
        
        .payslip-header {
            background: var(--bg-gradient-primary);
            color: var(--text-inverse);
            padding: var(--spacing-8);
            text-align: center;
        }
        
        .payslip-header h1 {
            margin: 0;
            font-size: var(--font-size-4xl);
            font-weight: var(--font-weight-bold);
        }
        
        .payslip-header p {
            margin: var(--spacing-2) 0 0 0;
            font-size: var(--font-size-lg);
            opacity: 0.9;
        }
        
        .payslip-body {
            padding: var(--spacing-10);
        }
        
        .employee-info {
            background: #f8f9fa;
            padding: 25px;
            border-radius: 8px;
            margin-bottom: 30px;
        }
        
        .info-row {
            display: flex;
            justify-content: space-between;
            margin-bottom: 15px;
            padding: 10px 0;
            border-bottom: 1px solid #e9ecef;
        }
        
        .info-row:last-child {
            border-bottom: none;
            margin-bottom: 0;
        }
        
        .info-label {
            font-weight: 600;
            color: #495057;
            min-width: 120px;
        }
        
        .info-value {
            color: #212529;
            text-align: right;
        }
        
        .salary-section {
            margin-bottom: 30px;
        }
        
        .section-title {
            font-size: 1.3rem;
            font-weight: 700;
            color: #0d6efd;
            margin-bottom: 20px;
            padding-bottom: 10px;
            border-bottom: 2px solid #0d6efd;
        }
        
        .salary-item {
            display: flex;
            justify-content: space-between;
            padding: 12px 0;
            border-bottom: 1px solid #e9ecef;
        }
        
        .salary-item:last-child {
            border-bottom: none;
        }
        
        .salary-label {
            font-weight: 500;
            color: #495057;
        }
        
        .salary-amount {
            font-weight: 600;
            color: #212529;
        }
        
        .total-row {
            background: #e7f3ff;
            padding: 15px;
            border-radius: 8px;
            margin-top: 20px;
            font-weight: 700;
            font-size: 1.1rem;
        }
        
        .deduction-amount {
            color: #dc3545;
        }
        
        .net-pay {
            color: #198754;
            font-size: 1.2rem;
        }
        
        .payslip-footer {
            background: #f8f9fa;
            padding: 20px 40px;
            text-align: center;
            color: #6c757d;
            font-size: 0.9rem;
        }
        
        .print-button {
            position: fixed;
            top: 20px;
            right: 20px;
            z-index: 1000;
        }
        
        .calculation-details {
            background: #fff3cd;
            border: 1px solid #ffeaa7;
            border-radius: 8px;
            padding: 20px;
            margin-top: 20px;
        }
        
        .calculation-details h6 {
            color: #856404;
            margin-bottom: 15px;
        }
        
        .detail-item {
            display: flex;
            justify-content: space-between;
            margin-bottom: 8px;
            font-size: 0.9rem;
        }
        
        .detail-label {
            color: #856404;
        }
        
        .detail-value {
            color: #495057;
            font-weight: 500;
        }
    </style>
</head>
<body class="bg-light">

<div class="print-button no-print">
    <button class="btn btn-primary" onclick="window.print()">
        <i class="fas fa-print me-2"></i>인쇄
    </button>
    <a href="${pageContext.request.contextPath}/hr/payroll" class="btn btn-secondary ms-2">
        <i class="fas fa-arrow-left me-2"></i>목록으로
    </a>
</div>

<div class="payslip-container">
    <!-- 급여명세서 헤더 -->
    <div class="payslip-header">
        <h1><i class="fas fa-file-invoice me-3"></i>급여명세서</h1>
        <p>${payroll.pay_year}년 ${payroll.pay_month}월</p>
    </div>
    
    <!-- 급여명세서 본문 -->
    <div class="payslip-body">
        <!-- 직원 정보 -->
        <div class="employee-info">
            <div class="info-row">
                <span class="info-label">사번</span>
                <span class="info-value">${payroll.emp_no}</span>
            </div>
            <div class="info-row">
                <span class="info-label">성명</span>
                <span class="info-value">${payroll.employee_name}</span>
            </div>
            <div class="info-row">
                <span class="info-label">부서</span>
                <span class="info-value">${payroll.dept_name}</span>
            </div>
            <div class="info-row">
                <span class="info-label">직책</span>
                <span class="info-value">${payroll.position_name}</span>
            </div>
            <div class="info-row">
                <span class="info-label">지급일</span>
                <span class="info-value">
                    <fmt:formatDate value="${payroll.created_date}" pattern="yyyy년 MM월 dd일" />
                </span>
            </div>
        </div>
        
        <!-- 급여 지급 내역 -->
        <div class="salary-section">
            <h5 class="section-title">
                <i class="fas fa-money-bill-wave me-2"></i>급여 지급 내역
            </h5>
            
            <div class="salary-item">
                <span class="salary-label">기본급</span>
                <span class="salary-amount">
                    <fmt:formatNumber value="${payroll.base_pay}" pattern="#,###" />원
                </span>
            </div>
            
            <div class="salary-item">
                <span class="salary-label">초과근무수당</span>
                <span class="salary-amount">
                    <fmt:formatNumber value="${payroll.overtime_pay}" pattern="#,###" />원
                </span>
            </div>
            
            <div class="salary-item">
                <span class="salary-label">상여금</span>
                <span class="salary-amount">
                    <fmt:formatNumber value="${payroll.bonus}" pattern="#,###" />원
                </span>
            </div>
            
            <div class="total-row">
                <div class="salary-item">
                    <span class="salary-label">지급 총액</span>
                    <span class="salary-amount">
                        <fmt:formatNumber value="${payroll.base_pay + payroll.overtime_pay + payroll.bonus}" pattern="#,###" />원
                    </span>
                </div>
            </div>
        </div>
        
        <!-- 공제 내역 -->
        <div class="salary-section">
            <h5 class="section-title">
                <i class="fas fa-minus-circle me-2"></i>공제 내역
            </h5>
            
            <div class="salary-item">
                <span class="salary-label">국민연금</span>
                <span class="salary-amount deduction-amount">
                    -<fmt:formatNumber value="${calculationDetails.nationalPension}" pattern="#,###" />원
                </span>
            </div>
            
            <div class="salary-item">
                <span class="salary-label">건강보험</span>
                <span class="salary-amount deduction-amount">
                    -<fmt:formatNumber value="${calculationDetails.healthInsurance}" pattern="#,###" />원
                </span>
            </div>
            
            <div class="salary-item">
                <span class="salary-label">고용보험</span>
                <span class="salary-amount deduction-amount">
                    -<fmt:formatNumber value="${calculationDetails.employmentInsurance}" pattern="#,###" />원
                </span>
            </div>
            
            <div class="salary-item">
                <span class="salary-label">소득세</span>
                <span class="salary-amount deduction-amount">
                    -<fmt:formatNumber value="${calculationDetails.incomeTax}" pattern="#,###" />원
                </span>
            </div>
            
            <div class="total-row">
                <div class="salary-item">
                    <span class="salary-label">공제 총액</span>
                    <span class="salary-amount deduction-amount">
                        -<fmt:formatNumber value="${payroll.total_deduction}" pattern="#,###" />원
                    </span>
                </div>
            </div>
        </div>
        
        <!-- 실수령액 -->
        <div class="salary-section">
            <div class="total-row" style="background: #d1ecf1; border: 2px solid #0d6efd;">
                <div class="salary-item">
                    <span class="salary-label">실수령액</span>
                    <span class="salary-amount net-pay">
                        <fmt:formatNumber value="${payroll.net_pay}" pattern="#,###" />원
                    </span>
                </div>
            </div>
        </div>
        
        <!-- 계산 상세 내역 -->
        <c:if test="${not empty calculationDetails}">
            <div class="calculation-details">
                <h6><i class="fas fa-calculator me-2"></i>계산 상세 내역</h6>
                
                <div class="detail-item">
                    <span class="detail-label">원본 기본급</span>
                    <span class="detail-value">
                        <fmt:formatNumber value="${calculationDetails.originalBaseSalary}" pattern="#,###" />원
                    </span>
                </div>
                
                <div class="detail-item">
                    <span class="detail-label">조정된 기본급 (근무일수 반영)</span>
                    <span class="detail-value">
                        <fmt:formatNumber value="${calculationDetails.adjustedBaseSalary}" pattern="#,###" />원
                        (${calculationDetails.workingDays}일 근무)
                    </span>
                </div>
                
                <div class="detail-item">
                    <span class="detail-label">시간당 임금</span>
                    <span class="detail-value">
                        <fmt:formatNumber value="${calculationDetails.hourlyRate}" pattern="#,###" />원
                    </span>
                </div>
                
                <div class="detail-item">
                    <span class="detail-label">초과근무시간</span>
                    <span class="detail-value">
                        ${calculationDetails.overtimeHours}시간
                    </span>
                </div>
                
                <div class="detail-item">
                    <span class="detail-label">총 급여 (공제 전)</span>
                    <span class="detail-value">
                        <fmt:formatNumber value="${calculationDetails.grossPay}" pattern="#,###" />원
                    </span>
                </div>
            </div>
        </c:if>
    </div>
    
    <!-- 급여명세서 푸터 -->
    <div class="payslip-footer">
        <p>
            <i class="fas fa-info-circle me-2"></i>
            본 명세서는 ${payroll.pay_year}년 ${payroll.pay_month}월 급여 지급 내역입니다.
        </p>
        <p>
            문의사항이 있으시면 인사부로 연락주시기 바랍니다.
        </p>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
