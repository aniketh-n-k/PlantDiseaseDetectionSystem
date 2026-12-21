package com.plantdisease.controller;

import com.plantdisease.dao.DetectionDAO;
import com.plantdisease.dao.DiseaseDAO;
import com.plantdisease.daoimplementation.DetectionDAOImpl;
import com.plantdisease.daoimplementation.DiseaseDAOImpl;
import com.plantdisease.model.DetectionHistory;
import com.plantdisease.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final transient DetectionDAO detectionDAO = new DetectionDAOImpl();
    private final transient DiseaseDAO diseaseDAO = new DiseaseDAOImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("currentUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        User user = (User) session.getAttribute("currentUser");

        // Load dashboard statistics and recent user detections
        List<DetectionHistory> userHistory = detectionDAO.getHistoryByUserId(user.getUserId());
        int totalUserScans = userHistory.size();
        int totalSupportedDiseases = diseaseDAO.getTotalDiseasesCount();
        List<String> supportedCrops = diseaseDAO.getAllSupportedCrops();

        // Recent 5 scans
        List<DetectionHistory> recentScans = userHistory.size() > 5 ? userHistory.subList(0, 5) : userHistory;

        request.setAttribute("totalUserScans", totalUserScans);
        request.setAttribute("totalSupportedDiseases", totalSupportedDiseases);
        request.setAttribute("supportedCrops", supportedCrops);
        request.setAttribute("recentScans", recentScans);

        request.getRequestDispatcher("/views/dashboard.jsp").forward(request, response);
    }
}
