package com.plantdisease.daoimplementation;

import com.plantdisease.dao.DiseaseDAO;
import com.plantdisease.model.DiseaseInfo;
import com.plantdisease.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class DiseaseDAOImpl implements DiseaseDAO {

    @Override
    public DiseaseInfo getDiseaseByCropAndName(String cropName, String diseaseName) {
        String sql = "SELECT * FROM disease_info WHERE LOWER(TRIM(crop_name)) = LOWER(TRIM(?)) "
                   + "AND LOWER(TRIM(disease_name)) = LOWER(TRIM(?))";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, cropName);
            ps.setString(2, diseaseName);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRowToDisease(rs);
                }
            }
        } catch (SQLException e) {
            System.err.println("[DiseaseDAOImpl] getDiseaseByCropAndName error: " + e.getMessage());
        }
        // Fallback: search by disease name only
        return getDiseaseByName(diseaseName);
    }

    @Override
    public DiseaseInfo getDiseaseByName(String diseaseName) {
        String sql = "SELECT * FROM disease_info WHERE LOWER(TRIM(disease_name)) = LOWER(TRIM(?)) "
                   + "OR LOWER(disease_name) LIKE LOWER(?) LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, diseaseName);
            ps.setString(2, "%" + diseaseName + "%");
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRowToDisease(rs);
                }
            }
        } catch (SQLException e) {
            System.err.println("[DiseaseDAOImpl] getDiseaseByName error: " + e.getMessage());
        }
        return null;
    }

    @Override
    public DiseaseInfo getDiseaseById(int diseaseId) {
        String sql = "SELECT * FROM disease_info WHERE disease_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, diseaseId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRowToDisease(rs);
                }
            }
        } catch (SQLException e) {
            System.err.println("[DiseaseDAOImpl] getDiseaseById error: " + e.getMessage());
        }
        return null;
    }

    @Override
    public List<DiseaseInfo> getAllDiseases() {
        List<DiseaseInfo> list = new ArrayList<>();
        String sql = "SELECT * FROM disease_info ORDER BY crop_name ASC, disease_name ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                list.add(mapRowToDisease(rs));
            }
        } catch (SQLException e) {
            System.err.println("[DiseaseDAOImpl] getAllDiseases error: " + e.getMessage());
        }
        return list;
    }

    @Override
    public List<String> getAllSupportedCrops() {
        List<String> list = new ArrayList<>();
        String sql = "SELECT DISTINCT crop_name FROM disease_info ORDER BY crop_name ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                list.add(rs.getString("crop_name"));
            }
        } catch (SQLException e) {
            System.err.println("[DiseaseDAOImpl] getAllSupportedCrops error: " + e.getMessage());
        }
        return list;
    }

    @Override
    public List<DiseaseInfo> getDiseasesByCrop(String cropName) {
        List<DiseaseInfo> list = new ArrayList<>();
        String sql = "SELECT * FROM disease_info WHERE LOWER(crop_name) = LOWER(?) ORDER BY disease_name ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, cropName);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRowToDisease(rs));
                }
            }
        } catch (SQLException e) {
            System.err.println("[DiseaseDAOImpl] getDiseasesByCrop error: " + e.getMessage());
        }
        return list;
    }

    @Override
    public boolean addDisease(DiseaseInfo disease) {
        String sql = "INSERT INTO disease_info (crop_name, disease_name, symptoms, prevention, management) "
                   + "VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, disease.getCropName());
            ps.setString(2, disease.getDiseaseName());
            ps.setString(3, disease.getSymptoms());
            ps.setString(4, disease.getPrevention());
            ps.setString(5, disease.getManagement());

            int rows = ps.executeUpdate();
            return rows > 0;
        } catch (SQLException e) {
            System.err.println("[DiseaseDAOImpl] addDisease error: " + e.getMessage());
            return false;
        }
    }

    @Override
    public boolean updateDisease(DiseaseInfo disease) {
        String sql = "UPDATE disease_info SET crop_name = ?, disease_name = ?, symptoms = ?, "
                   + "prevention = ?, management = ? WHERE disease_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, disease.getCropName());
            ps.setString(2, disease.getDiseaseName());
            ps.setString(3, disease.getSymptoms());
            ps.setString(4, disease.getPrevention());
            ps.setString(5, disease.getManagement());
            ps.setInt(6, disease.getDiseaseId());

            int rows = ps.executeUpdate();
            return rows > 0;
        } catch (SQLException e) {
            System.err.println("[DiseaseDAOImpl] updateDisease error: " + e.getMessage());
            return false;
        }
    }

    @Override
    public boolean deleteDisease(int diseaseId) {
        String sql = "DELETE FROM disease_info WHERE disease_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, diseaseId);
            int rows = ps.executeUpdate();
            return rows > 0;
        } catch (SQLException e) {
            System.err.println("[DiseaseDAOImpl] deleteDisease error: " + e.getMessage());
            return false;
        }
    }

    @Override
    public int getTotalDiseasesCount() {
        String sql = "SELECT COUNT(*) FROM disease_info";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("[DiseaseDAOImpl] getTotalDiseasesCount error: " + e.getMessage());
        }
        return 0;
    }

    private DiseaseInfo mapRowToDisease(ResultSet rs) throws SQLException {
        DiseaseInfo d = new DiseaseInfo();
        d.setDiseaseId(rs.getInt("disease_id"));
        d.setCropName(rs.getString("crop_name"));
        d.setDiseaseName(rs.getString("disease_name"));
        d.setSymptoms(rs.getString("symptoms"));
        d.setPrevention(rs.getString("prevention"));
        d.setManagement(rs.getString("management"));
        d.setCreatedAt(rs.getTimestamp("created_at"));
        return d;
    }
}
