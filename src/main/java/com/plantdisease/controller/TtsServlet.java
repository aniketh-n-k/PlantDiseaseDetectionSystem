package com.plantdisease.controller;

import com.plantdisease.util.PythonClient;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.BufferedReader;
import java.io.IOException;

@WebServlet("/tts")
public class TtsServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        handleTts(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        handleTts(request, response);
    }

    private void handleTts(HttpServletRequest request, HttpServletResponse response) throws IOException {
        request.setCharacterEncoding("UTF-8");
        String text = request.getParameter("text");
        String lang = request.getParameter("lang");

        if (text == null || text.trim().isEmpty()) {
            StringBuilder sb = new StringBuilder();
            try (BufferedReader reader = request.getReader()) {
                String line;
                while ((line = reader.readLine()) != null) {
                    sb.append(line);
                }
            }
            String body = sb.toString();
            text = PythonClient.extractJsonString(body, "text");
            if (lang == null)
                lang = PythonClient.extractJsonString(body, "lang");
        }

        if (text == null || text.trim().isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Missing text");
            return;
        }

        byte[] audioBytes = PythonClient.fetchTtsAudio(text.trim(), lang != null ? lang.trim() : "en");
        if (audioBytes == null || audioBytes.length == 0) {
            response.sendError(HttpServletResponse.SC_SERVICE_UNAVAILABLE, "TTS service unavailable");
            return;
        }

        response.setContentType("audio/mpeg");
        response.setContentLength(audioBytes.length);
        response.setHeader("Cache-Control", "no-store");
        response.getOutputStream().write(audioBytes);
    }
}
