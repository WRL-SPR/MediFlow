package com.mediflow.controller.hr;

import com.mediflow.dao.EmployeeDAO;
import com.mediflow.model.Employee;
import com.mediflow.util.DBUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/hr/test-employees")
public class EmployeeTestServlet extends HttpServlet {
    private EmployeeDAO employeeDAO;
    
    @Override
    public void init() throws ServletException {
        employeeDAO = new EmployeeDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("text/html;charset=UTF-8");
        
        StringBuilder html = new StringBuilder();
        html.append("<!DOCTYPE html>");
        html.append("<html><head><title>직원 데이터 테스트</title></head><body>");
        html.append("<h1>🔍 직원 데이터 테스트 결과</h1>");
        
        try {
            // 1. DB 연결 테스트
            html.append("<h2>1. DB 연결 테스트</h2>");
            try (Connection conn = DBUtil.getConnection()) {
                html.append("<p style='color: green;'>✅ DB 연결 성공</p>");
                
                // 2. employees 테이블 존재 확인
                html.append("<h2>2. 테이블 존재 확인</h2>");
                try (PreparedStatement pstmt = conn.prepareStatement(
                        "SELECT COUNT(*) FROM employees")) {
                    try (ResultSet rs = pstmt.executeQuery()) {
                        if (rs.next()) {
                            int count = rs.getInt(1);
                            html.append("<p>employees 테이블 레코드 수: <strong>").append(count).append("</strong></p>");
                        }
                    }
                }
                
                // 3. 간단한 직원 조회
                html.append("<h2>3. 간단한 직원 조회</h2>");
                try (PreparedStatement pstmt = conn.prepareStatement(
                        "SELECT * FROM employees WHERE is_active = 'Y'")) {
                    try (ResultSet rs = pstmt.executeQuery()) {
                        List<Employee> employees = new ArrayList<>();
                        while (rs.next()) {
                            Employee emp = new Employee();
                            emp.setEmployeeId(rs.getLong("employee_id"));
                            emp.setEmpNo(rs.getString("emp_no"));
                            emp.setName(rs.getString("name"));
                            emp.setEmail(rs.getString("email"));
                            emp.setDepartmentId(rs.getLong("department_id"));
                            emp.setPositionId(rs.getLong("position_id"));
                            emp.setIsActive(rs.getString("is_active"));
                            employees.add(emp);
                        }
                        
                        html.append("<p>활성 직원 수: <strong>").append(employees.size()).append("</strong></p>");
                        
                        if (!employees.isEmpty()) {
                            html.append("<table border='1' style='border-collapse: collapse; width: 100%;'>");
                            html.append("<tr><th>ID</th><th>사번</th><th>이름</th><th>이메일</th><th>부서ID</th><th>직책ID</th><th>활성여부</th></tr>");
                            
                            for (Employee emp : employees) {
                                html.append("<tr>");
                                html.append("<td>").append(emp.getEmployeeId()).append("</td>");
                                html.append("<td>").append(emp.getEmpNo()).append("</td>");
                                html.append("<td>").append(emp.getName()).append("</td>");
                                html.append("<td>").append(emp.getEmail()).append("</td>");
                                html.append("<td>").append(emp.getDepartmentId()).append("</td>");
                                html.append("<td>").append(emp.getPositionId()).append("</td>");
                                html.append("<td>").append(emp.getIsActive()).append("</td>");
                                html.append("</tr>");
                            }
                            html.append("</table>");
                        }
                    }
                }
                
                // 4. 부서 테이블 확인
                html.append("<h2>4. 부서 테이블 확인</h2>");
                try (PreparedStatement pstmt = conn.prepareStatement(
                        "SELECT COUNT(*) FROM departments")) {
                    try (ResultSet rs = pstmt.executeQuery()) {
                        if (rs.next()) {
                            int count = rs.getInt(1);
                            html.append("<p>departments 테이블 레코드 수: <strong>").append(count).append("</strong></p>");
                        }
                    }
                }
                
                // 5. 직책 테이블 확인
                html.append("<h2>5. 직책 테이블 확인</h2>");
                try (PreparedStatement pstmt = conn.prepareStatement(
                        "SELECT COUNT(*) FROM positions")) {
                    try (ResultSet rs = pstmt.executeQuery()) {
                        if (rs.next()) {
                            int count = rs.getInt(1);
                            html.append("<p>positions 테이블 레코드 수: <strong>").append(count).append("</strong></p>");
                        }
                    }
                }
                
            } catch (Exception e) {
                html.append("<p style='color: red;'>❌ DB 연결 실패: ").append(e.getMessage()).append("</p>");
                e.printStackTrace();
            }
            
        } catch (Exception e) {
            html.append("<p style='color: red;'>❌ 서블릿 오류: ").append(e.getMessage()).append("</p>");
            e.printStackTrace();
        }
        
        html.append("<br><a href='javascript:history.back()'>← 뒤로 가기</a>");
        html.append("</body></html>");
        
        response.getWriter().write(html.toString());
    }
}
