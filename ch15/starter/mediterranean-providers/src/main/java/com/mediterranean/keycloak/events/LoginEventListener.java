package com.mediterranean.keycloak.events;

import org.keycloak.events.Event;
import org.keycloak.events.EventListenerProvider;
import org.keycloak.events.admin.AdminEvent;

import java.time.Instant;
import java.util.Map;

public class LoginEventListener implements EventListenerProvider {

    @Override
    public void onEvent(Event event) {
        System.out.printf("[USER-EVENT] type=%s realm=%s client=%s user=%s ip=%s time=%s%s%n",
            event.getType(),
            event.getRealmId(),
            event.getClientId(),
            event.getUserId(),
            event.getIpAddress(),
            Instant.ofEpochMilli(event.getTime()),
            event.getError() != null ? " error=" + event.getError() : "");
    }

    @Override
    public void onEvent(AdminEvent event, boolean includeRepresentation) {
        System.out.printf("[ADMIN-EVENT] op=%s resource=%s path=%s time=%s admin=%s%n",
            event.getOperationType(),
            event.getResourceType() != null ? event.getResourceType() : "UNKNOWN",
            event.getResourcePath(),
            Instant.ofEpochMilli(event.getTime()),
            event.getAuthDetails() != null ? event.getAuthDetails().getUserId() : "system");
    }

    @Override
    public void close() {}
}
