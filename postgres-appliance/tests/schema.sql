CREATE EXTENSION pg_repack; /* the upgrade script must delete it before running pg_upgrade --check! */

CREATE DATABASE test_db;
\c test_db

CREATE UNLOGGED TABLE "bAr" ("bUz" INTEGER);
ALTER TABLE "bAr" ALTER COLUMN "bUz" SET STATISTICS 500;
INSERT INTO "bAr" SELECT * FROM generate_series(1, 100000);

CREATE TABLE users (
    id          BIGSERIAL PRIMARY KEY,
    username    VARCHAR(50) NOT NULL,
    email       VARCHAR(100) NOT NULL,
    age         INT NOT NULL,
    status      VARCHAR(20) NOT NULL,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO users (username, email, age, status, created_at)
SELECT
    'user_' || i,
    'user_' || i || '@example.com',
    (random() * 60 + 18)::int,
    (ARRAY['active', 'inactive', 'pending'])[floor(random() * 3 + 1)],
    NOW() - (random() * interval '365 days')
FROM generate_series(1, 5000000) AS s(i);
