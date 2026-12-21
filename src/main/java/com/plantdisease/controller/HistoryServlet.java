package com.plantdisease.controller;

import com.plantdisease.dao.DetectionDAO;
import com.plantdisease.daoimplementation.DetectionDAOImpl;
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

@WebServlet("/history")
public class HistoryServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final transient DetectionDAO detectionDAO = new DetectionDAOImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("currentUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        User user = (User) session.getAttribute("currentUser");
        List<DetectionHistory> historyList;

        if (user.isAdmin()) {
            historyList = detectionDAO.getAllDetections();
        } else {
            historyList = detectionDAO.getHistoryByUserId(user.getUserId());
        }

        request.setAttribute("historyList", historyList);
        request.getRequestDispatcher("/views/history.jsp").forward(request, response);
    }
}
