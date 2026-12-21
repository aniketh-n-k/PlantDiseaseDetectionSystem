package com.plantdisease.controller;

import com.plantdisease.dao.AuthLogDAO;
import com.plantdisease.dao.DetectionDAO;
import com.plantdisease.dao.DiseaseDAO;
import com.plantdisease.dao.UserDAO;
import com.plantdisease.daoimplementation.AuthLogDAOImpl;
import com.plantdisease.daoimplementation.ChatLogDAOImpl;
import com.plantdisease.daoimplementation.DetectionDAOImpl;
import com.plantdisease.daoimplementation.DiseaseDAOImpl;
import com.plantdisease.daoimplementation.MedicineSuggestionDAOImpl;
import com.plantdisease.daoimplementation.SiteReviewDAOImpl;
import com.plantdisease.daoimplementation.UserDAOImpl;
import com.plantdisease.daoimplementation.VisitLogDAOImpl;
import com.plantdisease.model.AuthLog;
import com.plantdisease.model.ChatLog;
import com.plantdisease.model.DetectionHistory;
import com.plantdisease.model.DiseaseInfo;
import com.plantdisease.model.MedicineSuggestion;
import com.plantdisease.model.SiteReview;
import com.plantdisease.model.User;
import com.plantdisease.model.VisitLog;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet("/admin")
public class AdminServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final transient UserDAO userDAO = new UserDAOImpl();
    private final transient DetectionDAO detectionDAO = new DetectionDAOImpl();
    private final transient DiseaseDAO diseaseDAO = new DiseaseDAOImpl();
    private final transient AuthLogDAO authLogDAO = new AuthLogDAOImpl();
    private final transient ChatLogDAOImpl chatLogDAO = new ChatLogDAOImpl();
    private final transient VisitLogDAOImpl visitLogDAO = new VisitLogDAOImpl();
    private final transient MedicineSuggestionDAOImpl medicineSuggestionDAO = new MedicineSuggestionDAOImpl();
    private final transient SiteReviewDAOImpl siteReviewDAO = new SiteReviewDAOImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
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

        // Summary counts
        int totalUsers = userDAO.getTotalUsersCount();
        int totalDetections = detectionDAO.getTotalDetectionsCount();
        int totalDiseases = diseaseDAO.getTotalDiseasesCount();

        // Data tables
        List<User> userList = userDAO.getAllUsers();
        List<DetectionHistory> allDetections = detectionDAO.getAllDetections();
        List<DiseaseInfo> allDiseases = diseaseDAO.getAllDiseases();
        List<AuthLog> recentAuthLogs = authLogDAO.getRecentAuthLogs(30);
        List<ChatLog> recentChatLogs = chatLogDAO.getRecentChatLogs(40);
        List<VisitLog> recentVisits = visitLogDAO.getRecentVisits(40);
        List<MedicineSuggestion> medicineSuggestions = medicineSuggestionDAO.getAllSuggestions(50);
        List<SiteReview> siteReviews = siteReviewDAO.getRecentReviews(50);
        double averageReviewRating = siteReviewDAO.getAverageRating();
        int totalReviewsCount = siteReviewDAO.getTotalReviewCount();

        request.setAttribute("totalUsers", totalUsers);
        request.setAttribute("totalDetections", totalDetections);
        request.setAttribute("totalDiseases", totalDiseases);
        request.setAttribute("userList", userList);
        request.setAttribute("allDetections", allDetections);
        request.setAttribute("allDiseases", allDiseases);
        request.setAttribute("recentAuthLogs", recentAuthLogs);
        request.setAttribute("recentChatLogs", recentChatLogs);
        request.setAttribute("recentVisits", recentVisits);
        request.setAttribute("medicineSuggestions", medicineSuggestions);
        request.setAttribute("siteReviews", siteReviews);
        request.setAttribute("averageReviewRating", averageReviewRating);
        request.setAttribute("totalReviewsCount", totalReviewsCount);

        request.getRequestDispatcher("/views/admin-dashboard.jsp").forward(request, response);
    }
}
