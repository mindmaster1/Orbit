-- Environment bootstrap only. Real domain schema starts at V2.
CREATE TABLE app_metadata (
    meta_key   VARCHAR(100) NOT NULL PRIMARY KEY,
    meta_value VARCHAR(500) NOT NULL,
    created_at TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;

INSERT INTO app_metadata (meta_key, meta_value)
VALUES ('schema_bootstrap', 'v1');
