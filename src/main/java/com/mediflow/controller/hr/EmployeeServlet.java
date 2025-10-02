// /src/main/java/com/mediflow/controller/hr/EmployeeServlet.java
package com.mediflow.controller.hr;

import com.mediflow.util.SessionUtil;
import com.mediflow.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.*;

@WebServlet("/hr/employee")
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
        System.out.println("[EmployeeServlet] 직원관리 접근 - User: " + loggedInUser.getUsername() + ", Action: " + action);
        
        req.setAttribute("currentUser", loggedInUser);
        
        switch (action != null ? action : "") {
            case "list" -> handleEmployeeList(req, resp);
            case "add" -> handleEmployeeAdd(req, resp);
            case "view" -> handleEmployeeView(req, resp);
            case "edit" -> handleEmployeeEdit(req, resp);
            case "payroll" -> handlePayrollManagement(req, resp);
            default -> handleMain(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String action = req.getParameter("action");
        System.out.println("[EmployeeServlet] POST 요청 - Action: " + action);
        
        switch (action != null ? action : "") {
            case "delete" -> handleEmployeeDelete(req, resp);
            case "verifyPassword" -> handlePasswordVerification(req, resp);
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
            // 검색 파라미터 추출
            String searchKeyword = req.getParameter("searchKeyword");
            String searchType = req.getParameter("searchType");
            String departmentIdStr = req.getParameter("departmentId");
            String positionIdStr = req.getParameter("positionId");
            String status = req.getParameter("status");
            
            // 파라미터를 Long으로 변환
            Long departmentId = null;
            Long positionId = null;
            if (departmentIdStr != null && !departmentIdStr.trim().isEmpty()) {
                try {
                    departmentId = Long.parseLong(departmentIdStr);
                } catch (NumberFormatException e) {
                    System.err.println("부서 ID 파싱 오류: " + departmentIdStr);
                }
            }
            if (positionIdStr != null && !positionIdStr.trim().isEmpty()) {
                try {
                    positionId = Long.parseLong(positionIdStr);
                } catch (NumberFormatException e) {
                    System.err.println("직급 ID 파싱 오류: " + positionIdStr);
                }
            }
            
            // EmployeeDAO를 사용하여 직원 목록 조회 (검색 조건 적용)
            com.mediflow.dao.EmployeeDAO employeeDAO = new com.mediflow.dao.EmployeeDAO();
            java.util.List<com.mediflow.model.Employee> employees;
            
            // 검색 조건이 있으면 검색 메서드 사용, 없으면 전체 조회
            if ((searchKeyword != null && !searchKeyword.trim().isEmpty()) || 
                departmentId != null || positionId != null || 
                (status != null && !status.trim().isEmpty())) {
                employees = employeeDAO.searchEmployees(searchKeyword, searchType, departmentId, positionId, status);
            } else {
                employees = employeeDAO.getAllActiveEmployees();
            }
            
            // DepartmentDAO를 사용하여 부서 목록 조회
            com.mediflow.dao.DepartmentDAO departmentDAO = new com.mediflow.dao.DepartmentDAO();
            java.util.List<com.mediflow.model.Department> departments = departmentDAO.getAllDepartments();
            
            // PositionDAO를 사용하여 직급 목록 조회
            com.mediflow.dao.PositionDAO positionDAO = new com.mediflow.dao.PositionDAO();
            java.util.List<com.mediflow.model.Position> positions = positionDAO.getAllPositions();
            
            // 요청 속성에 데이터 설정
            req.setAttribute("employees", employees);
            req.setAttribute("departments", departments);
            req.setAttribute("positions", positions);
            
            // 검색 파라미터를 JSP로 전달 (폼 유지용)
            req.setAttribute("searchKeyword", searchKeyword);
            req.setAttribute("searchType", searchType);
            req.setAttribute("selectedDepartmentId", departmentIdStr);
            req.setAttribute("selectedPositionId", positionIdStr);
            req.setAttribute("selectedStatus", status);
            
            // JSP 페이지로 포워딩
            req.getRequestDispatcher("/jsp/hr/employee-list.jsp").forward(req, resp);
            
        } catch (Exception e) {
            e.printStackTrace();
            
            // 응답이 이미 커밋되었는지 확인
            if (resp.isCommitted()) {
                System.err.println("응답이 이미 커밋되어 forward할 수 없습니다.");
                return;
            }
            
            try {
                req.setAttribute("error", "직원 목록을 불러오는 중 오류가 발생했습니다: " + e.getMessage());
        req.getRequestDispatcher("/jsp/hr/employee-list.jsp").forward(req, resp);
            } catch (Exception forwardException) {
                System.err.println("Forward 중 오류 발생: " + forwardException.getMessage());
                // Forward 실패 시 직접 응답 작성
                resp.setContentType("text/html; charset=UTF-8");
                resp.getWriter().write("<html><body><h1>오류 발생</h1><p>직원 목록을 불러오는 중 오류가 발생했습니다.</p></body></html>");
            }
        }
    }
    
    private void handleEmployeeAdd(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        try {
            // DepartmentDAO를 사용하여 부서 목록 조회
            com.mediflow.dao.DepartmentDAO departmentDAO = new com.mediflow.dao.DepartmentDAO();
            java.util.List<com.mediflow.model.Department> departments = departmentDAO.getAllDepartments();
            
            // PositionDAO를 사용하여 직급 목록 조회
            com.mediflow.dao.PositionDAO positionDAO = new com.mediflow.dao.PositionDAO();
            java.util.List<com.mediflow.model.Position> positions = positionDAO.getAllPositions();
            
            // 요청 속성에 데이터 설정
            req.setAttribute("departments", departments);
            req.setAttribute("positions", positions);
            
            // JSP 페이지로 포워딩
            req.getRequestDispatcher("/jsp/hr/employee-form.jsp").forward(req, resp);
            
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("error", "직원 등록 폼을 불러오는 중 오류가 발생했습니다: " + e.getMessage());
            req.getRequestDispatcher("/jsp/hr/employee-form.jsp").forward(req, resp);
        }
    }
    
    private void handleEmployeeView(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        try {
            String idParam = req.getParameter("id");
            if (idParam == null || idParam.trim().isEmpty()) {
                req.setAttribute("error", "직원 ID가 제공되지 않았습니다.");
                handleEmployeeList(req, resp);
                return;
            }
            
            Long employeeId = Long.parseLong(idParam);
            com.mediflow.dao.EmployeeDAO employeeDAO = new com.mediflow.dao.EmployeeDAO();
            com.mediflow.model.Employee employee = employeeDAO.getEmployeeById(employeeId);
            
            if (employee == null) {
                req.setAttribute("error", "해당 직원을 찾을 수 없습니다.");
                handleEmployeeList(req, resp);
                return;
            }
            
            req.setAttribute("employee", employee);
            req.getRequestDispatcher("/jsp/hr/employee-view.jsp").forward(req, resp);
            
        } catch (NumberFormatException e) {
            req.setAttribute("error", "잘못된 직원 ID 형식입니다.");
            handleEmployeeList(req, resp);
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("error", "직원 정보를 불러오는 중 오류가 발생했습니다: " + e.getMessage());
            handleEmployeeList(req, resp);
        }
    }
    
    private void handleEmployeeEdit(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        try {
            String idParam = req.getParameter("id");
            if (idParam == null || idParam.trim().isEmpty()) {
                req.setAttribute("error", "직원 ID가 제공되지 않았습니다.");
                handleEmployeeList(req, resp);
                return;
            }
            
            Long employeeId = Long.parseLong(idParam);
            com.mediflow.dao.EmployeeDAO employeeDAO = new com.mediflow.dao.EmployeeDAO();
            com.mediflow.model.Employee employee = employeeDAO.getEmployeeById(employeeId);
            
            if (employee == null) {
                req.setAttribute("error", "해당 직원을 찾을 수 없습니다.");
                handleEmployeeList(req, resp);
                return;
            }
            
            // DepartmentDAO를 사용하여 부서 목록 조회
            com.mediflow.dao.DepartmentDAO departmentDAO = new com.mediflow.dao.DepartmentDAO();
            java.util.List<com.mediflow.model.Department> departments = departmentDAO.getAllDepartments();
            
            // PositionDAO를 사용하여 직급 목록 조회
            com.mediflow.dao.PositionDAO positionDAO = new com.mediflow.dao.PositionDAO();
            java.util.List<com.mediflow.model.Position> positions = positionDAO.getAllPositions();
            
            // 요청 속성에 데이터 설정
            req.setAttribute("employee", employee);
            req.setAttribute("departments", departments);
            req.setAttribute("positions", positions);
            
        req.getRequestDispatcher("/jsp/hr/employee-form.jsp").forward(req, resp);
            
        } catch (NumberFormatException e) {
            req.setAttribute("error", "잘못된 직원 ID 형식입니다.");
            handleEmployeeList(req, resp);
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("error", "직원 정보를 불러오는 중 오류가 발생했습니다: " + e.getMessage());
            handleEmployeeList(req, resp);
        }
    }
    
    private void handlePasswordVerification(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        try {
            // JSON 응답을 위한 설정
            resp.setContentType("application/json; charset=UTF-8");
            
            // 현재 로그인한 사용자 확인
            User loggedInUser = SessionUtil.getLoggedInUser(req);
            if (loggedInUser == null) {
                resp.getWriter().write("{\"success\": false, \"message\": \"로그인이 필요합니다.\"}");
                return;
            }
            
            // 입력된 비밀번호 가져오기
            String inputPassword = req.getParameter("password");
            if (inputPassword == null || inputPassword.trim().isEmpty()) {
                resp.getWriter().write("{\"success\": false, \"message\": \"비밀번호를 입력해주세요.\"}");
                return;
            }
            
            // 데이터베이스에서 현재 사용자의 실제 비밀번호 조회
            com.mediflow.dao.UserDAO userDAO = new com.mediflow.dao.UserDAO();
            User dbUser = userDAO.getFullUserInfo(loggedInUser.getUserId().intValue());
            
            if (dbUser == null) {
                resp.getWriter().write("{\"success\": false, \"message\": \"사용자 정보를 찾을 수 없습니다.\"}");
                return;
            }
            
            // 비밀번호 검증
            boolean isValid = com.mediflow.util.PasswordUtil.matches(inputPassword, dbUser.getPassword());
            
            if (isValid) {
                resp.getWriter().write("{\"success\": true, \"message\": \"비밀번호가 확인되었습니다.\"}");
            } else {
                resp.getWriter().write("{\"success\": false, \"message\": \"비밀번호가 올바르지 않습니다.\"}");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            resp.getWriter().write("{\"success\": false, \"message\": \"비밀번호 확인 중 오류가 발생했습니다.\"}");
        }
    }
    
    private void handleEmployeeDelete(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        try {
            // 권한 확인
            User loggedInUser = SessionUtil.getLoggedInUser(req);
            if (loggedInUser == null || !"ADMIN".equals(loggedInUser.getRole())) {
                req.setAttribute("error", "직원 삭제는 관리자 권한이 필요합니다.");
                handleEmployeeList(req, resp);
                return;
            }
            
            String idParam = req.getParameter("id");
            if (idParam == null || idParam.trim().isEmpty()) {
                req.setAttribute("error", "직원 ID가 제공되지 않았습니다.");
                handleEmployeeList(req, resp);
                return;
            }
            
            Long employeeId = Long.parseLong(idParam);
            com.mediflow.dao.EmployeeDAO employeeDAO = new com.mediflow.dao.EmployeeDAO();
            
            // 직원 정보 조회 (삭제 전 확인)
            com.mediflow.model.Employee employee = employeeDAO.getEmployeeById(employeeId);
            if (employee == null) {
                req.setAttribute("error", "해당 직원을 찾을 수 없습니다.");
                handleEmployeeList(req, resp);
                return;
            }
            
            // 직원 삭제 (비활성화)
            boolean success = employeeDAO.deactivateEmployee(employeeId);
            
            if (success) {
                req.setAttribute("success", employee.getName() + " 직원이 성공적으로 삭제되었습니다.");
            } else {
                req.setAttribute("error", "직원 삭제에 실패했습니다.");
            }
            
            // 직원 목록으로 리다이렉트
            handleEmployeeList(req, resp);
            
        } catch (NumberFormatException e) {
            req.setAttribute("error", "잘못된 직원 ID 형식입니다.");
            handleEmployeeList(req, resp);
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("error", "직원 삭제 중 오류가 발생했습니다: " + e.getMessage());
            handleEmployeeList(req, resp);
        }
    }
    
    private void handlePayrollManagement(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        // PayrollServlet으로 리다이렉트
        String contextPath = req.getContextPath();
        String queryString = req.getQueryString();
        
        // 기존 쿼리 파라미터 유지하면서 action=list로 변경
        String redirectUrl = contextPath + "/hr/payroll?action=list";
        if (queryString != null && !queryString.isEmpty()) {
            // action=payroll을 action=list로 변경
            queryString = queryString.replace("action=payroll", "action=list");
            redirectUrl = contextPath + "/hr/payroll?" + queryString;
        }
        
        resp.sendRedirect(redirectUrl);
    }
    
    private String createEmployeeMainPage(HttpServletRequest req) {
        String contextPath = req.getContextPath();
        User user = (User) req.getAttribute("currentUser");
        
        // 실제 데이터베이스에서 통계 데이터 가져오기
        Map<String, Object> statistics = getEmployeeStatistics();
        
        StringBuilder html = new StringBuilder();
        html.append("<!DOCTYPE html>");
        html.append("<html lang=\"ko\">");
        html.append("<head>");
        html.append("<meta charset=\"UTF-8\">");
        html.append("<title>직원관리 | MediFlow</title>");
        html.append("<meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">");
        html.append("<link href=\"https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css\" rel=\"stylesheet\">");
        html.append("<link rel=\"stylesheet\" href=\"https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css\">");
        html.append("<style>");
        html.append(".stat-card { background: linear-gradient(135deg, #3498db 0%, #2980b9 100%); color: white; border-radius: 15px; padding: 1.5rem; margin-bottom: 1rem; box-shadow: 0 4px 15px rgba(52, 152, 219, 0.3); }");
        html.append(".stat-number { font-size: 2rem; font-weight: bold; }");
        html.append(".quick-action { border: 2px solid #3498db; border-radius: 10px; padding: 1rem; text-decoration: none; color: #3498db; display: block; transition: all 0.3s; margin-bottom: 1rem; }");
        html.append(".quick-action:hover { background: #3498db; color: white; text-decoration: none; }");
        html.append("</style>");
        html.append("</head>");
        html.append("<body>");
        html.append("<div class=\"container mt-4\">");
        html.append("<div class=\"d-flex justify-content-between align-items-center mb-4\">");
        html.append("<h1><i class=\"fas fa-users text-info me-2\"></i>직원 관리 시스템</h1>");
        html.append("<div>");
        html.append("<span class=\"badge bg-info\">").append(user.getDisplayName()).append("님 로그인됨</span>");
        html.append("<a href=\"").append(contextPath).append("/dashboard\" class=\"btn btn-outline-primary ms-2\">대시보드</a>");
        html.append("</div>");
        html.append("</div>");
        
        // 통계 카드
        html.append("<div class=\"row mb-4\">");
        html.append("<div class=\"col-md-3\">");
        html.append("<div class=\"stat-card text-center\">");
        html.append("<div class=\"stat-number\">").append(statistics.get("totalEmployees")).append("</div>");
        html.append("<div>총 직원 수</div>");
        html.append("</div>");
        html.append("</div>");
        html.append("<div class=\"col-md-3\">");
        html.append("<div class=\"stat-card text-center\">");
        html.append("<div class=\"stat-number\">").append(statistics.get("newEmployeesThisMonth")).append("</div>");
        html.append("<div>이번 달 신규</div>");
        html.append("</div>");
        html.append("</div>");
        html.append("<div class=\"col-md-3\">");
        html.append("<div class=\"stat-card text-center\">");
        html.append("<div class=\"stat-number\">").append(statistics.get("activeEmployees")).append("</div>");
        html.append("<div>활성 직원</div>");
        html.append("</div>");
        html.append("</div>");
        html.append("<div class=\"col-md-3\">");
        html.append("<div class=\"stat-card text-center\">");
        html.append("<div class=\"stat-number\">").append(statistics.get("totalDepartments")).append("</div>");
        html.append("<div>부서 수</div>");
        html.append("</div>");
        html.append("</div>");
        html.append("</div>");
        
        // 빠른 액션
        html.append("<div class=\"row mb-4\">");
        html.append("<div class=\"col-md-3\">");
        html.append("<a href=\"").append(contextPath).append("/employee?action=list\" class=\"quick-action text-center\">");
        html.append("<i class=\"fas fa-users d-block mb-2\" style=\"font-size: 2rem;\"></i>");
        html.append("직원 목록");
        html.append("</a>");
        html.append("</div>");
        html.append("<div class=\"col-md-3\">");
        html.append("<a href=\"").append(contextPath).append("/employee?action=add\" class=\"quick-action text-center\">");
        html.append("<i class=\"fas fa-user-plus d-block mb-2\" style=\"font-size: 2rem;\"></i>");
        html.append("직원 등록");
        html.append("</a>");
        html.append("</div>");
        html.append("<div class=\"col-md-3\">");
        html.append("<a href=\"").append(contextPath).append("/employee?action=payroll\" class=\"quick-action text-center\">");
        html.append("<i class=\"fas fa-money-bill-wave d-block mb-2\" style=\"font-size: 2rem;\"></i>");
        html.append("급여 관리");
        html.append("</a>");
        html.append("</div>");
        html.append("<div class=\"col-md-3\">");
        html.append("<a href=\"").append(contextPath).append("/reports\" class=\"quick-action text-center\">");
        html.append("<i class=\"fas fa-chart-pie d-block mb-2\" style=\"font-size: 2rem;\"></i>");
        html.append("HR 통계");
        html.append("</a>");
        html.append("</div>");
        html.append("</div>");
        
        // 부서별 현황
        html.append("<div class=\"card\">");
        html.append("<div class=\"card-header\">");
        html.append("<h5><i class=\"fas fa-building me-2\"></i>부서별 직원 현황</h5>");
        html.append("</div>");
        html.append("<div class=\"card-body\">");
        html.append("<div class=\"row\">");
        html.append(statistics.get("departmentStats"));
        html.append("</div>");
        html.append("<div class=\"text-center mt-3\">");
        html.append("<p class=\"text-muted\">");
        html.append("<i class=\"fas fa-info-circle me-1\"></i>");
        html.append("인사관리 시스템은 <strong>팀원D</strong>가 개발 중입니다.");
        html.append("</p>");
        html.append("</div>");
        html.append("</div>");
        html.append("</div>");
        html.append("</div>");
        html.append("</body>");
        html.append("</html>");
        
        return html.toString();
    }
    
    private Map<String, Object> getEmployeeStatistics() {
        Map<String, Object> stats = new HashMap<>();
        
        try {
            // EmployeeDAO와 DepartmentDAO 인스턴스 생성
            com.mediflow.dao.EmployeeDAO employeeDAO = new com.mediflow.dao.EmployeeDAO();
            com.mediflow.dao.DepartmentDAO departmentDAO = new com.mediflow.dao.DepartmentDAO();
            
            // 전체 직원 목록 가져오기
            List<com.mediflow.model.Employee> allEmployees = employeeDAO.getAllActiveEmployees();
            int totalEmployees = allEmployees.size();
            
            // 이번 달 신규 직원 수 계산 (현재 월에 입사한 직원)
            java.time.LocalDate now = java.time.LocalDate.now();
            int currentYear = now.getYear();
            int currentMonth = now.getMonthValue();
            
            int newEmployeesThisMonth = 0;
            for (com.mediflow.model.Employee emp : allEmployees) {
                if (emp.getHireDate() != null) {
                    // java.sql.Date를 LocalDate로 변환 (안전한 방법)
                    java.sql.Date sqlDate = (java.sql.Date) emp.getHireDate();
                    java.time.LocalDate hireDate = sqlDate.toLocalDate();
                    if (hireDate.getYear() == currentYear && hireDate.getMonthValue() == currentMonth) {
                        newEmployeesThisMonth++;
                    }
                }
            }
            
            // 활성 직원 수 (status가 'ACTIVE'인 직원)
            int activeEmployees = 0;
            for (com.mediflow.model.Employee emp : allEmployees) {
                if ("ACTIVE".equals(emp.getStatus())) {
                    activeEmployees++;
                }
            }
            
            // 부서 목록 가져오기
            List<com.mediflow.model.Department> departments = departmentDAO.getAllDepartments();
            int totalDepartments = departments.size();
            
            // 부서별 직원 수 계산
            Map<String, Integer> departmentCounts = new HashMap<>();
            for (com.mediflow.model.Employee emp : allEmployees) {
                String deptName = emp.getDepartmentName();
                if (deptName != null) {
                    departmentCounts.put(deptName, departmentCounts.getOrDefault(deptName, 0) + 1);
                }
            }
            
            // 부서별 현황 HTML 생성
            StringBuilder departmentStatsHtml = new StringBuilder();
            for (com.mediflow.model.Department dept : departments) {
                int count = departmentCounts.getOrDefault(dept.getDeptName(), 0);
                departmentStatsHtml.append(String.format("""
                                <div class="col-md-3 mb-3">
                                    <div class="text-center p-3 bg-light rounded">
                            <div class="h4 text-info">%d명</div>
                            <div class="text-muted">%s</div>
                        </div>
                    </div>
                    """, count, dept.getDeptName()));
            }
            
            // 통계 데이터 설정
            stats.put("totalEmployees", totalEmployees);
            stats.put("newEmployeesThisMonth", newEmployeesThisMonth);
            stats.put("activeEmployees", activeEmployees);
            stats.put("totalDepartments", totalDepartments);
            stats.put("departmentStats", departmentStatsHtml.toString());
            
            System.out.println("[EmployeeServlet] 통계 데이터 조회 완료:");
            System.out.println("  - 총 직원 수: " + totalEmployees);
            System.out.println("  - 이번 달 신규: " + newEmployeesThisMonth);
            System.out.println("  - 활성 직원: " + activeEmployees);
            System.out.println("  - 부서 수: " + totalDepartments);
            
        } catch (Exception e) {
            System.err.println("[EmployeeServlet] 통계 데이터 조회 중 오류 발생: " + e.getMessage());
            e.printStackTrace();
            
            // 오류 발생 시 기본값 사용
            stats.put("totalEmployees", 0);
            stats.put("newEmployeesThisMonth", 0);
            stats.put("activeEmployees", 0);
            stats.put("totalDepartments", 0);
            stats.put("departmentStats", "<div class='col-12 text-center text-muted'>데이터를 불러올 수 없습니다.</div>");
        }
        
        return stats;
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
}
