package com.plantdisease.dao;

import com.plantdisease.model.DiseaseInfo;
import java.util.List;

public interface DiseaseDAO {
    DiseaseInfo getDiseaseByCropAndName(String cropName, String diseaseName);
    DiseaseInfo getDiseaseByName(String diseaseName);
    DiseaseInfo getDiseaseById(int diseaseId);
    List<DiseaseInfo> getAllDiseases();
    List<String> getAllSupportedCrops();
    List<DiseaseInfo> getDiseasesByCrop(String cropName);
    boolean addDisease(DiseaseInfo disease);
    boolean updateDisease(DiseaseInfo disease);
    boolean deleteDisease(int diseaseId);
    int getTotalDiseasesCount();
}
