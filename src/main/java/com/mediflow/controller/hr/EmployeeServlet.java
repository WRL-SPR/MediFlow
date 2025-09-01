// /src/main/java/com/mediflow/controller/hr/EmployeeServlet.java
package com.mediflow.controller.hr;

import com.mediflow.util.SessionUtil;
import com.mediflow.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.HashMap;
import java.util.Map;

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
            case "create" -> handleEmployeeCreate(req, resp);
            case "payroll" -> handlePayrollManagement(req, resp);
            default -> handleMain(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        doGet(req, resp);
    }
    
    private void handleMain(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        resp.setContentType("text/html; charset=UTF-8");
        resp.getWriter().write(createEmployeeMainPage(req));
    }
    
    private void handleEmployeeList(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        try {
            // EmployeeDAO를 사용하여 직원 목록 조회
            com.mediflow.dao.EmployeeDAO employeeDAO = new com.mediflow.dao.EmployeeDAO();
            List<com.mediflow.model.Employee> employees = employeeDAO.getAllActiveEmployees();
            
            // 디버깅 정보 출력
            System.out.println("[EmployeeServlet] 조회된 직원 수: " + (employees != null ? employees.size() : 0));
            
            // 직원 목록을 request에 설정
            req.setAttribute("employees", employees);
            
            // JSP 페이지로 포워딩
            req.getRequestDispatcher("/jsp/hr/employee-list.jsp").forward(req, resp);
            
        } catch (Exception e) {
            System.err.println("[EmployeeServlet] 직원 목록 조회 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            // 오류 발생 시 빈 목록으로 설정
            req.setAttribute("employees", new ArrayList<>());
            req.setAttribute("error", "직원 목록을 불러오는 중 오류가 발생했습니다: " + e.getMessage());
            req.getRequestDispatcher("/jsp/hr/employee-list.jsp").forward(req, resp);
        }
    }
    
    private void handleEmployeeAdd(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        try {
            // 부서 목록 로드
            com.mediflow.dao.DepartmentDAO departmentDAO = new com.mediflow.dao.DepartmentDAO();
            List<com.mediflow.model.Department> departmentList = departmentDAO.getAllDepartments();
            
            // Department를 Map으로 변환
            List<Map<String, Object>> departments = new ArrayList<>();
            for (com.mediflow.model.Department dept : departmentList) {
                Map<String, Object> deptMap = new HashMap<>();
                deptMap.put("department_id", dept.getDepartmentId());
                deptMap.put("dept_name", dept.getDeptName());
                departments.add(deptMap);
            }
            req.setAttribute("departments", departments);
            
            // 직급 목록 로드  
            com.mediflow.dao.PositionDAO positionDAO = new com.mediflow.dao.PositionDAO();
            List<com.mediflow.model.Position> positionList = positionDAO.getAllPositions();
            
            // Position을 Map으로 변환
            List<Map<String, Object>> positions = new ArrayList<>();
            for (com.mediflow.model.Position pos : positionList) {
                Map<String, Object> posMap = new HashMap<>();
                posMap.put("position_id", pos.getPositionId());
                posMap.put("position_name", pos.getPositionName());
                positions.add(posMap);
            }
            req.setAttribute("positions", positions);
            
            System.out.println("[EmployeeServlet] 직원 등록 폼 데이터 로드:");
            System.out.println("  - 부서 수: " + (departments != null ? departments.size() : 0));
            System.out.println("  - 직급 수: " + (positions != null ? positions.size() : 0));
            
            // JSP 페이지로 포워딩
            req.getRequestDispatcher("/jsp/hr/employee-form.jsp").forward(req, resp);
            
        } catch (Exception e) {
            System.err.println("[EmployeeServlet] 직원 등록 폼 데이터 로드 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            // 오류 발생 시 빈 목록으로 설정
            req.setAttribute("departments", new ArrayList<>());
            req.setAttribute("positions", new ArrayList<>());
            req.setAttribute("error", "폼 데이터를 불러오는 중 오류가 발생했습니다: " + e.getMessage());
            req.getRequestDispatcher("/jsp/hr/employee-form.jsp").forward(req, resp);
        }
    }
    
    private void handleEmployeeCreate(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        try {
            System.out.println("[EmployeeServlet] 직원 생성 요청 처리 시작");
            
            // 폼 파라미터 가져오기
            String empNo = req.getParameter("empNo");
            String name = req.getParameter("name");
            String email = req.getParameter("email");
            String phone = req.getParameter("phone");
            String departmentId = req.getParameter("departmentId");
            String positionId = req.getParameter("positionId");
            String hireDate = req.getParameter("hireDate");
            String baseSalary = req.getParameter("baseSalary");
            String employmentType = req.getParameter("employmentType");
            String status = req.getParameter("status");
            
            System.out.println("[EmployeeServlet] 폼 파라미터:");
            System.out.println("  - 사번: " + empNo);
            System.out.println("  - 이름: " + name);
            System.out.println("  - 이메일: " + email);
            System.out.println("  - 전화번호: " + phone);
            System.out.println("  - 부서 ID: " + departmentId);
            System.out.println("  - 직급 ID: " + positionId);
            System.out.println("  - 입사일: " + hireDate);
            System.out.println("  - 기본급: " + baseSalary);
            
            // 필수 필드 검증
            if (empNo == null || empNo.trim().isEmpty() ||
                name == null || name.trim().isEmpty() ||
                email == null || email.trim().isEmpty() ||
                departmentId == null || departmentId.trim().isEmpty() ||
                positionId == null || positionId.trim().isEmpty() ||
                hireDate == null || hireDate.trim().isEmpty() ||
                baseSalary == null || baseSalary.trim().isEmpty()) {
                
                req.setAttribute("error", "필수 필드를 모두 입력해주세요.");
                handleEmployeeAdd(req, resp); // 다시 폼으로
                return;
            }
            
            // 이메일 중복 확인
            com.mediflow.dao.EmployeeDAO employeeDAO = new com.mediflow.dao.EmployeeDAO();
            try {
                if (employeeDAO.isEmailExists(email.trim())) {
                    req.setAttribute("error", "이미 사용 중인 이메일 주소입니다. 다른 이메일을 입력해주세요.");
                    handleEmployeeAdd(req, resp); // 다시 폼으로
                    return;
                }
            } catch (SQLException e) {
                System.err.println("[EmployeeServlet] 이메일 중복 확인 중 오류: " + e.getMessage());
                req.setAttribute("error", "이메일 중복 확인 중 오류가 발생했습니다.");
                handleEmployeeAdd(req, resp);
                return;
            }
            
            // 직원 객체 생성
            com.mediflow.model.Employee employee = new com.mediflow.model.Employee();
            employee.setEmpNo(empNo);
            employee.setName(name);
            employee.setEmail(email);
            employee.setPhone(phone);
            employee.setDepartmentId(Long.parseLong(departmentId));
            employee.setPositionId(Long.parseLong(positionId));
            
            // 입사일 설정
            try {
                java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("yyyy-MM-dd");
                employee.setHireDate(sdf.parse(hireDate));
            } catch (Exception e) {
                employee.setHireDate(new java.util.Date());
            }
            
            // 기본급 설정 (쉼표 제거 후 파싱)
            try {
                String cleanSalary = baseSalary.replaceAll("[,\\s]", "");
                employee.setBaseSalary(new java.math.BigDecimal(cleanSalary));
            } catch (Exception e) {
                employee.setBaseSalary(new java.math.BigDecimal("2500000")); // 기본값
            }
            
            // 고용 형태 및 상태 설정
            employee.setEmploymentType(employmentType != null ? employmentType : "FULL_TIME");
            employee.setStatus(status != null ? status : "ACTIVE");
            
            // 생성자 정보 설정
            User loggedInUser = SessionUtil.getLoggedInUser(req);
            employee.setCreatedBy(loggedInUser != null ? loggedInUser.getUsername() : "system");
            
            // 직원 저장 (이미 생성된 employeeDAO 인스턴스 재사용)
            boolean success = employeeDAO.createEmployee(employee);
            
            if (success) {
                System.out.println("[EmployeeServlet] 직원 생성 성공");
                req.setAttribute("success", "직원이 성공적으로 등록되었습니다.");
                
                // 성공 후 직원 목록으로 리다이렉트
                resp.sendRedirect(req.getContextPath() + "/employee?action=list");
            } else {
                System.out.println("[EmployeeServlet] 직원 생성 실패");
                req.setAttribute("error", "직원 등록에 실패했습니다.");
                handleEmployeeAdd(req, resp); // 다시 폼으로
            }
            
        } catch (java.sql.SQLIntegrityConstraintViolationException e) {
            System.err.println("[EmployeeServlet] 직원 생성 중 제약 조건 위배: " + e.getMessage());
            
            String errorMessage = "직원 등록 중 오류가 발생했습니다.";
            
            // 구체적인 제약 조건별 오류 메시지
            if (e.getMessage().contains("UK_EMP_EMAIL")) {
                errorMessage = "이미 사용 중인 이메일 주소입니다. 다른 이메일을 입력해주세요.";
            } else if (e.getMessage().contains("UK_EMP_NO")) {
                errorMessage = "이미 사용 중인 사번입니다. 다른 사번을 입력해주세요.";
            } else if (e.getMessage().contains("FK_")) {
                errorMessage = "선택된 부서나 직급 정보가 올바르지 않습니다.";
            }
            
            req.setAttribute("error", errorMessage);
            handleEmployeeAdd(req, resp);
        } catch (Exception e) {
            System.err.println("[EmployeeServlet] 직원 생성 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            req.setAttribute("error", "직원 등록 중 오류가 발생했습니다: " + e.getMessage());
            handleEmployeeAdd(req, resp); // 다시 폼으로
        }
    }
    
    private void handlePayrollManagement(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        // 실제 구현된 JSP 페이지로 포워딩
        req.getRequestDispatcher("/jsp/hr/payroll-list.jsp").forward(req, resp);
    }
    
    private String createEmployeeMainPage(HttpServletRequest req) {
        String contextPath = req.getContextPath();
        User user = (User) req.getAttribute("currentUser");
        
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
                                <div class="stat-number">32</div>
                                <div>총 직원 수</div>
                            </div>
                        </div>
                        <div class="col-md-3">
                            <div class="stat-card text-center">
                                <div class="stat-number">5</div>
                                <div>이번 달 신규</div>
                            </div>
                        </div>
                        <div class="col-md-3">
                            <div class="stat-card text-center">
                                <div class="stat-number">28</div>
                                <div>활성 직원</div>
                            </div>
                        </div>
                        <div class="col-md-3">
                            <div class="stat-card text-center">
                                <div class="stat-number">7</div>
                                <div>부서 수</div>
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
                                <div class="col-md-3 mb-3">
                                    <div class="text-center p-3 bg-light rounded">
                                        <div class="h4 text-info">8명</div>
                                        <div class="text-muted">내과</div>
                                    </div>
                                </div>
                                <div class="col-md-3 mb-3">
                                    <div class="text-center p-3 bg-light rounded">
                                        <div class="h4 text-info">6명</div>
                                        <div class="text-muted">외과</div>
                                    </div>
                                </div>
                                <div class="col-md-3 mb-3">
                                    <div class="text-center p-3 bg-light rounded">
                                        <div class="h4 text-info">4명</div>
                                        <div class="text-muted">약국</div>
                                    </div>
                                </div>
                                <div class="col-md-3 mb-3">
                                    <div class="text-center p-3 bg-light rounded">
                                        <div class="h4 text-info">14명</div>
                                        <div class="text-muted">기타</div>
                                    </div>
                                </div>
                            </div>
                            <div class="text-center mt-3">
                                <p class="text-muted">
                                    <i class="fas fa-info-circle me-1"></i>
                                    인사관리 시스템은 <strong>팀원D</strong>가 개발 중입니다.
                                </p>
                            </div>
                        </div>
                    </div>
                </div>
            </body>
            </html>
            """, 
            user.getDisplayName(), contextPath, contextPath, contextPath, contextPath, contextPath);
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
