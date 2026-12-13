package com.mediterranean.keycloak.storage;

import org.keycloak.component.ComponentModel;
import org.keycloak.credential.CredentialInput;
import org.keycloak.credential.CredentialInputValidator;
import org.keycloak.models.KeycloakSession;
import org.keycloak.models.RealmModel;
import org.keycloak.models.UserModel;
import org.keycloak.models.credential.PasswordCredentialModel;
import org.keycloak.storage.UserStorageProvider;
import org.keycloak.storage.user.UserLookupProvider;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class InsuranceUserStorageProvider
        implements UserStorageProvider, UserLookupProvider,
                   CredentialInputValidator {

    private final KeycloakSession session;
    private final ComponentModel model;

    public InsuranceUserStorageProvider(KeycloakSession session,
            ComponentModel model) {
        this.session = session;
        this.model = model;
    }

    @Override
    public UserModel getUserByUsername(RealmModel realm, String username) {
        try (Connection conn = getConnection()) {
            PreparedStatement stmt = conn.prepareStatement(
                "SELECT id, policy_number, full_name, email, status "
                + "FROM policyholders "
                + "WHERE policy_number = ? AND status = 'ACTIVE'");
            stmt.setString(1, username);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return new InsuranceUserAdapter(
                    session, realm, model, rs);
            }
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
        return null;
    }

    @Override
    public UserModel getUserByEmail(RealmModel realm, String email) {
        try (Connection conn = getConnection()) {
            PreparedStatement stmt = conn.prepareStatement(
                "SELECT id, policy_number, full_name, email, status "
                + "FROM policyholders "
                + "WHERE email = ? AND status = 'ACTIVE'");
            stmt.setString(1, email);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return new InsuranceUserAdapter(
                    session, realm, model, rs);
            }
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
        return null;
    }

    @Override
    public UserModel getUserById(RealmModel realm, String id) {
        return null;
    }

    @Override
    public boolean isValid(RealmModel realm, UserModel user,
            CredentialInput input) {
        if (!supportsCredentialType(input.getType())) return false;
        try (Connection conn = getConnection()) {
            PreparedStatement stmt = conn.prepareStatement(
                "SELECT pin_hash FROM policyholders "
                + "WHERE policy_number = ?");
            stmt.setString(1, user.getUsername());
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return org.mindrot.jbcrypt.BCrypt.checkpw(
                    input.getChallengeResponse(), rs.getString("pin_hash"));
            }
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
        return false;
    }

    @Override
    public boolean supportsCredentialType(String credentialType) {
        return PasswordCredentialModel.TYPE.equals(credentialType);
    }

    @Override
    public boolean isConfiguredFor(RealmModel realm, UserModel user,
            String credentialType) {
        return supportsCredentialType(credentialType);
    }

    @Override
    public void close() {
    }

    private Connection getConnection() throws SQLException {
        String jdbcUrl = model.get("jdbcUrl",
            "jdbc:postgresql://insurance-db:5432/policyholders");
        return DriverManager.getConnection(jdbcUrl, "insurance", "insurance");
    }
}
