// /src/main/java/com/mediflow/controller/hr/EmployeeServlet.java
package com.mediflow.controller.hr;

import com.mediflow.util.SessionUtil;
import com.mediflow.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;
import java.util.Map;
import java.util.ArrayList;
import java.util.HashMap;
import com.google.gson.Gson;

public class EmployeeServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        
        // 임시로 로그인 체크 비활성화 (테스트용)
        User loggedInUser = SessionUtil.getLoggedInUser(req);
        if (loggedInUser == null) {
            // 로그인하지 않은 사용자도 접근 허용 (테스트용)
            System.out.println("[EmployeeServlet] 비로그인 사용자 접근 허용 (테스트용)");
        } else {
            System.out.println("[EmployeeServlet] 로그인 사용자 접근: " + loggedInUser.getUsername());
        }

        String action = req.getParameter("action");
        String op = req.getParameter("op");
        
        // op 파라미터가 있으면 action으로 사용
        if (op != null && !op.isEmpty()) {
            action = op;
        }
        
        System.out.println("[EmployeeServlet] 직원관리 접근 - User: " + (loggedInUser != null ? loggedInUser.getUsername() : "비로그인") + ", Action: " + action);
        
        req.setAttribute("currentUser", loggedInUser);
        
        System.out.println("[EmployeeServlet] 처리할 action: " + action);
        switch (action != null ? action : "") {
            case "list" -> handleEmployeeList(req, resp);
            case "add", "form" -> handleAddEmployee(req, resp);
            case "view" -> handleViewEmployee(req, resp);
            case "edit" -> {
                System.out.println("[EmployeeServlet] edit action 처리 시작");
                handleEditEmployee(req, resp);
            }
            case "delete" -> handleDeleteEmployee(req, resp);
            case "payroll" -> handlePayroll(req, resp);
            case "export" -> handleExportEmployees(req, resp);
            default -> handleMain(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String action = req.getParameter("action");
        System.out.println("[EmployeeServlet] POST 요청 - action: " + action);
        
        switch (action != null ? action : "") {
            case "create" -> handleCreateEmployee(req, resp);
            case "update" -> handleUpdateEmployee(req, resp);
            case "delete" -> handleDeleteEmployee(req, resp);
            default -> doGet(req, resp);
        }
    }
    
    private void handleMain(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        resp.setContentType("text/html; charset=UTF-8");
        resp.getWriter().write(createEmployeeMainPage(req));
    }
    
    private void handleEmployeeList(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        try {
            // EmployeeDAO 인스턴스 생성
            com.mediflow.dao.EmployeeDAO employeeDAO = new com.mediflow.dao.EmployeeDAO();
            
            // JSON 형식 요청인지 확인
            String format = req.getParameter("format");
            if ("json".equals(format)) {
                try {
                    // JSON 요청 시에도 status 파라미터 처리
                    String status = req.getParameter("status");
                    if (status == null || status.trim().isEmpty()) {
                        status = "ACTIVE"; // 기본값을 ACTIVE로 설정
                    }
                    
                    // JSON 형식으로 직원 목록 반환
                    List<com.mediflow.model.Employee> employees = employeeDAO.findByConditions(
                        null, null, null, null, status
                    );
                    
                    System.out.println("[EmployeeServlet] JSON 요청 - 조회된 직원 수: " + (employees != null ? employees.size() : "null"));
                    
                    List<Map<String, Object>> employeeList = new ArrayList<>();
                    if (employees != null) {
                        for (com.mediflow.model.Employee emp : employees) {
                            try {
                                Map<String, Object> empMap = new HashMap<>();
                                empMap.put("employee_id", emp.getEmployeeId());
                                empMap.put("name", emp.getName() != null ? emp.getName() : "");
                                empMap.put("emp_no", emp.getEmpNo() != null ? emp.getEmpNo() : "");
                                empMap.put("dept_name", emp.getDepartmentName() != null ? emp.getDepartmentName() : "");
                                empMap.put("position_name", emp.getPositionName() != null ? emp.getPositionName() : "");
                                employeeList.add(empMap);
                            } catch (Exception e) {
                                System.err.println("[EmployeeServlet] 직원 데이터 변환 중 오류: " + e.getMessage());
                                e.printStackTrace();
                            }
                        }
                    }
                    
                    System.out.println("[EmployeeServlet] JSON 응답 - 변환된 직원 수: " + employeeList.size());
                    
                    resp.setContentType("application/json; charset=UTF-8");
                    resp.getWriter().write(new Gson().toJson(employeeList));
                    return;
                } catch (Exception e) {
                    System.err.println("[EmployeeServlet] JSON 응답 생성 중 오류: " + e.getMessage());
                    e.printStackTrace();
                    
                    // 오류 발생 시 빈 배열 반환
                    resp.setContentType("application/json; charset=UTF-8");
                    resp.getWriter().write(new Gson().toJson(new ArrayList<>()));
                    return;
                }
            }
            
            // 검색 및 필터 파라미터 추출
            String searchKeyword = req.getParameter("searchKeyword");
            String searchType = req.getParameter("searchType");
            String departmentIdStr = req.getParameter("departmentId");
            String positionId = req.getParameter("positionId");
            String status = req.getParameter("status");
            
            // departmentId를 Long으로 변환
            Long departmentId = null;
            if (departmentIdStr != null && !departmentIdStr.trim().isEmpty()) {
                try {
                    departmentId = Long.parseLong(departmentIdStr);
                } catch (NumberFormatException e) {
                    System.err.println("잘못된 부서 ID: " + departmentIdStr);
                }
            }
            
            // 검색 조건으로 직원 목록 조회 (기본값: ACTIVE 상태)
            if (status == null || status.trim().isEmpty()) {
                status = "ACTIVE"; // 기본값을 ACTIVE로 설정
            }
            List<com.mediflow.model.Employee> employees = employeeDAO.findByConditions(
                searchKeyword, searchType, departmentId, positionId, status
            );
            req.setAttribute("employees", employees);
            
            // 부서 목록 조회 (DepartmentDAO 사용)
            com.mediflow.dao.DepartmentDAO departmentDAO = new com.mediflow.dao.DepartmentDAO();
            List<com.mediflow.model.Department> departmentList = departmentDAO.findAll();
            // JSP에서 사용할 수 있도록 Map으로 변환
            List<Map<String, Object>> departments = new ArrayList<>();
            for (com.mediflow.model.Department dept : departmentList) {
                Map<String, Object> deptMap = new HashMap<>();
                deptMap.put("department_id", dept.getDepartmentId());
                deptMap.put("dept_name", dept.getDeptName());
                deptMap.put("dept_code", dept.getDeptCode());
                departments.add(deptMap);
            }
            req.setAttribute("departments", departments);
            
            // 직급 목록 조회 (PositionDAO 사용)
            com.mediflow.dao.PositionDAO positionDAO = new com.mediflow.dao.PositionDAO();
            List<com.mediflow.model.Position> positionList = positionDAO.findAll();
            // JSP에서 사용할 수 있도록 Map으로 변환
            List<Map<String, Object>> positions = new ArrayList<>();
            for (com.mediflow.model.Position pos : positionList) {
                Map<String, Object> posMap = new HashMap<>();
                posMap.put("position_id", pos.getPositionId());
                posMap.put("position_name", pos.getPositionName());
                posMap.put("position_level", pos.getPositionLevel());
                positions.add(posMap);
            }
            req.setAttribute("positions", positions);
            
            // 총 직원 수 설정
            req.setAttribute("totalCount", employees != null ? employees.size() : 0);
            
            // 페이징 정보 설정 (기본값)
            req.setAttribute("currentPage", 1);
            req.setAttribute("totalPages", 1);
            
            // 성공/오류 메시지 처리
            String successMessage = req.getParameter("successMessage");
            String errorMessage = req.getParameter("errorMessage");
            if (successMessage != null && !successMessage.trim().isEmpty()) {
                req.setAttribute("successMessage", successMessage);
            }
            if (errorMessage != null && !errorMessage.trim().isEmpty()) {
                req.setAttribute("errorMessage", errorMessage);
            }
            
            // 검색 파라미터들을 JSP로 전달 (폼 유지를 위해)
            req.setAttribute("searchKeyword", searchKeyword);
            req.setAttribute("searchType", searchType);
            req.setAttribute("selectedDepartmentId", departmentIdStr);
            req.setAttribute("selectedPositionId", positionId);
            req.setAttribute("selectedStatus", status);
            
            // JSP 헤더에서 사용하는 변수들 설정
            req.setAttribute("pageTitle", "직원 목록");
            req.setAttribute("currentUser", SessionUtil.getLoggedInUser(req));
            
            // employee-list.jsp로 포워딩
            req.getRequestDispatcher("/jsp/hr/employee-list.jsp").forward(req, resp);
            
        } catch (Exception e) {
            System.err.println("직원 목록 조회 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            // JSON 형식 요청인 경우 JSON 오류 응답
            String format = req.getParameter("format");
            if ("json".equals(format)) {
                resp.setContentType("application/json; charset=UTF-8");
                resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                Map<String, String> error = new HashMap<>();
                error.put("error", "직원 목록을 불러오는데 실패했습니다.");
                resp.getWriter().write(new Gson().toJson(error));
                return;
            }
            
            // 오류 발생 시 빈 데이터로 설정
            req.setAttribute("employees", new ArrayList<>());
            req.setAttribute("departments", new ArrayList<>());
            req.setAttribute("positions", new ArrayList<>());
            req.setAttribute("totalCount", 0);
            req.setAttribute("currentPage", 1);
            req.setAttribute("totalPages", 1);
            
            // employee-list.jsp로 포워딩
            req.getRequestDispatcher("/jsp/hr/employee-list.jsp").forward(req, resp);
        }
    }
    
    private void handleAddEmployee(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        try {
            // 관리자/매니저 권한 체크
            if (!SessionUtil.isAdmin(req) && !SessionUtil.isManager(req)) {
                req.getSession().setAttribute("errorMessage", "직원 등록은 관리자 또는 매니저만 가능합니다.");
                resp.sendRedirect(req.getContextPath() + "/hr/employee?action=list");
                return;
            }
            
            // 부서 목록 조회 (DepartmentDAO 사용)
            com.mediflow.dao.DepartmentDAO departmentDAO = new com.mediflow.dao.DepartmentDAO();
            List<com.mediflow.model.Department> departmentList = departmentDAO.findAll();
            // JSP에서 사용할 수 있도록 Map으로 변환
            List<Map<String, Object>> departments = new ArrayList<>();
            for (com.mediflow.model.Department dept : departmentList) {
                Map<String, Object> deptMap = new HashMap<>();
                deptMap.put("department_id", dept.getDepartmentId());
                deptMap.put("dept_name", dept.getDeptName());
                deptMap.put("dept_code", dept.getDeptCode());
                departments.add(deptMap);
            }
            req.setAttribute("departments", departments);
            
            // 직급 목록 조회 (PositionDAO 사용)
            com.mediflow.dao.PositionDAO positionDAO = new com.mediflow.dao.PositionDAO();
            List<com.mediflow.model.Position> positionList = positionDAO.findAll();
            // JSP에서 사용할 수 있도록 Map으로 변환
            List<Map<String, Object>> positions = new ArrayList<>();
            for (com.mediflow.model.Position pos : positionList) {
                Map<String, Object> posMap = new HashMap<>();
                posMap.put("position_id", pos.getPositionId());
                posMap.put("position_name", pos.getPositionName());
                posMap.put("position_level", pos.getPositionLevel());
                positions.add(posMap);
            }
            req.setAttribute("positions", positions);
            
            // JSP 헤더에서 사용하는 변수들 설정
            req.setAttribute("pageTitle", "직원 등록");
            req.setAttribute("currentUser", SessionUtil.getLoggedInUser(req));
            
            // employee-form.jsp로 포워딩
            req.getRequestDispatcher("/jsp/hr/employee-form.jsp").forward(req, resp);
            
        } catch (Exception e) {
            System.err.println("직원 등록 폼 로드 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            // 오류 발생 시 빈 데이터로 설정
            req.setAttribute("departments", new ArrayList<>());
            req.setAttribute("positions", new ArrayList<>());
            
            // employee-form.jsp로 포워딩
            req.getRequestDispatcher("/jsp/hr/employee-form.jsp").forward(req, resp);
        }
    }
    
    private void handlePayroll(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        // 급여관리 페이지로 리다이렉트
        resp.sendRedirect(req.getContextPath() + "/hr/payroll");
    }
    
    private void handleViewEmployee(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        try {
            // 직원 ID 파라미터 추출
            String employeeIdStr = req.getParameter("id");
            if (employeeIdStr == null || employeeIdStr.trim().isEmpty()) {
                req.setAttribute("errorMessage", "직원 ID가 제공되지 않았습니다.");
                resp.sendRedirect(req.getContextPath() + "/hr/employee?action=list");
                return;
            }
            
            Long employeeId;
            try {
                employeeId = Long.parseLong(employeeIdStr);
            } catch (NumberFormatException e) {
                req.setAttribute("errorMessage", "잘못된 직원 ID 형식입니다.");
                resp.sendRedirect(req.getContextPath() + "/hr/employees?action=list");
                return;
            }
            
            // EmployeeDAO를 사용하여 직원 정보 조회
            com.mediflow.dao.EmployeeDAO employeeDAO = new com.mediflow.dao.EmployeeDAO();
            com.mediflow.model.Employee employee = employeeDAO.findById(employeeId);
            
            if (employee == null) {
                req.setAttribute("errorMessage", "해당 직원을 찾을 수 없습니다. (ID: " + employeeId + ")");
                resp.sendRedirect(req.getContextPath() + "/hr/employees?action=list");
                return;
            }
            
            System.out.println("[EmployeeServlet] 직원 상세보기 - 조회된 직원: " + employee.getName() + " (ID: " + employee.getEmployeeId() + ")");
            
            // 직원 정보를 request에 설정
            req.setAttribute("employee", employee);
            
            // JSP 헤더에서 사용하는 변수들 설정
            req.setAttribute("pageTitle", "직원 상세 정보");
            req.setAttribute("currentUser", SessionUtil.getLoggedInUser(req));
            
            // employee-view.jsp로 포워딩
            req.getRequestDispatcher("/jsp/hr/employee-view.jsp").forward(req, resp);
            
        } catch (Exception e) {
            System.err.println("직원 상세보기 로드 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            req.setAttribute("errorMessage", "직원 정보를 불러오는데 실패했습니다: " + e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/hr/employee?action=list");
        }
    }
    
    private void handleEditEmployee(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        System.out.println("[EmployeeServlet] handleEditEmployee 시작");
        try {
            // 관리자/매니저 권한 체크
            if (!SessionUtil.isAdmin(req) && !SessionUtil.isManager(req)) {
                req.getSession().setAttribute("errorMessage", "직원 정보 수정은 관리자 또는 매니저만 가능합니다.");
                resp.sendRedirect(req.getContextPath() + "/hr/employee?action=list");
                return;
            }
            
            // 직원 ID 파라미터 추출
            String employeeIdStr = req.getParameter("id");
            System.out.println("[EmployeeServlet] 받은 직원 ID: " + employeeIdStr);
            if (employeeIdStr == null || employeeIdStr.trim().isEmpty()) {
                req.setAttribute("errorMessage", "직원 ID가 제공되지 않았습니다.");
                resp.sendRedirect(req.getContextPath() + "/hr/employee?action=list");
                return;
            }
            
            Long employeeId;
            try {
                employeeId = Long.parseLong(employeeIdStr);
            } catch (NumberFormatException e) {
                req.setAttribute("errorMessage", "잘못된 직원 ID 형식입니다.");
                resp.sendRedirect(req.getContextPath() + "/hr/employees?action=list");
                return;
            }
            
            // EmployeeDAO를 사용하여 직원 정보 조회
            com.mediflow.dao.EmployeeDAO employeeDAO = new com.mediflow.dao.EmployeeDAO();
            com.mediflow.model.Employee employee = employeeDAO.findById(employeeId);
            
            if (employee == null) {
                req.setAttribute("errorMessage", "해당 직원을 찾을 수 없습니다. (ID: " + employeeId + ")");
                resp.sendRedirect(req.getContextPath() + "/hr/employees?action=list");
                return;
            }
            
            System.out.println("[EmployeeServlet] 직원 수정 - 조회된 직원: " + employee.getName() + " (ID: " + employee.getEmployeeId() + ")");
            
            // 직원 정보를 request에 설정
            req.setAttribute("employee", employee);
            
            // 부서 목록 조회 (DepartmentDAO 사용)
            com.mediflow.dao.DepartmentDAO departmentDAO = new com.mediflow.dao.DepartmentDAO();
            List<com.mediflow.model.Department> departmentList = departmentDAO.findAll();
            // JSP에서 사용할 수 있도록 Map으로 변환
            List<Map<String, Object>> departments = new ArrayList<>();
            for (com.mediflow.model.Department dept : departmentList) {
                Map<String, Object> deptMap = new HashMap<>();
                deptMap.put("department_id", dept.getDepartmentId());
                deptMap.put("dept_name", dept.getDeptName());
                deptMap.put("dept_code", dept.getDeptCode());
                departments.add(deptMap);
            }
            req.setAttribute("departments", departments);
            
            // 직급 목록 조회 (PositionDAO 사용)
            com.mediflow.dao.PositionDAO positionDAO = new com.mediflow.dao.PositionDAO();
            List<com.mediflow.model.Position> positionList = positionDAO.findAll();
            // JSP에서 사용할 수 있도록 Map으로 변환
            List<Map<String, Object>> positions = new ArrayList<>();
            for (com.mediflow.model.Position pos : positionList) {
                Map<String, Object> posMap = new HashMap<>();
                posMap.put("position_id", pos.getPositionId());
                posMap.put("position_name", pos.getPositionName());
                posMap.put("position_level", pos.getPositionLevel());
                positions.add(posMap);
            }
            req.setAttribute("positions", positions);
            
            // JSP 헤더에서 사용하는 변수들 설정
            req.setAttribute("pageTitle", "직원 정보 수정");
            req.setAttribute("currentUser", SessionUtil.getLoggedInUser(req));
            
            // employee-form.jsp로 포워딩
            req.getRequestDispatcher("/jsp/hr/employee-form.jsp").forward(req, resp);
            
        } catch (Exception e) {
            System.err.println("직원 수정 폼 로드 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            req.setAttribute("errorMessage", "직원 정보를 불러오는데 실패했습니다: " + e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/hr/employee?action=list");
        }
    }
    
    private void handleDeleteEmployee(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        System.out.println("[EmployeeServlet] handleDeleteEmployee 시작");
        
        try {
            // 관리자 권한 체크
            if (!SessionUtil.isAdmin(req)) {
                req.getSession().setAttribute("errorMessage", "직원 삭제는 관리자만 가능합니다.");
                resp.sendRedirect(req.getContextPath() + "/hr/employee?action=list");
                return;
            }
            
            // 직원 ID 파라미터 추출
            String employeeIdStr = req.getParameter("id");
            System.out.println("[EmployeeServlet] 삭제할 직원 ID: " + employeeIdStr);
            
            if (employeeIdStr == null || employeeIdStr.trim().isEmpty()) {
                req.setAttribute("errorMessage", "직원 ID가 제공되지 않았습니다.");
                resp.sendRedirect(req.getContextPath() + "/hr/employee?action=list");
                return;
            }
            
            Long employeeId;
            try {
                employeeId = Long.parseLong(employeeIdStr);
            } catch (NumberFormatException e) {
                req.setAttribute("errorMessage", "잘못된 직원 ID 형식입니다.");
                resp.sendRedirect(req.getContextPath() + "/hr/employees?action=list");
                return;
            }
            
            // EmployeeDAO를 사용하여 직원 정보 조회
            com.mediflow.dao.EmployeeDAO employeeDAO = new com.mediflow.dao.EmployeeDAO();
            com.mediflow.model.Employee employee = employeeDAO.findById(employeeId);
            
            if (employee == null) {
                req.setAttribute("errorMessage", "해당 직원을 찾을 수 없습니다. (ID: " + employeeId + ")");
                resp.sendRedirect(req.getContextPath() + "/hr/employees?action=list");
                return;
            }
            
            System.out.println("[EmployeeServlet] 삭제할 직원: " + employee.getName() + " (ID: " + employee.getEmployeeId() + ")");
            
            // 실제 삭제 대신 상태를 'RESIGN'으로 변경 (소프트 삭제)
            boolean success = employeeDAO.updateEmployeeStatus(employeeId, "RESIGN");
            
            if (success) {
                System.out.println("[EmployeeServlet] 직원 삭제 성공: " + employee.getName());
                req.getSession().setAttribute("successMessage", "직원이 성공적으로 삭제되었습니다.");
                resp.sendRedirect(req.getContextPath() + "/hr/employee?action=list");
            } else {
                System.out.println("[EmployeeServlet] 직원 삭제 실패: " + employee.getName());
                req.getSession().setAttribute("errorMessage", "직원 삭제에 실패했습니다.");
                resp.sendRedirect(req.getContextPath() + "/hr/employee?action=list");
            }
            
        } catch (Exception e) {
            System.err.println("[EmployeeServlet] 직원 삭제 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            req.setAttribute("errorMessage", "직원 삭제 중 오류가 발생했습니다: " + e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/hr/employee?action=list");
        }
    }
    
    private void handleExportEmployees(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        // 엑셀 내보내기 기능 (임시로 목록으로 리다이렉트)
        resp.sendRedirect(req.getContextPath() + "/hr/employee?action=list");
    }
    
    private String createEmployeeMainPage(HttpServletRequest req) {
        String contextPath = req.getContextPath();
        User user = (User) req.getAttribute("currentUser");
        
        try {
            // 부서별 직원 수 조회
            com.mediflow.dao.EmployeeDAO employeeDAO = new com.mediflow.dao.EmployeeDAO();
            List<Map<String, Object>> departmentStats = null;
            
            try {
                departmentStats = employeeDAO.getEmployeeCountByDepartment();
                // 디버깅: 데이터 확인
                System.out.println("[EmployeeServlet] 부서별 통계 데이터: " + (departmentStats != null ? departmentStats.size() : 0) + "개");
                if (departmentStats != null) {
                    for (Map<String, Object> dept : departmentStats) {
                        System.out.println("[EmployeeServlet] 부서 데이터: " + dept);
                    }
                }
            } catch (Exception e) {
                System.err.println("[EmployeeServlet] 부서별 직원 수 조회 실패: " + e.getMessage());
                departmentStats = null;
            }
            
            // 실제 데이터베이스에서 부서별 직원 수 조회
            System.out.println("[EmployeeServlet] 실제 데이터 조회 결과: " + (departmentStats != null ? departmentStats.size() : 0) + "개 부서");
            
            // 임시 데이터 제거 - 실제 데이터만 사용
            if (departmentStats == null) {
                departmentStats = new ArrayList<>();
            }
            
            // 부서별 현황 HTML 생성
            StringBuilder departmentHtml = new StringBuilder();
            
            if (departmentStats != null && !departmentStats.isEmpty()) {
                for (Map<String, Object> dept : departmentStats) {
                    // EmployeeDAO.getEmployeeCountByDepartment()에서 반환하는 컬럼명 사용
                    String deptName = (String) dept.get("department_name");
                    Number employeeCount = (Number) dept.get("employee_count");
                    
                    System.out.println("[EmployeeServlet] 부서: " + deptName + ", 직원수: " + employeeCount);
                    
                    if (deptName != null && employeeCount != null) {
                        departmentHtml.append(String.format("""
                                    <div class="col-md-4 mb-3">
                                        <div class="text-center p-3 bg-light rounded">
                                            <div class="h4 text-info">%d명</div>
                                            <div class="text-muted">%s</div>
                                        </div>
                                    </div>
                                    """, employeeCount.intValue(), deptName));
                    }
                }
            } else {
                // 데이터가 없을 때 기본 메시지
                departmentHtml.append("""
                    <div class="col-12">
                        <div class="text-center p-4">
                            <i class="fas fa-info-circle text-muted mb-3" style="font-size: 2rem;"></i>
                            <h5 class="text-muted">부서별 직원 현황</h5>
                            <p class="text-muted">현재 등록된 부서별 직원 데이터가 없습니다.</p>
                        </div>
                    </div>
                    """);
            }
            
            // 전체 통계 조회 (활성 상태만)
            int totalEmployees = employeeDAO.getTotalCount(null, null, null, null, "ACTIVE");
            int activeEmployees = employeeDAO.getTotalCount(null, null, null, null, "ACTIVE");
            
            // 이번 달 신규 직원 수 조회
            int newEmployeesThisMonth = employeeDAO.getNewEmployeesThisMonth();
            
            System.out.println("[EmployeeServlet] 직원 통계 - 총 직원수: " + totalEmployees + "명, 활성 직원수: " + activeEmployees + "명, 이번 달 신규: " + newEmployeesThisMonth + "명");
            
            // 부서 수 조회
            com.mediflow.dao.DepartmentDAO departmentDAO = new com.mediflow.dao.DepartmentDAO();
            List<com.mediflow.model.Department> departments = departmentDAO.findAll();
            int totalDepartments = departments.size();
            
            return String.format("""
                <!DOCTYPE html>
                <html lang="ko">
                <head>
                    <meta charset="UTF-8">
                    <title>직원관리 | MediFlow</title>
                    <meta name="viewport" content="width=device-width, initial-scale=1">
                    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
                    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
                    <style>
                        .stat-card { 
                            background: linear-gradient(135deg, #3498db 0%%, #2980b9 100%%); 
                            color: white; 
                            border-radius: 15px; 
                            padding: 1.5rem; 
                            margin-bottom: 1rem; 
                            box-shadow: 0 4px 15px rgba(52, 152, 219, 0.3);
                        }
                        .stat-number { font-size: 2rem; font-weight: bold; }
                        .quick-action { 
                            border: 2px solid #3498db; 
                            border-radius: 10px; 
                            padding: 1rem; 
                            text-decoration: none; 
                            color: #3498db; 
                            display: block; 
                            transition: all 0.3s; 
                            margin-bottom: 1rem;
                        }
                        .quick-action:hover { 
                            background: #3498db; 
                            color: white; 
                            text-decoration: none; 
                        }
                    </style>
                </head>
                <body>
                    <div class="container mt-4">
                        <div class="d-flex justify-content-between align-items-center mb-4">
                            <h1><i class="fas fa-users text-info me-2"></i>직원 관리 시스템</h1>
                            <div>
                                <span class="badge bg-info">%s님 로그인됨</span>
                                <a href="%s/dashboard" class="btn btn-outline-primary ms-2">대시보드</a>
                            </div>
                        </div>
                        
                        <!-- 통계 카드 -->
                        <div class="row mb-4">
                            <div class="col-md-3">
                                <div class="stat-card text-center">
                                    <div class="stat-number">%d</div>
                                    <div>총 직원 수</div>
                                </div>
                            </div>
                            <div class="col-md-3">
                                <div class="stat-card text-center">
                                    <div class="stat-number">%d</div>
                                    <div>활성 직원</div>
                                </div>
                            </div>
                            <div class="col-md-3">
                                <div class="stat-card text-center">
                                    <div class="stat-number">%d</div>
                                    <div>부서 수</div>
                                </div>
                            </div>
                            <div class="col-md-3">
                                <div class="stat-card text-center">
                                    <div class="stat-number">%d</div>
                                    <div>이번 달 신규</div>
                                </div>
                            </div>
                        </div>
                        
                        <!-- 빠른 액션 -->
                        <div class="row mb-4">
                            <div class="col-md-3">
                                <a href="%s/employee?action=list" class="quick-action text-center">
                                    <i class="fas fa-users d-block mb-2" style="font-size: 2rem;"></i>
                                    직원 목록
                                </a>
                            </div>
                            <div class="col-md-3">
                                <a href="%s/employee?action=add" class="quick-action text-center">
                                    <i class="fas fa-user-plus d-block mb-2" style="font-size: 2rem;"></i>
                                    직원 등록
                                </a>
                            </div>
                            <div class="col-md-3">
                                <a href="%s/employee?action=payroll" class="quick-action text-center">
                                    <i class="fas fa-money-bill-wave d-block mb-2" style="font-size: 2rem;"></i>
                                    급여 관리
                                </a>
                            </div>
                            <div class="col-md-3">
                                <a href="%s/reports" class="quick-action text-center">
                                    <i class="fas fa-chart-pie d-block mb-2" style="font-size: 2rem;"></i>
                                    HR 통계
                                </a>
                            </div>
                        </div>
                        
                        <!-- 부서별 현황 -->
                        <div class="card">
                            <div class="card-header">
                                <h5><i class="fas fa-building me-2"></i>부서별 직원 현황</h5>
                            </div>
                            <div class="card-body">
                                <div class="row">
                                    %s
                                </div>
                                <div class="text-center mt-3">
                                    <p class="text-muted">
                                        <i class="fas fa-info-circle me-1"></i>
                                        부서별 직원 현황이 실시간으로 업데이트됩니다.
                                    </p>
                                </div>
                            </div>
                        </div>
                    </div>
                </body>
                </html>
                """, 
                user.getDisplayName(), contextPath, totalEmployees, activeEmployees, totalDepartments, newEmployeesThisMonth, 
                contextPath, contextPath, contextPath, contextPath, departmentHtml.toString());
                
        } catch (Exception e) {
            System.err.println("[EmployeeServlet] 메인 페이지 생성 실패: " + e.getMessage());
            e.printStackTrace();
            
            // 오류 발생 시 기본 페이지 반환
            return String.format("""
                <!DOCTYPE html>
                <html lang="ko">
                <head>
                    <meta charset="UTF-8">
                    <title>직원관리 | MediFlow</title>
                    <meta name="viewport" content="width=device-width, initial-scale=1">
                    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
                    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
                </head>
                <body>
                    <div class="container mt-4">
                        <div class="alert alert-danger">
                            <h4><i class="fas fa-exclamation-triangle me-2"></i>시스템 오류</h4>
                            <p>페이지를 불러오는데 실패했습니다. 잠시 후 다시 시도해주세요.</p>
                            <a href="%s/dashboard" class="btn btn-primary">대시보드로 돌아가기</a>
                        </div>
                    </div>
                </body>
                </html>
                """, contextPath);
        }
    }
    
    private String createSimplePage(String title, String description, String contextPath) {
        return String.format("""
            <!DOCTYPE html>
            <html lang="ko">
            <head>
                <meta charset="UTF-8">
                <title>%s | MediFlow</title>
                <meta name="viewport" content="width=device-width, initial-scale=1">
                <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
                <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
            </head>
            <body>
                <div class="container mt-5">
                    <div class="card">
                        <div class="card-header bg-info text-white">
                            <h4><i class="fas fa-users me-2"></i>%s</h4>
                        </div>
                        <div class="card-body text-center py-5">
                            <i class="fas fa-cogs text-muted mb-3" style="font-size: 3rem;"></i>
                            <h5>기능 개발 중</h5>
                            <p class="text-muted">%s</p>
                            <div class="mt-4">
                                <a href="%s/employee" class="btn btn-info me-2">직원관리 메인</a>
                                <a href="%s/dashboard" class="btn btn-outline-primary">대시보드</a>
                            </div>
                        </div>
                    </div>
                </div>
            </body>
            </html>
            """, title, title, description, contextPath, contextPath);
    }
    
    private void handleCreateEmployee(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        try {
            // 관리자/매니저 권한 체크
            if (!SessionUtil.isAdmin(req) && !SessionUtil.isManager(req)) {
                req.getSession().setAttribute("errorMessage", "직원 등록은 관리자 또는 매니저만 가능합니다.");
                resp.sendRedirect(req.getContextPath() + "/hr/employee?action=list");
                return;
            }
            
            System.out.println("[EmployeeServlet] 직원 생성 요청 처리 시작");
            
            // 폼 데이터 파싱
            com.mediflow.model.Employee employee = parseEmployeeFromRequest(req);
            
            // 사번 중복 체크
            String empNo = employee.getEmpNo();
            if (empNo != null && !empNo.trim().isEmpty()) {
                com.mediflow.dao.EmployeeDAO employeeDAO = new com.mediflow.dao.EmployeeDAO();
                if (employeeDAO.existsByEmpNo(empNo)) {
                    req.setAttribute("errorMessage", "이미 존재하는 사번입니다: " + empNo);
                    req.setAttribute("employee", employee);
                    handleAddEmployee(req, resp);
                    return;
                }
            }
            
            // 이메일 중복 체크
            String email = employee.getEmail();
            if (email != null && !email.trim().isEmpty()) {
                com.mediflow.dao.EmployeeDAO employeeDAO = new com.mediflow.dao.EmployeeDAO();
                if (employeeDAO.existsByEmail(email)) {
                    req.setAttribute("errorMessage", "이미 존재하는 이메일입니다: " + email);
                    req.setAttribute("employee", employee);
                    handleAddEmployee(req, resp);
                    return;
                }
            }
            
            // 데이터베이스에 저장
            com.mediflow.dao.EmployeeDAO employeeDAO = new com.mediflow.dao.EmployeeDAO();
            Long newEmployeeId = employeeDAO.insert(employee);
            
            if (newEmployeeId != null && newEmployeeId > 0) {
                System.out.println("[EmployeeServlet] 직원 생성 성공 - ID: " + newEmployeeId);
                req.getSession().setAttribute("successMessage", "직원이 성공적으로 등록되었습니다.");
                resp.sendRedirect(req.getContextPath() + "/hr/employee?action=list");
            } else {
                System.out.println("[EmployeeServlet] 직원 생성 실패");
                req.setAttribute("errorMessage", "직원 등록에 실패했습니다.");
                req.setAttribute("employee", employee);
                handleAddEmployee(req, resp);
            }
            
        } catch (Exception e) {
            System.err.println("[EmployeeServlet] 직원 생성 중 오류: " + e.getMessage());
            e.printStackTrace();
            req.setAttribute("errorMessage", "직원 등록 중 오류가 발생했습니다: " + e.getMessage());
            handleAddEmployee(req, resp);
        }
    }
    
    private void handleUpdateEmployee(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        try {
            // 관리자/매니저 권한 체크
            if (!SessionUtil.isAdmin(req) && !SessionUtil.isManager(req)) {
                req.getSession().setAttribute("errorMessage", "직원 정보 수정은 관리자 또는 매니저만 가능합니다.");
                resp.sendRedirect(req.getContextPath() + "/hr/employee?action=list");
                return;
            }
            
            System.out.println("[EmployeeServlet] 직원 수정 요청 처리 시작");
            
            // 직원 ID 파라미터 추출
            String employeeIdStr = req.getParameter("employeeId");
            if (employeeIdStr == null || employeeIdStr.trim().isEmpty()) {
                req.setAttribute("errorMessage", "직원 ID가 제공되지 않았습니다.");
                resp.sendRedirect(req.getContextPath() + "/hr/employee?action=list");
                return;
            }
            
            Long employeeId;
            try {
                employeeId = Long.parseLong(employeeIdStr);
            } catch (NumberFormatException e) {
                req.setAttribute("errorMessage", "잘못된 직원 ID 형식입니다.");
                resp.sendRedirect(req.getContextPath() + "/hr/employee?action=list");
                return;
            }
            
            // 폼 데이터 파싱
            com.mediflow.model.Employee employee = parseEmployeeFromRequest(req);
            employee.setEmployeeId(employeeId);
            
            // 데이터베이스 업데이트
            com.mediflow.dao.EmployeeDAO employeeDAO = new com.mediflow.dao.EmployeeDAO();
            boolean success = employeeDAO.update(employee);
            
            if (success) {
                System.out.println("[EmployeeServlet] 직원 수정 성공 - ID: " + employeeId);
                req.getSession().setAttribute("successMessage", "직원 정보가 성공적으로 수정되었습니다.");
                resp.sendRedirect(req.getContextPath() + "/hr/employee?action=list");
            } else {
                System.out.println("[EmployeeServlet] 직원 수정 실패 - ID: " + employeeId);
                req.setAttribute("errorMessage", "직원 정보 수정에 실패했습니다.");
                req.setAttribute("employee", employee);
                handleEditEmployee(req, resp);
            }
            
        } catch (Exception e) {
            System.err.println("[EmployeeServlet] 직원 수정 중 오류: " + e.getMessage());
            e.printStackTrace();
            req.setAttribute("errorMessage", "직원 수정 중 오류가 발생했습니다: " + e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/hr/employee?action=list");
        }
    }
    
    private com.mediflow.model.Employee parseEmployeeFromRequest(HttpServletRequest req) {
        com.mediflow.model.Employee employee = new com.mediflow.model.Employee();
        
        // 기본 정보
        employee.setName(req.getParameter("name"));
        employee.setEmpNo(req.getParameter("empNo"));
        employee.setEmail(req.getParameter("email"));
        employee.setPhone(req.getParameter("phone"));
        
        // 부서 정보
        String departmentIdStr = req.getParameter("departmentId");
        if (departmentIdStr != null && !departmentIdStr.trim().isEmpty()) {
            try {
                employee.setDepartmentId(Long.parseLong(departmentIdStr));
            } catch (NumberFormatException e) {
                System.err.println("잘못된 부서 ID: " + departmentIdStr);
            }
        }
        
        // 직급 정보
        String positionIdStr = req.getParameter("positionId");
        if (positionIdStr != null && !positionIdStr.trim().isEmpty()) {
            employee.setPositionId(positionIdStr);
        }
        
        // 고용형태
        employee.setEmploymentType(req.getParameter("employmentType"));
        
        // 기본급
        String baseSalaryStr = req.getParameter("baseSalary");
        if (baseSalaryStr != null && !baseSalaryStr.trim().isEmpty()) {
            try {
                // 천단위 콤마 제거
                baseSalaryStr = baseSalaryStr.replace(",", "");
                employee.setBaseSalary(new java.math.BigDecimal(baseSalaryStr));
            } catch (NumberFormatException e) {
                System.err.println("잘못된 기본급: " + baseSalaryStr);
            }
        }
        
        // 입사일
        String hireDateStr = req.getParameter("hireDate");
        if (hireDateStr != null && !hireDateStr.trim().isEmpty()) {
            try {
                java.time.format.DateTimeFormatter formatter = java.time.format.DateTimeFormatter.ofPattern("yyyy-MM-dd");
                java.time.LocalDate hireDate = java.time.LocalDate.parse(hireDateStr, formatter);
                employee.setHireDate(hireDate);
            } catch (Exception e) {
                System.err.println("잘못된 입사일: " + hireDateStr + " - " + e.getMessage());
            }
        }
        
        // 상태 (기본값: ACTIVE)
        String status = req.getParameter("status");
        if (status == null || status.trim().isEmpty()) {
            status = "ACTIVE";
        }
        employee.setStatus(status);
        
        return employee;
    }
}
