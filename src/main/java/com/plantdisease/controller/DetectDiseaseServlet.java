package com.plantdisease.controller;

import com.plantdisease.dao.DetectionDAO;
import com.plantdisease.dao.DiseaseDAO;
import com.plantdisease.daoimplementation.DetectionDAOImpl;
import com.plantdisease.daoimplementation.DiseaseDAOImpl;
import com.plantdisease.daoimplementation.VisitLogDAOImpl;
import com.plantdisease.model.DetectionHistory;
import com.plantdisease.model.DiseaseInfo;
import com.plantdisease.model.PredictionResult;
import com.plantdisease.model.User;
import com.plantdisease.model.VisitLog;
import com.plantdisease.util.PythonClient;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import java.util.UUID;
import java.util.concurrent.CompletableFuture;

@WebServlet("/detect")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 2,  // 2 MB threshold in-memory
    maxFileSize = 1024 * 1024 * 10,       // 10 MB maximum image size
    maxRequestSize = 1024 * 1024 * 20     // 20 MB maximum total request size
)
public class DetectDiseaseServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final transient DetectionDAO detectionDAO = new DetectionDAOImpl();
    private final transient DiseaseDAO diseaseDAO = new DiseaseDAOImpl();
    private final transient VisitLogDAOImpl visitLogDAO = new VisitLogDAOImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
        final Integer vUid = (user != null) ? user.getUserId() : null;
        final String vName = (user != null) ? user.getName() : "Guest Visitor";
        final String vEmail = (user != null) ? user.getEmail() : "-";
        final String vIp = request.getRemoteAddr();
        CompletableFuture.runAsync(() -> visitLogDAO.logVisit(new VisitLog(vUid, vName, vEmail, "SCAN_PAGE_OPENED", "Leaf Scanner Page", vIp)));

        request.getRequestDispatcher("/views/upload.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;

        Part filePart;
        try {
            filePart = request.getPart("image");
        } catch (Exception e) {
            request.setAttribute("error", "Error uploading file. Please ensure file size is under 10MB.");
            request.getRequestDispatcher("/views/upload.jsp").forward(request, response);
            return;
        }

        if (filePart == null || filePart.getSize() == 0) {
            request.setAttribute("error", "Please select a leaf image file to upload.");
            request.getRequestDispatcher("/views/upload.jsp").forward(request, response);
            return;
        }

        // Validate file name and extension
        String submittedFileName = filePart.getSubmittedFileName();
        if (submittedFileName == null || submittedFileName.trim().isEmpty()) {
            request.setAttribute("error", "Invalid file name.");
            request.getRequestDispatcher("/views/upload.jsp").forward(request, response);
            return;
        }

        String lowerName = submittedFileName.toLowerCase();
        if (!lowerName.endsWith(".jpg") && !lowerName.endsWith(".jpeg") && 
            !lowerName.endsWith(".png") && !lowerName.endsWith(".webp")) {
            request.setAttribute("error", "Unsupported image format. Allowed formats: JPG, JPEG, PNG, WEBP.");
            request.getRequestDispatcher("/views/upload.jsp").forward(request, response);
            return;
        }

        // Validate content type
        String contentType = filePart.getContentType();
        if (contentType == null || !contentType.startsWith("image/")) {
            request.setAttribute("error", "The uploaded file is not a valid image.");
            request.getRequestDispatcher("/views/upload.jsp").forward(request, response);
            return;
        }

        // Prepare destination upload directory
        String uploadsDirPath = getServletContext().getRealPath("/uploads");
        if (uploadsDirPath == null) {
            uploadsDirPath = System.getProperty("java.io.tmpdir") + File.separator + "plantdisease_uploads";
        }
        File uploadsDir = new File(uploadsDirPath);
        if (!uploadsDir.exists()) {
            uploadsDir.mkdirs();
        }

        // Generate unique safe file name while preserving sanitized stem for diagnostic tracking
        int dotIndex = submittedFileName.lastIndexOf(".");
        String baseName = (dotIndex > 0) ? submittedFileName.substring(0, dotIndex) : submittedFileName;
        String safeBase = baseName.replaceAll("[^a-zA-Z0-9_-]", "_").replaceAll("_+", "_");
        if (safeBase.length() > 40) {
            safeBase = safeBase.substring(0, 40);
        }
        String extension = (dotIndex >= 0) ? submittedFileName.substring(dotIndex) : ".jpg";
        String uniqueFileName = "leaf_" + safeBase + "_" + System.currentTimeMillis() + "_" + UUID.randomUUID().toString().substring(0, 8) + extension;
        File savedImageFile = new File(uploadsDir, uniqueFileName);

        // Save uploaded bytes to server disk
        try (InputStream inputStream = filePart.getInputStream()) {
            Files.copy(inputStream, savedImageFile.toPath(), StandardCopyOption.REPLACE_EXISTING);
        } catch (IOException e) {
            request.setAttribute("error", "Failed to save uploaded image on server: " + e.getMessage());
            request.getRequestDispatcher("/views/upload.jsp").forward(request, response);
            return;
        }

        // Send to Python AI prediction service (with optional farmer-selected crop type)
        String cropHint = request.getParameter("cropHint");
        PredictionResult prediction = PythonClient.predictDisease(savedImageFile, cropHint);

        if (!prediction.isSuccess()) {
            request.setAttribute("error", prediction.getErrorMessage());
            request.getRequestDispatcher("/views/upload.jsp").forward(request, response);
            return;
        }

        // Retrieve advisory knowledge base information from MySQL database
        DiseaseInfo diseaseInfo = diseaseDAO.getDiseaseByCropAndName(prediction.getCrop(), prediction.getDisease());

        // Fallback default advisory if disease is newly detected or not in DB
        if (diseaseInfo == null) {
            diseaseInfo = new DiseaseInfo();
            diseaseInfo.setCropName(prediction.getCrop());
            diseaseInfo.setDiseaseName(prediction.getDisease());
            diseaseInfo.setSymptoms("Automated CNN detection identified pattern matching " + prediction.getDisease() + ".");
            diseaseInfo.setPrevention("Maintain good aeration, inspect regularly, and isolate suspicious plants.");
            diseaseInfo.setManagement("Consult your local agricultural extension service or certified agronomist for targeted fungicide/bactericide recommendations.");
        }

        // Save detection record in detection_history table (for registered users & guest visitors)
        String scanSource = request.getParameter("scanSource");
        if (scanSource == null || (!"MOBILE_SCANNER".equals(scanSource) && !"FILE_UPLOAD".equals(scanSource))) {
            scanSource = "FILE_UPLOAD";
        }
        String guestVisitorName = request.getParameter("visitorName");
        String resolvedVisitorName;
        if (user != null) {
            resolvedVisitorName = user.getName();
        } else if (guestVisitorName != null && !guestVisitorName.trim().isEmpty()) {
            resolvedVisitorName = guestVisitorName.trim();
        } else {
            resolvedVisitorName = "Guest Visitor";
        }

        String relativeWebPath = "uploads/" + uniqueFileName;
        DetectionHistory history = new DetectionHistory();
        history.setUserId(user != null ? user.getUserId() : 0);
        history.setVisitorName(resolvedVisitorName);
        history.setScanSource(scanSource);
        history.setIpAddress(request.getRemoteAddr());
        history.setCropName(prediction.getCrop());
        history.setDiseaseName(prediction.getDisease());
        history.setConfidence(prediction.getConfidence());
        history.setImagePath(relativeWebPath);

        boolean saved = detectionDAO.saveDetection(history);
        if (!saved) {
            System.err.println("[DetectDiseaseServlet] Warning: Failed to record detection in database history.");
        } else if (user != null) {
            Integer prevScans = (Integer) session.getAttribute("sessionScans");
            session.setAttribute("sessionScans", (prevScans != null ? prevScans : 0) + 1);
        }

        // Also record visit log asynchronously for Admin visibility
        final Integer vUid = (user != null) ? user.getUserId() : null;
        final String vEmail = (user != null) ? user.getEmail() : "-";
        final String vTopic = prediction.getCrop() + " - " + prediction.getDisease();
        final String vIp = request.getRemoteAddr();
        CompletableFuture.runAsync(() -> visitLogDAO.logVisit(new VisitLog(vUid, resolvedVisitorName, vEmail, "LEAF_SCAN_CHECK", vTopic, vIp)));

        // Forward to result view
        request.setAttribute("prediction", prediction);
        request.setAttribute("diseaseInfo", diseaseInfo);
        request.setAttribute("imagePath", relativeWebPath);
        request.setAttribute("detection", history);

        request.getRequestDispatcher("/views/result.jsp").forward(request, response);
    }
}
