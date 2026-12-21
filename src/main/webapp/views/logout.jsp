<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String userName = (String) request.getAttribute("loggedOutUserName");
    String userEmail = (String) request.getAttribute("loggedOutEmail");
    String userRole = (String) request.getAttribute("loggedOutRole");
    String sessionDuration = (String) request.getAttribute("sessionDuration");
    Integer sessionScans = (Integer) request.getAttribute("sessionScans");
    Boolean logoutRecorded = (Boolean) request.getAttribute("logoutRecorded");
    Object logoutTime = request.getAttribute("logoutTime");
    boolean hadSession = (userName != null);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Logged Out - Plant Disease Detection System</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>

    <jsp:include page="/views/common/navbar.jsp" />

    <main class="main-wrapper">
        <div class="container">
            <div class="form-box auth-card" style="max-width: 540px; text-align: center;">
                <div style="font-size: 3rem; margin-bottom: 10px;">👋</div>
                <h2 class="form-title">
                    <%= hadSession ? "You Have Safely Logged Out" : "Session Closed" %>
                </h2>
                <p class="form-subtitle" style="margin-bottom: 22px;">
                    <%= hadSession
                        ? "Thank you for using AgriAI LeafDoctor. Your session has been terminated securely."
                        : "You are currently signed out of the AgriAI portal." %>
                </p>

                <% if (hadSession) { %>
                    <div class="logout-summary-card">
                        <div class="logout-summary-row">
                            <span>User</span>
                            <strong><%= userName %> (<%= userRole %>)</strong>
                        </div>
                        <div class="logout-summary-row">
                            <span>Email</span>
                            <span><%= userEmail %></span>
                        </div>
                        <div class="logout-summary-row">
                            <span>Session Duration</span>
                            <span><%= sessionDuration != null ? sessionDuration : "-" %></span>
                        </div>
                        <div class="logout-summary-row">
                            <span>Leaf Scans This Session</span>
                            <strong><%= sessionScans != null ? sessionScans : 0 %></strong>
                        </div>
                        <% if (logoutTime != null) { %>
                            <div class="logout-summary-row">
                                <span>Logout Timestamp</span>
                                <span style="font-size: 0.85rem;"><%= logoutTime %></span>
                            </div>
                        <% } %>
                    </div>

                    <% if (Boolean.TRUE.equals(logoutRecorded)) { %>
                        <div class="alert alert-success" style="justify-content: center; margin-top: 16px;">
                            <span>✅</span>
                            <span>Logout event recorded in database activity log.</span>
                        </div>
                    <% } %>
                <% } %>

                <div style="display: flex; gap: 12px; justify-content: center; flex-wrap: wrap; margin-top: 24px;">
                    <a href="<%= request.getContextPath() %>/login" class="btn btn-primary" style="padding: 11px 22px; border-radius: var(--radius-sm); font-weight: 600;">
                        🔑 Sign In Again
                    </a>
                    <a href="<%= request.getContextPath() %>/detect" class="btn btn-outline" style="padding: 11px 20px; border-radius: var(--radius-sm); font-weight: 600;">
                        📱 Scan Leaf as Guest
                    </a>
                    <a href="<%= request.getContextPath() %>/" class="btn btn-secondary" style="padding: 11px 20px; border-radius: var(--radius-sm); font-weight: 600; color: #fff;">
                        🏠 Home
                    </a>
                </div>
            </div>
        </div>
    </main>

    <jsp:include page="/views/common/footer.jsp" />

</body>
</html>
