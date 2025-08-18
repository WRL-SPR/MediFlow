package com.mediflow.test;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.*;

@WebServlet("/jsp-test")
public class JSPTestServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // 테스트 데이터 설정
        request.setAttribute("pageTitle", "JSP/JSTL 테스트");
        request.setAttribute("testMessage", "Jakarta JSTL이 정상적으로 작동합니다!");
        request.setAttribute("currentTime", new Date());
        request.setAttribute("randomNumber", new Random().nextInt(1000));
        
        // 테스트 리스트
        List<Map<String, Object>> testList = new ArrayList<>();
        for (int i = 1; i <= 5; i++) {
            Map<String, Object> item = new HashMap<>();
            item.put("id", i);
            item.put("name", "테스트 항목 " + i);
            item.put("status", i % 2 == 0 ? "ACTIVE" : "INACTIVE");
            testList.add(item);
        }
        request.setAttribute("testList", testList);
        
        // JSP 포워딩
        request.getRequestDispatcher("/test/jsp-test.jsp").forward(request, response);
    }
}
