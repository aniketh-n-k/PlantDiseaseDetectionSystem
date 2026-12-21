package com.plantdisease.controller;

import com.plantdisease.daoimplementation.MedicineSuggestionDAOImpl;
import com.plantdisease.model.MedicineSuggestion;
import com.plantdisease.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/**
 * Handles disease-related medicine suggestions submitted directly to Admin,
 * plus Admin-only moderation updates.
 */
@WebServlet("/medicine-suggestion")
public class MedicineSuggestionServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final transient MedicineSuggestionDAOImpl suggestionDAO = new MedicineSuggestionDAOImpl();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        String action = request.getParameter("action");
        if ("review".equals(action)) {
            if (currentUser == null || !currentUser.isAdmin()) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied: Administrator role required.");
                return;
            }
            try {
                int id = Integer.parseInt(request.getParameter("suggestionId"));
                String status = request.getParameter("status");
                String adminNote = request.getParameter("adminNote");
                suggestionDAO.updateAdminReview(id, status, adminNote);
                response.sendRedirect(request.getContextPath() + "/admin?medReviewed=true#medicine-suggestions");
            } catch (Exception e) {
                response.sendRedirect(request.getContextPath() + "/admin#medicine-suggestions");
            }
            return;
        }

        String returnBase = resolveReturnPath(request.getContextPath(), request.getParameter("returnTo"));
        String diseaseName = request.getParameter("diseaseName");
        String medicineName = request.getParameter("medicineName");
        String opinionText = request.getParameter("opinionText");
        String submitterName = request.getParameter("submitterName");

        if (isBlank(diseaseName) || isBlank(medicineName) || isBlank(opinionText)) {
            response.sendRedirect(returnBase + "?medError=true#medicine-suggestion-bar");
            return;
        }

        MedicineSuggestion s = new MedicineSuggestion();
        if (currentUser != null) {
            s.setUserId(currentUser.getUserId());
            s.setSubmitterName(currentUser.getName());
            s.setSubmitterEmail(currentUser.getEmail());
        } else {
            s.setSubmitterName(!isBlank(submitterName) ? submitterName.trim() : "Guest Farmer");
            s.setSubmitterEmail(null);
        }
        s.setDiseaseName(diseaseName.trim());
        s.setMedicineName(medicineName.trim());
        s.setOpinionText(opinionText.trim());

        boolean saved = suggestionDAO.saveSuggestion(s);
        if (saved) {
            response.sendRedirect(returnBase + "?medSuggested=true#medicine-suggestion-bar");
        } else {
            response.sendRedirect(returnBase + "?medError=true#medicine-suggestion-bar");
        }
    }

    private String resolveReturnPath(String contextPath, String returnTo) {
        if ("/dashboard".equals(returnTo) || "/admin".equals(returnTo) || "/diseases".equals(returnTo)) {
            return contextPath + returnTo;
        }
        return contextPath + "/";
    }

    private boolean isBlank(String val) {
        return val == null || val.trim().isEmpty();
    }
}
