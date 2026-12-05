#!/bin/sh
# Creates the user and schema of b2b-auth; safe to repeat, also on databases created before it
set -e

psql -v ON_ERROR_STOP=1 -U postgres -d colima -v auth="$AUTH_DB_PASSWORD" <<'SQL'
SELECT format('CREATE ROLE auth LOGIN PASSWORD %L', :'auth')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'auth') \gexec
GRANT CONNECT ON DATABASE colima TO auth;
CREATE SCHEMA IF NOT EXISTS auth AUTHORIZATION auth;
SQL
