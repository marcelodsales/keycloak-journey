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
import org.keycloak.storage.StorageId;
import org.keycloak.storage.DatastoreProvider;
import org.keycloak.storage.datastore.DefaultDatastoreProvider;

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
                + "WHERE UPPER(policy_number) = UPPER(?) AND status = 'ACTIVE'");
            stmt.setString(1, username);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return importUser(realm, rs);
            }
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
        return null;
    }

    private UserModel importUser(RealmModel realm, ResultSet rs) throws SQLException {
        String policyNumber = rs.getString("policy_number");
        String email = rs.getString("email");
        String fullName = rs.getString("full_name");

        String firstName = null;
        String lastName = null;
        if (fullName != null && fullName.contains(" ")) {
            firstName = fullName.substring(0, fullName.indexOf(" "));
            lastName = fullName.substring(fullName.indexOf(" ") + 1);
        } else {
            firstName = fullName;
        }

        UserModel local = ((DefaultDatastoreProvider) session.getProvider(DatastoreProvider.class)).userLocalStorage().getUserByUsername(realm, policyNumber.toLowerCase());
        if (local == null) {
            local = ((DefaultDatastoreProvider) session.getProvider(DatastoreProvider.class)).userLocalStorage().addUser(realm, policyNumber.toLowerCase());
            local.setFederationLink(model.getId());
        }
        local.setEmail(email);
        local.setEmailVerified(true);
        local.setFirstName(firstName);
        local.setLastName(lastName);
        local.setEnabled(true);
        return local;
    }

    @Override
    public boolean isValid(RealmModel realm, UserModel user,
            CredentialInput input) {
        if (!supportsCredentialType(input.getType())) return false;
        try (Connection conn = getConnection()) {
            PreparedStatement stmt = conn.prepareStatement(
                "SELECT pin_hash FROM policyholders "
                + "WHERE UPPER(policy_number) = UPPER(?)");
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
    public UserModel getUserByEmail(RealmModel realm, String email) {
        try (Connection conn = getConnection()) {
            PreparedStatement stmt = conn.prepareStatement(
                "SELECT id, policy_number, full_name, email, status "
                + "FROM policyholders "
                + "WHERE UPPER(email) = UPPER(?) AND status = 'ACTIVE'");
            stmt.setString(1, email);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return importUser(realm, rs);
            }
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
        return null;
    }

    @Override
    public UserModel getUserById(RealmModel realm, String id) {
        StorageId storageId = new StorageId(id);
        return getUserByUsername(realm, storageId.getExternalId());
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
        String jdbcUrl = model.get("jdbcUrl");
        String dbUser = model.get("dbUser");
        String dbPassword = model.get("dbPassword");
        return DriverManager.getConnection(jdbcUrl, dbUser, dbPassword);
    }
}
