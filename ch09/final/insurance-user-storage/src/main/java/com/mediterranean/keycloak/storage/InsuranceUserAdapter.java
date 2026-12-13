package com.mediterranean.keycloak.storage;

import org.keycloak.component.ComponentModel;
import org.keycloak.models.KeycloakSession;
import org.keycloak.models.RealmModel;
import org.keycloak.storage.adapter.AbstractUserAdapterFederatedStorage;

import java.sql.ResultSet;
import java.sql.SQLException;

public class InsuranceUserAdapter extends AbstractUserAdapterFederatedStorage {

    private final String username;
    private final String email;
    private final String fullName;

    public InsuranceUserAdapter(KeycloakSession session,
            RealmModel realm, ComponentModel model,
            ResultSet rs) throws SQLException {
        super(session, realm, model);
        this.username = rs.getString("policy_number");
        this.email = rs.getString("email");
        this.fullName = rs.getString("full_name");
    }

    @Override
    public String getUsername() {
        return username;
    }

    @Override
    public void setUsername(String username) {
    }

    @Override
    public String getEmail() {
        return email;
    }

    @Override
    public String getFirstName() {
        if (fullName != null && fullName.contains(" ")) {
            return fullName.substring(0, fullName.indexOf(" "));
        }
        return fullName;
    }

    @Override
    public String getLastName() {
        if (fullName != null && fullName.contains(" ")) {
            return fullName.substring(fullName.indexOf(" ") + 1);
        }
        return null;
    }
}
