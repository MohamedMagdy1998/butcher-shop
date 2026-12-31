\getenv app_password APP_DB_PASSWORD
CREATE ROLE butcher_app LOGIN PASSWORD :'app_password';
GRANT CONNECT ON DATABASE butcher_shop TO butcher_app;
GRANT USAGE, CREATE ON SCHEMA public TO butcher_app;
