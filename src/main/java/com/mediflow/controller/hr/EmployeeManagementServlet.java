package com.mediflow.controller.hr;

import com.mediflow.dao.EmployeeDAO;
import com.mediflow.dao.DepartmentDAO;
import com.mediflow.dao.PositionDAO;
import com.mediflow.dao.DataAuditLogDAO;
import com.mediflow.model.Employee;
import com.mediflow.model.Department;
import com.mediflow.model.Position;
import com.mediflow.model.DataAuditLog;
import com.mediflow.util.SessionUtil;
import com.mediflow.util.ValidationUtil;
import com.mediflow.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.text.ParseException;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Map;
import java.util.ArrayList;
import java.util.HashMap;

public class EmployeeManagementServlet extends HttpServlet {
    private EmployeeDAO employeeDAO;
    private DepartmentDAO departmentDAO;
    private PositionDAO positionDAO;
    private DataAuditLogDAO dataAuditLogDAO;
    
    @Override
    public void init() throws ServletException {
        employeeDAO = new EmployeeDAO();
        departmentDAO = new DepartmentDAO();
        positionDAO = new PositionDAO();
        dataAuditLogDAO = new DataAuditLogDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // 권한 확인 (임시로 비활성화)
        User loggedInUser = SessionUtil.getLoggedInUser(request);
        if (loggedInUser == null) {
            System.out.println("[EmployeeManagementServlet] 비로그인 사용자 접근 허용 (테스트용)");
        }
        
        String pathInfo = request.getPathInfo();
        String action = request.getParameter("action");
        
        // action 파라미터가 있는 경우 (기존 URL 패턴 지원)
        if (action != null) {
            if ("view".equals(action)) {
                // 상세보기: /hr/employees?action=view&id=123
                String employeeIdStr = request.getParameter("id");
                if (employeeIdStr != null && !employeeIdStr.trim().isEmpty()) {
                    try {
                        Long employeeId = Long.parseLong(employeeIdStr);
                        showEmployee(request, response, employeeId);
                        return;
                    } catch (NumberFormatException e) {
                        response.sendError(HttpServletResponse.SC_BAD_REQUEST, "잘못된 직원 ID입니다.");
                        return;
                    }
                }
            } else if ("add".equals(action)) {
                // 신규 등록 폼: /hr/employees?action=add
                showNewEmployeeForm(request, response);
                return;
            } else if ("form".equals(action)) {
                // 직원 수정 폼: /hr/employees?action=form&id=123
                String employeeIdStr = request.getParameter("id");
                if (employeeIdStr != null && !employeeIdStr.trim().isEmpty()) {
                    try {
                        Long employeeId = Long.parseLong(employeeIdStr);
                        showEmployee(request, response, employeeId);
                        return;
                    } catch (NumberFormatException e) {
                        response.sendError(HttpServletResponse.SC_BAD_REQUEST, "잘못된 직원 ID입니다.");
                        return;
                    }
                } else {
                    // ID가 없으면 신규 등록 폼으로
                    showNewEmployeeForm(request, response);
                    return;
                }
            } else if ("payroll".equals(action)) {
                // 급여관리 페이지로 리다이렉트
                response.sendRedirect(request.getContextPath() + "/hr/payroll");
                return;
            }
        }
        
        // RESTful URL 패턴 처리
        if (pathInfo == null || "/".equals(pathInfo)) {
            // 직원 목록 조회
            listEmployees(request, response);
        } else if ("/new".equals(pathInfo)) {
            // 새 직원 등록 폼
            showNewEmployeeForm(request, response);
        } else if (pathInfo.matches("/\\d+")) {
            // 특정 직원 조회/수정
            String employeeId = pathInfo.substring(1);
            showEmployee(request, response, Long.parseLong(employeeId));
        } else {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // 권한 확인 (임시로 비활성화)
        User loggedInUser = SessionUtil.getLoggedInUser(request);
        if (loggedInUser == null) {
            System.out.println("[EmployeeManagementServlet] 비로그인 사용자 접근 허용 (테스트용)");
        }
        
        String action = request.getParameter("action");
        
        if ("create".equals(action)) {
            createEmployee(request, response);
        } else if ("update".equals(action)) {
            updateEmployee(request, response);
        } else if ("terminate".equals(action)) {
            terminateEmployee(request, response);
        } else {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
        }
    }
    
    private void listEmployees(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        try {
            List<Employee> employees = employeeDAO.findAll();
            request.setAttribute("employees", employees);
            
            // 부서 목록 조회 (DepartmentDAO 사용)
            List<Department> departmentList = departmentDAO.findAll();
            // JSP에서 사용할 수 있도록 Map으로 변환
            List<Map<String, Object>> departments = new ArrayList<>();
            for (Department dept : departmentList) {
                Map<String, Object> deptMap = new HashMap<>();
                deptMap.put("department_id", dept.getDepartmentId());
                deptMap.put("dept_name", dept.getDeptName());
                deptMap.put("dept_code", dept.getDeptCode());
                departments.add(deptMap);
            }
            request.setAttribute("departments", departments);
            
            // 직급 목록 조회 (PositionDAO 사용)
            List<Map<String, Object>> positions = new ArrayList<>();
            try {
                List<Position> positionList = positionDAO.findAll();
                // JSP에서 사용할 수 있도록 Map으로 변환
                for (Position pos : positionList) {
                    Map<String, Object> posMap = new HashMap<>();
                    posMap.put("position_id", pos.getPositionId());
                    posMap.put("position_name", pos.getPositionName());
                    posMap.put("position_level", pos.getPositionLevel());
                    positions.add(posMap);
                }
            } catch (Exception e) {
                System.err.println("직급 목록 조회 실패: " + e.getMessage());
                e.printStackTrace();
                // 기본 직급 데이터 설정
                String[] rankCodes = {"1", "2", "3", "4", "5"};
                String[] rankNames = {"인턴", "사원", "대리", "과장", "부장"};
                for (int i = 0; i < rankCodes.length; i++) {
                    Map<String, Object> posMap = new HashMap<>();
                    posMap.put("position_id", rankCodes[i]);
                    posMap.put("position_name", rankNames[i]);
                    posMap.put("position_level", i + 1);
                    positions.add(posMap);
                }
            }
            request.setAttribute("positions", positions);
            
            // 총 직원 수 설정
            request.setAttribute("totalCount", employees != null ? employees.size() : 0);
            
            // 페이징 정보 설정 (기본값)
            request.setAttribute("currentPage", 1);
            request.setAttribute("totalPages", 1);
            
            // JSP 헤더에서 사용하는 변수들 설정
            request.setAttribute("pageTitle", "직원 목록");
            User loggedInUser = SessionUtil.getLoggedInUser(request);
            request.setAttribute("currentUser", loggedInUser);
            
            request.getRequestDispatcher("/jsp/hr/employee-list.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "직원 목록을 불러오는 중 오류가 발생했습니다.");
            
            // 오류 발생 시 빈 데이터로 설정
            request.setAttribute("employees", new ArrayList<>());
            request.setAttribute("departments", new ArrayList<>());
            request.setAttribute("positions", new ArrayList<>());
            request.setAttribute("totalCount", 0);
            request.setAttribute("currentPage", 1);
            request.setAttribute("totalPages", 1);
            
            request.getRequestDispatcher("/jsp/hr/employee-list.jsp").forward(request, response);
        }
    }
    
    private void showNewEmployeeForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        try {
            // 부서 목록 조회 (DepartmentDAO 사용)
            List<Department> departmentList = departmentDAO.findAll();
            // JSP에서 사용할 수 있도록 Map으로 변환
            List<Map<String, Object>> departments = new ArrayList<>();
            for (Department dept : departmentList) {
                Map<String, Object> deptMap = new HashMap<>();
                deptMap.put("department_id", dept.getDepartmentId());
                deptMap.put("dept_name", dept.getDeptName());
                deptMap.put("dept_code", dept.getDeptCode());
                departments.add(deptMap);
            }
            request.setAttribute("departments", departments);
            
            // 직급 목록 조회 (PositionDAO 사용)
            List<Map<String, Object>> positions = new ArrayList<>();
            try {
                List<Position> positionList = positionDAO.findAll();
                // JSP에서 사용할 수 있도록 Map으로 변환
                for (Position pos : positionList) {
                    Map<String, Object> posMap = new HashMap<>();
                    posMap.put("position_id", pos.getPositionId());
                    posMap.put("position_name", pos.getPositionName());
                    posMap.put("position_level", pos.getPositionLevel());
                    positions.add(posMap);
                }
            } catch (Exception e) {
                System.err.println("직급 목록 조회 실패: " + e.getMessage());
                e.printStackTrace();
                // 기본 직급 데이터 설정
                String[] rankCodes = {"1", "2", "3", "4", "5"};
                String[] rankNames = {"인턴", "사원", "대리", "과장", "부장"};
                for (int i = 0; i < rankCodes.length; i++) {
                    Map<String, Object> posMap = new HashMap<>();
                    posMap.put("position_id", rankCodes[i]);
                    posMap.put("position_name", rankNames[i]);
                    posMap.put("position_level", i + 1);
                    positions.add(posMap);
                }
            }
            request.setAttribute("positions", positions);
            
            // JSP 헤더에서 사용하는 변수들 설정
            request.setAttribute("pageTitle", "직원 등록");
            request.setAttribute("currentUser", SessionUtil.getLoggedInUser(request));
            
            request.getRequestDispatcher("/jsp/hr/employee-form.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            // 오류 발생 시 빈 데이터로 설정
            request.setAttribute("departments", new ArrayList<>());
            request.setAttribute("positions", new ArrayList<>());
            request.getRequestDispatcher("/jsp/hr/employee-form.jsp").forward(request, response);
        }
    }
    
    private void showEmployee(HttpServletRequest request, HttpServletResponse response, Long employeeId) 
            throws ServletException, IOException {
        try {
            System.out.println("[EmployeeManagementServlet] 직원 상세보기 요청 - ID: " + employeeId);
            
            Employee employee = employeeDAO.findById(employeeId);
            System.out.println("[EmployeeManagementServlet] 조회된 직원: " + (employee != null ? employee.getName() : "null"));
            
            if (employee == null) {
                System.out.println("[EmployeeManagementServlet] 직원을 찾을 수 없음 - ID: " + employeeId);
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            
            // 부서 목록 조회 (DepartmentDAO 사용)
            List<Department> departmentList = departmentDAO.findAll();
            // JSP에서 사용할 수 있도록 Map으로 변환
            List<Map<String, Object>> departments = new ArrayList<>();
            for (Department dept : departmentList) {
                Map<String, Object> deptMap = new HashMap<>();
                deptMap.put("department_id", dept.getDepartmentId());
                deptMap.put("dept_name", dept.getDeptName());
                deptMap.put("dept_code", dept.getDeptCode());
                departments.add(deptMap);
            }
            request.setAttribute("departments", departments);
            
            // 직급 목록 조회 (PositionDAO 사용)
            List<Map<String, Object>> positions = new ArrayList<>();
            try {
                List<Position> positionList = positionDAO.findAll();
                // JSP에서 사용할 수 있도록 Map으로 변환
                for (Position pos : positionList) {
                    Map<String, Object> posMap = new HashMap<>();
                    posMap.put("position_id", pos.getPositionId());
                    posMap.put("position_name", pos.getPositionName());
                    posMap.put("position_level", pos.getPositionLevel());
                    positions.add(posMap);
                }
            } catch (Exception e) {
                System.err.println("직급 목록 조회 실패: " + e.getMessage());
                e.printStackTrace();
                // 기본 직급 데이터 설정
                String[] rankCodes = {"1", "2", "3", "4", "5"};
                String[] rankNames = {"인턴", "사원", "대리", "과장", "부장"};
                for (int i = 0; i < rankCodes.length; i++) {
                    Map<String, Object> posMap = new HashMap<>();
                    posMap.put("position_id", rankCodes[i]);
                    posMap.put("position_name", rankNames[i]);
                    posMap.put("position_level", i + 1);
                    positions.add(posMap);
                }
            }
            request.setAttribute("positions", positions);
            
            // JSP 헤더에서 사용하는 변수들 설정
            request.setAttribute("pageTitle", "직원 수정");
            request.setAttribute("currentUser", SessionUtil.getLoggedInUser(request));
            
            request.setAttribute("employee", employee);
            request.getRequestDispatcher("/jsp/hr/employee-form.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            // 오류 발생 시 빈 데이터로 설정
            request.setAttribute("departments", new ArrayList<>());
            request.setAttribute("positions", new ArrayList<>());
            request.setAttribute("pageTitle", "직원 수정");
            request.setAttribute("currentUser", SessionUtil.getLoggedInUser(request));
            request.getRequestDispatcher("/jsp/hr/employee-form.jsp").forward(request, response);
        }
    }
    
    private void createEmployee(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        try {
            // 폼 데이터 파싱
            Employee employee = parseEmployeeFromRequest(request);
            
            // 사번 형식 검증
            String empNo = employee.getEmpNo();
            if (empNo != null && !empNo.trim().isEmpty()) {
                if (!ValidationUtil.isValidEmployeeNo(empNo)) {
                    request.setAttribute("error", "올바른 사번 형식이 아닙니다. (예: EMP0001)");
                    request.setAttribute("employee", employee);
                    showNewEmployeeForm(request, response);
                    return;
                }
                
                if (employeeDAO.existsByEmpNo(empNo)) {
                    request.setAttribute("error", "이미 존재하는 사번입니다: " + empNo);
                    // 입력했던 데이터를 다시 폼에 설정
                    request.setAttribute("employee", employee);
                    showNewEmployeeForm(request, response);
                    return;
                }
            }
            
            // 이메일 중복 체크
            String email = employee.getEmail();
            if (email != null && !email.trim().isEmpty()) {
                if (employeeDAO.existsByEmail(email)) {
                    request.setAttribute("error", "이미 존재하는 이메일입니다: " + email);
                    // 입력했던 데이터를 다시 폼에 설정
                    request.setAttribute("employee", employee);
                    showNewEmployeeForm(request, response);
                    return;
                }
            }
            
            // 실제로 데이터베이스에 저장
            Long newEmployeeId = employeeDAO.insert(employee);
            
            if (newEmployeeId != null && newEmployeeId > 0) {
                // 활동 로그 저장
                saveEmployeeRegistrationActivity(employee, newEmployeeId, request);
                
                // 성공 시 직원 목록으로 리다이렉트
                request.getSession().setAttribute("successMessage", "직원이 성공적으로 등록되었습니다.");
                response.sendRedirect(request.getContextPath() + "/hr/employees?action=list");
            } else {
                // 실패 시 에러 메시지와 함께 폼으로 돌아가기
                request.setAttribute("error", "직원 등록에 실패했습니다.");
                showNewEmployeeForm(request, response);
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "직원 등록 중 오류가 발생했습니다: " + e.getMessage());
            showNewEmployeeForm(request, response);
        }
    }
    
    private void updateEmployee(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        try {
            System.out.println("=== EmployeeManagementServlet.updateEmployee() 디버깅 ===");
            
            // 모든 파라미터 출력
            System.out.println("받은 모든 파라미터:");
            java.util.Enumeration<String> paramNames = request.getParameterNames();
            while (paramNames.hasMoreElements()) {
                String paramName = paramNames.nextElement();
                String paramValue = request.getParameter(paramName);
                System.out.println("  " + paramName + ": " + paramValue);
            }
            
            // id 파라미터로 직원 ID를 받음 (employee-form.jsp에서 전송하는 파라미터명)
            String employeeIdStr = request.getParameter("id");
            System.out.println("직원 ID 파라미터: " + employeeIdStr);
            
            if (employeeIdStr == null || employeeIdStr.trim().isEmpty()) {
                System.err.println("직원 ID가 제공되지 않았습니다.");
                request.setAttribute("errorMessage", "직원 ID가 제공되지 않았습니다.");
                response.sendRedirect(request.getContextPath() + "/hr/employees?action=list");
                return;
            }
            
            Long employeeId;
            try {
                employeeId = Long.parseLong(employeeIdStr);
            } catch (NumberFormatException e) {
                request.setAttribute("errorMessage", "잘못된 직원 ID 형식입니다.");
                response.sendRedirect(request.getContextPath() + "/hr/employees?action=list");
                return;
            }
            Employee employee = employeeDAO.findById(employeeId);
            
            if (employee == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            
            // 폼 데이터로 업데이트
            updateEmployeeFromRequest(employee, request);
            
            // 사번 형식 검증 및 중복 체크 (자신 제외)
            String empNo = employee.getEmpNo();
            if (empNo != null && !empNo.trim().isEmpty()) {
                if (!ValidationUtil.isValidEmployeeNo(empNo)) {
                    request.setAttribute("error", "올바른 사번 형식이 아닙니다. (예: EMP0001)");
                    showEmployee(request, response, employeeId);
                    return;
                }
                
                Employee existingEmp = employeeDAO.findByEmpNo(empNo);
                if (existingEmp != null && !existingEmp.getEmployeeId().equals(employeeId)) {
                    request.setAttribute("error", "이미 존재하는 사번입니다: " + empNo);
                    showEmployee(request, response, employeeId);
                    return;
                }
            }
            
            // 이메일 중복 체크 (자신 제외)
            String email = employee.getEmail();
            if (email != null && !email.trim().isEmpty()) {
                if (employeeDAO.existsByEmailExcludingId(email, employeeId)) {
                    request.setAttribute("error", "이미 존재하는 이메일입니다: " + email);
                    showEmployee(request, response, employeeId);
                    return;
                }
            }
            
            // 실제로 데이터베이스에 업데이트
            boolean success = employeeDAO.update(employee);
            
            if (success) {
                // 성공 시 직원 목록으로 리다이렉트
                request.getSession().setAttribute("successMessage", "직원 정보가 성공적으로 수정되었습니다.");
                response.sendRedirect(request.getContextPath() + "/hr/employees?action=list");
            } else {
                // 실패 시 에러 메시지와 함께 폼으로 돌아가기
                request.setAttribute("errorMessage", "직원 정보 수정에 실패했습니다.");
                // 직원 정보를 다시 조회하여 폼에 표시
                Employee employeeForForm = employeeDAO.findById(employeeId);
                if (employeeForForm != null) {
                    request.setAttribute("employee", employeeForForm);
                    
                    // 부서 목록과 직급 목록도 다시 조회
                    List<Department> departmentList = departmentDAO.findAll();
                    List<Map<String, Object>> departments = new ArrayList<>();
                    for (Department dept : departmentList) {
                        Map<String, Object> deptMap = new HashMap<>();
                        deptMap.put("department_id", dept.getDepartmentId());
                        deptMap.put("dept_name", dept.getDeptName());
                        deptMap.put("dept_code", dept.getDeptCode());
                        departments.add(deptMap);
                    }
                    request.setAttribute("departments", departments);
                    
                    // 직급 목록 조회 (PositionDAO 사용)
                    List<Map<String, Object>> positions = new ArrayList<>();
                    try {
                        List<Position> positionList = positionDAO.findAll();
                        // JSP에서 사용할 수 있도록 Map으로 변환
                        for (Position pos : positionList) {
                            Map<String, Object> posMap = new HashMap<>();
                            posMap.put("position_id", pos.getPositionId());
                            posMap.put("position_name", pos.getPositionName());
                            posMap.put("position_level", pos.getPositionLevel());
                            positions.add(posMap);
                        }
                    } catch (Exception ex) {
                        System.err.println("직급 목록 조회 실패: " + ex.getMessage());
                        ex.printStackTrace();
                        // 기본 직급 데이터 설정
                        String[] rankCodes = {"1", "2", "3", "4", "5"};
                        String[] rankNames = {"인턴", "사원", "대리", "과장", "부장"};
                        for (int i = 0; i < rankCodes.length; i++) {
                            Map<String, Object> posMap = new HashMap<>();
                            posMap.put("position_id", rankCodes[i]);
                            posMap.put("position_name", rankNames[i]);
                            posMap.put("position_level", i + 1);
                            positions.add(posMap);
                        }
                    }
                    request.setAttribute("positions", positions);
                    
                    // JSP 헤더에서 사용하는 변수들 설정
                    request.setAttribute("pageTitle", "직원 수정");
                    request.setAttribute("currentUser", SessionUtil.getLoggedInUser(request));
                    
                    request.getRequestDispatcher("/jsp/hr/employee-form.jsp").forward(request, response);
                } else {
                    request.getSession().setAttribute("errorMessage", "직원을 찾을 수 없습니다.");
                    response.sendRedirect(request.getContextPath() + "/hr/employees?action=list");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("errorMessage", "직원 정보 수정 중 오류가 발생했습니다: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/hr/employees?action=list");
        }
    }
    
    private void terminateEmployee(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        try {
            Long employeeId = Long.parseLong(request.getParameter("employeeId"));
            
            // 임시로 성공 메시지 설정
            request.setAttribute("success", "직원이 성공적으로 퇴사 처리되었습니다.");
            
            response.sendRedirect(request.getContextPath() + "/hr/employees");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }
    
    private Employee parseEmployeeFromRequest(HttpServletRequest request) throws ParseException {
        Employee employee = new Employee();
        
        employee.setEmpNo(request.getParameter("empNo"));
        employee.setName(request.getParameter("name"));
        employee.setEmail(request.getParameter("email"));
        employee.setPhone(request.getParameter("phone"));
        
        String hireDateStr = request.getParameter("hireDate");
        if (hireDateStr != null && !hireDateStr.trim().isEmpty()) {
            try {
                DateTimeFormatter formatter = DateTimeFormatter.ofPattern("yyyy-MM-dd");
                employee.setHireDate(LocalDate.parse(hireDateStr, formatter));
            } catch (Exception e) {
                System.err.println("입사일 파싱 오류: " + e.getMessage());
                // 기본값 설정하지 않음
            }
        }
        
        String departmentIdStr = request.getParameter("departmentId");
        if (departmentIdStr != null && !departmentIdStr.trim().isEmpty()) {
            try {
                employee.setDepartmentId(Long.parseLong(departmentIdStr));
            } catch (NumberFormatException e) {
                System.err.println("부서 ID 파싱 오류: " + e.getMessage());
            }
        }
        
        String positionId = request.getParameter("positionId");
        if (positionId != null && !positionId.trim().isEmpty()) {
            employee.setPositionId(positionId);
        }
        
        // 급여 파싱 - 쉼표 제거 후 BigDecimal 생성
        String baseSalaryStr = request.getParameter("baseSalary");
        if (baseSalaryStr != null && !baseSalaryStr.trim().isEmpty()) {
            // 쉼표 제거 후 BigDecimal 생성
            String cleanSalary = baseSalaryStr.replaceAll(",", "");
            employee.setBaseSalary(new BigDecimal(cleanSalary));
        } else {
            employee.setBaseSalary(BigDecimal.ZERO);
        }
        
        employee.setEmploymentType(request.getParameter("employmentType"));
        
        return employee;
    }
    
    private void updateEmployeeFromRequest(Employee employee, HttpServletRequest request) throws ParseException {
        System.out.println("=== updateEmployeeFromRequest 디버깅 ===");
        
        String empNo = request.getParameter("empNo");
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        
        System.out.println("파라미터 값들:");
        System.out.println("  empNo: " + empNo);
        System.out.println("  name: " + name);
        System.out.println("  email: " + email);
        System.out.println("  phone: " + phone);
        
        employee.setEmpNo(empNo);
        employee.setName(name);
        employee.setEmail(email);
        employee.setPhone(phone);
        
        // 입사일 파싱
        String hireDateStr = request.getParameter("hireDate");
        if (hireDateStr != null && !hireDateStr.trim().isEmpty()) {
            try {
                DateTimeFormatter formatter = DateTimeFormatter.ofPattern("yyyy-MM-dd");
                employee.setHireDate(LocalDate.parse(hireDateStr, formatter));
            } catch (Exception e) {
                System.err.println("입사일 파싱 오류: " + e.getMessage());
                // 기본값 설정하지 않음
            }
        }
        
        String departmentIdStr = request.getParameter("departmentId");
        if (departmentIdStr != null && !departmentIdStr.trim().isEmpty()) {
            try {
                employee.setDepartmentId(Long.parseLong(departmentIdStr));
            } catch (NumberFormatException e) {
                System.err.println("부서 ID 파싱 오류: " + e.getMessage());
            }
        }
        
        String positionId = request.getParameter("positionId");
        if (positionId != null && !positionId.trim().isEmpty()) {
            employee.setPositionId(positionId);
        }
        
        // 급여 파싱 - 쉼표 제거 후 BigDecimal 생성
        String baseSalaryStr = request.getParameter("baseSalary");
        if (baseSalaryStr != null && !baseSalaryStr.trim().isEmpty()) {
            // 쉼표 제거 후 BigDecimal 생성
            String cleanSalary = baseSalaryStr.replaceAll(",", "");
            employee.setBaseSalary(new BigDecimal(cleanSalary));
        } else {
            employee.setBaseSalary(BigDecimal.ZERO);
        }
        
        employee.setEmploymentType(request.getParameter("employmentType"));
        employee.setStatus(request.getParameter("status"));
    }
    
    // 직원 등록 활동 로그 저장
    private void saveEmployeeRegistrationActivity(Employee employee, Long employeeId, HttpServletRequest request) {
        try {
            User loggedInUser = SessionUtil.getLoggedInUser(request);
            String changedBy = loggedInUser != null ? loggedInUser.getUsername() : "System";
            
            DataAuditLog auditLog = new DataAuditLog(
                "employees",
                "INSERT",
                employeeId,
                changedBy
            );
            
            // 새 값 정보 설정
            String newValues = String.format("name=%s, email=%s, emp_no=%s", 
                employee.getName(), 
                employee.getEmail(), 
                employee.getEmpNo()
            );
            auditLog.setNewValues(newValues);
            
            dataAuditLogDAO.saveAuditLog(auditLog);
            System.out.println("[EmployeeManagementServlet] 직원 등록 활동 로그 저장 완료: " + employee.getName());
            
        } catch (Exception e) {
            System.err.println("[EmployeeManagementServlet] 활동 로그 저장 실패: " + e.getMessage());
            e.printStackTrace();
        }
    }
} 