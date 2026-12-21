<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.plantdisease.model.DiseaseInfo" %>
<%@ page import="com.plantdisease.model.User" %>
<%
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null || !currentUser.isAdmin()) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }

    String mode = (String) request.getAttribute("mode");
    DiseaseInfo disease = (DiseaseInfo) request.getAttribute("disease");
    boolean isEdit = "edit".equalsIgnoreCase(mode) && disease != null;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= isEdit ? "Edit Disease Record" : "Add New Disease Record" %> - Admin</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>

    <jsp:include page="/views/common/navbar.jsp" />

    <main class="main-wrapper">
        <div class="container">
            <div class="form-box" style="max-width: 750px;">
                <h2 class="form-title">
                    <%= isEdit ? "✏️ Edit Disease Advisory Entry" : "➕ Add New Disease Advisory Entry" %>
                </h2>
                <p class="form-subtitle">
                    Keep the agronomic advisory library up to date with verified disease symptoms and treatments
                </p>

                <% String error = (String) request.getAttribute("error"); %>
                <% if (error != null) { %>
                    <div class="alert alert-danger">
                        <span>⚠️</span>
                        <span><%= error %></span>
                    </div>
                <% } %>

                <form action="<%= request.getContextPath() %>/admin/disease" method="post">
                    <% if (isEdit) { %>
                        <input type="hidden" name="diseaseId" value="<%= disease.getDiseaseId() %>">
                    <% } %>

                    <div class="grid-2" style="margin-bottom: 0;">
                        <div class="form-group">
                            <label class="form-label" for="cropName">Crop Name *</label>
                            <input type="text" id="cropName" name="cropName" class="form-control" 
                                   value="<%= isEdit ? disease.getCropName() : "" %>" 
                                   placeholder="e.g. Tomato, Potato, Rice, Arecanut" required autofocus>
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="diseaseName">Disease / Condition Name *</label>
                            <input type="text" id="diseaseName" name="diseaseName" class="form-control" 
                                   value="<%= isEdit ? disease.getDiseaseName() : "" %>" 
                                   placeholder="e.g. Rice Leaf Blast, Arecanut Mahali (Koleroga)" required>
                        </div>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="symptoms">Visual & Foliar Symptoms *</label>
                        <textarea id="symptoms" name="symptoms" class="form-control" rows="4" 
                                  placeholder="Describe lesions, leaf spots, color rings, chlorosis patterns..." required><%= isEdit ? disease.getSymptoms() : "" %></textarea>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="prevention">Cultural & Biological Prevention *</label>
                        <textarea id="prevention" name="prevention" class="form-control" rows="4" 
                                  placeholder="List crop rotation guidelines, spacing, sanitation, resistant varieties..." required><%= isEdit ? disease.getPrevention() : "" %></textarea>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="management">Chemical & Curative Management *</label>
                        <textarea id="management" name="management" class="form-control" rows="4" 
                                  placeholder="Specify fungicides, bactericides, bio-agents, and application doses..." required><%= isEdit ? disease.getManagement() : "" %></textarea>
                    </div>

                    <div style="display: flex; gap: 15px; margin-top: 25px;">
                        <button type="submit" class="btn btn-primary" style="flex: 1; padding: 12px; font-weight: 700; border-radius: var(--radius-sm); border: none; cursor: pointer;">
                            <%= isEdit ? "Update Disease Record" : "Save Disease Record" %>
                        </button>
                        <a href="<%= request.getContextPath() %>/admin" class="btn btn-secondary" style="padding: 12px 20px; border-radius: var(--radius-sm); font-weight: 600;">
                            Cancel
                        </a>
                    </div>
                </form>
            </div>
        </div>
    </main>

    <jsp:include page="/views/common/footer.jsp" />

</body>
</html>
