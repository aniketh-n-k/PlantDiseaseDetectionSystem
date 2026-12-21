package com.plantdisease.controller;

import com.plantdisease.daoimplementation.UserDAOImpl;
import com.plantdisease.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/admin/user-role")
public class AdminUserRoleServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final transient UserDAOImpl userDAO = new UserDAOImpl();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("currentUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login?adminRequired=true");
            return;
        }

        User currentUser = (User) session.getAttribute("currentUser");
        if (!currentUser.isAdmin()) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied: Administrator role required.");
            return;
        }

        String userIdStr = request.getParameter("userId");
        String role = request.getParameter("role");
        try {
            int targetId = Integer.parseInt(userIdStr);
            User targetUser = userDAO.getUserById(targetId);
            if (targetUser == null) {
                response.sendRedirect(request.getContextPath() + "/admin#all-users");
                return;
            }
            // Only the designated primary Admin email can hold ADMIN role; everyone else remains a Farmer (USER).
            if (User.PRIMARY_ADMIN_EMAIL.equalsIgnoreCase(targetUser.getEmail()) && !"ADMIN".equalsIgnoreCase(role)) {
                response.sendRedirect(request.getContextPath() + "/admin?roleError=self#all-users");
                return;
            }
            if (!User.PRIMARY_ADMIN_EMAIL.equalsIgnoreCase(targetUser.getEmail()) && "ADMIN".equalsIgnoreCase(role)) {
                response.sendRedirect(request.getContextPath() + "/admin?roleError=onlyPrimary#all-users");
                return;
            }
            userDAO.updateUserRole(targetId, role);
            response.sendRedirect(request.getContextPath() + "/admin?roleUpdated=true#all-users");
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + "/admin#all-users");
        }
    }
}
