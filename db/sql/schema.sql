-- ReelDock MySQL schema (standalone)
-- Database: reeldock  |  Port on host: 3308

CREATE DATABASE IF NOT EXISTS reeldock;
USE reeldock;

-- members: campus borrowers (students / staff)
CREATE TABLE IF NOT EXISTS members (
    id            BIGINT AUTO_INCREMENT PRIMARY KEY,          -- primary key
    campus_id     VARCHAR(40)  NOT NULL,                      -- unique / candidate key
    display_name  VARCHAR(120) NOT NULL,
    mail          VARCHAR(160) NOT NULL,                      -- alternate unique key
    programme     VARCHAR(60)  NOT NULL,
    cohort        VARCHAR(20)  NOT NULL,
    created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_members_campus (campus_id),
    UNIQUE KEY uq_members_mail (mail),
    INDEX idx_members_programme (programme),
    INDEX idx_members_cohort (cohort)
);

-- kits: camera / audio / light / grip / drone units
CREATE TABLE IF NOT EXISTS kits (
    id              BIGINT AUTO_INCREMENT PRIMARY KEY,
    tag             VARCHAR(40)  NOT NULL,                    -- unique business key
    label           VARCHAR(120) NOT NULL,
    kind            ENUM('CAMERA','AUDIO','LIGHT','GRIP','DRONE') NOT NULL,
    serial          VARCHAR(60)  NOT NULL,                    -- alternate unique key
    bay             VARCHAR(40)  NOT NULL,
    day_rate_cents  INT          NOT NULL,
    status          ENUM('READY','OUT','SERVICE') NOT NULL DEFAULT 'READY',
    UNIQUE KEY uq_kits_tag (tag),
    UNIQUE KEY uq_kits_serial (serial),
    INDEX idx_kits_kind_status (kind, status),
    INDEX idx_kits_bay (bay),
    CONSTRAINT chk_kits_rate CHECK (day_rate_cents >= 0)
);

-- loans: who borrowed which kit (composite uniqueness not forced; business allows history)
CREATE TABLE IF NOT EXISTS loans (
    id           BIGINT AUTO_INCREMENT PRIMARY KEY,
    member_id    BIGINT NOT NULL,                             -- foreign key
    kit_id       BIGINT NOT NULL,                             -- foreign key
    taken_at     DATETIME NOT NULL,
    due_at       DATETIME NOT NULL,
    returned_at  DATETIME NULL,
    locker_pin   VARCHAR(6)  NOT NULL,
    status       ENUM('OPEN','RETURNED','LATE') NOT NULL DEFAULT 'OPEN',
    note         VARCHAR(240) NULL,
    INDEX idx_loans_kit_status (kit_id, status),
    INDEX idx_loans_member_status (member_id, status),
    INDEX idx_loans_due (due_at),
    CONSTRAINT fk_loans_member FOREIGN KEY (member_id) REFERENCES members(id),
    CONSTRAINT fk_loans_kit    FOREIGN KEY (kit_id)    REFERENCES kits(id),
    CONSTRAINT chk_loans_window CHECK (due_at > taken_at)
);

-- productions: student cuts linked to owner + optional kit
CREATE TABLE IF NOT EXISTS productions (
    id           BIGINT AUTO_INCREMENT PRIMARY KEY,
    slug         VARCHAR(80)  NOT NULL,                       -- unique candidate key
    title        VARCHAR(160) NOT NULL,
    kind         ENUM('SHORT','DOC','PODCAST','VR') NOT NULL,
    owner_id     BIGINT NOT NULL,
    kit_id       BIGINT NULL,
    runtime_sec  INT NOT NULL,
    cut_status   ENUM('DRAFT','REVIEW','LOCKED') NOT NULL DEFAULT 'DRAFT',
    payload      JSON NOT NULL,                               -- flexible crew/codec card
    created_at   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_productions_slug (slug),
    INDEX idx_productions_owner (owner_id),
    INDEX idx_productions_kind_status (kind, cut_status),
    CONSTRAINT fk_productions_owner FOREIGN KEY (owner_id) REFERENCES members(id),
    CONSTRAINT fk_productions_kit   FOREIGN KEY (kit_id)   REFERENCES kits(id),
    CONSTRAINT chk_productions_runtime CHECK (runtime_sec >= 0)
);

-- reviews: star ratings on productions
CREATE TABLE IF NOT EXISTS reviews (
    id             BIGINT AUTO_INCREMENT PRIMARY KEY,
    production_id  BIGINT NOT NULL,
    member_id      BIGINT NOT NULL,
    stars          INT NOT NULL,
    body           VARCHAR(400) NOT NULL,
    posted_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_reviews_production (production_id),
    INDEX idx_reviews_stars (stars),
    CONSTRAINT fk_reviews_production FOREIGN KEY (production_id) REFERENCES productions(id),
    CONSTRAINT fk_reviews_member     FOREIGN KEY (member_id)     REFERENCES members(id),
    CONSTRAINT chk_reviews_stars CHECK (stars BETWEEN 1 AND 5)
);

-- audit log filled by triggers
CREATE TABLE IF NOT EXISTS loan_audit (
    id            BIGINT AUTO_INCREMENT PRIMARY KEY,
    loan_id       BIGINT NOT NULL,
    old_status    VARCHAR(20) NULL,
    new_status    VARCHAR(20) NOT NULL,
    changed_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_loan_audit_loan (loan_id)
);
