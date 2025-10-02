package com.mediflow.controller.hr;

import com.mediflow.dao.EmployeeDAO;
import com.mediflow.dao.DepartmentDAO;
import com.mediflow.dao.PositionDAO;
import com.mediflow.model.Employee;
import com.mediflow.model.Department;
import com.mediflow.model.Position;
import com.mediflow.util.SessionUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.List;

@WebServlet("/hr/employee-management/*")
public class EmployeeManagementServlet extends HttpServlet {
    private EmployeeDAO employeeDAO;
    private DepartmentDAO departmentDAO;
    private PositionDAO positionDAO;
    
    @Override
    public void init() throws ServletException {
        employeeDAO = new EmployeeDAO();
        departmentDAO = new DepartmentDAO();
        positionDAO = new PositionDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // 권한 확인
        if (!SessionUtil.hasRole(request, "ADMIN") && !SessionUtil.hasRole(request, "MANAGER")) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "접근 권한이 없습니다.");
            return;
        }
        
        String pathInfo = request.getPathInfo();
        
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
        
        // 권한 확인
        if (!SessionUtil.hasRole(request, "ADMIN") && !SessionUtil.hasRole(request, "MANAGER")) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "접근 권한이 없습니다.");
            return;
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
            List<Employee> employees = employeeDAO.getAllActiveEmployees();
            request.setAttribute("employees", employees);
            request.getRequestDispatcher("/jsp/hr/employee-list.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "직원 목록을 불러오는 중 오류가 발생했습니다.");
            request.getRequestDispatcher("/jsp/hr/employee-list.jsp").forward(request, response);
        }
    }
    
    private void showNewEmployeeForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        try {
            List<Department> departments = departmentDAO.getAllDepartments();
            List<Position> positions = positionDAO.getAllPositions();
            
            request.setAttribute("departments", departments);
            request.setAttribute("positions", positions);
            request.getRequestDispatcher("/jsp/hr/employee-form.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }
    
    private void showEmployee(HttpServletRequest request, HttpServletResponse response, Long employeeId) 
            throws ServletException, IOException {
        try {
            Employee employee = employeeDAO.getEmployeeById(employeeId);
            if (employee == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            
            List<Department> departments = departmentDAO.getAllDepartments();
            List<Position> positions = positionDAO.getAllPositions();
            
            request.setAttribute("employee", employee);
            request.setAttribute("departments", departments);
            request.setAttribute("positions", positions);
            request.getRequestDispatcher("/jsp/hr/employee-form.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }
    
    private void createEmployee(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        System.out.println("=== 직원 등록 시작 ===");
        try {
            // 폼 데이터 파싱
            Employee employee = parseEmployeeFromRequest(request);
            employee.setCreatedBy(SessionUtil.getCurrentUsername(request));
            
            System.out.println("직원 정보 파싱 완료:");
            System.out.println("- 사번: " + employee.getEmpNo());
            System.out.println("- 이름: " + employee.getName());
            System.out.println("- 이메일: " + employee.getEmail());
            
            // 중복 체크
            if (employeeDAO.isEmpNoExists(employee.getEmpNo())) {
                System.out.println("사번 중복 체크 실패: " + employee.getEmpNo());
                request.setAttribute("error", "이미 존재하는 사번입니다. 다른 사번을 입력해주세요.");
                showNewEmployeeForm(request, response);
                return;
            }
            
            if (employeeDAO.isEmailExists(employee.getEmail())) {
                System.out.println("이메일 중복 체크 실패: " + employee.getEmail());
                request.setAttribute("error", "이미 존재하는 이메일 주소입니다. 다른 이메일을 입력해주세요.");
                showNewEmployeeForm(request, response);
                return;
            }
            
            System.out.println("중복 체크 통과, 직원 생성 시도...");
            if (employeeDAO.createEmployee(employee)) {
                System.out.println("직원 생성 성공! 리다이렉트 시도...");
                request.setAttribute("success", "직원이 성공적으로 등록되었습니다.");
                String redirectUrl = request.getContextPath() + "/hr/employee?action=list";
                System.out.println("리다이렉트 URL: " + redirectUrl);
                response.sendRedirect(redirectUrl);
                return;
            } else {
                System.out.println("직원 생성 실패");
                request.setAttribute("error", "직원 등록에 실패했습니다.");
                showNewEmployeeForm(request, response);
            }
        } catch (Exception e) {
            System.out.println("직원 등록 중 예외 발생: " + e.getMessage());
            e.printStackTrace();
            String errorMessage = "직원 등록 중 오류가 발생했습니다.";
            
            // 특정 오류 메시지 처리
            if (e.getMessage() != null) {
                if (e.getMessage().contains("UK_EMP_EMAIL")) {
                    errorMessage = "이미 존재하는 이메일 주소입니다. 다른 이메일을 입력해주세요.";
                } else if (e.getMessage().contains("UK_EMP_NO")) {
                    errorMessage = "이미 존재하는 사번입니다. 다른 사번을 입력해주세요.";
                } else {
                    errorMessage += " " + e.getMessage();
                }
            }
            
            request.setAttribute("error", errorMessage);
            showNewEmployeeForm(request, response);
        }
        System.out.println("=== 직원 등록 종료 ===");
    }
    
    private void updateEmployee(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        try {
            String employeeIdStr = request.getParameter("employeeId");
            if (employeeIdStr == null || employeeIdStr.trim().isEmpty()) {
                request.setAttribute("error", "직원 ID가 제공되지 않았습니다.");
                response.sendRedirect(request.getContextPath() + "/hr/employee?action=list");
                return;
            }
            
            Long employeeId;
            try {
                employeeId = Long.parseLong(employeeIdStr);
            } catch (NumberFormatException e) {
                request.setAttribute("error", "잘못된 직원 ID 형식입니다.");
                response.sendRedirect(request.getContextPath() + "/hr/employee?action=list");
                return;
            }
            
            Employee employee = employeeDAO.getEmployeeById(employeeId);
            
            if (employee == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            
            // 폼 데이터로 업데이트
            updateEmployeeFromRequest(employee, request);
            employee.setUpdatedBy(SessionUtil.getCurrentUsername(request));
            
            if (employeeDAO.updateEmployee(employee)) {
                request.setAttribute("success", "직원 정보가 성공적으로 수정되었습니다.");
                response.sendRedirect(request.getContextPath() + "/hr/employee?action=list");
            } else {
                request.setAttribute("error", "직원 정보 수정에 실패했습니다.");
                showEmployee(request, response, employeeId);
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "직원 정보 수정 중 오류가 발생했습니다.");
            response.sendRedirect(request.getContextPath() + "/hr/employee?action=list");
        }
    }
    
    private void terminateEmployee(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        try {
            Long employeeId = Long.parseLong(request.getParameter("employeeId"));
            String updatedBy = SessionUtil.getCurrentUsername(request);
            
            // java.util.Date를 java.sql.Date로 변환
            java.util.Date utilDate = new java.util.Date();
            java.sql.Date sqlDate = new java.sql.Date(utilDate.getTime());
            
            if (employeeDAO.terminateEmployee(employeeId, sqlDate, updatedBy)) {
                request.setAttribute("success", "직원이 성공적으로 퇴사 처리되었습니다.");
            } else {
                request.setAttribute("error", "직원 퇴사 처리에 실패했습니다.");
            }
            
            response.sendRedirect(request.getContextPath() + "/hr/employee?action=list");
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
        
        String birthDateStr = request.getParameter("birthDate");
        if (birthDateStr != null && !birthDateStr.trim().isEmpty()) {
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
            employee.setBirthDate(sdf.parse(birthDateStr));
        }
        
        String hireDateStr = request.getParameter("hireDate");
        if (hireDateStr != null && !hireDateStr.trim().isEmpty()) {
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
            employee.setHireDate(sdf.parse(hireDateStr));
        }
        
        employee.setDepartmentId(Long.parseLong(request.getParameter("departmentId")));
        employee.setPositionId(Long.parseLong(request.getParameter("positionId")));
        
        // 급여 파라미터에서 콤마 제거 후 BigDecimal로 변환
        String baseSalaryStr = request.getParameter("baseSalary");
        if (baseSalaryStr != null && !baseSalaryStr.trim().isEmpty()) {
            // 콤마와 공백 제거
            String cleanSalary = baseSalaryStr.replaceAll("[,\\s]", "");
            employee.setBaseSalary(new BigDecimal(cleanSalary));
        }
        
        employee.setEmploymentType(request.getParameter("employmentType"));
        
        return employee;
    }
    
    private void updateEmployeeFromRequest(Employee employee, HttpServletRequest request) throws ParseException {
        employee.setName(request.getParameter("name"));
        employee.setEmail(request.getParameter("email"));
        employee.setPhone(request.getParameter("phone"));
        
        String birthDateStr = request.getParameter("birthDate");
        if (birthDateStr != null && !birthDateStr.trim().isEmpty()) {
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
            employee.setBirthDate(sdf.parse(birthDateStr));
        }
        
        employee.setDepartmentId(Long.parseLong(request.getParameter("departmentId")));
        employee.setPositionId(Long.parseLong(request.getParameter("positionId")));
        
        // 급여 파라미터에서 콤마 제거 후 BigDecimal로 변환
        String baseSalaryStr = request.getParameter("baseSalary");
        if (baseSalaryStr != null && !baseSalaryStr.trim().isEmpty()) {
            // 콤마와 공백 제거
            String cleanSalary = baseSalaryStr.replaceAll("[,\\s]", "");
            employee.setBaseSalary(new BigDecimal(cleanSalary));
        }
        
        employee.setEmploymentType(request.getParameter("employmentType"));
    }
} 