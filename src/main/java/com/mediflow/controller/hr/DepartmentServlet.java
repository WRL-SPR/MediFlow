package com.mediflow.controller.hr;

import com.mediflow.dao.DepartmentDAO;
import com.mediflow.model.Department;
import com.mediflow.util.SessionUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import com.google.gson.Gson;
import java.util.ArrayList;

public class DepartmentServlet extends HttpServlet {

    private DepartmentDAO departmentDAO;

    @Override
    public void init() {
        System.out.println("=== DepartmentServlet 초기화 시작 ===");
        
        try {
            this.departmentDAO = new DepartmentDAO();
            System.out.println("DepartmentDAO 객체 생성 완료");
            System.out.println("=== DepartmentServlet 초기화 완료 ===");
            
        } catch (Exception e) {
            System.err.println("DepartmentServlet 초기화 중 오류 발생: " + e.getMessage());
            e.printStackTrace();
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        System.out.println("=== DepartmentServlet doGet 호출 ===");
        System.out.println("요청 URL: " + req.getRequestURL());
        System.out.println("쿼리 문자열: " + req.getQueryString());
        
        // DAO 객체 null 체크
        if (this.departmentDAO == null) {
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
                case "list" -> showDepartmentList(req, resp);
                case "add" -> showDepartmentForm(req, resp);
                case "edit" -> showDepartmentEdit(req, resp);
                case "view" -> showDepartmentDetail(req, resp);
                case "save" -> saveDepartment(req, resp);
                case "update" -> updateDepartment(req, resp);
                case "delete" -> deleteDepartment(req, resp);
                case "stats" -> getDepartmentStats(req, resp);
                default -> {
                    System.out.println("기본 부서 목록 페이지로 이동");
                    showDepartmentList(req, resp);
                }
            }
        } catch (Exception e) {
            System.err.println("DepartmentServlet doGet 처리 중 오류: " + e.getMessage());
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
     * 부서 목록 조회
     */
    private void showDepartmentList(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        System.out.println("=== 부서 목록 조회 ===");
        
        try {
            // 검색 파라미터
            String searchKeyword = req.getParameter("searchKeyword");
            String searchType = req.getParameter("searchType");

            System.out.println("부서 목록 조회 파라미터:");
            System.out.println("- searchKeyword: " + searchKeyword);
            System.out.println("- searchType: " + searchType);

            // 모든 부서 정보 조회
            System.out.println("부서 정보 조회 시작...");
            List<Department> departmentList = departmentDAO.findAll();
            System.out.println("부서 정보 조회 완료 - 조회된 부서 수: " + (departmentList != null ? departmentList.size() : "null"));

            // 부서별 직원 수 통계 조회
            System.out.println("부서별 통계 조회 시작...");
            
            // 디버깅 정보 출력
            departmentDAO.debugDepartmentTable();
            
            List<Map<String, Object>> departmentStats = departmentDAO.getEmployeeCountByDepartment();
            System.out.println("부서별 통계 조회 완료 - 조회된 통계 수: " + (departmentStats != null ? departmentStats.size() : "null"));

            // 요청 속성 설정
            req.setAttribute("departmentList", departmentList != null ? departmentList : new ArrayList<>());
            req.setAttribute("departmentStats", departmentStats != null ? departmentStats : new ArrayList<>());
            req.setAttribute("searchKeyword", searchKeyword);
            req.setAttribute("searchType", searchType);

            System.out.println("JSP 포워딩 시작...");
            // 페이지 포워딩
            req.getRequestDispatcher("/jsp/hr/department-list.jsp").forward(req, resp);
            System.out.println("JSP 포워딩 완료");

        } catch (Exception e) {
            System.err.println("부서 목록 조회 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            // 오류 발생 시에도 기본 데이터로 페이지 표시
            try {
                req.setAttribute("departmentList", new ArrayList<>());
                req.setAttribute("departmentStats", new ArrayList<>());
                req.setAttribute("searchKeyword", "");
                req.setAttribute("searchType", "");
                req.setAttribute("errorMessage", "부서 목록 조회 중 오류가 발생했습니다: " + e.getMessage());
                
                req.getRequestDispatcher("/jsp/hr/department-list.jsp").forward(req, resp);
            } catch (Exception forwardError) {
                System.err.println("오류 페이지 포워딩 중 추가 오류: " + forwardError.getMessage());
                resp.setContentType("text/html; charset=UTF-8");
                resp.getWriter().write("<h1>부서 관리 시스템 오류</h1><p>부서 목록을 불러오는데 실패했습니다: " + e.getMessage() + "</p>");
            }
        }
    }

    /**
     * 부서 등록 폼
     */
    private void showDepartmentForm(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        try {
            // 관리자/매니저 권한 체크
            if (!SessionUtil.isAdmin(req) && !SessionUtil.isManager(req)) {
                req.setAttribute("errorMessage", "부서 등록은 관리자 또는 매니저만 가능합니다.");
                req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
                return;
            }
            
            req.setAttribute("isEdit", false);
            req.getRequestDispatcher("/jsp/hr/department-form.jsp").forward(req, resp);

        } catch (Exception e) {
            System.err.println("부서 등록 폼 로드 중 오류: " + e.getMessage());
            e.printStackTrace();
            req.setAttribute("errorMessage", "부서 등록 폼 로드 중 오류가 발생했습니다: " + e.getMessage());
            req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
        }
    }

    /**
     * 부서 수정 폼
     */
    private void showDepartmentEdit(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        try {
            // 관리자/매니저 권한 체크
            if (!SessionUtil.isAdmin(req) && !SessionUtil.isManager(req)) {
                req.setAttribute("errorMessage", "부서 수정은 관리자 또는 매니저만 가능합니다.");
                req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
                return;
            }
            
            Long departmentId = parseLongParameter(req, "id");
            
            if (departmentId == null) {
                req.setAttribute("errorMessage", "부서 ID가 필요합니다.");
                req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
                return;
            }

            Department department = departmentDAO.findById(departmentId);
            if (department == null) {
                req.setAttribute("errorMessage", "부서 정보를 찾을 수 없습니다.");
                req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
                return;
            }

            req.setAttribute("department", department);
            req.setAttribute("isEdit", true);
            req.getRequestDispatcher("/jsp/hr/department-form.jsp").forward(req, resp);

        } catch (Exception e) {
            System.err.println("부서 수정 폼 로드 중 오류: " + e.getMessage());
            e.printStackTrace();
            req.setAttribute("errorMessage", "부서 수정 폼 로드 중 오류가 발생했습니다: " + e.getMessage());
            req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
        }
    }

    /**
     * 부서 상세 조회
     */
    private void showDepartmentDetail(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        try {
            Long departmentId = parseLongParameter(req, "id");
            
            if (departmentId == null) {
                req.setAttribute("errorMessage", "부서 ID가 필요합니다.");
                req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
                return;
            }

            Department department = departmentDAO.findById(departmentId);
            if (department == null) {
                req.setAttribute("errorMessage", "부서 정보를 찾을 수 없습니다.");
                req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
                return;
            }

            // 부서별 직원 수 조회
            int employeeCount = departmentDAO.getEmployeeCountByDepartment(departmentId);

            req.setAttribute("department", department);
            req.setAttribute("employeeCount", employeeCount);
            req.getRequestDispatcher("/jsp/hr/department-detail.jsp").forward(req, resp);

        } catch (Exception e) {
            System.err.println("부서 상세 조회 중 오류: " + e.getMessage());
            e.printStackTrace();
            req.setAttribute("errorMessage", "부서 상세 조회 중 오류가 발생했습니다: " + e.getMessage());
            req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
        }
    }

    /**
     * 부서 저장
     */
    private void saveDepartment(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        try {
            // 관리자/매니저 권한 체크
            if (!SessionUtil.isAdmin(req) && !SessionUtil.isManager(req)) {
                Map<String, Object> errorResult = new HashMap<>();
                errorResult.put("success", false);
                errorResult.put("message", "부서 등록은 관리자 또는 매니저만 가능합니다.");
                resp.setContentType("application/json; charset=UTF-8");
                resp.getWriter().write(new Gson().toJson(errorResult));
                return;
            }
            
            // 파라미터 파싱
            String deptCode = req.getParameter("deptCode");
            String deptName = req.getParameter("deptName");
            String deptType = req.getParameter("deptType");
            BigDecimal budget = parseBigDecimalParameter(req, "budget");
            String description = req.getParameter("description");

            // 필수 필드 검증
            if (deptCode == null || deptCode.trim().isEmpty()) {
                throw new RuntimeException("부서 코드는 필수입니다.");
            }
            if (deptName == null || deptName.trim().isEmpty()) {
                throw new RuntimeException("부서명은 필수입니다.");
            }

            // Department 객체 생성
            Department department = new Department();
            department.setDeptCode(deptCode.trim());
            department.setDeptName(deptName.trim());
            department.setDeptType(deptType != null ? deptType.trim() : "");
            department.setBudget(budget);
            department.setDescription(description != null ? description.trim() : "");
            department.setActive(true);
            department.setCreatedBy(getCurrentUsername(req));
            department.setUpdatedBy(getCurrentUsername(req));

            // 저장
            Long departmentId = departmentDAO.insert(department);

            Map<String, Object> result = new HashMap<>();
            if (departmentId != null) {
                result.put("success", true);
                result.put("message", "부서가 성공적으로 등록되었습니다.");
                result.put("departmentId", departmentId);
            } else {
                result.put("success", false);
                result.put("message", "부서 등록에 실패했습니다.");
            }

            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(result));

        } catch (Exception e) {
            System.err.println("부서 저장 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            Map<String, Object> errorResult = new HashMap<>();
            errorResult.put("success", false);
            errorResult.put("message", e.getMessage());
            
            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(errorResult));
        }
    }

    /**
     * 부서 수정
     */
    private void updateDepartment(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        try {
            // 관리자/매니저 권한 체크
            if (!SessionUtil.isAdmin(req) && !SessionUtil.isManager(req)) {
                Map<String, Object> errorResult = new HashMap<>();
                errorResult.put("success", false);
                errorResult.put("message", "부서 수정은 관리자 또는 매니저만 가능합니다.");
                resp.setContentType("application/json; charset=UTF-8");
                resp.getWriter().write(new Gson().toJson(errorResult));
                return;
            }
            
            // 파라미터 파싱
            Long departmentId = parseLongParameter(req, "departmentId");
            String deptCode = req.getParameter("deptCode");
            String deptName = req.getParameter("deptName");
            String deptType = req.getParameter("deptType");
            BigDecimal budget = parseBigDecimalParameter(req, "budget");
            String description = req.getParameter("description");

            if (departmentId == null) {
                throw new RuntimeException("부서 ID가 필요합니다.");
            }

            // 기존 부서 정보 조회
            Department existingDepartment = departmentDAO.findById(departmentId);
            if (existingDepartment == null) {
                throw new RuntimeException("부서 정보를 찾을 수 없습니다.");
            }

            // 필수 필드 검증
            if (deptCode == null || deptCode.trim().isEmpty()) {
                throw new RuntimeException("부서 코드는 필수입니다.");
            }
            if (deptName == null || deptName.trim().isEmpty()) {
                throw new RuntimeException("부서명은 필수입니다.");
            }

            // Department 객체 업데이트
            existingDepartment.setDeptCode(deptCode.trim());
            existingDepartment.setDeptName(deptName.trim());
            existingDepartment.setDeptType(deptType != null ? deptType.trim() : "");
            existingDepartment.setBudget(budget);
            existingDepartment.setDescription(description != null ? description.trim() : "");
            existingDepartment.setUpdatedBy(getCurrentUsername(req));

            // 수정
            boolean success = departmentDAO.update(existingDepartment);

            Map<String, Object> result = new HashMap<>();
            result.put("success", success);
            result.put("message", success ? "부서가 성공적으로 수정되었습니다." : "부서 수정에 실패했습니다.");

            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(result));

        } catch (Exception e) {
            System.err.println("부서 수정 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            Map<String, Object> errorResult = new HashMap<>();
            errorResult.put("success", false);
            errorResult.put("message", e.getMessage());
            
            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(errorResult));
        }
    }

    /**
     * 부서 삭제
     */
    private void deleteDepartment(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        try {
            // 관리자 권한 체크
            if (!SessionUtil.isAdmin(req)) {
                Map<String, Object> errorResult = new HashMap<>();
                errorResult.put("success", false);
                errorResult.put("message", "부서 삭제는 관리자만 가능합니다.");
                resp.setContentType("application/json; charset=UTF-8");
                resp.getWriter().write(new Gson().toJson(errorResult));
                return;
            }
            
            Long departmentId = parseLongParameter(req, "id");
            
            if (departmentId == null) {
                throw new RuntimeException("부서 ID가 필요합니다.");
            }

            // 부서가 사용 중인지 확인
            if (departmentDAO.isDepartmentInUse(departmentId)) {
                Map<String, Object> errorResult = new HashMap<>();
                errorResult.put("success", false);
                errorResult.put("message", "해당 부서에 소속된 직원이 있어 삭제할 수 없습니다.");
                resp.setContentType("application/json; charset=UTF-8");
                resp.getWriter().write(new Gson().toJson(errorResult));
                return;
            }

            boolean success = departmentDAO.delete(departmentId);

            Map<String, Object> result = new HashMap<>();
            result.put("success", success);
            result.put("message", success ? "부서가 성공적으로 삭제되었습니다." : "부서 삭제에 실패했습니다.");

            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(result));

        } catch (Exception e) {
            System.err.println("부서 삭제 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            Map<String, Object> errorResult = new HashMap<>();
            errorResult.put("success", false);
            errorResult.put("message", e.getMessage());
            
            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(errorResult));
        }
    }

