#!/bin/sh
# Starts Kafka and ensures the topics exist
set -eu
rm -f /tmp/ready

# The tool starts its own JVM, kept smaller than the broker
topics() {
    KAFKA_HEAP_OPTS=-Xmx64m /opt/kafka/bin/kafka-topics.sh "$@"
}

(
    until topics --bootstrap-server localhost:19092 --list >/dev/null 2>&1; do sleep 2; done
    # Commands, replies and events of oms; .dlt topics keep the failed messages
    for topic in oms.order-commands oms.order-commands.dlt oms.order-replies \
            oms.order-events oms.order-events.dlt; do
        until topics --bootstrap-server localhost:19092 --create --if-not-exists \
            --topic "$topic" --partitions 3 --replication-factor 1; do sleep 2; done
    done
    touch /tmp/ready
) &

exec /etc/kafka/docker/run
