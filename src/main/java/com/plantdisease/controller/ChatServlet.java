package com.plantdisease.controller;

import com.plantdisease.dao.DiseaseDAO;
import com.plantdisease.daoimplementation.ChatLogDAOImpl;
import com.plantdisease.daoimplementation.DiseaseDAOImpl;
import com.plantdisease.model.User;
import com.plantdisease.util.ChatEngine;
import com.plantdisease.util.PythonClient;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.BufferedReader;
import java.io.IOException;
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
            reply = ChatEngine.reply(trimmedMessage, contextCrop, contextDisease, resolvedLang,
                    historyJson, diseaseDAO.getAllDiseases());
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
