package com.plantdisease.controller;

import com.plantdisease.dao.DiseaseDAO;
import com.plantdisease.daoimplementation.DiseaseDAOImpl;
import com.plantdisease.model.DiseaseInfo;
import com.plantdisease.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/admin/disease")
public class AdminDiseaseServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final transient DiseaseDAO diseaseDAO = new DiseaseDAOImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        if (!isAdmin(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied");
            return;
        }

        String action = request.getParameter("action");
        if (action == null) {
            action = "list";
        }

        switch (action) {
            case "add":
                request.setAttribute("mode", "add");
                request.getRequestDispatcher("/views/admin-disease-form.jsp").forward(request, response);
                break;

            case "edit":
                String editId = request.getParameter("id");
                if (editId != null && !editId.trim().isEmpty()) {
                    try {
                        int id = Integer.parseInt(editId);
                        DiseaseInfo disease = diseaseDAO.getDiseaseById(id);
                        if (disease != null) {
                            request.setAttribute("disease", disease);
                            request.setAttribute("mode", "edit");
                            request.getRequestDispatcher("/views/admin-disease-form.jsp").forward(request, response);
                            return;
                        }
                    } catch (NumberFormatException ignored) {}
                }
                response.sendRedirect(request.getContextPath() + "/admin");
                break;

            case "delete":
                String deleteId = request.getParameter("id");
                if (deleteId != null && !deleteId.trim().isEmpty()) {
                    try {
                        int id = Integer.parseInt(deleteId);
                        diseaseDAO.deleteDisease(id);
                    } catch (NumberFormatException ignored) {}
                }
                response.sendRedirect(request.getContextPath() + "/admin?deleted=true");
                break;

            default:
                response.sendRedirect(request.getContextPath() + "/admin");
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        if (!isAdmin(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied");
            return;
        }

        String idStr = request.getParameter("diseaseId");
        String cropName = request.getParameter("cropName");
        String diseaseName = request.getParameter("diseaseName");
        String symptoms = request.getParameter("symptoms");
        String prevention = request.getParameter("prevention");
        String management = request.getParameter("management");

        if (cropName == null || cropName.trim().isEmpty() ||
            diseaseName == null || diseaseName.trim().isEmpty() ||
            symptoms == null || symptoms.trim().isEmpty()) {
            request.setAttribute("error", "Crop name, Disease name, and Symptoms are required fields.");
            request.setAttribute("mode", (idStr != null && !idStr.isEmpty()) ? "edit" : "add");
            request.getRequestDispatcher("/views/admin-disease-form.jsp").forward(request, response);
            return;
        }

        DiseaseInfo d = new DiseaseInfo();
        d.setCropName(cropName.trim());
        d.setDiseaseName(diseaseName.trim());
        d.setSymptoms(symptoms.trim());
        d.setPrevention(prevention != null ? prevention.trim() : "");
        d.setManagement(management != null ? management.trim() : "");

        boolean success;
        if (idStr != null && !idStr.trim().isEmpty()) {
            d.setDiseaseId(Integer.parseInt(idStr));
            success = diseaseDAO.updateDisease(d);
        } else {
            success = diseaseDAO.addDisease(d);
        }

        if (success) {
            response.sendRedirect(request.getContextPath() + "/admin?saved=true");
        } else {
            request.setAttribute("error", "Database operation failed. Check if duplicate crop & disease exists.");
            request.setAttribute("disease", d);
            request.setAttribute("mode", (idStr != null && !idStr.isEmpty()) ? "edit" : "add");
            request.getRequestDispatcher("/views/admin-disease-form.jsp").forward(request, response);
        }
    }

    private boolean isAdmin(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session != null) {
            User user = (User) session.getAttribute("currentUser");
            return user != null && user.isAdmin();
        }
        return false;
    }
}
