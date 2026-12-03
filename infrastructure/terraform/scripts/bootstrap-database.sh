#!/bin/sh

set -eu

export PGSSLMODE=require

echo "Connecting to PlatformOps PostgreSQL..."

psql -X -w -v ON_ERROR_STOP=1 <<'SQL'
\getenv app_password APP_PASSWORD

BEGIN;

SELECT 'CREATE ROLE platformops_app LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE'
WHERE NOT EXISTS (
    SELECT 1 FROM pg_roles
    WHERE rolname = 'platformops_app'
)
\gexec

ALTER ROLE platformops_app
WITH LOGIN
PASSWORD :'app_password';

GRANT CONNECT ON DATABASE platformops TO platformops_app;

GRANT USAGE, CREATE ON SCHEMA public TO platformops_app;

COMMIT;

SQL

echo "Application database role configured."

export PGUSER=platformops_app
export PGPASSWORD="$APP_PASSWORD"

psql -X -w -v ON_ERROR_STOP=1 <<'SQL'

SELECT current_user, current_database();

BEGIN;

CREATE TABLE public.platformops_bootstrap_check (
    id INTEGER PRIMARY KEY
);

ROLLBACK;

SELECT 'Database permissions verified' AS result;

SQL

echo "Database initialization completed successfully."
