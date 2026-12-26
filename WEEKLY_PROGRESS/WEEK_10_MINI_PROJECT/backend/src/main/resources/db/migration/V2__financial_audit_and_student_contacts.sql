ALTER TABLE students
    ADD COLUMN email VARCHAR(254) NULL;

ALTER TABLE students
    ADD COLUMN phone_number VARCHAR(32) NULL;

ALTER TABLE payments
    ADD COLUMN class_vice_name VARCHAR(160) NOT NULL DEFAULT '';

ALTER TABLE payments
    ADD COLUMN transaction_reference VARCHAR(128) NULL;

ALTER TABLE payments
    ADD CONSTRAINT uq_payments_transaction_reference
        UNIQUE (transaction_reference);

CREATE TABLE audit_logs (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    admin_email VARCHAR(254) NOT NULL,
    action VARCHAR(64) NOT NULL,
    entity_type VARCHAR(64) NOT NULL,
    entity_id BIGINT NOT NULL,
    details VARCHAR(1000) NOT NULL DEFAULT '',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX ix_audit_logs_entity_created
    ON audit_logs(entity_type, entity_id, created_at);
