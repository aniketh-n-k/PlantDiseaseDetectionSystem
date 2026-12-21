<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.plantdisease.model.DiseaseInfo" %>
<%@ page import="java.util.List" %>
<%
    List<DiseaseInfo> diseases = (List<DiseaseInfo>) request.getAttribute("diseases");
    List<String> crops = (List<String>) request.getAttribute("crops");
    String selectedCrop = (String) request.getAttribute("selectedCrop");
    DiseaseInfo selectedDisease = (DiseaseInfo) request.getAttribute("selectedDisease");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Agronomic Disease Guide - Plant Disease Detection</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>

    <jsp:include page="/views/common/navbar.jsp" />

    <main class="main-wrapper">
        <div class="container">
            <div style="text-align: center; margin-bottom: 30px;">
                <h1 style="font-size: 2rem; font-weight: 800; color: var(--text-primary); margin-bottom: 8px;">
                    🌿 Agronomic Plant Pathology Encyclopedia
                </h1>
                <p style="color: var(--text-secondary); max-width: 700px; margin: 0 auto;">
                    Explore verified symptoms, biological preventative measures, and chemical control solutions 
                    for major agricultural crops supported by our AI model.
                </p>
            </div>

            <!-- Crop Filter Tabs -->
            <div style="display: flex; justify-content: center; gap: 10px; margin-bottom: 35px; flex-wrap: wrap;">
                <a href="<%= request.getContextPath() %>/diseases?crop=all" 
                   class="nav-btn <%= (selectedCrop == null || "all".equalsIgnoreCase(selectedCrop)) ? "btn-primary" : "btn-outline" %>">
                    All Crops
                </a>
                <% if (crops != null) { 
                    for (String c : crops) { 
                        boolean active = c.equalsIgnoreCase(selectedCrop);
                %>
                    <a href="<%= request.getContextPath() %>/diseases?crop=<%= java.net.URLEncoder.encode(c, "UTF-8") %>" 
                       class="nav-btn <%= active ? "btn-primary" : "btn-outline" %>">
                        <%= c %>
                    </a>
                <%  } 
                } %>
            </div>

            <!-- Disease Cards -->
            <div class="grid-2">
                <% if (diseases != null && !diseases.isEmpty()) { 
                    for (DiseaseInfo d : diseases) { 
                        boolean healthy = d.getDiseaseName().toLowerCase().contains("healthy");
                %>
                    <div class="card" style="border-top: 5px solid <%= healthy ? "var(--primary-color)" : "#e11d48" %>;">
                        <div style="display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 12px;">
                            <span class="crop-badge"><%= d.getCropName() %></span>
                            <span style="font-size: 0.85rem; color: var(--text-secondary);">ID #<%= d.getDiseaseId() %></span>
                        </div>

                        <h3 class="card-title" style="margin-bottom: 15px; <%= healthy ? "color: #16a34a;" : "color: #be123c;" %>">
                            <%= healthy ? "✨ " : "⚠️ " %><%= d.getDiseaseName() %>
                        </h3>

                        <div style="margin-bottom: 14px;">
                            <strong style="color: #b45309; font-size: 0.9rem; display: block; margin-bottom: 4px;">🔍 Symptoms:</strong>
                            <p style="font-size: 0.9rem; color: var(--text-primary); white-space: pre-line; line-height: 1.5;">
                                <%= d.getSymptoms() %>
                            </p>
                        </div>

                        <div style="margin-bottom: 14px;">
                            <strong style="color: var(--primary-dark); font-size: 0.9rem; display: block; margin-bottom: 4px;">🛡️ Prevention:</strong>
                            <p style="font-size: 0.9rem; color: var(--text-primary); white-space: pre-line; line-height: 1.5;">
                                <%= d.getPrevention() %>
                            </p>
                        </div>

                        <div>
                            <strong style="color: #1d4ed8; font-size: 0.9rem; display: block; margin-bottom: 4px;">💊 Management:</strong>
                            <p style="font-size: 0.9rem; color: var(--text-primary); white-space: pre-line; line-height: 1.5;">
                                <%= d.getManagement() %>
                            </p>
                        </div>
                    </div>
                <%  } 
                } else { %>
                    <div style="grid-column: 1 / -1; text-align: center; padding: 40px; color: var(--text-secondary);">
                        <p style="font-size: 1.1rem;">No disease records found for the selected filter.</p>
                    </div>
                <% } %>
            </div>

        </div>
    </main>

    <jsp:include page="/views/common/footer.jsp" />

</body>
</html>
