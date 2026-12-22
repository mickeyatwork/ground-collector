package com.groundcollector.account.repository;

import com.groundcollector.account.model.ResetToken;

import java.sql.Timestamp;

public interface PasswordRepository {

    void deleteUnusedTokensForUser(int userId);

    void saveToken(int userId, String tokenHash, Timestamp expiresAt);

    ResetToken findValidTokenByHash(String tokenHash);

    void markTokenUsed(long tokenId);
}
