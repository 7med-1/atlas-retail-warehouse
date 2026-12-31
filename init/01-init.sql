-- Runs once when PostgreSQL initializes a new volume.
\getenv mb_password METABASE_DB_PASSWORD
CREATE USER metabase_user WITH PASSWORD :'mb_password';
CREATE DATABASE metabase OWNER metabase_user;
