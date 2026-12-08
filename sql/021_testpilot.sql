-- Testpilot: begeleide feedbacksessies per behandeling
-- Voer uit via phpMyAdmin of MySQL CLI

CREATE TABLE IF NOT EXISTS `testpilot_sessions` (
    `id`              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `token`           VARCHAR(64)  NOT NULL,
    `user_id`         INT UNSIGNED NOT NULL,
    `tester_name`     VARCHAR(100) NOT NULL,
    `practice_id`     INT UNSIGNED DEFAULT NULL,
    `practice_name`   VARCHAR(120) DEFAULT NULL,
    `treatment_type`  VARCHAR(80)  DEFAULT NULL,
    `appointment_id`  INT UNSIGNED DEFAULT NULL,
    `started_at`      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `completed_at`    DATETIME     DEFAULT NULL,
    `overall_rating`  TINYINT UNSIGNED DEFAULT NULL,
    `improve_text`    TEXT         DEFAULT NULL,
    `works_well_text` TEXT         DEFAULT NULL,
    UNIQUE KEY `uq_token` (`token`),
    INDEX `idx_user`     (`user_id`),
    INDEX `idx_practice` (`practice_id`),
    INDEX `idx_appt`     (`appointment_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `testpilot_step_responses` (
    `id`          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `token`       VARCHAR(64)  NOT NULL,
    `step_num`    TINYINT UNSIGNED NOT NULL,
    `step_key`    VARCHAR(40)  NOT NULL,
    `rating`      TINYINT UNSIGNED DEFAULT NULL,
    `comment`     TEXT         DEFAULT NULL,
    `has_problem` TINYINT(1)   NOT NULL DEFAULT 0,
    `saved_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_token` (`token`),
    INDEX `idx_step`  (`token`, `step_num`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
