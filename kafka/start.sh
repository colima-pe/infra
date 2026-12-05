#!/bin/sh
# Starts Kafka and ensures the topics exist
set -eu
rm -f /tmp/ready
topics=/opt/kafka/bin/kafka-topics.sh

(
    until $topics --bootstrap-server localhost:19092 --list >/dev/null 2>&1; do sleep 2; done
    # Commands, their replies, and the .dlt topic for failed commands
    for topic in oms.order-commands oms.order-commands.dlt oms.order-replies; do
        until $topics --bootstrap-server localhost:19092 --create --if-not-exists \
            --topic "$topic" --partitions 3 --replication-factor 1; do sleep 2; done
    done
    touch /tmp/ready
) &

exec /etc/kafka/docker/run
