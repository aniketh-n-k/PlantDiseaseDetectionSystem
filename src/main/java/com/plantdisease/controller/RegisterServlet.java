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

import java.io.IOException;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final transient UserDAO userDAO = new UserDAOImpl();
    private final transient AuthLogDAO authLogDAO = new AuthLogDAOImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        request.getRequestDispatcher("/views/register.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        String phone = request.getParameter("phone");
        String address = request.getParameter("address");

        // Input validation
        if (name == null || name.trim().isEmpty() ||
            email == null || email.trim().isEmpty() ||
            password == null || password.trim().isEmpty()) {
            request.setAttribute("error", "Name, email, and password are required fields.");
            request.getRequestDispatcher("/views/register.jsp").forward(request, response);
            return;
        }

        if (!password.equals(confirmPassword)) {
            request.setAttribute("error", "Passwords do not match.");
            request.setAttribute("name", name);
            request.setAttribute("email", email);
            request.setAttribute("phone", phone);
            request.setAttribute("address", address);
            request.getRequestDispatcher("/views/register.jsp").forward(request, response);
            return;
        }

        if (password.length() < 6) {
            request.setAttribute("error", "Password must be at least 6 characters long.");
            request.setAttribute("name", name);
            request.setAttribute("email", email);
            request.setAttribute("phone", phone);
            request.setAttribute("address", address);
            request.getRequestDispatcher("/views/register.jsp").forward(request, response);
            return;
        }

        // Check if email already registered
        if (userDAO.isEmailRegistered(email.trim())) {
            request.setAttribute("error", "An account with email '" + email + "' already exists. Please login instead.");
            request.setAttribute("name", name);
            request.setAttribute("phone", phone);
            request.setAttribute("address", address);
            request.getRequestDispatcher("/views/register.jsp").forward(request, response);
            return;
        }

        User user = new User();
        user.setName(name.trim());
        user.setEmail(email.trim().toLowerCase());
        user.setPassword(password); // Will be hashed inside UserDAOImpl
        user.setPhone(phone != null ? phone.trim() : "");
        user.setAddress(address != null ? address.trim() : "");
        user.setRole(User.PRIMARY_ADMIN_EMAIL.equalsIgnoreCase(user.getEmail()) ? "ADMIN" : "USER");

        boolean success = userDAO.registerUser(user);
        if (success) {
            User savedUser = userDAO.getUserByEmail(user.getEmail());
            authLogDAO.logAuthEvent(new AuthLog(
                savedUser != null ? savedUser.getUserId() : null,
                user.getName(),
                user.getEmail(),
                user.getRole(),
                "REGISTER",
                request.getRemoteAddr(),
                request.getHeader("User-Agent")
            ));
            request.setAttribute("success", "Registration successful! You can now log in.");
            request.getRequestDispatcher("/views/login.jsp").forward(request, response);
        } else {
            request.setAttribute("error", "Database error occurred during registration. Please ensure MySQL is running.");
            request.getRequestDispatcher("/views/register.jsp").forward(request, response);
        }
    }
}
