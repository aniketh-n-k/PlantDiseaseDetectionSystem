package com.plantdisease.controller;

import com.plantdisease.dao.DiseaseDAO;
import com.plantdisease.daoimplementation.ChatLogDAOImpl;
import com.plantdisease.daoimplementation.DiseaseDAOImpl;
import com.plantdisease.model.DiseaseInfo;
import com.plantdisease.model.User;
import com.plantdisease.util.PythonClient;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.BufferedReader;
import java.io.IOException;
import java.util.List;
import java.util.concurrent.CompletableFuture;

@WebServlet("/chat")
public class ChatServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final transient DiseaseDAO diseaseDAO = new DiseaseDAOImpl();
    private final transient ChatLogDAOImpl chatLogDAO = new ChatLogDAOImpl();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json; charset=UTF-8");

        String message = request.getParameter("message");
        String contextCrop = request.getParameter("crop");
        String contextDisease = request.getParameter("disease");
        String lang = request.getParameter("lang");
        String historyJson = "[]";

        if (message == null || message.trim().isEmpty()) {
            String body = readRequestBody(request);
            message = PythonClient.extractJsonString(body, "message");
            if (contextCrop == null) contextCrop = PythonClient.extractJsonString(body, "crop");
            if (contextDisease == null) contextDisease = PythonClient.extractJsonString(body, "disease");
            if (lang == null) lang = PythonClient.extractJsonString(body, "lang");
            historyJson = PythonClient.extractJsonArray(body, "history");
        }

        if (message == null || message.trim().isEmpty()) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("{\"status\":\"error\",\"reply\":\"Please enter or speak a question.\"}");
            return;
        }

        String trimmedMessage = message.trim();
        String requestedLang = (lang != null && !lang.trim().isEmpty()) ? lang.trim() : "auto";
        String source = "ai_service";
        String[] aiRes = PythonClient.askChatbotWithLang(trimmedMessage, contextCrop, contextDisease, requestedLang, historyJson);
        String reply = (aiRes != null) ? aiRes[0] : null;
        String resolvedLang = (aiRes != null) ? aiRes[1] : (isKannadaText(trimmedMessage, requestedLang) ? "kn" : "en");

        if (reply == null || reply.trim().isEmpty()) {
            source = "db_fallback";
            reply = buildDatabaseFallbackReply(trimmedMessage, contextCrop, contextDisease, resolvedLang);
        }

        // Persist chat interaction asynchronously so AI replies return immediately
        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        final Integer userId = (currentUser != null) ? currentUser.getUserId() : null;
        final String visitorLabel = (currentUser != null) ? currentUser.getName() : "Guest Visitor (" + request.getRemoteAddr() + ")";
        final String finalReply = reply;
        CompletableFuture.runAsync(() -> chatLogDAO.saveChatLog(userId, visitorLabel, trimmedMessage, finalReply));

        String json = "{\"status\":\"success\",\"source\":\"" + source + "\",\"lang\":\"" + resolvedLang
                + "\",\"reply\":\"" + PythonClient.escapeJson(reply) + "\"}";
        response.getWriter().write(json);
    }

    private boolean isKannadaText(String text, String requestedLang) {
        if ("kn".equalsIgnoreCase(requestedLang)) return true;
        if (text == null) return false;
        for (int i = 0; i < text.length(); i++) {
            char c = text.charAt(i);
            if (c >= '\u0C80' && c <= '\u0CFF') {
                return true;
            }
        }
        return false;
    }

    private String buildDatabaseFallbackReply(String message, String contextCrop, String contextDisease, String lang) {
        if ("kn".equals(lang)) {
            return "ನಮಸ್ಕಾರ! ದಯವಿಟ್ಟು 'Scan Leaf' ಪುಟದಲ್ಲಿ ಎಲೆಯನ್ನು ಸ್ಕ್ಯಾನ್ ಮಾಡಿ ಅಥವಾ 'Disease Guide' ನಲ್ಲಿ ಭತ್ತ, ಅಡಿಕೆ, ಕಾಫಿ, ಕಾಳುಮೆಣಸು, ಟೊಮೆಟೊ, ಆಲೂಗಡ್ಡೆ ರೋಗಗಳ ಮಾಹಿತಿ ನೋಡಿ.";
        }
        String q = message.toLowerCase();
        if (q.contains("scan") || q.contains("camera") || q.contains("mobile")) {
            return "To scan a leaf using your mobile phone:\n"
                    + "1. Go to 'Scan Leaf' in the top menu.\n"
                    + "2. Choose 'Mobile / Camera Scanner'.\n"
                    + "3. Tap 'Start Camera Scanner' (or 'Open Phone Camera App'), capture the leaf in daylight, and click 'Analyze Leaf with AI'.";
        }
        if (q.contains("login") || q.contains("logout") || q.contains("guest") || q.contains("account")) {
            return "You can scan leaves either as a registered farmer or directly as a guest visitor — all scans are stored safely in our database. Login/Register lets you access your personal dashboard and scan history.";
        }

        List<DiseaseInfo> all = diseaseDAO.getAllDiseases();
        String searchText = q.replace("paddy", "rice").replace("areca", "arecanut");
        if (contextDisease != null && !contextDisease.isEmpty()
                && (q.contains("this") || q.contains("it") || q.contains("treat") || q.contains("symptom") || q.contains("prevent"))) {
            searchText = searchText + " " + contextDisease.toLowerCase() + " " + (contextCrop != null ? contextCrop.toLowerCase() : "");
        }

        String explicitCrop = null;
        for (String cName : new String[]{"rice", "arecanut", "coffee", "black pepper", "pepper bell", "tomato", "potato", "corn"}) {
            if (searchText.contains(cName)) {
                explicitCrop = cName;
                break;
            }
        }

        DiseaseInfo best = null;
        int bestScore = 0;
        for (DiseaseInfo d : all) {
            String cName = d.getCropName().toLowerCase();
            if (explicitCrop != null && !cName.contains(explicitCrop)) {
                continue;
            }
            int score = 0;
            String dName = d.getDiseaseName().toLowerCase();
            if (searchText.contains(cName)) score += 3;
            for (String token : dName.split("[\\s()]+")) {
                if (token.length() > 3 && searchText.contains(token)) {
                    score += 2;
                }
            }
            if (score > bestScore) {
                bestScore = score;
                best = d;
            }
        }

        if (best != null && bestScore >= 3) {
            return best.getDiseaseName() + " (" + best.getCropName() + "):\n"
                    + "• Symptoms: " + best.getSymptoms() + "\n"
                    + "• Prevention: " + best.getPrevention() + "\n"
                    + "• Management: " + best.getManagement();
        }

        List<String> crops = diseaseDAO.getAllSupportedCrops();
        if (!crops.isEmpty()) {
            return "I can assist with diseases for: " + String.join(", ", crops)
                    + ".\nAsk me about any specific crop disease (e.g., Rice Leaf Blast, Arecanut Yellow Leaf, Coffee Leaf Rust) or how to use the mobile leaf scanner!";
        }
        return "Hello! Ask me about supported crop diseases, treatment advisories, or how to scan a leaf with your mobile camera.";
    }

    private String readRequestBody(HttpServletRequest request) throws IOException {
        StringBuilder sb = new StringBuilder();
        try (BufferedReader reader = request.getReader()) {
            String line;
            while ((line = reader.readLine()) != null) {
                sb.append(line);
            }
        }
        return sb.toString();
    }
}
