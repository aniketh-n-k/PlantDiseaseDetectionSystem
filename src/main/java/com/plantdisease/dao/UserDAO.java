package com.plantdisease.dao;

import com.plantdisease.model.User;
import java.util.List;

public interface UserDAO {
    boolean registerUser(User user);
    User loginUser(String email, String password);
    User getUserById(int userId);
    User getUserByEmail(String email);
    boolean isEmailRegistered(String email);
    List<User> getAllUsers();
    int getTotalUsersCount();
}
