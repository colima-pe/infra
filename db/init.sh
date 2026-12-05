#!/bin/sh
# Runs once on an empty volume: one user and schema per service
set -e

psql -v ON_ERROR_STOP=1 -U postgres -d colima \
  -v bff="$BFF_DB_PASSWORD" -v pim="$PIM_DB_PASSWORD" -v oms="$OMS_DB_PASSWORD" <<'SQL'
REVOKE ALL ON DATABASE colima FROM PUBLIC;

CREATE ROLE bff LOGIN PASSWORD :'bff';
CREATE ROLE pim LOGIN PASSWORD :'pim';
CREATE ROLE oms LOGIN PASSWORD :'oms';
GRANT CONNECT ON DATABASE colima TO bff, pim, oms;

CREATE SCHEMA bff AUTHORIZATION bff;
CREATE SCHEMA pim AUTHORIZATION pim;
CREATE SCHEMA oms AUTHORIZATION oms;
SQL

sh /opt/colima/add-schemas.sh
