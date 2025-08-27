package com.mediflow.controller.auth;

import com.mediflow.dao.UserDAO;
import com.mediflow.model.User;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet("/debug/user")
public class DebugUserServlet extends HttpServlet {
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String u = req.getParameter("u");
        System.out.println("[DebugUserServlet] call DAO with: " + u);
        User user = userDAO.findByUsername(u);
        resp.setContentType("text/plain; charset=UTF-8");
        resp.getWriter().println(user == null ? "NOT FOUND" : "FOUND: " + user.getUsername());
    }
}
