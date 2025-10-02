package com.mediflow.controller.hr;

import com.mediflow.dao.EmployeeDAO;
import com.mediflow.dao.PayrollDAO;
import com.mediflow.dao.DataAuditLogDAO;
import com.mediflow.dao.DepartmentDAO;
import com.mediflow.model.User;
import com.mediflow.model.Payroll;
import com.mediflow.model.Department;
import com.mediflow.model.DataAuditLog;
import com.mediflow.util.SessionUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import com.google.gson.Gson;

public class PayrollServlet extends HttpServlet {

    private PayrollDAO payrollDAO;
    private EmployeeDAO employeeDAO;
    private DataAuditLogDAO dataAuditLogDAO;
    private DepartmentDAO departmentDAO;

    @Override
    public void init() {
        System.out.println("=== PayrollServlet 초기화 시작 ===");
        
        try {
            this.payrollDAO = new PayrollDAO();
            this.employeeDAO = new EmployeeDAO();
            this.dataAuditLogDAO = new DataAuditLogDAO();
            this.departmentDAO = new DepartmentDAO();
            
            System.out.println("DAO 객체 생성 완료");
            System.out.println("- payrollDAO: " + (this.payrollDAO != null ? "생성됨" : "null"));
            System.out.println("- employeeDAO: " + (this.employeeDAO != null ? "생성됨" : "null"));
            System.out.println("- dataAuditLogDAO: " + (this.dataAuditLogDAO != null ? "생성됨" : "null"));
            
            System.out.println("=== PayrollServlet 초기화 완료 ===");
            
        } catch (Exception e) {
            System.err.println("PayrollServlet 초기화 중 오류 발생: " + e.getMessage());
            e.printStackTrace();
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        System.out.println("=== PayrollServlet doGet 호출 ===");
        System.out.println("요청 URL: " + req.getRequestURL());
        System.out.println("쿼리 문자열: " + req.getQueryString());
        
        // DAO 객체 null 체크
        if (this.employeeDAO == null || this.payrollDAO == null) {
            System.err.println("DAO 객체가 초기화되지 않았습니다!");
            resp.setContentType("text/html; charset=UTF-8");
            resp.getWriter().write("<h1>서버 오류</h1><p>데이터베이스 연결이 초기화되지 않았습니다.</p>");
            return;
        }

        String action = req.getParameter("action");
        if (action != null) action = action.trim().toLowerCase();

        System.out.println("처리할 action: [" + action + "]");

        try {
            switch (action == null ? "" : action) {
                case "calculate" -> calculatePayroll(req, resp);
                case "calculateworkingdays" -> calculateWorkingDays(req, resp);
                case "save" -> savePayroll(req, resp);
                case "list" -> showPayrollList(req, resp);
                case "detail" -> showPayrollDetail(req, resp);
                case "edit" -> showPayrollEdit(req, resp);
                case "update" -> updatePayroll(req, resp);
                case "delete" -> deletePayroll(req, resp);
                case "approve" -> approvePayroll(req, resp);
                case "approveall" -> approveAllPayrolls(req, resp);
                case "markaspaid" -> markAsPaid(req, resp);
                case "payslip" -> generatePayslip(req, resp);
                case "exportpdf" -> exportPDF(req, resp); // 추가된 기능
                case "generatepayroll" -> generatePayroll(req, resp); // 추가된 기능
                case "generateallpayrolls" -> generateAllPayrolls(req, resp); // 일괄 급여 생성
                default -> {
                    System.out.println("기본 급여 목록 페이지로 이동");
                    showPayrollList(req, resp);
                }
            }
        } catch (Exception e) {
            System.err.println("PayrollServlet doGet 처리 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            // 응답이 이미 커밋되었는지 확인
            if (!resp.isCommitted()) {
                req.setAttribute("errorMessage", "페이지 처리 중 오류가 발생했습니다: " + e.getMessage());
                req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
            } else {
                resp.setContentType("text/html; charset=UTF-8");
                resp.getWriter().write("<h1>오류 발생</h1><p>" + e.getMessage() + "</p>");
            }
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        doGet(req, resp);
    }

    /**
     * 근무일수 자동 계산
     */
    private void calculateWorkingDays(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        System.out.println("=== 근무일수 자동 계산 요청 처리 ===");
        
        try {
            // 파라미터 파싱
            Long employeeId = parseLongParameter(req, "employeeId");
            Integer payYear = parseIntParameter(req, "payYear");
            Integer payMonth = parseIntParameter(req, "payMonth");

            // 기본값 설정
            if (payYear == null) payYear = LocalDate.now().getYear();
            if (payMonth == null) payMonth = LocalDate.now().getMonthValue();

            System.out.println("근무일수 계산 파라미터:");
            System.out.println("- employeeId: " + employeeId);
            System.out.println("- payYear: " + payYear);
            System.out.println("- payMonth: " + payMonth);

            // employeeId null 체크
            if (employeeId == null) {
                Map<String, Object> result = new HashMap<>();
                result.put("success", false);
                result.put("message", "직원 ID가 필요합니다.");
                result.put("workingDays", 22); // 기본값

                resp.setContentType("application/json; charset=UTF-8");
                resp.getWriter().write(new Gson().toJson(result));
                return;
            }

            // 근무일수 자동 계산
            int workingDays = payrollDAO.calculateWorkingDays(employeeId, payYear, payMonth);

            // JSON 응답
            Map<String, Object> result = new HashMap<>();
            result.put("success", true);
            result.put("workingDays", workingDays);
            result.put("message", "근무일수가 자동으로 계산되었습니다.");

            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(result));

        } catch (Exception e) {
            System.err.println("근무일수 계산 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            Map<String, Object> result = new HashMap<>();
            result.put("success", false);
            result.put("message", "근무일수 계산 중 오류가 발생했습니다: " + e.getMessage());
            result.put("workingDays", 22); // 기본값

            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(result));
        }
    }

    /**
     * 급여 계산
     */
    private void calculatePayroll(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        System.out.println("=== 급여 계산 요청 처리 ===");
        System.out.println("요청 메서드: " + req.getMethod());
        System.out.println("Content-Type: " + req.getContentType());
        
        // 모든 파라미터 로깅
        System.out.println("=== 모든 파라미터 ===");
        java.util.Enumeration<String> paramNames = req.getParameterNames();
        while (paramNames.hasMoreElements()) {
            String paramName = paramNames.nextElement();
            String paramValue = req.getParameter(paramName);
            System.out.println("- " + paramName + ": " + paramValue);
        }
        
        try {
            // 파라미터 파싱
            Long employeeId = parseLongParameter(req, "employeeId");
            Integer payYear = parseIntParameter(req, "payYear");
            Integer payMonth = parseIntParameter(req, "payMonth");
            Integer workingDays = parseIntParameter(req, "workingDays");
            BigDecimal overtimeHours = parseBigDecimalParameter(req, "overtimeHours");
            BigDecimal bonus = parseBigDecimalParameter(req, "bonus");
            BigDecimal allowances = parseBigDecimalParameter(req, "allowances");

            // 기본값 설정
            if (payYear == null) payYear = LocalDate.now().getYear();
            if (payMonth == null) payMonth = LocalDate.now().getMonthValue();
            if (workingDays == null) workingDays = 22;
            if (overtimeHours == null) overtimeHours = BigDecimal.ZERO;
            if (bonus == null) bonus = BigDecimal.ZERO;
            if (allowances == null) allowances = BigDecimal.ZERO;

            System.out.println("계산 파라미터:");
            System.out.println("- employeeId: " + employeeId);
            System.out.println("- payYear: " + payYear);
            System.out.println("- payMonth: " + payMonth);
            System.out.println("- workingDays: " + workingDays);
            System.out.println("- overtimeHours: " + overtimeHours);
            System.out.println("- bonus: " + bonus);
            System.out.println("- allowances: " + allowances);

            // employeeId null 체크
            if (employeeId == null) {
                Map<String, Object> errorResult = new HashMap<>();
                errorResult.put("error", true);
                errorResult.put("message", "직원 ID가 필요합니다.");
                
                resp.setContentType("application/json; charset=UTF-8");
                resp.getWriter().write(new Gson().toJson(errorResult));
                return;
            }

            // 급여 계산
            Map<String, Object> result = payrollDAO.calculatePayroll(
                employeeId, payYear, payMonth, workingDays, overtimeHours, bonus, allowances
            );

            // JSON 응답
            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(result));

        } catch (Exception e) {
            System.err.println("급여 계산 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            Map<String, Object> errorResult = new HashMap<>();
            errorResult.put("error", true);
            errorResult.put("message", e.getMessage());
            
            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(errorResult));
        }
    }

    /**
     * 급여 저장
     */
    private void savePayroll(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        System.out.println("=== 급여 저장 요청 처리 ===");
        System.out.println("요청 메서드: " + req.getMethod());
        System.out.println("Content-Type: " + req.getContentType());
        
        // 모든 파라미터 로깅
        System.out.println("=== 모든 파라미터 ===");
        java.util.Enumeration<String> paramNames = req.getParameterNames();
        while (paramNames.hasMoreElements()) {
            String paramName = paramNames.nextElement();
            String paramValue = req.getParameter(paramName);
            System.out.println("- " + paramName + ": " + paramValue);
        }
        
        try {
            // 파라미터 파싱
            Long employeeId = parseLongParameter(req, "employeeId");
            Integer payYear = parseIntParameter(req, "payYear");
            Integer payMonth = parseIntParameter(req, "payMonth");
            BigDecimal basePay = parseBigDecimalParameter(req, "basePay");
            BigDecimal overtimePay = parseBigDecimalParameter(req, "overtimePay");
            BigDecimal bonus = parseBigDecimalParameter(req, "bonus");
            BigDecimal totalDeduction = parseBigDecimalParameter(req, "totalDeduction");
            BigDecimal netPay = parseBigDecimalParameter(req, "netPay");

            // employeeId null 체크
            if (employeeId == null) {
                Map<String, Object> errorResult = new HashMap<>();
                errorResult.put("success", false);
                errorResult.put("message", "직원 ID가 필요합니다.");
                
                resp.setContentType("application/json; charset=UTF-8");
                resp.getWriter().write(new Gson().toJson(errorResult));
                return;
            }

            // Payroll 객체 생성
            Payroll payroll = new Payroll();
            payroll.setEmployeeId(employeeId);
            payroll.setPayYear(payYear);
            payroll.setPayMonth(payMonth);
            payroll.setBasePay(basePay);
            payroll.setOvertimePay(overtimePay);
            payroll.setBonus(bonus);
            payroll.setTotalDeduction(totalDeduction);
            payroll.setNetPay(netPay);
            payroll.setStatus("CALCULATED");
            payroll.setCreatedBy(getCurrentUsername(req));

            // 저장
            boolean success = payrollDAO.savePayroll(payroll);

            Map<String, Object> result = new HashMap<>();
            result.put("success", success);
            result.put("message", success ? "급여가 성공적으로 저장되었습니다." : "급여 저장에 실패했습니다.");

            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(result));

        } catch (Exception e) {
            System.err.println("급여 저장 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            Map<String, Object> errorResult = new HashMap<>();
            errorResult.put("success", false);
            errorResult.put("message", e.getMessage());
            
            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(errorResult));
        }
    }

