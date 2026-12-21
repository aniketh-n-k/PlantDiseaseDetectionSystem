<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - AgriAI LeafDoctor</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css?v=2">
</head>
<body>

    <jsp:include page="/views/common/navbar.jsp" />

    <main class="main-wrapper">
        <div class="container">
            <div class="auth-split-shell">

                <!-- Left Botanical Showcase Pane -->
                <section class="auth-visual-pane">
                    <div>
                        <div class="hero-pill" style="margin-bottom: 10px;">
                            <span>🌱</span>
                            <span>AgriAI LeafDoctor Portal</span>
                        </div>
                        <h1 class="auth-visual-title">Smarter Crop Protection Starts Here</h1>
                        <p class="auth-visual-sub">
                            Sign in to manage your farm leaf scans, explore personalized treatment advisories,
                            and access full agronomic records.
                        </p>

                        <div class="auth-perk-list">
                            <div class="auth-perk-item">
                                <span>📱</span>
                                <span>Live Mobile &amp; Camera Leaf Disease Scanner</span>
                            </div>
                            <div class="auth-perk-item">
                                <span>🎙️</span>
                                <span>Instant English &amp; ಕನ್ನಡ Voice AI Assistant</span>
                            </div>
                            <div class="auth-perk-item">
                                <span>📊</span>
                                <span>Secure MySQL Scan &amp; Session Activity History</span>
                            </div>
                        </div>
                    </div>

                    <div class="auth-visual-footer">
                        <span style="opacity: 0.9;">🌿 Checking a leaf in the field right now?</span><br>
                        <a href="<%= request.getContextPath() %>/detect" style="color: #86efac; font-weight: 700; display: inline-block; margin-top: 4px;">
                            Continue to Guest Leaf Scanner &rarr;
                        </a>
                    </div>
                </section>

                <!-- Right Authentication Form Pane -->
                <section class="auth-form-pane">
                    <div class="auth-header-badge" style="margin: 0 0 12px 0; align-self: flex-start;">
                        🔐 Secure Farmer &amp; Admin Sign-In
                    </div>
                    <h2 style="font-size: 1.7rem; font-weight: 800; color: var(--text-primary); margin-bottom: 6px;">
                        Welcome Back
                    </h2>
                    <p style="color: var(--text-secondary); font-size: 0.92rem; margin-bottom: 22px;">
                        Enter your email and password to open your dashboard.
                    </p>

                    <% String error = (String) request.getAttribute("error"); %>
                    <% if (error != null) { %>
                        <div class="alert alert-danger">
                            <span>⚠️</span>
                            <span><%= error %></span>
                        </div>
                    <% } %>

                    <% String success = (String) request.getAttribute("success"); %>
                    <% if (success != null) { %>
                        <div class="alert alert-success">
                            <span>✅</span>
                            <span><%= success %></span>
                        </div>
                    <% } %>

                    <% if ("true".equals(request.getParameter("logout"))) { %>
                        <div class="alert alert-info">
                            <span>ℹ️</span>
                            <span>You have been logged out successfully.</span>
                        </div>
                    <% } %>

                    <% if ("true".equals(request.getParameter("adminRequired")) || Integer.valueOf(403).equals(request.getAttribute("jakarta.servlet.error.status_code"))) { %>
                        <div class="alert alert-info">
                            <span>⚙️</span>
                            <span><strong>Administrator Access Only:</strong> Only the authorized Admin account (<code>anikethgowda08@gmail.com</code>) can open the Admin Console. All other accounts log in as Farmers.</span>
                        </div>
                    <% } %>

                    <form action="<%= request.getContextPath() %>/login" method="post" id="loginForm">
                        <div class="form-group">
                            <label class="form-label" for="email">Email Address</label>
                            <div class="input-icon-wrap">
                                <span class="input-leading-icon">✉️</span>
                                <input type="email" id="email" name="email" class="form-control input-with-icon"
                                       value="<%= request.getAttribute("email") != null ? request.getAttribute("email") : "" %>"
                                       placeholder="farmer@agriai.com" required autofocus>
                            </div>
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="password">Password</label>
                            <div class="password-field-wrap input-icon-wrap">
                                <span class="input-leading-icon">🔒</span>
                                <input type="password" id="password" name="password" class="form-control input-with-icon"
                                       placeholder="Enter your password" required>
                                <button type="button" id="togglePasswordBtn" class="password-toggle-btn" aria-label="Show or hide password">
                                    👁️
                                </button>
                            </div>
                        </div>

                        <button type="submit" class="auth-submit-btn">
                            Sign In to Portal &rarr;
                        </button>
                    </form>

                    <!-- Quick Demo Credentials Box (Farmer Only) -->
                    <div class="demo-box-modern">
                        <strong style="display: block; margin-bottom: 8px; color: var(--primary-dark);">
                            💡 One-Click Farmer Demo Sign-In:
                        </strong>
                        <div style="display: flex; gap: 8px; flex-wrap: wrap; margin-bottom: 8px;">
                            <button type="button" class="btn btn-outline demo-fill-btn" data-email="farmer@agriai.com" data-pass="farmer123" style="padding: 6px 12px; font-size: 0.82rem; border-radius: 8px;">
                                🌾 Use Farmer Demo
                            </button>
                        </div>
                        <div style="color: var(--text-secondary); font-size: 0.8rem;">
                            &bull; Demo Farmer: <code>farmer@agriai.com</code> / <code>farmer123</code>
                        </div>
                    </div>

                    <div class="guest-cta-box">
                        <span>🌿 Need a quick scan without an account?</span>
                        <a href="<%= request.getContextPath() %>/detect" style="font-weight: 700;">
                            Scan Leaf Now &rarr;
                        </a>
                    </div>

                    <div style="text-align: center; margin-top: 18px; font-size: 0.94rem; color: var(--text-secondary);">
                        New to AgriAI?
                        <a href="<%= request.getContextPath() %>/register" style="font-weight: 700;">Create Free Farmer Account</a>
                    </div>
                </section>

            </div>
        </div>
    </main>

    <jsp:include page="/views/common/footer.jsp" />

</body>
</html>
