package com.plantdisease.controller;

import com.plantdisease.dao.AuthLogDAO;
import com.plantdisease.dao.UserDAO;
import com.plantdisease.daoimplementation.AuthLogDAOImpl;
import com.plantdisease.daoimplementation.UserDAOImpl;
import com.plantdisease.model.AuthLog;
import com.plantdisease.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final transient UserDAO userDAO = new UserDAOImpl();
    private final transient AuthLogDAO authLogDAO = new AuthLogDAOImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("currentUser") != null) {
            User existingUser = (User) session.getAttribute("currentUser");
            if (existingUser.isAdmin()) {
                response.sendRedirect(request.getContextPath() + "/admin");
            } else {
                response.sendRedirect(request.getContextPath() + "/dashboard");
            }
            return;
        }
        request.getRequestDispatcher("/views/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        if (email == null || email.trim().isEmpty() || password == null || password.trim().isEmpty()) {
            request.setAttribute("error", "Both email and password are required.");
            request.getRequestDispatcher("/views/login.jsp").forward(request, response);
            return;
        }

        User user = userDAO.loginUser(email.trim(), password);

        if (user != null) {
            // Establish session
            HttpSession session = request.getSession(true);
            session.setAttribute("currentUser", user);
            session.setAttribute("role", user.getRole());
            session.setAttribute("loginTime", System.currentTimeMillis());
            session.setAttribute("sessionScans", 0);

            // Persist LOGIN event to database
            AuthLog log = new AuthLog(
                user.getUserId(),
                user.getName(),
                user.getEmail(),
                user.getRole(),
                "LOGIN",
                request.getRemoteAddr(),
                request.getHeader("User-Agent")
            );
            authLogDAO.logAuthEvent(log);

            if (user.isAdmin()) {
                response.sendRedirect(request.getContextPath() + "/admin");
            } else {
                response.sendRedirect(request.getContextPath() + "/dashboard");
            }
        } else {
            request.setAttribute("error", "Invalid email or password. Please try again.");
            request.setAttribute("email", email);
            request.getRequestDispatcher("/views/login.jsp").forward(request, response);
        }
    }
}