    /**
     * 부서 통계 조회
     */
    private void getDepartmentStats(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        try {
            List<Map<String, Object>> stats = departmentDAO.getEmployeeCountByDepartment();
            
            Map<String, Object> result = new HashMap<>();
            result.put("success", true);
            result.put("stats", stats);

            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(result));

        } catch (Exception e) {
            System.err.println("부서 통계 조회 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            Map<String, Object> errorResult = new HashMap<>();
            errorResult.put("success", false);
            errorResult.put("message", e.getMessage());
            
            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(errorResult));
        }
    }

    // 유틸리티 메서드들
    private Long parseLongParameter(HttpServletRequest req, String paramName) {
        try {
            String value = req.getParameter(paramName);
            return value != null && !value.trim().isEmpty() ? Long.valueOf(value.trim()) : null;
        } catch (NumberFormatException e) {
            System.err.println("parseLongParameter 오류 - " + paramName + ": " + e.getMessage());
            return null;
        }
    }

    private BigDecimal parseBigDecimalParameter(HttpServletRequest req, String paramName) {
        try {
            String value = req.getParameter(paramName);
            return value != null && !value.trim().isEmpty() ? new BigDecimal(value.trim()) : BigDecimal.ZERO;
        } catch (NumberFormatException e) {
            System.err.println("parseBigDecimalParameter 오류 - " + paramName + ": " + e.getMessage());
            return BigDecimal.ZERO;
        }
    }

    private String getCurrentUsername(HttpServletRequest req) {
        return SessionUtil.getCurrentUser(req) != null ? 
               SessionUtil.getCurrentUser(req).getUsername() : "SYSTEM";
    }
}
