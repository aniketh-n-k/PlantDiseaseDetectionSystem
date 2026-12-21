<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Farmer Registration - Plant Disease Detection System</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>

    <jsp:include page="/views/common/navbar.jsp" />

    <main class="main-wrapper">
        <div class="container">
            <div class="form-box">
                <div style="text-align: center; font-size: 2.2rem; margin-bottom: 8px;">🌱</div>
                <h2 class="form-title">Create Farmer Account</h2>
                <p class="form-subtitle">Register to track your farm crop health and disease scan history</p>

                <% String error = (String) request.getAttribute("error"); %>
                <% if (error != null) { %>
                    <div class="alert alert-danger">
                        <span>⚠️</span>
                        <span><%= error %></span>
                    </div>
                <% } %>

                <form action="<%= request.getContextPath() %>/register" method="post">
                    <div class="form-group">
                        <label class="form-label" for="name">Full Name *</label>
                        <input type="text" id="name" name="name" class="form-control" 
                               value="<%= request.getAttribute("name") != null ? request.getAttribute("name") : "" %>"
                               placeholder="e.g. Ramesh Patel" required autofocus>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="email">Email Address *</label>
                        <input type="email" id="email" name="email" class="form-control" 
                               value="<%= request.getAttribute("email") != null ? request.getAttribute("email") : "" %>"
                               placeholder="name@farm.com" required>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="phone">Phone Number</label>
                        <input type="tel" id="phone" name="phone" class="form-control" 
                               value="<%= request.getAttribute("phone") != null ? request.getAttribute("phone") : "" %>"
                               placeholder="e.g. 9876543210">
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="address">Farm Location / Address</label>
                        <input type="text" id="address" name="address" class="form-control" 
                               value="<%= request.getAttribute("address") != null ? request.getAttribute("address") : "" %>"
                               placeholder="e.g. Green Acres Farm, Sector 4">
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="password">Password (min 6 characters) *</label>
                        <input type="password" id="password" name="password" class="form-control" 
                               placeholder="Create a secure password" minlength="6" required>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="confirmPassword">Confirm Password *</label>
                        <input type="password" id="confirmPassword" name="confirmPassword" class="form-control" 
                               placeholder="Re-enter password" minlength="6" required>
                    </div>

                    <button type="submit" class="btn btn-primary" style="width: 100%; padding: 12px; font-size: 1rem; border-radius: var(--radius-sm); border: none; cursor: pointer; font-weight: 600;">
                        Complete Registration
                    </button>
                </form>

                <div style="text-align: center; margin-top: 20px; font-size: 0.95rem; color: var(--text-secondary);">
                    Already have an account? 
                    <a href="<%= request.getContextPath() %>/login" style="font-weight: 600;">Login Here</a>
                </div>
            </div>
        </div>
    </main>

    <jsp:include page="/views/common/footer.jsp" />

</body>
</html>
