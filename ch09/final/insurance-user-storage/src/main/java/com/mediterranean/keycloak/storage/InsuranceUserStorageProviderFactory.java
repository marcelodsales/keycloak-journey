package com.mediterranean.keycloak.storage;

import org.keycloak.component.ComponentModel;
import org.keycloak.models.KeycloakSession;
import org.keycloak.provider.ProviderConfigProperty;
import org.keycloak.storage.UserStorageProviderFactory;

import java.util.List;

public class InsuranceUserStorageProviderFactory
        implements UserStorageProviderFactory<InsuranceUserStorageProvider> {

    public static final String PROVIDER_ID = "insurance-policyholders";

    @Override
    public String getId() {
        return PROVIDER_ID;
    }

    @Override
    public InsuranceUserStorageProvider create(KeycloakSession session,
            ComponentModel model) {
        return new InsuranceUserStorageProvider(session, model);
    }

    @Override
    public List<ProviderConfigProperty> getConfigProperties() {
        return List.of(
            new ProviderConfigProperty("jdbcUrl", "JDBC URL",
                "JDBC connection URL for the policyholders database",
                ProviderConfigProperty.STRING_TYPE, null),
            new ProviderConfigProperty("dbUser", "Database User",
                "Username for the database connection",
                ProviderConfigProperty.STRING_TYPE, null),
            new ProviderConfigProperty("dbPassword", "Database Password",
                "Password for the database connection",
                ProviderConfigProperty.PASSWORD, null)
        );
    }
}
