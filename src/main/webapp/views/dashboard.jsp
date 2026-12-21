<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.plantdisease.model.User" %>
<%@ page import="com.plantdisease.model.DetectionHistory" %>
<%@ page import="java.util.List" %>
<%
    User user = (User) session.getAttribute("currentUser");
    if (user == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    Integer totalUserScans = (Integer) request.getAttribute("totalUserScans");
    Integer totalSupportedDiseases = (Integer) request.getAttribute("totalSupportedDiseases");
    List<String> supportedCrops = (List<String>) request.getAttribute("supportedCrops");
    List<DetectionHistory> recentScans = (List<DetectionHistory>) request.getAttribute("recentScans");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard - Plant Disease Detection System</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>

    <jsp:include page="/views/common/navbar.jsp" />

    <main class="main-wrapper">
        <div class="container">
            <!-- Welcome Header -->
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 30px; flex-wrap: wrap; gap: 15px;">
                <div>
                    <h1 style="font-size: 1.8rem; font-weight: 800; color: var(--text-primary);">
                        Welcome back, <%= user.getName() %>! 👋
                    </h1>
                    <p style="color: var(--text-secondary); font-size: 0.95rem;">
                        Farm Portal &bull; <%= user.getEmail() %> <%= user.getAddress() != null && !user.getAddress().isEmpty() ? " &bull; " + user.getAddress() : "" %>
                    </p>
                </div>
                <div style="display: flex; gap: 12px;">
                    <a href="<%= request.getContextPath() %>/detect" class="btn btn-primary" style="padding: 10px 20px; font-weight: 600; border-radius: var(--radius-sm); display: inline-flex; align-items: center; gap: 8px;">
                        <span>📷</span> Scan Leaf Now
                    </a>
                </div>
            </div>

            <!-- Stats Overview -->
            <div class="grid-3" style="margin-bottom: 35px;">
                <div class="stat-card">
                    <div class="stat-icon">🔬</div>
                    <div>
                        <div class="stat-value"><%= totalUserScans != null ? totalUserScans : 0 %></div>
                        <div class="stat-label">Total Foliar Scans Done</div>
                    </div>
                </div>

                <div class="stat-card" style="border-left-color: #3b82f6;">
                    <div class="stat-icon" style="background: #eff6ff; color: #1d4ed8;">🌱</div>
                    <div>
                        <div class="stat-value"><%= supportedCrops != null ? supportedCrops.size() : 8 %></div>
                        <div class="stat-label">Supported Crop Types</div>
                    </div>
                </div>

                <div class="stat-card" style="border-left-color: #f59e0b;">
                    <div class="stat-icon" style="background: #fef3c7; color: #b45309;">📚</div>
                    <div>
                        <div class="stat-value"><%= totalSupportedDiseases != null ? totalSupportedDiseases : 24 %></div>
                        <div class="stat-label">Diseases in Advisory KB</div>
                    </div>
                </div>
            </div>

            <!-- Quick Action Cards -->
            <div class="grid-3" style="margin-bottom: 40px;">
                <div class="card">
                    <div style="font-size: 2rem; margin-bottom: 10px;">📸</div>
                    <h3 class="card-title">Upload Leaf Image</h3>
                    <p class="card-desc">Submit high-resolution photos of infected leaves for instant CNN neural network disease classification.</p>
                    <a href="<%= request.getContextPath() %>/detect" class="btn btn-outline" style="display: inline-block; padding: 8px 16px; font-size: 0.9rem;">
                        Analyze Leaf &rarr;
                    </a>
                </div>

                <div class="card">
                    <div style="font-size: 2rem; margin-bottom: 10px;">📋</div>
                    <h3 class="card-title">Detection History</h3>
                    <p class="card-desc">Review your past disease inspections, diagnoses, confidence scores, and leaf snapshot archives.</p>
                    <a href="<%= request.getContextPath() %>/history" class="btn btn-outline" style="display: inline-block; padding: 8px 16px; font-size: 0.9rem;">
                        View Full History &rarr;
                    </a>
                </div>

                <div class="card">
                    <div style="font-size: 2rem; margin-bottom: 10px;">🌿</div>
                    <h3 class="card-title">Disease Information Library</h3>
                    <p class="card-desc">Search our agronomic database to learn symptoms, cultural prevention, and certified fungicides for each pathology.</p>
                    <a href="<%= request.getContextPath() %>/diseases" class="btn btn-outline" style="display: inline-block; padding: 8px 16px; font-size: 0.9rem;">
                        Browse Library &rarr;
                    </a>
                </div>
            </div>

            <!-- Recent Scans Table -->
            <div class="card" style="padding: 24px;">
                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px;">
                    <h3 style="font-size: 1.25rem; font-weight: 700; color: var(--text-primary);">
                        Recent Foliar Diagnoses
                    </h3>
                    <a href="<%= request.getContextPath() %>/history" style="font-size: 0.9rem; font-weight: 600;">View All &rarr;</a>
                </div>

                <% if (recentScans != null && !recentScans.isEmpty()) { %>
                    <div class="table-responsive">
                        <table class="data-table">
                            <thead>
                                <tr>
                                    <th>Sample</th>
                                    <th>Crop</th>
                                    <th>Predicted Pathology</th>
                                    <th>Confidence</th>
                                    <th>Scan Date</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (DetectionHistory item : recentScans) { %>
                                    <tr>
                                        <td>
                                            <img src="<%= request.getContextPath() %>/<%= item.getImagePath() %>" 
                                                 alt="Leaf Image" class="table-img" 
                                                 onerror="this.src='<%= request.getContextPath() %>/images/leaf-placeholder.png';">
                                        </td>
                                        <td><strong><%= item.getCropName() %></strong></td>
                                        <td>
                                            <% if (item.getDiseaseName().toLowerCase().contains("healthy")) { %>
                                                <span style="color: #16a34a; font-weight: 600;">✨ <%= item.getDiseaseName() %></span>
                                            <% } else { %>
                                                <span style="color: #dc2626; font-weight: 600;">⚠️ <%= item.getDiseaseName() %></span>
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
                                    </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                <% } else { %>
                    <div style="text-align: center; padding: 40px; color: var(--text-secondary);">
                        <p style="font-size: 1.1rem; margin-bottom: 12px;">No disease scans performed yet.</p>
                        <a href="<%= request.getContextPath() %>/detect" class="btn btn-primary" style="padding: 8px 18px; font-size: 0.9rem;">
                            Upload Your First Leaf Image
                        </a>
                    </div>
                <% } %>
            </div>

            <!-- Disease Medicine Suggestion Bar (Admin-Only) & Website Reviews -->
            <jsp:include page="/views/common/community-feedback.jsp">
                <jsp:param name="returnTo" value="/dashboard" />
            </jsp:include>

        </div>
    </main>

    <jsp:include page="/views/common/footer.jsp" />

</body>
</html>
