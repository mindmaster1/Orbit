-- Hibernate 7 (Spring Boot 4.1.x) maps UUID to BINARY(16).
-- The Spring Modulith 2.1.1 appendix DDL still shows VARCHAR(36); align with the
-- actual entity mapping (@Column(length = 16)) instead.
ALTER TABLE event_publication
    MODIFY COLUMN id BINARY(16) NOT NULL;

ALTER TABLE event_publication_archive
    MODIFY COLUMN id BINARY(16) NOT NULL;
