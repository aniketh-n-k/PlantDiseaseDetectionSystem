<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.plantdisease.model.User" %>
<%@ page import="com.plantdisease.model.AuthLog" %>
<%@ page import="com.plantdisease.model.ChatLog" %>
<%@ page import="com.plantdisease.model.VisitLog" %>
<%@ page import="com.plantdisease.model.DiseaseInfo" %>
<%@ page import="com.plantdisease.model.DetectionHistory" %>
<%@ page import="com.plantdisease.model.MedicineSuggestion" %>
<%@ page import="com.plantdisease.model.SiteReview" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Locale" %>
<%!
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
%>
<%
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null || !currentUser.isAdmin()) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }

    Integer totalUsers = (Integer) request.getAttribute("totalUsers");
    Integer totalDetections = (Integer) request.getAttribute("totalDetections");
    Integer totalDiseases = (Integer) request.getAttribute("totalDiseases");

    List<User> userList = (List<User>) request.getAttribute("userList");
    List<DetectionHistory> allDetections = (List<DetectionHistory>) request.getAttribute("allDetections");
    List<DiseaseInfo> allDiseases = (List<DiseaseInfo>) request.getAttribute("allDiseases");
    List<AuthLog> recentAuthLogs = (List<AuthLog>) request.getAttribute("recentAuthLogs");
    List<ChatLog> recentChatLogs = (List<ChatLog>) request.getAttribute("recentChatLogs");
    List<VisitLog> recentVisits = (List<VisitLog>) request.getAttribute("recentVisits");
    List<MedicineSuggestion> medicineSuggestions = (List<MedicineSuggestion>) request.getAttribute("medicineSuggestions");
    List<SiteReview> siteReviews = (List<SiteReview>) request.getAttribute("siteReviews");
    Double averageReviewRating = (Double) request.getAttribute("averageReviewRating");
    Integer totalReviewsCount = (Integer) request.getAttribute("totalReviewsCount");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Administrator Dashboard - Plant Disease Detection</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>

    <jsp:include page="/views/common/navbar.jsp" />

    <main class="main-wrapper">
        <div class="container">
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 25px; flex-wrap: wrap; gap: 15px;">
                <div>
                    <h1 style="font-size: 1.8rem; font-weight: 800; color: var(--text-primary);">
                        ⚙️ System Administration Console
                    </h1>
                    <p style="color: var(--text-secondary); font-size: 0.95rem;">
                        Manage agronomic disease database, review registered farmers, and inspect AI detections
                    </p>
                </div>
                <a href="<%= request.getContextPath() %>/admin/disease?action=add" class="btn btn-primary" style="padding: 10px 18px; font-weight: 600; border-radius: var(--radius-sm);">
                    + Add New Disease Entry
                </a>
            </div>

            <!-- Notifications -->
            <% if ("true".equals(request.getParameter("saved"))) { %>
                <div class="alert alert-success">
                    <span>✅</span>
                    <span>Disease information entry successfully saved into MySQL!</span>
                </div>
            <% } %>

            <% if ("true".equals(request.getParameter("deleted"))) { %>
                <div class="alert alert-info">
                    <span>🗑️</span>
                    <span>Disease information entry was deleted successfully.</span>
                </div>
            <% } %>

            <% if ("true".equals(request.getParameter("suggested"))) { %>
                <div class="alert alert-success">
                    <span>💡</span>
                    <span>Admin suggestion saved to database for this farmer query!</span>
                </div>
            <% } %>

            <% if ("true".equals(request.getParameter("suggestionError"))) { %>
                <div class="alert alert-danger">
                    <span>⚠️</span>
                    <span>Could not save suggestion. Please enter a non-empty suggestion.</span>
                </div>
            <% } %>

            <% if ("true".equals(request.getParameter("roleUpdated"))) { %>
                <div class="alert alert-success">
                    <span>✅</span>
                    <span>User role updated successfully!</span>
                </div>
            <% } %>

            <% if ("self".equals(request.getParameter("roleError"))) { %>
                <div class="alert alert-danger">
                    <span>⚠️</span>
                    <span>You cannot remove your own Admin role while signed in.</span>
                </div>
            <% } %>

            <% if ("true".equals(request.getParameter("medReviewed"))) { %>
                <div class="alert alert-success">
                    <span>💊</span>
                    <span>Medicine suggestion review saved!</span>
                </div>
            <% } %>

            <% if ("true".equals(request.getParameter("reviewDeleted"))) { %>
                <div class="alert alert-info">
                    <span>🗑️</span>
                    <span>Website review deleted.</span>
                </div>
            <% } %>

            <!-- Admin Stats -->
            <div class="grid-4" style="margin-bottom: 35px;">
                <div class="stat-card" style="border-left-color: #2563eb;">
                    <div class="stat-icon" style="background: #dbeafe; color: #1d4ed8;">👥</div>
                    <div>
                        <div class="stat-value"><%= totalUsers != null ? totalUsers : 0 %></div>
                        <div class="stat-label">Total Registered Users</div>
                    </div>
                </div>

                <div class="stat-card" style="border-left-color: #10b981;">
                    <div class="stat-icon" style="background: #d1fae5; color: #047857;">🔬</div>
                    <div>
                        <div class="stat-value"><%= totalDetections != null ? totalDetections : 0 %></div>
                        <div class="stat-label">Total Foliar Scans</div>
                    </div>
                </div>

                <div class="stat-card" style="border-left-color: #f59e0b;">
                    <div class="stat-icon" style="background: #fef3c7; color: #b45309;">📖</div>
                    <div>
                        <div class="stat-value"><%= totalDiseases != null ? totalDiseases : 0 %></div>
                        <div class="stat-label">Advisory Diseases</div>
                    </div>
                </div>

                <div class="stat-card" style="border-left-color: #8b5cf6;">
                    <div class="stat-icon" style="background: #ede9fe; color: #6d28d9;">💬</div>
                    <div>
                        <div class="stat-value"><%= recentChatLogs != null ? recentChatLogs.size() : 0 %></div>
                        <div class="stat-label">Farmer Queries (Admin-Only)</div>
                    </div>
                </div>
            </div>

            <!-- SECTION 1: Disease Advisory Knowledge Base Table -->
            <div class="card" style="margin-bottom: 35px; padding: 24px;">
                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 18px; flex-wrap: wrap; gap: 10px;">
                    <div>
                        <h2 style="font-size: 1.3rem; font-weight: 800; color: var(--text-primary);">
                            🌿 Plant Disease Knowledge Base
                        </h2>
                        <p style="font-size: 0.85rem; color: var(--text-secondary);">
                            Advisory data delivered to farmers upon CNN prediction matches
                        </p>
                    </div>
                    <a href="<%= request.getContextPath() %>/admin/disease?action=add" class="btn btn-primary" style="padding: 6px 14px; font-size: 0.85rem;">
                        + New Disease
                    </a>
                </div>

                <div class="table-responsive">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Crop</th>
                                <th>Disease Name</th>
                                <th>Symptoms Preview</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (allDiseases != null) { 
                                for (DiseaseInfo d : allDiseases) { 
                                    String symp = d.getSymptoms();
                                    if (symp != null && symp.length() > 70) {
                                        symp = symp.substring(0, 70) + "...";
                                    }
                            %>
                                <tr>
                                    <td>#<%= d.getDiseaseId() %></td>
                                    <td><span class="crop-badge"><%= d.getCropName() %></span></td>
                                    <td><strong><%= d.getDiseaseName() %></strong></td>
                                    <td style="font-size: 0.85rem; color: var(--text-secondary);"><%= symp %></td>
                                    <td>
                                        <div style="display: flex; gap: 6px;">
                                            <a href="<%= request.getContextPath() %>/admin/disease?action=edit&id=<%= d.getDiseaseId() %>" 
                                               class="btn btn-outline" style="padding: 4px 8px; font-size: 0.8rem;">
                                                Edit
                                            </a>
                                            <a href="<%= request.getContextPath() %>/admin/disease?action=delete&id=<%= d.getDiseaseId() %>" 
                                               class="btn btn-danger" style="padding: 4px 8px; font-size: 0.8rem;"
                                               onclick="return confirm('Are you sure you want to delete this disease entry?');">
                                                Delete
                                            </a>
                                        </div>
                                    </td>
                                </tr>
                            <%  } 
                            } %>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- SECTION 2: Registered Users Table (All Admins & Farmers) -->
            <div class="card" id="all-users" style="margin-bottom: 35px; padding: 24px;">
                <h2 style="font-size: 1.3rem; font-weight: 800; color: var(--text-primary); margin-bottom: 18px;">
                    👥 All Registered Users (Admins &amp; Farmers)
                </h2>
                <div class="table-responsive">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>User ID</th>
                                <th>Name</th>
                                <th>Email</th>
                                <th>Phone</th>
                                <th>Location</th>
                                <th>Role</th>
                                <th>Registered On</th>
                                <th>Access Level</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (userList != null && !userList.isEmpty()) { 
                                for (User u : userList) { %>
                                <tr>
                                    <td>#<%= u.getUserId() %></td>
                                    <td><strong><%= esc(u.getName()) %></strong></td>
                                    <td><%= esc(u.getEmail()) %></td>
                                    <td><%= u.getPhone() != null && !u.getPhone().isEmpty() ? esc(u.getPhone()) : "-" %></td>
                                    <td><%= u.getAddress() != null && !u.getAddress().isEmpty() ? esc(u.getAddress()) : "-" %></td>
                                    <td>
                                        <% if (u.isAdmin()) { %>
                                            <span class="badge-role badge-admin">ADMIN</span>
                                        <% } else { %>
                                            <span class="badge-role">FARMER</span>
                                        <% } %>
                                    </td>
                                    <td style="font-size: 0.85rem; color: var(--text-secondary);"><%= u.getCreatedAt() %></td>
                                    <td>
                                        <% if (u.isAdmin()) { %>
                                            <span style="font-size: 0.8rem; font-weight: 700; color: #92400e;">🛡️ Primary Admin</span>
                                        <% } else { %>
                                            <span style="font-size: 0.8rem; color: var(--text-secondary);">🌾 Farmer / User</span>
                                        <% } %>
                                    </td>
                                </tr>
                            <%  } 
                            } else { %>
                                <tr><td colspan="8" style="text-align: center; color: var(--text-secondary);">No users registered yet.</td></tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- SECTION 3: Global Disease Detections (Registered Users & Guest Visitors) -->
            <div class="card" style="margin-bottom: 35px; padding: 24px;">
                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 18px; flex-wrap: wrap; gap: 10px;">
                    <h2 style="font-size: 1.3rem; font-weight: 800; color: var(--text-primary);">
                        🔬 Recent Disease Checks (Farmers &amp; Website Visitors)
                    </h2>
                    <a href="<%= request.getContextPath() %>/history" class="btn btn-outline" style="padding: 6px 14px; font-size: 0.85rem;">
                        View All Scans &rarr;
                    </a>
                </div>
                <div class="table-responsive">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Visitor / User</th>
                                <th>Source</th>
                                <th>Crop</th>
                                <th>Detected Disease</th>
                                <th>Confidence</th>
                                <th>Checked At</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (allDetections != null && !allDetections.isEmpty()) {
                                int shown = 0;
                                for (DetectionHistory det : allDetections) {
                                    if (shown++ >= 15) break;
                                    String who = det.getUserName() != null ? det.getUserName()
                                            : (det.getVisitorName() != null && !det.getVisitorName().isEmpty() ? det.getVisitorName() : "Guest Visitor");
                            %>
                                <tr>
                                    <td>#<%= det.getDetectionId() %></td>
                                    <td>
                                        <strong><%= who %></strong>
                                        <% if (det.getUserId() == 0) { %>
                                            <span class="badge-role" style="background: #fef3c7; color: #92400e;">Guest</span>
                                        <% } %>
                                    </td>
                                    <td style="font-size: 0.85rem;">
                                        <%= "MOBILE_SCANNER".equals(det.getScanSource()) ? "📱 Mobile Scanner" : "📁 File Upload" %>
                                    </td>
                                    <td><%= det.getCropName() %></td>
                                    <td><%= det.getDiseaseName() %></td>
                                    <td><%= det.getFormattedConfidence() %>%</td>
                                    <td style="font-size: 0.85rem; color: var(--text-secondary);"><%= det.getDetectedAt() %></td>
                                </tr>
                            <%  }
                            } else { %>
                                <tr><td colspan="7" style="text-align: center; color: var(--text-secondary);">No scans recorded yet.</td></tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- SECTION 4: User Login / Logout / Registration Activity Logs -->
            <div class="card" style="margin-bottom: 35px; padding: 24px;">
                <h2 style="font-size: 1.3rem; font-weight: 800; color: var(--text-primary); margin-bottom: 18px;">
                    🔐 User Login &amp; Logout Activity Logs
                </h2>
                <div class="table-responsive">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>Log ID</th>
                                <th>Event</th>
                                <th>User</th>
                                <th>Email</th>
                                <th>Role</th>
                                <th>IP Address</th>
                                <th>Timestamp</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (recentAuthLogs != null && !recentAuthLogs.isEmpty()) {
                                for (AuthLog al : recentAuthLogs) {
                                    String ev = al.getEventType();
                                    String evStyle = "LOGIN".equals(ev) ? "background:#dcfce7;color:#166534;"
                                            : ("LOGOUT".equals(ev) ? "background:#fee2e2;color:#991b1b;" : "background:#dbeafe;color:#1d4ed8;");
                            %>
                                <tr>
                                    <td>#<%= al.getLogId() %></td>
                                    <td><span class="badge-role" style="<%= evStyle %>"><%= ev %></span></td>
                                    <td><strong><%= al.getUserName() %></strong></td>
                                    <td><%= al.getEmail() %></td>
                                    <td><%= al.getRole() %></td>
                                    <td style="font-size: 0.85rem; color: var(--text-secondary);"><%= al.getIpAddress() %></td>
                                    <td style="font-size: 0.85rem; color: var(--text-secondary);"><%= al.getEventTime() %></td>
                                </tr>
                            <%  }
                            } else { %>
                                <tr><td colspan="7" style="text-align: center; color: var(--text-secondary);">No login/logout events recorded yet.</td></tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- SECTION 5: Admin-Only Farmer Queries & Admin Suggestions -->
            <div class="card" id="farmer-queries" style="margin-bottom: 35px; padding: 24px; border-top: 4px solid #7c3aed;">
                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 18px; flex-wrap: wrap; gap: 10px;">
                    <div>
                        <h2 style="font-size: 1.3rem; font-weight: 800; color: var(--text-primary);">
                            💬 Farmer &amp; Visitor Queries &mdash; Admin Suggestions (Admin-Only)
                        </h2>
                        <p style="font-size: 0.85rem; color: var(--text-secondary);">
                            All questions asked by farmers &amp; visitors are visible only to Administrators. Review each query and save your expert suggestion below.
                        </p>
                    </div>
                    <span class="badge-role" style="background: #ede9fe; color: #6d28d9;">🔒 Admin Private View</span>
                </div>

                <div class="table-responsive">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Farmer / Visitor</th>
                                <th>Query Asked</th>
                                <th>AI Response Preview</th>
                                <th>Status &amp; Time</th>
                                <th style="min-width: 280px;">Admin Suggestion</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (recentChatLogs != null && !recentChatLogs.isEmpty()) {
                                for (ChatLog cl : recentChatLogs) {
                                    String botPrev = cl.getBotReply();
                                    if (botPrev != null && botPrev.length() > 110) {
                                        botPrev = botPrev.substring(0, 110) + "...";
                                    }
                                    boolean isSuggested = "SUGGESTED".equalsIgnoreCase(cl.getStatus());
                            %>
                                <tr>
                                    <td>#<%= cl.getChatId() %></td>
                                    <td>
                                        <strong><%= esc(cl.getVisitorLabel()) %></strong>
                                        <% if (cl.getUserEmail() != null && !cl.getUserEmail().isEmpty()) { %>
                                            <div style="font-size: 0.78rem; color: var(--text-secondary);"><%= esc(cl.getUserEmail()) %></div>
                                        <% } %>
                                    </td>
                                    <td style="max-width: 220px; font-weight: 600;"><%= esc(cl.getUserMessage()) %></td>
                                    <td style="max-width: 240px; font-size: 0.84rem; color: var(--text-secondary);"><%= esc(botPrev) %></td>
                                    <td style="font-size: 0.8rem; color: var(--text-secondary);">
                                        <span class="badge-role" style="<%= isSuggested ? "background:#dcfce7;color:#166534;" : "background:#fef3c7;color:#92400e;" %>">
                                            <%= isSuggested ? "SUGGESTED" : "OPEN" %>
                                        </span>
                                        <div style="margin-top: 6px;"><%= cl.getCreatedAt() %></div>
                                    </td>
                                    <td>
                                        <form action="<%= request.getContextPath() %>/admin/query-suggestion" method="post" style="display: flex; flex-direction: column; gap: 6px;">
                                            <input type="hidden" name="chatId" value="<%= cl.getChatId() %>">
                                            <textarea name="adminSuggestion" class="form-control" rows="2" style="min-height: 54px; font-size: 0.84rem;"
                                                      placeholder="Write agronomist suggestion for this farmer query..." required><%= esc(cl.getAdminSuggestion()) %></textarea>
                                            <div style="display: flex; justify-content: space-between; align-items: center; gap: 8px;">
                                                <button type="submit" class="btn btn-primary" style="padding: 5px 12px; font-size: 0.8rem; border: none; border-radius: var(--radius-sm); cursor: pointer;">
                                                    <%= isSuggested ? "Update Suggestion" : "Save Suggestion" %>
                                                </button>
                                                <% if (cl.getSuggestedAt() != null) { %>
                                                    <span style="font-size: 0.72rem; color: var(--text-secondary);">
                                                        By <%= esc(cl.getSuggestionBy()) %>
                                                    </span>
                                                <% } %>
                                            </div>
                                        </form>
                                    </td>
                                </tr>
                            <%  }
                            } else { %>
                                <tr><td colspan="6" style="text-align: center; color: var(--text-secondary);">No farmer queries recorded yet.</td></tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- SECTION 6: Who Viewed & Checked Crops / Disease Guide -->
            <div class="card" style="margin-bottom: 35px; padding: 24px;">
                <h2 style="font-size: 1.3rem; font-weight: 800; color: var(--text-primary); margin-bottom: 8px;">
                    👀 Who Viewed &amp; Checked Diseases / Guides
                </h2>
                <p style="font-size: 0.85rem; color: var(--text-secondary); margin-bottom: 18px;">
                    Tracks every farmer or visitor who checked the Disease Guide or scanned a crop leaf.
                </p>
                <div class="table-responsive">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>Visit ID</th>
                                <th>Visitor / Farmer</th>
                                <th>Email</th>
                                <th>Action</th>
                                <th>Crop / Disease Checked</th>
                                <th>IP Address</th>
                                <th>Checked At</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (recentVisits != null && !recentVisits.isEmpty()) {
                                for (VisitLog vl : recentVisits) {
                                    String pn = vl.getPageName();
                                    boolean isScan = "LEAF_SCAN_CHECK".equals(pn);
                                    boolean isScanPage = "SCAN_PAGE_OPENED".equals(pn);
                                    String pBadge = isScan ? "background:#dbeafe;color:#1d4ed8;"
                                            : (isScanPage ? "background:#fef3c7;color:#92400e;" : "background:#dcfce7;color:#166534;");
                                    String pLabel = isScan ? "Leaf Scan Check"
                                            : (isScanPage ? "Opened Leaf Scanner" : "Viewed Disease Guide");
                            %>
                                <tr>
                                    <td>#<%= vl.getVisitId() %></td>
                                    <td><strong><%= esc(vl.getVisitorName()) %></strong></td>
                                    <td style="font-size: 0.85rem;"><%= esc(vl.getVisitorEmail()) %></td>
                                    <td>
                                        <span class="badge-role" style="<%= pBadge %>">
                                            <%= pLabel %>
                                        </span>
                                    </td>
                                    <td><strong><%= esc(vl.getViewedTopic()) %></strong></td>
                                    <td style="font-size: 0.85rem; color: var(--text-secondary);"><%= esc(vl.getIpAddress()) %></td>
                                    <td style="font-size: 0.85rem; color: var(--text-secondary);"><%= vl.getViewedAt() %></td>
                                </tr>
                            <%  }
                            } else { %>
                                <tr><td colspan="7" style="text-align: center; color: var(--text-secondary);">No page/disease checks logged yet.</td></tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- SECTION 7: Farmer Disease Medicine Suggestions (Admin-Only Inbox + Suggestion Bar) -->
            <div class="card" id="medicine-suggestions" style="margin-bottom: 35px; padding: 24px; border-top: 4px solid #0f766e;">
                <div style="display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 10px; margin-bottom: 14px;">
                    <div>
                        <h2 style="font-size: 1.3rem; font-weight: 800; color: var(--text-primary);">
                            💊 Farmer Medicine Suggestions (Admin-Only View)
                        </h2>
                        <p style="font-size: 0.85rem; color: var(--text-secondary);">
                            Disease-related medicine suggestions &amp; field opinions submitted via the Suggestion Bar. Only Admin can view all submissions.
                        </p>
                    </div>
                    <span class="badge-role" style="background: #0f172a; color: #f8fafc;">
                        <%= medicineSuggestions != null ? medicineSuggestions.size() : 0 %> Submissions
                    </span>
                </div>

                <div class="table-responsive" style="margin-bottom: 22px;">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Submitted By</th>
                                <th>Crop / Disease</th>
                                <th>Suggested Medicine</th>
                                <th>User Opinion</th>
                                <th>Status &amp; Time</th>
                                <th style="min-width: 240px;">Admin Note / Status</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (medicineSuggestions != null && !medicineSuggestions.isEmpty()) {
                                for (MedicineSuggestion ms : medicineSuggestions) {
                                    boolean isRev = "REVIEWED".equalsIgnoreCase(ms.getStatus());
                            %>
                                <tr>
                                    <td>#<%= ms.getSuggestionId() %></td>
                                    <td>
                                        <strong><%= esc(ms.getSubmitterName()) %></strong>
                                        <% if (ms.getSubmitterEmail() != null && !ms.getSubmitterEmail().isEmpty()) { %>
                                            <div style="font-size: 0.78rem; color: var(--text-secondary);"><%= esc(ms.getSubmitterEmail()) %></div>
                                        <% } else { %>
                                            <div style="font-size: 0.78rem; color: var(--text-secondary);">Website Visitor</div>
                                        <% } %>
                                    </td>
                                    <td><strong><%= esc(ms.getDiseaseName()) %></strong></td>
                                    <td style="color: #0f766e; font-weight: 700;"><%= esc(ms.getMedicineName()) %></td>
                                    <td style="max-width: 260px; font-size: 0.88rem;"><%= esc(ms.getOpinionText()) %></td>
                                    <td style="font-size: 0.8rem; color: var(--text-secondary);">
                                        <span class="badge-role" style="<%= isRev ? "background:#dcfce7;color:#166534;" : "background:#ccfbf1;color:#0f766e;" %>">
                                            <%= esc(ms.getStatus()) %>
                                        </span>
                                        <div style="margin-top: 6px;"><%= ms.getCreatedAt() %></div>
                                    </td>
                                    <td>
                                        <form action="<%= request.getContextPath() %>/medicine-suggestion" method="post" style="display: flex; flex-direction: column; gap: 6px;">
                                            <input type="hidden" name="action" value="review">
                                            <input type="hidden" name="suggestionId" value="<%= ms.getSuggestionId() %>">
                                            <input type="hidden" name="status" value="REVIEWED">
                                            <input type="text" name="adminNote" class="form-control" style="padding: 6px 10px; font-size: 0.82rem;"
                                                   value="<%= esc(ms.getAdminNote()) %>" placeholder="Add verification note...">
                                            <button type="submit" class="btn btn-primary" style="padding: 5px 10px; font-size: 0.78rem; border: none; border-radius: var(--radius-sm); cursor: pointer;">
                                                <%= isRev ? "Update Note" : "Mark Reviewed" %>
                                            </button>
                                        </form>
                                    </td>
                                </tr>
                            <%  }
                            } else { %>
                                <tr><td colspan="7" style="text-align: center; color: var(--text-secondary);">No medicine suggestions submitted yet.</td></tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- SECTION 8: Website Reviews & Suggestion Bar View for Admin -->
            <jsp:include page="/views/common/community-feedback.jsp">
                <jsp:param name="returnTo" value="/admin" />
            </jsp:include>

            <div class="card" style="margin-bottom: 35px; padding: 24px;">
                <div style="display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 10px; margin-bottom: 16px;">
                    <div>
                        <h2 style="font-size: 1.3rem; font-weight: 800; color: var(--text-primary);">
                            ⭐ Website Reviews Moderation (All Feedback)
                        </h2>
                        <p style="font-size: 0.85rem; color: var(--text-secondary);">
                            Average Rating: <strong><%= (totalReviewsCount != null && totalReviewsCount > 0 && averageReviewRating != null) ? String.format(Locale.US, "%.1f", averageReviewRating) : "New" %> / 5.0</strong>
                            from <strong><%= totalReviewsCount != null ? totalReviewsCount : 0 %></strong> user reviews.
                        </p>
                    </div>
                </div>
                <div class="table-responsive">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Reviewer</th>
                                <th>Rating</th>
                                <th>Feedback / Review</th>
                                <th>Posted At</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (siteReviews != null && !siteReviews.isEmpty()) {
                                for (SiteReview sr : siteReviews) { %>
                                <tr>
                                    <td>#<%= sr.getReviewId() %></td>
                                    <td>
                                        <strong><%= esc(sr.getReviewerName()) %></strong>
                                        <% if (sr.getReviewerEmail() != null && !sr.getReviewerEmail().isEmpty()) { %>
                                            <div style="font-size: 0.78rem; color: var(--text-secondary);"><%= esc(sr.getReviewerEmail()) %></div>
                                        <% } %>
                                    </td>
                                    <td style="color: #d97706; font-weight: 700;"><%= sr.getRating() %> / 5 ★</td>
                                    <td style="max-width: 360px; font-size: 0.9rem;"><%= esc(sr.getReviewText()) %></td>
                                    <td style="font-size: 0.84rem; color: var(--text-secondary);"><%= sr.getCreatedAt() %></td>
                                    <td>
                                        <form action="<%= request.getContextPath() %>/review" method="post"
                                              onsubmit="return confirm('Delete this review?');">
                                            <input type="hidden" name="action" value="delete">
                                            <input type="hidden" name="reviewId" value="<%= sr.getReviewId() %>">
                                            <button type="submit" style="background: #fee2e2; color: #b91c1c; border: none; padding: 5px 10px; border-radius: 6px; font-size: 0.78rem; font-weight: 700; cursor: pointer;">
                                                Delete
                                            </button>
                                        </form>
                                    </td>
                                </tr>
                            <%  }
                            } else { %>
                                <tr><td colspan="6" style="text-align: center; color: var(--text-secondary);">No website reviews submitted yet.</td></tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>

        </div>
    </main>

    <jsp:include page="/views/common/footer.jsp" />

</body>
</html>
