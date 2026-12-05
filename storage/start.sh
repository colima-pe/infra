#!/bin/sh
# Starts SeaweedFS with its S3 API and ensures the public bucket exists
set -eu
: "${PIM_STORAGE_ACCESS_KEY:?missing}" "${PIM_STORAGE_SECRET_KEY:?missing}"

# Anonymous users only read objects; pim writes under its own prefix
cat > /tmp/s3.json <<JSON
{
  "identities": [
    {
      "name": "pim",
      "credentials": [{"accessKey": "$PIM_STORAGE_ACCESS_KEY", "secretKey": "$PIM_STORAGE_SECRET_KEY"}],
      "actions": ["Read:colima-public/pim/*", "Write:colima-public/pim/*"]
    },
    {"name": "anonymous", "actions": ["Read:colima-public"]}
  ]
}
JSON
chmod 644 /tmp/s3.json
rm -f /tmp/ready

(
    until echo "s3.bucket.list" | weed shell -master=127.0.0.1:9333 2>/dev/null | grep -q colima-public; do
        sleep 2
        echo "s3.bucket.create -name colima-public" | weed shell -master=127.0.0.1:9333 >/dev/null 2>&1 || true
    done
    touch /tmp/ready
) &

exec /entrypoint.sh server -ip=127.0.0.1 -ip.bind=0.0.0.0 -s3 -s3.port=8333 -s3.config=/tmp/s3.json
