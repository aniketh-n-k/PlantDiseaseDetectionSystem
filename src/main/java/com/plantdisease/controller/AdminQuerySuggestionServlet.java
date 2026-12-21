package com.plantdisease.controller;

import com.plantdisease.daoimplementation.ChatLogDAOImpl;
import com.plantdisease.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/admin/query-suggestion")
public class AdminQuerySuggestionServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final transient ChatLogDAOImpl chatLogDAO = new ChatLogDAOImpl();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("currentUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        User currentUser = (User) session.getAttribute("currentUser");
        if (!currentUser.isAdmin()) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied: Administrator role required.");
            return;
        }

        String chatIdStr = request.getParameter("chatId");
        String suggestion = request.getParameter("adminSuggestion");

        if (chatIdStr == null || suggestion == null || suggestion.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/admin?suggestionError=true#farmer-queries");
            return;
        }

        try {
            int chatId = Integer.parseInt(chatIdStr.trim());
            boolean saved = chatLogDAO.saveAdminSuggestion(chatId, suggestion.trim(), currentUser.getName());
            if (saved) {
                response.sendRedirect(request.getContextPath() + "/admin?suggested=true#farmer-queries");
            } else {
                response.sendRedirect(request.getContextPath() + "/admin?suggestionError=true#farmer-queries");
            }
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/admin?suggestionError=true#farmer-queries");
        }
    }
}
