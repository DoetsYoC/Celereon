-- Migratie 022: Verzekeringstype op patiënten + BEMA-velden op declaratietabellen
-- Voer uit via phpMyAdmin of MySQL CLI vóór migratie 023

-- ── patients: verzekeringstype ────────────────────────────────────────────────
ALTER TABLE `patients`
  ADD COLUMN `insurance_type` ENUM('privat','gkv','zusatz') NOT NULL DEFAULT 'privat'
  AFTER `phone`;

-- Alle bestaande patiënten zijn Privat (app was GOZ-only)
UPDATE `patients` SET `insurance_type` = 'privat';

-- ── treatment_items: billing systeem + BEMA-velden ────────────────────────────
ALTER TABLE `treatment_items`
  ADD COLUMN `billing_type` ENUM('goz','bema','both') NOT NULL DEFAULT 'goz' AFTER `goz_code`,
  ADD COLUMN `bema_code`    VARCHAR(10)  DEFAULT NULL AFTER `billing_type`,
  ADD COLUMN `bema_fee`     DECIMAL(8,2) DEFAULT NULL AFTER `bema_code`;

-- Alle bestaande items zijn GOZ
UPDATE `treatment_items` SET `billing_type` = 'goz';

-- ── session_codes: billing systeem ────────────────────────────────────────────
ALTER TABLE `session_codes`
  ADD COLUMN `billing_type` ENUM('goz','bema') NOT NULL DEFAULT 'goz' AFTER `goz_code`;

-- Alle bestaande session_codes zijn GOZ
UPDATE `session_codes` SET `billing_type` = 'goz';

-- ── Verificatie ───────────────────────────────────────────────────────────────
-- SELECT column_name, column_type FROM information_schema.columns
-- WHERE table_schema = DATABASE()
--   AND table_name IN ('patients','treatment_items','session_codes')
--   AND column_name IN ('insurance_type','billing_type','bema_code','bema_fee')
-- ORDER BY table_name, column_name;
