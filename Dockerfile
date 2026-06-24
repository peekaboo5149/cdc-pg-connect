FROM alpine:3.16 AS connector-extractor

WORKDIR /tmp
RUN apk add --no-cache wget unzip
RUN wget -q https://hub-downloads.confluent.io/api/plugins/confluentinc/kafka-connect-jdbc/versions/10.7.4/confluentinc-kafka-connect-jdbc-10.7.4.zip && \
    unzip confluentinc-kafka-connect-jdbc-10.7.4.zip -d extracted && \
    rm confluentinc-kafka-connect-jdbc-10.7.4.zip

FROM confluentinc/cp-kafka-connect:6.2.0
USER root

# Install JDBC connector
RUN confluent-hub install --no-prompt confluentinc/kafka-connect-jdbc:10.7.4 && \
    confluent-hub install --no-prompt debezium/debezium-connector-postgresql:1.9.7 && \
    curl -o /usr/share/confluent-hub-components/confluentinc-kafka-connect-jdbc/lib/postgresql-42.6.0.jar \
    https://repo1.maven.org/maven2/org/postgresql/postgresql/42.6.0/postgresql-42.6.0.jar


ENV CONNECT_PLUGIN_PATH="/usr/share/java,/usr/share/confluent-hub-components"

RUN chmod -R 755 /usr/share/confluent-hub-components

USER appuser

CMD ["/etc/confluent/docker/run"]