    /**
     * 급여 목록 조회
     */
    private void showPayrollList(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        System.out.println("=== 급여 목록 조회 ===");
        
        try {
            // 검색 파라미터
            String searchKeyword = req.getParameter("searchKeyword");
            String searchType = req.getParameter("searchType");
            Long departmentId = parseLongParameter(req, "departmentId");
            Integer payYear = parseIntParameter(req, "payYear");
            Integer payMonth = parseIntParameter(req, "payMonth");

            // 기본값 설정
            if (payYear == null) payYear = LocalDate.now().getYear();
            if (payMonth == null) payMonth = LocalDate.now().getMonthValue();

            System.out.println("급여 목록 조회 파라미터:");
            System.out.println("- searchKeyword: " + searchKeyword);
            System.out.println("- searchType: " + searchType);
            System.out.println("- departmentId: " + departmentId);
            System.out.println("- payYear: " + payYear);
            System.out.println("- payMonth: " + payMonth);

            // 모든 직원의 급여 정보 조회 (급여가 등록되지 않은 직원도 포함)
            System.out.println("모든 직원의 급여 정보 조회 시작...");
            List<Map<String, Object>> payrollList = payrollDAO.getEmployeePayrollInfo(
                searchKeyword, searchType, departmentId, payYear, payMonth
            );
            System.out.println("모든 직원의 급여 정보 조회 완료 - 조회된 직원 수: " + (payrollList != null ? payrollList.size() : "null"));

            // 부서 목록 조회 (필터용)
            System.out.println("부서 목록 조회 시작...");
            List<Department> departments = departmentDAO.findAll();
            System.out.println("부서 목록 조회 완료 - 조회된 부서 수: " + (departments != null ? departments.size() : "null"));
            
            List<Map<String, Object>> departmentList = new ArrayList<>();
            if (departments != null) {
                for (Department dept : departments) {
                    Map<String, Object> deptMap = new HashMap<>();
                    deptMap.put("department_id", dept.getDepartmentId());
                    deptMap.put("dept_name", dept.getDeptName());
                    deptMap.put("dept_code", dept.getDeptCode());
                    departmentList.add(deptMap);
                }
            }

            // 요청 속성 설정
            req.setAttribute("payrollList", payrollList != null ? payrollList : new ArrayList<>());
            req.setAttribute("departmentList", departmentList);
            req.setAttribute("searchKeyword", searchKeyword);
            req.setAttribute("searchType", searchType);
            req.setAttribute("departmentId", departmentId);
            req.setAttribute("payYear", payYear);
            req.setAttribute("payMonth", payMonth);

            System.out.println("JSP 포워딩 시작...");
            // 페이지 포워딩
            req.getRequestDispatcher("/jsp/hr/payroll-list.jsp").forward(req, resp);
            System.out.println("JSP 포워딩 완료");

        } catch (Exception e) {
            System.err.println("급여 목록 조회 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            // 오류 발생 시에도 기본 데이터로 페이지 표시
            try {
                req.setAttribute("payrollList", new ArrayList<>());
                req.setAttribute("departmentList", new ArrayList<>());
                req.setAttribute("searchKeyword", "");
                req.setAttribute("searchType", "");
                req.setAttribute("departmentId", null);
                req.setAttribute("payYear", LocalDate.now().getYear());
                req.setAttribute("payMonth", LocalDate.now().getMonthValue());
                req.setAttribute("errorMessage", "급여 목록 조회 중 오류가 발생했습니다: " + e.getMessage());
                
                req.getRequestDispatcher("/jsp/hr/payroll-list.jsp").forward(req, resp);
            } catch (Exception forwardError) {
                System.err.println("오류 페이지 포워딩 중 추가 오류: " + forwardError.getMessage());
                resp.setContentType("text/html; charset=UTF-8");
                resp.getWriter().write("<h1>급여 관리 시스템 오류</h1><p>급여 목록을 불러오는데 실패했습니다: " + e.getMessage() + "</p>");
            }
        }
    }

    /**
     * 급여 상세 조회
     */
    private void showPayrollDetail(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        try {
            Long payrollId = parseLongParameter(req, "payrollId");
            
            if (payrollId == null) {
                req.setAttribute("errorMessage", "급여 ID가 필요합니다.");
                req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
                return;
            }

            var payrollResult = payrollDAO.getPayrollById(payrollId);
            if (payrollResult.isEmpty()) {
                req.setAttribute("errorMessage", "급여 정보를 찾을 수 없습니다.");
                req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
                return;
            }

            // JSON 형식 요청인지 확인
            String format = req.getParameter("format");
            if ("json".equals(format)) {
                Map<String, Object> payroll = payrollResult.get();
                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("payroll", payroll);
                
                resp.setContentType("application/json; charset=UTF-8");
                resp.getWriter().write(new Gson().toJson(response));
                return;
            }

            req.setAttribute("payroll", payrollResult.get());
            req.getRequestDispatcher("/jsp/hr/payroll-detail.jsp").forward(req, resp);

        } catch (Exception e) {
            System.err.println("급여 상세 조회 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            // JSON 형식 요청인 경우 JSON 오류 응답
            String format = req.getParameter("format");
            if ("json".equals(format)) {
                resp.setContentType("application/json; charset=UTF-8");
                resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                Map<String, Object> error = new HashMap<>();
                error.put("success", false);
                error.put("message", "급여 정보를 불러오는데 실패했습니다: " + e.getMessage());
                resp.getWriter().write(new Gson().toJson(error));
                return;
            }
            
            req.setAttribute("errorMessage", "급여 상세 조회 중 오류가 발생했습니다: " + e.getMessage());
            req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
        }
    }

    /**
     * 급여 수정 페이지
     */
    private void showPayrollEdit(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        try {
            // 관리자/매니저 권한 체크
            if (!SessionUtil.isAdmin(req) && !SessionUtil.isManager(req)) {
                req.setAttribute("errorMessage", "급여 수정은 관리자 또는 매니저만 가능합니다.");
                req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
                return;
            }
            
            Long payrollId = parseLongParameter(req, "payrollId");
            
            if (payrollId == null) {
                req.setAttribute("errorMessage", "급여 ID가 필요합니다.");
                req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
                return;
            }

            var payrollResult = payrollDAO.getPayrollById(payrollId);
            if (payrollResult.isEmpty()) {
                req.setAttribute("errorMessage", "급여 정보를 찾을 수 없습니다.");
                req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
                return;
            }

            req.setAttribute("payroll", payrollResult.get());
            req.getRequestDispatcher("/jsp/hr/payroll-form.jsp").forward(req, resp);

        } catch (Exception e) {
            System.err.println("급여 수정 페이지 로드 중 오류: " + e.getMessage());
            e.printStackTrace();
            req.setAttribute("errorMessage", "급여 수정 페이지 로드 중 오류가 발생했습니다: " + e.getMessage());
            req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
        }
    }

    /**
     * 급여 수정
     */
    private void updatePayroll(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        try {
            Long payrollId = parseLongParameter(req, "payrollId");
            BigDecimal basePay = parseBigDecimalParameter(req, "basePay");
            BigDecimal overtimePay = parseBigDecimalParameter(req, "overtimePay");
            BigDecimal bonus = parseBigDecimalParameter(req, "bonus");
            BigDecimal totalDeduction = parseBigDecimalParameter(req, "totalDeduction");
            BigDecimal netPay = parseBigDecimalParameter(req, "netPay");

            var payrollResult = payrollDAO.getPayrollById(payrollId);
            if (payrollResult.isEmpty()) {
                throw new RuntimeException("급여 정보를 찾을 수 없습니다.");
            }

            Map<String, Object> payrollData = payrollResult.get();
            Payroll payroll = new Payroll();
            payroll.setPayrollId(payrollId);
            
            // BigDecimal을 Long으로 안전하게 변환
            Object employeeIdObj = payrollData.get("employee_id");
            Long employeeId;
            if (employeeIdObj instanceof BigDecimal) {
                employeeId = ((BigDecimal) employeeIdObj).longValue();
            } else if (employeeIdObj instanceof Long) {
                employeeId = (Long) employeeIdObj;
            } else {
                employeeId = Long.valueOf(employeeIdObj.toString());
            }
            payroll.setEmployeeId(employeeId);
            
            // pay_year와 pay_month도 안전하게 변환
            Object payYearObj = payrollData.get("pay_year");
            Integer payYear;
            if (payYearObj instanceof BigDecimal) {
                payYear = ((BigDecimal) payYearObj).intValue();
            } else if (payYearObj instanceof Integer) {
                payYear = (Integer) payYearObj;
            } else {
                payYear = Integer.valueOf(payYearObj.toString());
            }
            payroll.setPayYear(payYear);
            
            Object payMonthObj = payrollData.get("pay_month");
            Integer payMonth;
            if (payMonthObj instanceof BigDecimal) {
                payMonth = ((BigDecimal) payMonthObj).intValue();
            } else if (payMonthObj instanceof Integer) {
                payMonth = (Integer) payMonthObj;
            } else {
                payMonth = Integer.valueOf(payMonthObj.toString());
            }
            payroll.setPayMonth(payMonth);
            payroll.setBasePay(basePay);
            payroll.setOvertimePay(overtimePay);
            payroll.setBonus(bonus);
            payroll.setTotalDeduction(totalDeduction);
            payroll.setNetPay(netPay);
            payroll.setStatus("CALCULATED");
            payroll.setUpdatedBy(getCurrentUsername(req));

            boolean success = payrollDAO.updatePayroll(payroll);

            Map<String, Object> result = new HashMap<>();
            result.put("success", success);
            result.put("message", success ? "급여가 성공적으로 수정되었습니다." : "급여 수정에 실패했습니다.");

            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(result));

        } catch (Exception e) {
            System.err.println("급여 수정 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            Map<String, Object> errorResult = new HashMap<>();
            errorResult.put("success", false);
            errorResult.put("message", e.getMessage());
            
            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(errorResult));
        }
    }

    /**
     * 급여 삭제 (관리자만 가능)
     */
    private void deletePayroll(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        try {
            // 관리자 권한 체크
            if (!SessionUtil.isAdmin(req)) {
                Map<String, Object> errorResult = new HashMap<>();
                errorResult.put("success", false);
                errorResult.put("message", "급여 삭제는 관리자만 가능합니다.");
                
                resp.setContentType("application/json; charset=UTF-8");
                resp.getWriter().write(new Gson().toJson(errorResult));
                return;
            }
            
            Long payrollId = parseLongParameter(req, "payrollId");
            
            if (payrollId == null) {
                throw new RuntimeException("급여 ID가 필요합니다.");
            }

            boolean success = payrollDAO.deletePayroll(payrollId);

            Map<String, Object> result = new HashMap<>();
            result.put("success", success);
            result.put("message", success ? "급여가 성공적으로 삭제되었습니다." : "급여 삭제에 실패했습니다.");

            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(result));

        } catch (Exception e) {
            System.err.println("급여 삭제 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            Map<String, Object> errorResult = new HashMap<>();
            errorResult.put("success", false);
            errorResult.put("message", e.getMessage());
            
            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(errorResult));
        }
    }

