SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE
  usename = 'tickets_user' OR datname = 'tickets_db';
DROP DATABASE IF EXISTS tickets_db;
DROP USER IF EXISTS tickets_user;

CREATE USER tickets_user PASSWORD 'password';
CREATE DATABASE tickets_db owner tickets_user ENCODING = 'UTF-8';
