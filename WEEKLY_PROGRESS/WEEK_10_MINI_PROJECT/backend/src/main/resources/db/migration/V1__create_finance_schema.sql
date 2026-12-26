CREATE TABLE academic_years (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    code VARCHAR(32) NOT NULL UNIQUE,
    name VARCHAR(64) NOT NULL UNIQUE
);

CREATE TABLE classes (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    academic_year_id BIGINT NOT NULL,
    name VARCHAR(32) NOT NULL,
    CONSTRAINT fk_classes_academic_year
        FOREIGN KEY (academic_year_id) REFERENCES academic_years(id),
    CONSTRAINT uq_classes_year_name UNIQUE (academic_year_id, name)
);

CREATE TABLE admins (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    email VARCHAR(254) NOT NULL UNIQUE,
    password_hash VARCHAR(100) NOT NULL,
    enabled BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE students (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    class_id BIGINT NOT NULL,
    name VARCHAR(160) NOT NULL,
    register_number VARCHAR(64) NOT NULL UNIQUE,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_students_class
        FOREIGN KEY (class_id) REFERENCES classes(id)
);

CREATE TABLE events (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    academic_year_id BIGINT NOT NULL,
    name VARCHAR(160) NOT NULL,
    description TEXT NOT NULL,
    event_date DATE NOT NULL,
    participation_fee DECIMAL(12, 2) NOT NULL,
    budget DECIMAL(12, 2) NOT NULL,
    status VARCHAR(32) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_events_academic_year
        FOREIGN KEY (academic_year_id) REFERENCES academic_years(id),
    CONSTRAINT ck_events_fee_nonnegative CHECK (participation_fee >= 0),
    CONSTRAINT ck_events_budget_nonnegative CHECK (budget >= 0)
);

CREATE TABLE event_classes (
    event_id BIGINT NOT NULL,
    class_id BIGINT NOT NULL,
    PRIMARY KEY (event_id, class_id),
    CONSTRAINT fk_event_classes_event
        FOREIGN KEY (event_id) REFERENCES events(id),
    CONSTRAINT fk_event_classes_class
        FOREIGN KEY (class_id) REFERENCES classes(id)
);

CREATE TABLE event_participants (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    event_id BIGINT NOT NULL,
    student_id BIGINT NOT NULL,
    class_id BIGINT NOT NULL,
    expected_amount DECIMAL(12, 2) NOT NULL,
    CONSTRAINT fk_participants_event
        FOREIGN KEY (event_id) REFERENCES events(id),
    CONSTRAINT fk_participants_student
        FOREIGN KEY (student_id) REFERENCES students(id),
    CONSTRAINT fk_participants_class
        FOREIGN KEY (class_id) REFERENCES classes(id),
    CONSTRAINT uq_event_participant UNIQUE (event_id, student_id),
    CONSTRAINT ck_participant_expected_nonnegative CHECK (expected_amount >= 0)
);

CREATE TABLE payments (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    participant_id BIGINT NOT NULL,
    amount DECIMAL(12, 2) NOT NULL,
    payment_date DATE NOT NULL,
    method VARCHAR(32) NOT NULL,
    status VARCHAR(32) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_payments_participant
        FOREIGN KEY (participant_id) REFERENCES event_participants(id),
    CONSTRAINT ck_payments_amount_positive CHECK (amount > 0)
);

CREATE TABLE receipts (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    payment_id BIGINT NOT NULL UNIQUE,
    receipt_number VARCHAR(48) NOT NULL UNIQUE,
    issued_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_receipts_payment
        FOREIGN KEY (payment_id) REFERENCES payments(id)
);

CREATE TABLE expenses (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    event_id BIGINT NOT NULL,
    category VARCHAR(48) NOT NULL,
    description VARCHAR(500) NOT NULL,
    amount DECIMAL(12, 2) NOT NULL,
    expense_date DATE NOT NULL,
    method VARCHAR(32) NOT NULL,
    receipt_reference VARCHAR(512) NOT NULL DEFAULT '',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_expenses_event
        FOREIGN KEY (event_id) REFERENCES events(id),
    CONSTRAINT ck_expenses_amount_positive CHECK (amount > 0)
);

CREATE INDEX ix_students_class_active ON students(class_id, active);
CREATE INDEX ix_events_year_date ON events(academic_year_id, event_date);
CREATE INDEX ix_participants_student ON event_participants(student_id);
CREATE INDEX ix_participants_class ON event_participants(class_id);
CREATE INDEX ix_payments_status_date ON payments(status, payment_date);
CREATE INDEX ix_payments_participant ON payments(participant_id, payment_date);
CREATE INDEX ix_expenses_event_date ON expenses(event_id, expense_date);

INSERT INTO academic_years (code, name) VALUES
    ('YEAR_2', '2nd Year'),
    ('YEAR_3', '3rd Year');

INSERT INTO classes (academic_year_id, name)
SELECT academic_years.id, class_names.name
FROM academic_years
CROSS JOIN (
    SELECT 'CSE-A' AS name
    UNION ALL SELECT 'CSE-B'
    UNION ALL SELECT 'CSE-C'
) AS class_names;
