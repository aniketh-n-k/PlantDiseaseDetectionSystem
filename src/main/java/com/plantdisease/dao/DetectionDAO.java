package com.plantdisease.dao;

import com.plantdisease.model.DetectionHistory;
import java.util.List;

public interface DetectionDAO {
    boolean saveDetection(DetectionHistory history);
    List<DetectionHistory> getHistoryByUserId(int userId);
    List<DetectionHistory> getAllDetections();
    List<DetectionHistory> getRecentDetections(int limit);
    DetectionHistory getDetectionById(int detectionId);
    int getTotalDetectionsCount();
    int getUserDetectionsCount(int userId);
    boolean deleteDetection(int detectionId);
}
