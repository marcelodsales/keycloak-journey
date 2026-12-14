package com.mediterranean.keycloak.events;

import org.keycloak.Config;
import org.keycloak.events.EventListenerProvider;
import org.keycloak.events.EventListenerProviderFactory;
import org.keycloak.models.KeycloakSession;
import org.keycloak.models.KeycloakSessionFactory;

public class LoginEventListenerFactory implements EventListenerProviderFactory {

    @Override
    public String getId() {
        return "mediterranean-event-logger";
    }

    @Override
    public EventListenerProvider create(KeycloakSession session) {
        return new LoginEventListener();
    }

    @Override
    public void init(Config.Scope config) {}

    @Override
    public void postInit(KeycloakSessionFactory factory) {}

    @Override
    public void close() {}
}
