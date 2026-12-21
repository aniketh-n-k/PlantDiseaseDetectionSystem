<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.plantdisease.model.DetectionHistory" %>
<%@ page import="com.plantdisease.model.User" %>
<%@ page import="java.util.List" %>
<%
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    List<DetectionHistory> historyList = (List<DetectionHistory>) request.getAttribute("historyList");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Detection History - Plant Disease Detection</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>

    <jsp:include page="/views/common/navbar.jsp" />

    <main class="main-wrapper">
        <div class="container">
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 25px; flex-wrap: wrap; gap: 15px;">
                <div>
                    <h1 style="font-size: 1.8rem; font-weight: 800; color: var(--text-primary);">
                        <%= currentUser.isAdmin() ? "🌾 Global Foliar Inspection Log" : "📜 Your Foliar Scan History" %>
                    </h1>
                    <p style="color: var(--text-secondary); font-size: 0.95rem;">
                        <%= currentUser.isAdmin() ? "Reviewing all scans across registered farmers" : "Track previous leaf disease identifications and health progression" %>
                    </p>
                </div>
                <a href="<%= request.getContextPath() %>/detect" class="btn btn-primary" style="padding: 10px 18px; font-weight: 600; border-radius: var(--radius-sm);">
                    + Scan New Leaf
                </a>
            </div>

            <div class="card" style="padding: 20px;">
                <% if (historyList != null && !historyList.isEmpty()) { %>
                    <div class="table-responsive">
                        <table class="data-table">
                            <thead>
                                <tr>
                                    <th>ID</th>
                                    <th>Leaf Photo</th>
                                    <% if (currentUser.isAdmin()) { %>
                                        <th>Visitor / Farmer</th>
                                        <th>Source</th>
                                    <% } %>
                                    <th>Crop</th>
                                    <th>Identified Disease</th>
                                    <th>AI Confidence</th>
                                    <th>Inspection Date</th>
                                    <th>Action</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (DetectionHistory item : historyList) { 
                                    boolean healthy = item.getDiseaseName().toLowerCase().contains("healthy");
                                %>
                                    <tr>
                                        <td>#<%= item.getDetectionId() %></td>
                                        <td>
                                            <a href="<%= request.getContextPath() %>/<%= item.getImagePath() %>" target="_blank">
                                                <img src="<%= request.getContextPath() %>/<%= item.getImagePath() %>" 
                                                     alt="Leaf Sample" class="table-img"
                                                     title="Click to view full image">
                                            </a>
                                        </td>
                                        <% if (currentUser.isAdmin()) { %>
                                            <td>
                                                <%= item.getUserName() != null ? item.getUserName() : (item.getVisitorName() != null ? item.getVisitorName() : "Guest Visitor") %>
                                                <% if (item.getUserId() == 0) { %>
                                                    <span class="badge-role" style="background: #fef3c7; color: #92400e;">Guest</span>
                                                <% } %>
                                            </td>
                                            <td style="font-size: 0.85rem;">
                                                <%= "MOBILE_SCANNER".equals(item.getScanSource()) ? "📱 Mobile Scanner" : "📁 Upload" %>
                                            </td>
                                        <% } %>
                                        <td><strong><%= item.getCropName() %></strong></td>
                                        <td>
                                            <% if (healthy) { %>
                                                <span style="color: #16a34a; font-weight: 700;">✨ <%= item.getDiseaseName() %></span>
                                            <% } else { %>
                                                <span style="color: #dc2626; font-weight: 700;">⚠️ <%= item.getDiseaseName() %></span>
                                            <% } %>
                                        </td>
                                        <td>
                                            <span style="background: var(--primary-soft); color: var(--primary-dark); padding: 4px 10px; border-radius: 12px; font-weight: 700; font-size: 0.85rem;">
                                                <%= item.getFormattedConfidence() %>%
                                            </span>
                                        </td>
                                        <td style="color: var(--text-secondary); font-size: 0.85rem;">
                                            <%= item.getDetectedAt() %>
                                        </td>
                                        <td>
                                            <a href="<%= request.getContextPath() %>/diseases?crop=<%= java.net.URLEncoder.encode(item.getCropName(), "UTF-8") %>" 
                                               class="btn btn-outline" style="padding: 4px 10px; font-size: 0.8rem; border-radius: var(--radius-sm);">
                                                View Guide &rarr;
                                            </a>
                                        </td>
                                    </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                <% } else { %>
                    <div style="text-align: center; padding: 50px; color: var(--text-secondary);">
                        <div style="font-size: 3rem; margin-bottom: 12px;">📂</div>
                        <p style="font-size: 1.1rem; margin-bottom: 15px;">No leaf scans have been recorded yet.</p>
                        <a href="<%= request.getContextPath() %>/detect" class="btn btn-primary" style="padding: 10px 20px; font-weight: 600;">
                            Start First Scan
                        </a>
                    </div>
                <% } %>
            </div>
        </div>
    </main>

    <jsp:include page="/views/common/footer.jsp" />

</body>
</html>
