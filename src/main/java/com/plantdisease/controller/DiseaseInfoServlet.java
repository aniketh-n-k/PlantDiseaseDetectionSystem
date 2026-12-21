package com.plantdisease.controller;

import com.plantdisease.dao.DiseaseDAO;
import com.plantdisease.daoimplementation.DiseaseDAOImpl;
import com.plantdisease.daoimplementation.VisitLogDAOImpl;
import com.plantdisease.model.DiseaseInfo;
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
import java.util.concurrent.CompletableFuture;

@WebServlet("/diseases")
public class DiseaseInfoServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final transient DiseaseDAO diseaseDAO = new DiseaseDAOImpl();
    private final transient VisitLogDAOImpl visitLogDAO = new VisitLogDAOImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String cropParam = request.getParameter("crop");
        String idParam = request.getParameter("id");

        List<String> allCrops = diseaseDAO.getAllSupportedCrops();
        request.setAttribute("crops", allCrops);

        if (idParam != null && !idParam.trim().isEmpty()) {
            try {
                int id = Integer.parseInt(idParam);
                DiseaseInfo singleDisease = diseaseDAO.getDiseaseById(id);
                request.setAttribute("selectedDisease", singleDisease);
            } catch (NumberFormatException e) {
                // Ignore invalid id format
            }
        }

        List<DiseaseInfo> diseases;
        if (cropParam != null && !cropParam.trim().isEmpty() && !"all".equalsIgnoreCase(cropParam)) {
            diseases = diseaseDAO.getDiseasesByCrop(cropParam);
            request.setAttribute("selectedCrop", cropParam);
        } else {
            diseases = diseaseDAO.getAllDiseases();
            request.setAttribute("selectedCrop", "all");
        }

        request.setAttribute("diseases", diseases);

        // Record who viewed the Disease Guide asynchronously for Admin tracking
        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        final Integer uid = (currentUser != null) ? currentUser.getUserId() : null;
        final String vName = (currentUser != null) ? currentUser.getName() : "Guest Visitor";
        final String vEmail = (currentUser != null) ? currentUser.getEmail() : "-";
        final String topic = (cropParam != null && !cropParam.trim().isEmpty() && !"all".equalsIgnoreCase(cropParam))
                ? cropParam.trim() : "All Crops";
        final String ip = request.getRemoteAddr();
        CompletableFuture.runAsync(() -> visitLogDAO.logVisit(new VisitLog(uid, vName, vEmail, "DISEASE_GUIDE", topic, ip)));

        request.getRequestDispatcher("/views/disease-info.jsp").forward(request, response);
    }
}
