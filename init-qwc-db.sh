#!/bin/bash
set -e

# Script de inicialização do QWC DB
# Força a criação ou atualização do usuário qwc_admin com a senha correta

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<-EOSQL
    -- 1. Cria o usuário se não existir
    DO
    \$do\$
    BEGIN
       IF NOT EXISTS (
          SELECT FROM pg_catalog.pg_roles
          WHERE  rolname = 'qwc_admin') THEN
          CREATE ROLE qwc_admin LOGIN SUPERUSER;
       END IF;
    END
    \$do\$;

    -- 2. O PULO DO GATO: Força a senha correta AGORA, existindo ou não.
    ALTER ROLE qwc_admin WITH PASSWORD 'qwc_admin_password';
    
    -- 3. Garante que é superusuário (para evitar erros de permissão em migrations)
    ALTER ROLE qwc_admin WITH SUPERUSER;

    -- 4. Cria o banco de dados qwc_config_db se não existir
    SELECT 'CREATE DATABASE qwc_config_db OWNER qwc_admin'
    WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'qwc_config_db')\gexec
    
    -- 5. Garante privilégios
    GRANT ALL PRIVILEGES ON DATABASE qwc_config_db TO qwc_admin;
EOSQL