<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.plantdisease.model.PredictionResult" %>
<%@ page import="com.plantdisease.model.DiseaseInfo" %>
<%@ page import="com.plantdisease.model.DetectionHistory" %>
<%@ page import="com.plantdisease.model.User" %>
<%
    PredictionResult prediction = (PredictionResult) request.getAttribute("prediction");
    DiseaseInfo diseaseInfo = (DiseaseInfo) request.getAttribute("diseaseInfo");
    String imagePath = (String) request.getAttribute("imagePath");
    DetectionHistory detection = (DetectionHistory) request.getAttribute("detection");
    User currentUser = (User) session.getAttribute("currentUser");

    if (prediction == null || diseaseInfo == null) {
        response.sendRedirect(request.getContextPath() + "/detect");
        return;
    }

    boolean isHealthy = prediction.getDisease().toLowerCase().contains("healthy");
    double conf = prediction.getConfidence();
    String scanSourceLabel = (detection != null && "MOBILE_SCANNER".equals(detection.getScanSource()))
            ? "📱 Mobile / Camera Scanner" : "📁 Photo Upload";
    String visitorDisplay = (detection != null && detection.getVisitorName() != null)
            ? detection.getVisitorName() : (currentUser != null ? currentUser.getName() : "Guest Visitor");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Diagnosis Result - <%= prediction.getDisease() %></title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <style>
        @media print {
            .navbar, .footer, .no-print { display: none !important; }
            .main-wrapper { padding: 0 !important; }
            .card, .result-header, .advisory-card { box-shadow: none !important; border: 1px solid #ccc !important; }
        }
    </style>
</head>
<body>

    <jsp:include page="/views/common/navbar.jsp" />

    <main class="main-wrapper">
        <div class="container">
            <!-- Header Breadcrumb & Actions -->
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 25px; flex-wrap: wrap; gap: 15px;" class="no-print">
                <a href="<%= request.getContextPath() %>/detect" style="font-weight: 600; display: inline-flex; align-items: center; gap: 6px;">
                    &larr; Scan Another Leaf
                </a>
                <div style="display: flex; gap: 10px;">
                    <button onclick="window.print()" class="btn btn-outline" style="padding: 8px 16px; font-size: 0.9rem; border-radius: var(--radius-sm); cursor: pointer;">
                        🖨️ Print / Save PDF
                    </button>
                    <% if (currentUser != null) { %>
                        <a href="<%= request.getContextPath() %>/history" class="btn btn-primary" style="padding: 8px 16px; font-size: 0.9rem; border-radius: var(--radius-sm);">
                            📜 View In History
                        </a>
                    <% } else { %>
                        <a href="<%= request.getContextPath() %>/register" class="btn btn-primary" style="padding: 8px 16px; font-size: 0.9rem; border-radius: var(--radius-sm);">
                            🌱 Create Account
                        </a>
                    <% } %>
                </div>
            </div>

            <!-- Prediction Result Header Card -->
            <div class="result-header">
                <div class="result-image-box">
                    <img src="<%= request.getContextPath() %>/<%= imagePath %>" alt="Analyzed Leaf Sample">
                </div>

                <div class="result-info">
                    <span class="crop-badge"><%= prediction.getCrop() %></span>
                    <span class="crop-badge" style="background: #eff6ff; color: #1d4ed8; margin-left: 6px;"><%= scanSourceLabel %></span>
                    <span class="crop-badge" style="background: #f1f5f9; color: #475569; margin-left: 6px;">👤 <%= visitorDisplay %> &bull; Saved to DB</span>
                    
                    <h1 class="disease-heading" style="<%= isHealthy ? "color: #16a34a;" : "color: #b91c1c;" %>">
                        <%= isHealthy ? "✨ " : "⚠️ " %><%= prediction.getDisease() %>
                    </h1>

                    <p style="color: var(--text-secondary); font-size: 0.95rem; margin-bottom: 15px;">
                        <%= isHealthy ? "Foliage indicates prime physiological health with no pathogen lesions detected." : "Pathological fungal or bacterial foliar disease detected by CNN vision model." %>
                    </p>

                    <div class="confidence-box">
                        <div class="confidence-label">
                            <span>Prediction Confidence:</span>
                            <span style="font-weight: 800; color: var(--primary-dark);"><%= prediction.getFormattedConfidence() %>%</span>
                        </div>
                        <div class="progress-bar-bg">
                            <div class="progress-bar-fill" style="width: <%= conf %>%; <%= conf < 75 ? "background: #f59e0b;" : "" %>"></div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Agronomic Advisory Detail Cards -->
            <div style="margin-bottom: 20px;">
                <h2 style="font-size: 1.5rem; font-weight: 800; color: var(--text-primary); margin-bottom: 6px;">
                    Agronomic Disease Profile & Management Advice
                </h2>
                <p style="color: var(--text-secondary); font-size: 0.95rem;">
                    Validated agricultural practices recommended for <%= prediction.getCrop() %>
                </p>
            </div>

            <!-- Symptoms Section -->
            <div class="advisory-card" style="border-left: 5px solid #f59e0b;">
                <div class="advisory-header" style="color: #b45309;">
                    <span>🔍</span>
                    <span>Recognized Symptoms</span>
                </div>
                <div class="advisory-text">
                    <%= diseaseInfo.getSymptoms() %>
                </div>
            </div>

            <!-- Prevention Section -->
            <div class="advisory-card" style="border-left: 5px solid var(--primary-color);">
                <div class="advisory-header" style="color: var(--primary-dark);">
                    <span>🛡️</span>
                    <span>Cultural & Biological Prevention</span>
                </div>
                <div class="advisory-text">
                    <%= diseaseInfo.getPrevention() %>
                </div>
            </div>

            <!-- Management Section -->
            <div class="advisory-card" style="border-left: 5px solid #2563eb;">
                <div class="advisory-header" style="color: #1d4ed8;">
                    <span>💊</span>
                    <span>Chemical & Agronomic Management</span>
                </div>
                <div class="advisory-text">
                    <%= diseaseInfo.getManagement() %>
                </div>
            </div>

            <!-- Bottom Disclaimer -->
            <div style="background: #f1f5f9; padding: 16px; border-radius: var(--radius-sm); font-size: 0.85rem; color: var(--text-secondary); text-align: center; margin-top: 30px;">
                <strong>Disclaimer:</strong> This diagnosis is generated by an Artificial Intelligence Convolutional Neural Network (CNN) 
                trained on agricultural benchmark datasets. Always cross-verify with your local certified agricultural extension office before deploying chemical treatments.
            </div>

        </div>
    </main>

    <script>
        window.AGRI_CHAT_CONTEXT = {
            crop: "<%= prediction.getCrop().replace("\"", "\\\"") %>",
            disease: "<%= prediction.getDisease().replace("\"", "\\\"") %>"
        };
    </script>
    <jsp:include page="/views/common/footer.jsp" />

</body>
</html>