    /**
     * 급여 승인 (관리자만 가능)
     */
    private void approvePayroll(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        try {
            // 관리자 권한 체크
            if (!SessionUtil.isAdmin(req)) {
                Map<String, Object> errorResult = new HashMap<>();
                errorResult.put("success", false);
                errorResult.put("message", "급여 승인은 관리자만 가능합니다.");
                
                resp.setContentType("application/json; charset=UTF-8");
                resp.getWriter().write(new Gson().toJson(errorResult));
                return;
            }
            
            Long payrollId = parseLongParameter(req, "payrollId");
            
            if (payrollId == null) {
                throw new RuntimeException("급여 ID가 필요합니다.");
            }

            var payrollResult = payrollDAO.getPayrollById(payrollId);
            if (payrollResult.isEmpty()) {
                throw new RuntimeException("급여 정보를 찾을 수 없습니다.");
            }

            Map<String, Object> payrollData = payrollResult.get();
            Payroll payroll = new Payroll();
            payroll.setPayrollId(payrollId);
            
            // BigDecimal을 Long으로 안전하게 변환
            Object employeeIdObj = payrollData.get("employee_id");
            Long employeeId;
            if (employeeIdObj instanceof BigDecimal) {
                employeeId = ((BigDecimal) employeeIdObj).longValue();
            } else if (employeeIdObj instanceof Long) {
                employeeId = (Long) employeeIdObj;
            } else {
                employeeId = Long.valueOf(employeeIdObj.toString());
            }
            payroll.setEmployeeId(employeeId);
            
            // BigDecimal을 Integer로 안전하게 변환
            Object payYearObj = payrollData.get("pay_year");
            Integer payYear;
            if (payYearObj instanceof BigDecimal) {
                payYear = ((BigDecimal) payYearObj).intValue();
            } else if (payYearObj instanceof Integer) {
                payYear = (Integer) payYearObj;
            } else {
                payYear = Integer.valueOf(payYearObj.toString());
            }
            
            Object payMonthObj = payrollData.get("pay_month");
            Integer payMonth;
            if (payMonthObj instanceof BigDecimal) {
                payMonth = ((BigDecimal) payMonthObj).intValue();
            } else if (payMonthObj instanceof Integer) {
                payMonth = (Integer) payMonthObj;
            } else {
                payMonth = Integer.valueOf(payMonthObj.toString());
            }
            
            payroll.setPayYear(payYear);
            payroll.setPayMonth(payMonth);
            payroll.setBasePay((BigDecimal) payrollData.get("base_pay"));
            payroll.setOvertimePay((BigDecimal) payrollData.get("overtime_pay"));
            payroll.setBonus((BigDecimal) payrollData.get("bonus"));
            payroll.setTotalDeduction((BigDecimal) payrollData.get("total_deduction"));
            payroll.setNetPay((BigDecimal) payrollData.get("net_pay"));
            payroll.setStatus("APPROVED");
            payroll.setUpdatedBy(getCurrentUsername(req));

            boolean success = payrollDAO.updatePayroll(payroll);

            Map<String, Object> result = new HashMap<>();
            result.put("success", success);
            result.put("message", success ? "급여가 승인되었습니다." : "급여 승인에 실패했습니다.");

            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(result));

        } catch (Exception e) {
            System.err.println("급여 승인 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            Map<String, Object> errorResult = new HashMap<>();
            errorResult.put("success", false);
            errorResult.put("message", e.getMessage());
            
            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(errorResult));
        }
    }

    /**
     * 모든 급여 일괄 승인 (관리자만 가능)
     */
    private void approveAllPayrolls(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        try {
            System.out.println("=== 일괄 승인 요청 시작 ===");
            
            // 관리자 권한 체크
            if (!SessionUtil.isAdmin(req)) {
                System.out.println("일괄 승인 실패: 관리자 권한이 없습니다.");
                Map<String, Object> errorResult = new HashMap<>();
                errorResult.put("success", false);
                errorResult.put("message", "일괄 승인은 관리자만 가능합니다.");
                
                resp.setContentType("application/json; charset=UTF-8");
                resp.getWriter().write(new Gson().toJson(errorResult));
                return;
            }

            // 현재 년월 파라미터 가져오기
            Integer payYear = parseIntParameter(req, "payYear");
            Integer payMonth = parseIntParameter(req, "payMonth");
            
            // 기본값 설정
            if (payYear == null) payYear = LocalDate.now().getYear();
            if (payMonth == null) payMonth = LocalDate.now().getMonthValue();

            System.out.println("일괄 승인 요청 - 년도: " + payYear + ", 월: " + payMonth);
            System.out.println("현재 사용자: " + getCurrentUsername(req));

            // 승인 가능한 급여 개수 확인
            int approvableCount = payrollDAO.getApprovablePayrollCount(payYear, payMonth);
            System.out.println("승인 가능한 급여 개수: " + approvableCount);
            
            if (approvableCount == 0) {
                System.out.println("승인할 급여가 없습니다.");
                Map<String, Object> result = new HashMap<>();
                result.put("success", true);
                result.put("message", "승인할 급여가 없습니다.");
                resp.setContentType("application/json; charset=UTF-8");
                resp.getWriter().write(new Gson().toJson(result));
                return;
            }

            // 일괄 승인 실행
            System.out.println("일괄 승인 실행 시작...");
            int approvedCount = payrollDAO.approveAllPayrolls(payYear, payMonth, getCurrentUsername(req));
            System.out.println("일괄 승인 완료 - 승인된 급여 수: " + approvedCount);

            Map<String, Object> result = new HashMap<>();
            result.put("success", true);
            result.put("message", approvedCount + "개의 급여가 일괄 승인되었습니다.");
            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(result));
            
            System.out.println("=== 일괄 승인 요청 완료 ===");

        } catch (Exception e) {
            System.err.println("일괄 승인 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            Map<String, Object> errorResult = new HashMap<>();
            errorResult.put("success", false);
            errorResult.put("message", e.getMessage());
            
            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(errorResult));
        }
    }

    /**
     * 급여 지급 완료 처리 (관리자만 가능)
     */
    private void markAsPaid(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        try {
            // 관리자 권한 체크
            if (!SessionUtil.isAdmin(req)) {
                Map<String, Object> errorResult = new HashMap<>();
                errorResult.put("success", false);
                errorResult.put("message", "급여 지급완료 처리는 관리자만 가능합니다.");
                
                resp.setContentType("application/json; charset=UTF-8");
                resp.getWriter().write(new Gson().toJson(errorResult));
                return;
            }
            
            Long payrollId = parseLongParameter(req, "payrollId");
            
            if (payrollId == null) {
                throw new RuntimeException("급여 ID가 필요합니다.");
            }

            var payrollResult = payrollDAO.getPayrollById(payrollId);
            if (payrollResult.isEmpty()) {
                throw new RuntimeException("급여 정보를 찾을 수 없습니다.");
            }

            Map<String, Object> payrollData = payrollResult.get();
            Payroll payroll = new Payroll();
            payroll.setPayrollId(payrollId);
            
            // BigDecimal을 Long으로 안전하게 변환
            Object employeeIdObj = payrollData.get("employee_id");
            Long employeeId;
            if (employeeIdObj instanceof BigDecimal) {
                employeeId = ((BigDecimal) employeeIdObj).longValue();
            } else if (employeeIdObj instanceof Long) {
                employeeId = (Long) employeeIdObj;
            } else {
                employeeId = Long.valueOf(employeeIdObj.toString());
            }
            payroll.setEmployeeId(employeeId);
            
            // BigDecimal을 Integer로 안전하게 변환
            Object payYearObj = payrollData.get("pay_year");
            Integer payYear;
            if (payYearObj instanceof BigDecimal) {
                payYear = ((BigDecimal) payYearObj).intValue();
            } else if (payYearObj instanceof Integer) {
                payYear = (Integer) payYearObj;
            } else {
                payYear = Integer.valueOf(payYearObj.toString());
            }
            
            Object payMonthObj = payrollData.get("pay_month");
            Integer payMonth;
            if (payMonthObj instanceof BigDecimal) {
                payMonth = ((BigDecimal) payMonthObj).intValue();
            } else if (payMonthObj instanceof Integer) {
                payMonth = (Integer) payMonthObj;
            } else {
                payMonth = Integer.valueOf(payMonthObj.toString());
            }
            
            payroll.setPayYear(payYear);
            payroll.setPayMonth(payMonth);
            payroll.setBasePay((BigDecimal) payrollData.get("base_pay"));
            payroll.setOvertimePay((BigDecimal) payrollData.get("overtime_pay"));
            payroll.setBonus((BigDecimal) payrollData.get("bonus"));
            payroll.setTotalDeduction((BigDecimal) payrollData.get("total_deduction"));
            payroll.setNetPay((BigDecimal) payrollData.get("net_pay"));
            payroll.setStatus("PAID");
            payroll.setUpdatedBy(getCurrentUsername(req));

            boolean success = payrollDAO.updatePayroll(payroll);

            Map<String, Object> result = new HashMap<>();
            result.put("success", success);
            result.put("message", success ? "급여 지급이 완료되었습니다." : "급여 지급 완료 처리에 실패했습니다.");

            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(result));

        } catch (Exception e) {
            System.err.println("급여 지급 완료 처리 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            Map<String, Object> errorResult = new HashMap<>();
            errorResult.put("success", false);
            errorResult.put("message", e.getMessage());
            
            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(errorResult));
        }
    }

    /**
     * 급여 자동 생성 (한 번에 처리)
     */
    private void generatePayroll(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        System.out.println("=== 급여 자동 생성 요청 처리 ===");
        
        try {
            // 파라미터 파싱
            Long employeeId = parseLongParameter(req, "employeeId");
            Integer payYear = parseIntParameter(req, "payYear");
            Integer payMonth = parseIntParameter(req, "payMonth");

            // 기본값 설정
            if (payYear == null) payYear = LocalDate.now().getYear();
            if (payMonth == null) payMonth = LocalDate.now().getMonthValue();

            System.out.println("급여 자동 생성 파라미터:");
            System.out.println("- employeeId: " + employeeId);
            System.out.println("- payYear: " + payYear);
            System.out.println("- payMonth: " + payMonth);

            // employeeId null 체크
            if (employeeId == null) {
                Map<String, Object> result = new HashMap<>();
                result.put("success", false);
                result.put("message", "직원 ID가 필요합니다.");
                
                resp.setContentType("application/json; charset=UTF-8");
                resp.getWriter().write(new Gson().toJson(result));
                return;
            }

            // 1단계: 근무일수 자동 계산
            System.out.println("1단계: 근무일수 자동 계산 시작...");
            int workingDays = payrollDAO.calculateWorkingDays(employeeId, payYear, payMonth);
            System.out.println("근무일수 계산 완료: " + workingDays + "일");

            // 2단계: 급여 자동 계산
            System.out.println("2단계: 급여 자동 계산 시작...");
            Map<String, Object> calculationResult = payrollDAO.calculatePayroll(
                employeeId, payYear, payMonth, workingDays, 
                BigDecimal.ZERO, BigDecimal.ZERO, BigDecimal.ZERO
            );
            System.out.println("급여 계산 완료");

            // 3단계: 급여 저장
            System.out.println("3단계: 급여 저장 시작...");
            Payroll payroll = new Payroll();
            payroll.setEmployeeId(employeeId);
            payroll.setPayYear(payYear);
            payroll.setPayMonth(payMonth);
            payroll.setBasePay((BigDecimal) calculationResult.get("adjustedBaseSalary"));
            payroll.setOvertimePay((BigDecimal) calculationResult.get("overtimePay"));
            payroll.setBonus((BigDecimal) calculationResult.get("bonus"));
            payroll.setTotalDeduction((BigDecimal) calculationResult.get("totalDeduction"));
            payroll.setNetPay((BigDecimal) calculationResult.get("netPay"));
            payroll.setStatus("CALCULATED");
            payroll.setCreatedBy(getCurrentUsername(req));

            boolean saveSuccess = payrollDAO.savePayroll(payroll);
            System.out.println("급여 저장 완료: " + (saveSuccess ? "성공" : "실패"));

            // 결과 반환
            Map<String, Object> result = new HashMap<>();
            result.put("success", saveSuccess);
            result.put("message", saveSuccess ? 
                "급여가 성공적으로 생성되었습니다." : "급여 생성에 실패했습니다.");
            result.put("workingDays", workingDays);
            result.put("calculationResult", calculationResult);

            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(result));

        } catch (Exception e) {
            System.err.println("급여 자동 생성 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            Map<String, Object> result = new HashMap<>();
            result.put("success", false);
            result.put("message", "급여 자동 생성 중 오류가 발생했습니다: " + e.getMessage());
            
            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(result));
        }
    }

    /**
     * 일괄 급여 생성 (모든 급여 미등록 직원 대상)
     */
    private void generateAllPayrolls(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        try {
            // 파라미터 파싱
            Integer payYear = parseIntParameter(req, "payYear");
            Integer payMonth = parseIntParameter(req, "payMonth");

            // 기본값 설정
            if (payYear == null) payYear = LocalDate.now().getYear();
            if (payMonth == null) payMonth = LocalDate.now().getMonthValue();

            System.out.println("일괄 급여 생성 파라미터:");
            System.out.println("- payYear: " + payYear);
            System.out.println("- payMonth: " + payMonth);

            // 1단계: 급여 미등록 직원 목록 조회
            System.out.println("1단계: 급여 미등록 직원 목록 조회...");
            List<Map<String, Object>> unpaidEmployees = payrollDAO.getEmployeePayrollInfo(
                null, null, null, payYear, payMonth
            );
            
            // 급여 미등록 직원만 필터링 (payroll_status가 NOT_CALCULATED인 직원들)
            List<Map<String, Object>> targetEmployees = unpaidEmployees.stream()
                .filter(emp -> "NOT_CALCULATED".equals(emp.get("payroll_status")))
                .collect(java.util.stream.Collectors.toList());

            System.out.println("대상 직원 수: " + targetEmployees.size() + "명");

            if (targetEmployees.isEmpty()) {
                Map<String, Object> result = new HashMap<>();
                result.put("success", true);
                result.put("message", "급여 생성 대상 직원이 없습니다.");
                result.put("totalCount", 0);
                result.put("successCount", 0);
                result.put("failCount", 0);
                
                resp.setContentType("application/json; charset=UTF-8");
                resp.getWriter().write(new Gson().toJson(result));
                return;
            }

            // 2단계: 각 직원별 급여 생성
            int successCount = 0;
            int failCount = 0;
            List<String> failedEmployees = new ArrayList<>();

            for (Map<String, Object> employee : targetEmployees) {
                try {
                    Long employeeId = ((Number) employee.get("employee_id")).longValue();
                    String employeeName = (String) employee.get("name");
                    
                    System.out.println("직원 급여 생성 중: " + employeeName + " (ID: " + employeeId + ")");

                    // 근무일수 계산
                    int workingDays = payrollDAO.calculateWorkingDays(employeeId, payYear, payMonth);
                    
                    // 급여 계산
                    Map<String, Object> calculationResult = payrollDAO.calculatePayroll(
                        employeeId, payYear, payMonth, workingDays, 
                        BigDecimal.ZERO, BigDecimal.ZERO, BigDecimal.ZERO
                    );

                    // 급여 저장
                    Payroll payroll = new Payroll();
                    payroll.setEmployeeId(employeeId);
                    payroll.setPayYear(payYear);
                    payroll.setPayMonth(payMonth);
                    payroll.setBasePay((BigDecimal) calculationResult.get("adjustedBaseSalary"));
                    payroll.setOvertimePay((BigDecimal) calculationResult.get("overtimePay"));
                    payroll.setBonus((BigDecimal) calculationResult.get("bonus"));
                    payroll.setTotalDeduction((BigDecimal) calculationResult.get("totalDeduction"));
                    payroll.setNetPay((BigDecimal) calculationResult.get("netPay"));
                    payroll.setStatus("CALCULATED");
                    payroll.setCreatedBy(getCurrentUsername(req));

                    boolean saveSuccess = payrollDAO.savePayroll(payroll);
                    
                    if (saveSuccess) {
                        successCount++;
                        System.out.println("성공: " + employeeName);
                    } else {
                        failCount++;
                        failedEmployees.add(employeeName);
                        System.out.println("실패: " + employeeName);
                    }

                } catch (Exception e) {
                    failCount++;
                    String employeeName = (String) employee.get("name");
                    failedEmployees.add(employeeName);
                    System.err.println("직원 급여 생성 오류 (" + employeeName + "): " + e.getMessage());
                }
            }

            // 3단계: 결과 반환
            Map<String, Object> result = new HashMap<>();
            result.put("success", true);
            result.put("message", String.format("일괄 급여 생성 완료: 총 %d명 중 %d명 성공, %d명 실패", 
                targetEmployees.size(), successCount, failCount));
            result.put("totalCount", targetEmployees.size());
            result.put("successCount", successCount);
            result.put("failCount", failCount);
            result.put("failedEmployees", failedEmployees);

            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(result));

        } catch (Exception e) {
            System.err.println("일괄 급여 생성 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            Map<String, Object> result = new HashMap<>();
            result.put("success", false);
            result.put("message", "일괄 급여 생성 중 오류가 발생했습니다: " + e.getMessage());
            
            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(result));
        }
    }

    // 유틸리티 메서드들
    private Long parseLongParameter(HttpServletRequest req, String paramName) {
        try {
            String value = req.getParameter(paramName);
            System.out.println("parseLongParameter - " + paramName + ": [" + value + "]");
            return value != null && !value.trim().isEmpty() ? Long.valueOf(value.trim()) : null;
        } catch (NumberFormatException e) {
            System.err.println("parseLongParameter 오류 - " + paramName + ": " + e.getMessage());
            return null;
        }
    }

    private Integer parseIntParameter(HttpServletRequest req, String paramName) {
        try {
            String value = req.getParameter(paramName);
            System.out.println("parseIntParameter - " + paramName + ": [" + value + "]");
            return value != null && !value.trim().isEmpty() ? Integer.valueOf(value.trim()) : null;
        } catch (NumberFormatException e) {
            System.err.println("parseIntParameter 오류 - " + paramName + ": " + e.getMessage());
            return null;
        }
    }

    private BigDecimal parseBigDecimalParameter(HttpServletRequest req, String paramName) {
        try {
            String value = req.getParameter(paramName);
            System.out.println("parseBigDecimalParameter - " + paramName + ": [" + value + "]");
            return value != null && !value.trim().isEmpty() ? new BigDecimal(value.trim()) : BigDecimal.ZERO;
        } catch (NumberFormatException e) {
            System.err.println("parseBigDecimalParameter 오류 - " + paramName + ": " + e.getMessage());
            return BigDecimal.ZERO;
        }
    }

    /**
     * 급여명세서 생성
     */
    private void generatePayslip(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        try {
            Long payrollId = parseLongParameter(req, "payrollId");
            
            if (payrollId == null) {
                req.setAttribute("errorMessage", "급여 ID가 필요합니다.");
                req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
                return;
            }

            var payrollResult = payrollDAO.getPayrollById(payrollId);
            if (payrollResult.isEmpty()) {
                req.setAttribute("errorMessage", "급여 정보를 찾을 수 없습니다.");
                req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
                return;
            }

            Map<String, Object> payroll = payrollResult.get();
            
            // 급여 계산 정보 추가 (BigDecimal을 Long으로 안전하게 변환)
            Object employeeIdObj = payroll.get("employee_id");
            Long employeeId;
            if (employeeIdObj instanceof BigDecimal) {
                employeeId = ((BigDecimal) employeeIdObj).longValue();
            } else if (employeeIdObj instanceof Long) {
                employeeId = (Long) employeeIdObj;
            } else {
                throw new RuntimeException("employee_id의 타입을 확인할 수 없습니다: " + employeeIdObj.getClass().getName());
            }
            
            // pay_year와 pay_month도 안전하게 변환
            Object payYearObj = payroll.get("pay_year");
            Integer payYear;
            if (payYearObj instanceof BigDecimal) {
                payYear = ((BigDecimal) payYearObj).intValue();
            } else if (payYearObj instanceof Integer) {
                payYear = (Integer) payYearObj;
            } else {
                payYear = Integer.valueOf(payYearObj.toString());
            }
            
            Object payMonthObj = payroll.get("pay_month");
            Integer payMonth;
            if (payMonthObj instanceof BigDecimal) {
                payMonth = ((BigDecimal) payMonthObj).intValue();
            } else if (payMonthObj instanceof Integer) {
                payMonth = (Integer) payMonthObj;
            } else {
                payMonth = Integer.valueOf(payMonthObj.toString());
            }
            
            // 상세 계산 정보 조회
            Map<String, Object> calculationDetails = payrollDAO.calculatePayroll(
                employeeId, payYear, payMonth, 22, BigDecimal.ZERO, BigDecimal.ZERO, BigDecimal.ZERO
            );
            
            req.setAttribute("payroll", payroll);
            req.setAttribute("calculationDetails", calculationDetails);
            req.getRequestDispatcher("/jsp/hr/payslip.jsp").forward(req, resp);

        } catch (Exception e) {
            System.err.println("급여명세서 생성 중 오류: " + e.getMessage());
            e.printStackTrace();
            req.setAttribute("errorMessage", "급여명세서 생성 중 오류가 발생했습니다: " + e.getMessage());
            req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
        }
    }

    /**
     * PDF 내보내기
     */
    private void exportPDF(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        System.out.println("=== CSV 내보내기 요청 처리 ===");
        
        try {
            Integer year = parseIntParameter(req, "year");
            Integer month = parseIntParameter(req, "month");
            
            System.out.println("CSV 내보내기 파라미터:");
            System.out.println("- year: " + year);
            System.out.println("- month: " + month);
            
            if (year == null || month == null) {
                System.err.println("년도 또는 월이 null입니다.");
                resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "년도와 월이 필요합니다.");
                return;
            }
            
            // 급여 목록 조회
            System.out.println("급여 목록 조회 시작...");
            List<Map<String, Object>> payrollList = payrollDAO.getPayrollList(year, month);
            System.out.println("급여 목록 조회 완료 - 조회된 직원 수: " + (payrollList != null ? payrollList.size() : "null"));
            
            // CSV 형식으로 내보내기 (PDF 대신 CSV로 변경)
            System.out.println("CSV 파일 생성 시작...");
            exportToCSV(resp, payrollList, year, month);
            System.out.println("CSV 파일 생성 완료");
            
        } catch (Exception e) {
            System.err.println("CSV 내보내기 중 오류: " + e.getMessage());
            e.printStackTrace();
            resp.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "파일 내보내기 중 오류가 발생했습니다.");
        }
    }
    
    /**
     * 급여 목록 CSV 내보내기
     */
    private void exportToCSV(HttpServletResponse resp, List<Map<String, Object>> payrollList, 
                            Integer year, Integer month) throws IOException {
        
        // 응답 헤더 설정
        resp.setContentType("text/csv; charset=UTF-8");
        resp.setHeader("Content-Disposition", 
            "attachment; filename=\"급여목록_" + year + "년" + month + "월.csv\"");
        
        // BOM 추가 (한글 깨짐 방지)
        resp.getWriter().write('\ufeff');
        
        // CSV 헤더
        resp.getWriter().write("사번,이름,부서,직책,기본급,초과근무수당,상여금,총 공제액,실수령액\n");
        
        // 데이터 행
        for (Map<String, Object> payroll : payrollList) {
            StringBuilder row = new StringBuilder();
            row.append(getStringValue(payroll, "emp_no")).append(",");
            row.append(getStringValue(payroll, "employee_name")).append(",");
            row.append(getStringValue(payroll, "dept_name")).append(",");
            row.append(getStringValue(payroll, "position_name")).append(",");
            row.append(getStringValue(payroll, "base_pay")).append(",");
            row.append(getStringValue(payroll, "overtime_pay")).append(",");
            row.append(getStringValue(payroll, "bonus")).append(",");
            row.append(getStringValue(payroll, "total_deduction")).append(",");
            row.append(getStringValue(payroll, "net_pay")).append("\n");
            
            resp.getWriter().write(row.toString());
        }
        
        resp.getWriter().flush();
    }
    
    /**
     * Map에서 안전하게 문자열 값 추출
     */
    private String getStringValue(Map<String, Object> map, String key) {
        Object value = map.get(key);
        return value != null ? value.toString() : "";
    }

    private String getCurrentUsername(HttpServletRequest req) {
        User user = SessionUtil.getCurrentUser(req);
        return user != null ? user.getUsername() : "SYSTEM";
    }
}