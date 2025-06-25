SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE
 usename = 'tasks_user' OR datname = 'tasks_db';
DROP DATABASE IF EXISTS tasks_db;
DROP USER IF EXISTS tasks_user;

CREATE USER tasks_user PASSWORD 'password';
CREATE DATABASE tasks_db owner tasks_user ENCODING = 'UTF-8';
