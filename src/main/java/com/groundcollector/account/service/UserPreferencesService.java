package com.groundcollector.account.service;

import com.groundcollector.account.model.UserProfile;

public interface UserPreferencesService {

    UserProfile getProfileByUsername(String username);

    void updateProfile(int userId, String firstName, String lastName, int favouriteTeam);

    String updateUsername(int userId, String currentUsername, String newUsername);

    void changePassword(int userId, String username, String currentPassword, String newPassword, String confirmPassword);
}
