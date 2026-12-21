<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<jsp:include page="/views/common/chatbot.jsp" />
<footer class="footer">
    <div class="container">
        <p style="margin-bottom: 6px; font-weight: 600; color: var(--text-primary);">
            AI-Based Plant Disease Detection and Advisory System
        </p>
        <p style="font-size: 0.85rem;">
            A Final Year Computer Science &amp; Agricultural Engineering Project &copy; <%= java.time.Year.now().getValue() %>
            &bull; Powered by Java 17, Apache Tomcat 10.1, MySQL &amp; Deep Learning CNN
        </p>
    </div>
</footer>
<script src="<%= request.getContextPath() %>/js/main.js?v=5"></script>
