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

@WebServlet("/hr/employees/*")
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
        try {
            // 폼 데이터 파싱
            Employee employee = parseEmployeeFromRequest(request);
            employee.setCreatedBy(SessionUtil.getCurrentUsername(request));
            
            if (employeeDAO.createEmployee(employee)) {
                request.setAttribute("success", "직원이 성공적으로 등록되었습니다.");
                response.sendRedirect(request.getContextPath() + "/hr/employees");
            } else {
                request.setAttribute("error", "직원 등록에 실패했습니다.");
                showNewEmployeeForm(request, response);
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "직원 등록 중 오류가 발생했습니다.");
            showNewEmployeeForm(request, response);
        }
    }
    
    private void updateEmployee(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        try {
            Long employeeId = Long.parseLong(request.getParameter("employeeId"));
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
                response.sendRedirect(request.getContextPath() + "/hr/employees/" + employeeId);
            } else {
                request.setAttribute("error", "직원 정보 수정에 실패했습니다.");
                showEmployee(request, response, employeeId);
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "직원 정보 수정 중 오류가 발생했습니다.");
            response.sendRedirect(request.getContextPath() + "/hr/employees");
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
        employee.setBaseSalary(new BigDecimal(request.getParameter("baseSalary")));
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
        employee.setBaseSalary(new BigDecimal(request.getParameter("baseSalary")));
        employee.setEmploymentType(request.getParameter("employmentType"));
    }
} 