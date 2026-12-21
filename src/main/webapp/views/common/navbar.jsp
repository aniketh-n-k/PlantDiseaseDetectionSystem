<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.plantdisease.model.User" %>
<%
    User currentUser = (User) session.getAttribute("currentUser");
%>
<nav class="navbar">
    <div class="container navbar-inner">
        <a href="<%= request.getContextPath() %>/" class="brand-logo">
            <span class="brand-icon">🌱</span>
            <span>AgriAI LeafDoctor</span>
        </a>

        <button type="button" class="mobile-nav-toggle" id="mobileNavToggle" aria-label="Toggle Menu">☰</button>

        <ul class="nav-menu" id="navMenu">
            <li><a href="<%= request.getContextPath() %>/" class="nav-link">Home</a></li>
            <li><a href="<%= request.getContextPath() %>/detect" class="nav-link">📱 Scan Leaf</a></li>
            <li><a href="<%= request.getContextPath() %>/diseases" class="nav-link">Disease Guide</a></li>
            <% if (currentUser != null && currentUser.isAdmin()) { %>
                <li>
                    <a href="<%= request.getContextPath() %>/admin" class="nav-link" style="color: #92400e; font-weight: 700;">
                        ⚙️ Admin
                    </a>
                </li>
            <% } %>

            <% if (currentUser != null) { %>
                <li><a href="<%= request.getContextPath() %>/dashboard" class="nav-link">Dashboard</a></li>
                <li><a href="<%= request.getContextPath() %>/history" class="nav-link">History</a></li>

                <li style="margin-left: 6px;">
                    <span style="font-weight: 600; font-size: 0.92rem;">
                        👤 <%= currentUser.getName() %>
                        <% if (currentUser.isAdmin()) { %>
                            <span class="badge-role badge-admin">Admin</span>
                        <% } else { %>
                            <span class="badge-role">Farmer</span>
                        <% } %>
                    </span>
                </li>

                <li>
                    <a href="<%= request.getContextPath() %>/logout" class="nav-btn btn-outline" style="padding: 6px 14px; font-size: 0.85rem;">
                        Logout
                    </a>
                </li>
            <% } else { %>
                <li><a href="<%= request.getContextPath() %>/login" class="nav-btn btn-outline">Login</a></li>
                <li><a href="<%= request.getContextPath() %>/register" class="nav-btn btn-primary">Register</a></li>
            <% } %>
        </ul>
    </div>
</nav>
