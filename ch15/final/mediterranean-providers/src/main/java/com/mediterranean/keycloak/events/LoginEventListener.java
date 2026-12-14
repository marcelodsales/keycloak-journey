package com.mediterranean.keycloak.events;

import org.apache.kafka.clients.producer.KafkaProducer;
import org.apache.kafka.clients.producer.ProducerRecord;
import org.keycloak.events.Event;
import org.keycloak.events.EventListenerProvider;
import org.keycloak.events.admin.AdminEvent;

import java.time.Instant;
import java.util.Map;

public class LoginEventListener implements EventListenerProvider {

    private final KafkaProducer<String, String> producer;
    private final String userEventsTopic;
    private final String adminEventsTopic;

    public LoginEventListener(KafkaProducer<String, String> producer,
                              String userEventsTopic,
                              String adminEventsTopic) {
        this.producer = producer;
        this.userEventsTopic = userEventsTopic;
        this.adminEventsTopic = adminEventsTopic;
    }

    @Override
    public void onEvent(Event event) {
        String key = event.getUserId() != null ? event.getUserId() : "unknown";
        String value = formatUserEvent(event);
        producer.send(new ProducerRecord<>(userEventsTopic, key, value));
    }

    @Override
    public void onEvent(AdminEvent event, boolean includeRepresentation) {
        String key = event.getAuthDetails() != null
            ? event.getAuthDetails().getUserId()
            : "system";
        String value = formatAdminEvent(event, includeRepresentation);
        producer.send(new ProducerRecord<>(adminEventsTopic, key, value));
    }

    private String formatUserEvent(Event event) {
        StringBuilder sb = new StringBuilder();
        sb.append("{");
        appendField(sb, "type", event.getType().toString());
        appendField(sb, "realmId", event.getRealmId());
        appendField(sb, "clientId", event.getClientId());
        appendField(sb, "userId", event.getUserId());
        appendField(sb, "ipAddress", event.getIpAddress());
        appendField(sb, "timestamp",
            Instant.ofEpochMilli(event.getTime()).toString());
        if (event.getError() != null) {
            appendField(sb, "error", event.getError());
        }
        if (event.getDetails() != null) {
            for (Map.Entry<String, String> detail
                    : event.getDetails().entrySet()) {
                appendField(sb, detail.getKey(), detail.getValue());
            }
        }
        sb.setLength(sb.length() - 1);
        sb.append("}");
        return sb.toString();
    }

    private String formatAdminEvent(AdminEvent event,
                                     boolean includeRepresentation) {
        StringBuilder sb = new StringBuilder();
        sb.append("{");
        appendField(sb, "operationType",
            event.getOperationType().toString());
        appendField(sb, "resourceType",
            event.getResourceType() != null
                ? event.getResourceType().toString() : "UNKNOWN");
        appendField(sb, "resourcePath", event.getResourcePath());
        appendField(sb, "timestamp",
            Instant.ofEpochMilli(event.getTime()).toString());
        if (event.getAuthDetails() != null) {
            appendField(sb, "adminUserId",
                event.getAuthDetails().getUserId());
            appendField(sb, "adminIpAddress",
                event.getAuthDetails().getIpAddress());
            appendField(sb, "adminClientId",
                event.getAuthDetails().getClientId());
        }
        if (includeRepresentation && event.getRepresentation() != null) {
            sb.append("\"representation\":")
              .append(event.getRepresentation()).append(",");
        }
        sb.setLength(sb.length() - 1);
        sb.append("}");
        return sb.toString();
    }

    private void appendField(StringBuilder sb, String key, String value) {
        sb.append("\"").append(key).append("\":\"")
          .append(value != null ? value.replace("\"", "\\\"") : "")
          .append("\",");
    }

    @Override
    public void close() {}
}
