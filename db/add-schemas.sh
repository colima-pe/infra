#!/bin/sh
# Creates the users and schemas added after the first services; safe to repeat on existing databases
set -e

add() {
    psql -v ON_ERROR_STOP=1 -U postgres -d colima -v name="$1" -v password="$2" <<'SQL'
SELECT format('CREATE ROLE %I LOGIN PASSWORD %L', :'name', :'password')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = :'name') \gexec
GRANT CONNECT ON DATABASE colima TO :"name";
CREATE SCHEMA IF NOT EXISTS :"name" AUTHORIZATION :"name";
SQL
}

add auth "$AUTH_DB_PASSWORD"
add cct "$CCT_DB_PASSWORD"
