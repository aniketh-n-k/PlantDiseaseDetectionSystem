package com.plantdisease.controller;

import com.plantdisease.daoimplementation.SiteReviewDAOImpl;
import com.plantdisease.model.SiteReview;
import com.plantdisease.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/**
 * Handles public website reviews visible on both User and Admin pages.
 */
@WebServlet("/review")
public class SiteReviewServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final transient SiteReviewDAOImpl reviewDAO = new SiteReviewDAOImpl();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        String action = request.getParameter("action");
        if ("delete".equals(action)) {
            if (currentUser == null || !currentUser.isAdmin()) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied: Administrator role required.");
                return;
            }
            try {
                int reviewId = Integer.parseInt(request.getParameter("reviewId"));
                reviewDAO.deleteReview(reviewId);
                response.sendRedirect(request.getContextPath() + "/admin?reviewDeleted=true#website-reviews");
            } catch (Exception e) {
                response.sendRedirect(request.getContextPath() + "/admin#website-reviews");
            }
            return;
        }

        String returnBase = resolveReturnPath(request.getContextPath(), request.getParameter("returnTo"));
        String reviewerName = request.getParameter("reviewerName");
        String ratingStr = request.getParameter("rating");
        String reviewText = request.getParameter("reviewText");

        int rating = 0;
        try {
            if (ratingStr != null && !ratingStr.trim().isEmpty()) {
                rating = Integer.parseInt(ratingStr.trim());
            }
        } catch (Exception ignored) {
        }

        if (rating < 1 || rating > 5 || reviewText == null || reviewText.trim().isEmpty()) {
            response.sendRedirect(returnBase + "?reviewError=true#website-reviews");
            return;
        }

        SiteReview r = new SiteReview();
        if (currentUser != null) {
            r.setUserId(currentUser.getUserId());
            r.setReviewerName(currentUser.getName());
            r.setReviewerEmail(currentUser.getEmail());
        } else {
            r.setReviewerName(reviewerName != null && !reviewerName.trim().isEmpty() ? reviewerName.trim() : "Farmer Visitor");
            r.setReviewerEmail(null);
        }
        r.setRating(rating);
        r.setReviewText(reviewText.trim());

        boolean saved = reviewDAO.saveReview(r);
        if (saved) {
            response.sendRedirect(returnBase + "?reviewed=true#website-reviews");
        } else {
            response.sendRedirect(returnBase + "?reviewError=true#website-reviews");
        }
    }

    private String resolveReturnPath(String contextPath, String returnTo) {
        if ("/dashboard".equals(returnTo) || "/admin".equals(returnTo) || "/diseases".equals(returnTo)) {
            return contextPath + returnTo;
        }
        return contextPath + "/";
    }
}
