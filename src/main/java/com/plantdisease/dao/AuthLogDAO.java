package com.plantdisease.dao;

import com.plantdisease.model.AuthLog;
import java.util.List;

public interface AuthLogDAO {
    boolean logAuthEvent(AuthLog log);
    List<AuthLog> getRecentAuthLogs(int limit);
    List<AuthLog> getAuthLogsByUserId(int userId);
}
