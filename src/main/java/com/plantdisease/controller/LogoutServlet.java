package com.plantdisease.controller;

import com.plantdisease.dao.AuthLogDAO;
import com.plantdisease.daoimplementation.AuthLogDAOImpl;
import com.plantdisease.model.AuthLog;
import com.plantdisease.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.Timestamp;

@WebServlet("/logout")
public class LogoutServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final transient AuthLogDAO authLogDAO = new AuthLogDAOImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);

        if (session != null) {
            User currentUser = (User) session.getAttribute("currentUser");
            Long loginTime = (Long) session.getAttribute("loginTime");
            Integer sessionScans = (Integer) session.getAttribute("sessionScans");

            if (currentUser != null) {
                AuthLog log = new AuthLog(
                    currentUser.getUserId(),
                    currentUser.getName(),
                    currentUser.getEmail(),
                    currentUser.getRole(),
                    "LOGOUT",
                    request.getRemoteAddr(),
                    request.getHeader("User-Agent")
                );
                boolean logged = authLogDAO.logAuthEvent(log);

                request.setAttribute("loggedOutUserName", currentUser.getName());
                request.setAttribute("loggedOutEmail", currentUser.getEmail());
                request.setAttribute("loggedOutRole", currentUser.getRole());
                request.setAttribute("sessionScans", sessionScans != null ? sessionScans : 0);
                request.setAttribute("logoutRecorded", logged);
                request.setAttribute("logoutTime", new Timestamp(System.currentTimeMillis()));
                request.setAttribute("sessionDuration", formatDuration(loginTime));
            }
            session.invalidate();
        }

        request.getRequestDispatcher("/views/logout.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }

    private String formatDuration(Long loginTime) {
        if (loginTime == null) {
            return "Active session";
        }
        long elapsedSec = Math.max(1, (System.currentTimeMillis() - loginTime) / 1000);
        long mins = elapsedSec / 60;
        long secs = elapsedSec % 60;
        if (mins == 0) {
            return secs + " sec";
        }
        return mins + " min " + secs + " sec";
    }
}
