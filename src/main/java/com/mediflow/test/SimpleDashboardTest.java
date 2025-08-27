// /src/main/java/com/mediflow/test/SimpleDashboardTest.java
package com.mediflow.test;

import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

public class SimpleDashboardTest extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) 
            throws IOException {
        resp.setContentType("text/plain; charset=UTF-8");
        resp.getWriter().println("✅ 대시보드 테스트 서블릿 작동!");
        resp.getWriter().println("시간: " + new java.util.Date());
        resp.getWriter().println("Context Path: " + req.getContextPath());
    }
}
