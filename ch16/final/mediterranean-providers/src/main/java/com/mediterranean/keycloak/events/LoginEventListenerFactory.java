package com.mediterranean.keycloak.events;

import org.apache.kafka.clients.producer.KafkaProducer;
import org.apache.kafka.clients.producer.ProducerConfig;
import org.apache.kafka.common.serialization.StringSerializer;
import org.keycloak.Config;
import org.keycloak.events.EventListenerProvider;
import org.keycloak.events.EventListenerProviderFactory;
import org.keycloak.models.KeycloakSession;
import org.keycloak.models.KeycloakSessionFactory;

import java.util.Properties;

public class LoginEventListenerFactory
        implements EventListenerProviderFactory {

    private KafkaProducer<String, String> producer;
    private String userEventsTopic;
    private String adminEventsTopic;

    @Override
    public String getId() {
        return "mediterranean-event-logger";
    }

    @Override
    public EventListenerProvider create(KeycloakSession session) {
        return new LoginEventListener(
            producer, userEventsTopic, adminEventsTopic);
    }

    @Override
    public void init(Config.Scope config) {
        String bootstrapServers = config.get(
            "bootstrapServers",
            "kafka.mediterranean.svc:9092");
        userEventsTopic = config.get(
            "userEventsTopic", "keycloak-user-events");
        adminEventsTopic = config.get(
            "adminEventsTopic", "keycloak-admin-events");

        Properties props = new Properties();
        props.put(ProducerConfig.BOOTSTRAP_SERVERS_CONFIG,
            bootstrapServers);
        props.put(ProducerConfig.KEY_SERIALIZER_CLASS_CONFIG,
            StringSerializer.class.getName());
        props.put(ProducerConfig.VALUE_SERIALIZER_CLASS_CONFIG,
            StringSerializer.class.getName());
        props.put(ProducerConfig.ACKS_CONFIG, "1");
        props.put(ProducerConfig.RETRIES_CONFIG, 3);

        producer = new KafkaProducer<>(props);
    }

    @Override
    public void postInit(KeycloakSessionFactory factory) {}

    @Override
    public void close() {
        if (producer != null) {
            producer.close();
        }
    }
}
