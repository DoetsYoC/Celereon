-- Migratie 023: BEMA-codes koppelen aan bestaande items + nieuwe BEMA-items toevoegen
-- Voer uit NA migratie 022
--
-- BEMA-tarieven zijn GESCHATTE waarden op basis van landelijk gemiddelde 2024.
-- Verifieer en pas aan op basis van uw KZV-contract (Punktwert varieert per regio).
-- De bedragen zijn aanpasbaar via Beheer → Behandeltypen → item bewerken.

-- ─────────────────────────────────────────────────────────────────────────────
-- 1. Bestaande items die zowel GOZ als BEMA kennen → billing_type = 'both'
-- ─────────────────────────────────────────────────────────────────────────────

-- GOZ 0010 ↔ BEMA 01 (Eingehende Untersuchung / Behandler-consult)
UPDATE `treatment_items` SET billing_type='both', bema_code='01', bema_fee=6.30
WHERE goz_code='0010';

-- GOZ 0060 ↔ BEMA 04 (PSI — parodontale screening)
UPDATE `treatment_items` SET billing_type='both', bema_code='04', bema_fee=3.80
WHERE goz_code='0060';

-- GOZ 0030 ↔ BEMA 08 (Vitalitätsprüfung — vitaliteitstest)
-- Let op: in Füllung zit 0030 niet standaard; wordt via 023 toegevoegd
UPDATE `treatment_items` SET billing_type='both', bema_code='08', bema_fee=3.30
WHERE goz_code='0030';

-- GOZ 0080 (Kofferdam in Vorbereitung-groep) is verkeerde code — GOZ 2040 is juist.
-- De Anästhesie-groep heeft ook een 0080 (Oberflächenanästhesie).
-- Alleen de Anästhesie-0080 koppelen aan BEMA 41b:
UPDATE `treatment_items` ti
JOIN treatment_groups tg ON tg.id = ti.group_id
JOIN treatment_types  tt ON tt.id = tg.treatment_type_id
SET ti.billing_type='both', ti.bema_code='41b', ti.bema_fee=3.50
WHERE ti.goz_code='0080'
  AND tg.name_de='Anästhesie'
  AND tt.name_de='Füllung (Komposit)';

-- GOZ 0090 ↔ BEMA 40 (Infiltrationsanästhesie)
UPDATE `treatment_items` SET billing_type='both', bema_code='40', bema_fee=7.50
WHERE goz_code='0090';

-- GOZ 0100 ↔ BEMA 41a (Leitungsanästhesie)
UPDATE `treatment_items` SET billing_type='both', bema_code='41a', bema_fee=9.50
WHERE goz_code='0100';

-- GOZ 4050 ↔ BEMA 107 (Subgingivale reiniging / Zahnstein)
UPDATE `treatment_items` SET billing_type='both', bema_code='107', bema_fee=16.50
WHERE goz_code='4050';

-- GOZ 1200 ↔ BEMA 1020 (Fluoridierung)
UPDATE `treatment_items` SET billing_type='both', bema_code='1020', bema_fee=4.80
WHERE goz_code='1200';

-- GOZ 1040 ↔ BEMA 1040 (Professionele reiniging alle tanden)
UPDATE `treatment_items` SET billing_type='both', bema_code='1040', bema_fee=22.00
WHERE goz_code='1040';

-- ─────────────────────────────────────────────────────────────────────────────
-- 2. Füllung (Komposit) — BEMA-only items toevoegen
--    GKV-patiënten gebruiken BEMA 13a-d (Bulk-techniek) in plaats van GOZ 2060-2090
-- ─────────────────────────────────────────────────────────────────────────────

SET @t_fil = (SELECT id FROM treatment_types WHERE name_de='Füllung (Komposit)' LIMIT 1);
SET @g_res = (SELECT id FROM treatment_groups WHERE treatment_type_id=@t_fil AND name_de='Restauration (Füllung wählen)' LIMIT 1);

-- Bestaande GOZ-vullingen zijn Privat-only
UPDATE treatment_items SET billing_type='goz'
WHERE group_id=@g_res AND goz_code IN ('2060','2070','2080','2090');

-- Nieuwe BEMA-vullingen (GKV Bulk-techniek)
INSERT INTO treatment_items
    (group_id, name_de, name_nl, name_en, goz_code, billing_type, bema_code, bema_fee,
     factor_min, factor_max, factor_default, fee_base,
     is_proposed, is_mandatory, motivation_required, bill_per_tooth, sort_order)
VALUES
    (@g_res, 'Kompositfüllung GKV, einflächig (Bulk)',    'Composietvulling GKV, één vlak (Bulk)',     'Composite GKV, one surface (Bulk)',     '13a', 'bema','13a', 17.00, 1.0,1.0,1.0, 0.00, 1,0,0,1, 15),
    (@g_res, 'Kompositfüllung GKV, zweiflächig (Bulk)',   'Composietvulling GKV, twee vlakken (Bulk)', 'Composite GKV, two surfaces (Bulk)',    '13b', 'bema','13b', 26.50, 1.0,1.0,1.0, 0.00, 0,0,0,1, 16),
    (@g_res, 'Kompositfüllung GKV, dreiflächig (Bulk)',   'Composietvulling GKV, drie vlakken (Bulk)', 'Composite GKV, three surfaces (Bulk)',  '13c', 'bema','13c', 35.50, 1.0,1.0,1.0, 0.00, 0,0,0,1, 17),
    (@g_res, 'Kompositfüllung GKV, vier+ flächig (Bulk)', 'Composietvulling GKV, vier+ vlakken (Bulk)','Composite GKV, four+ surfaces (Bulk)', '13d', 'bema','13d', 44.50, 1.0,1.0,1.0, 0.00, 0,0,0,1, 18);

-- Uitsluitingen voor BEMA-vullingen (onderling exclusief)
SET @i_13a = (SELECT id FROM treatment_items WHERE group_id=@g_res AND goz_code='13a' LIMIT 1);
SET @i_13b = (SELECT id FROM treatment_items WHERE group_id=@g_res AND goz_code='13b' LIMIT 1);
SET @i_13c = (SELECT id FROM treatment_items WHERE group_id=@g_res AND goz_code='13c' LIMIT 1);
SET @i_13d = (SELECT id FROM treatment_items WHERE group_id=@g_res AND goz_code='13d' LIMIT 1);

INSERT INTO treatment_exclusions (item_id, excludes_item_id) VALUES
    (@i_13a, @i_13b), (@i_13a, @i_13c), (@i_13a, @i_13d),
    (@i_13b, @i_13a), (@i_13b, @i_13c), (@i_13b, @i_13d),
    (@i_13c, @i_13a), (@i_13c, @i_13b), (@i_13c, @i_13d),
    (@i_13d, @i_13a), (@i_13d, @i_13b), (@i_13d, @i_13c);

-- ─────────────────────────────────────────────────────────────────────────────
-- 3. Füllung — ontbrekende items toevoegen (GOZ + BEMA)
-- ─────────────────────────────────────────────────────────────────────────────

-- Befund & Diagnose groep: Vitalitätsprüfung (GOZ 0030 / BEMA 08)
SET @g_bef = (SELECT id FROM treatment_groups WHERE treatment_type_id=@t_fil AND name_de='Befund & Diagnose' LIMIT 1);

INSERT INTO treatment_items
    (group_id, name_de, name_nl, name_en, goz_code, billing_type, bema_code, bema_fee,
     factor_min, factor_max, factor_default, fee_base,
     is_proposed, is_mandatory, motivation_required, bill_per_tooth, sort_order,
     suggestion_de, suggestion_nl, suggestion_en)
VALUES
    (@g_bef, 'Vitalitätsprüfung der Pulpa',
             'Vitaliteitstest pulpa',
             'Pulp vitality testing',
             '0030', 'both', '08', 3.30,
             1.00, 3.50, 2.30, ROUND(30*0.0562421,2),
             1, 0, 0, 0, 20,
             'Dokumentiert positiv/negativ/verzögert.', 'Gedocumenteerd positief/negatief/vertraagd.', 'Document positive/negative/delayed.'),

    (@g_bef, 'Indirekte Überkappung',
             'Indirecte overkapping',
             'Indirect pulp capping',
             '2330', 'both', '25', 8.50,
             1.00, 3.50, 2.30, ROUND(90*0.0562421,2),
             0, 0, 1, 1, 30,
             'Nur bei reversibel erkrankter Pulpa ansetzbar.', 'Alleen declarabel bij reversibel aangetaste pulpa.', 'Only billable for reversibly diseased pulp.'),

    (@g_bef, 'Direkte Überkappung',
             'Directe overkapping',
             'Direct pulp capping',
             '2340', 'both', '26', 11.00,
             1.00, 3.50, 2.30, ROUND(100*0.0562421,2),
             0, 0, 1, 1, 40,
             'Nur bei Pulpaexposition durch Karies oder Trauma.', 'Alleen bij pulpablootstelling door cariës of trauma.', 'Only for pulp exposure by caries or trauma.');

-- Vorbereitung groep: Kofferdam code corrigeren naar GOZ 2040
SET @g_vor = (SELECT id FROM treatment_groups WHERE treatment_type_id=@t_fil AND name_de='Vorbereitung' LIMIT 1);

UPDATE treatment_items SET
    goz_code='2040', billing_type='both', bema_code='12', bema_fee=6.50,
    fee_base=ROUND(60*0.0562421,2),
    name_de='Anlegen eines Kofferdams',
    name_nl='Aanbrengen kofferdam',
    name_en='Rubber dam application'
WHERE group_id=@g_vor AND goz_code='0080';

-- Nabehandeling: fluoridierung + okklusion (aan Vorbereitung als afsluiting)
-- Voeg nieuwe groep 'Nabehandlung' toe aan Füllung
INSERT INTO treatment_groups (treatment_type_id, name_de, name_nl, name_en, sort_order)
VALUES (@t_fil, 'Nabehandlung', 'Nabehandeling', 'Post-treatment', 50);

SET @g_nab = LAST_INSERT_ID();

INSERT INTO treatment_items
    (group_id, name_de, name_nl, name_en, goz_code, billing_type, bema_code, bema_fee,
     factor_min, factor_max, factor_default, fee_base,
     is_proposed, is_mandatory, motivation_required, bill_per_tooth, sort_order)
VALUES
    (@g_nab, 'Lokale Fluoridierung nach Füllung',
             'Lokale fluoridering na vulling',
             'Local fluoride after filling',
             '1020', 'both', '1020', 4.80,
             1.00, 3.50, 2.30, ROUND(30*0.0562421,2),
             1, 0, 0, 0, 10),

    (@g_nab, 'Füllungen und ZE kontrolliert / finiert / poliert',
             'Vullingen en KP gecontroleerd / gefinieerd / gepolijst',
             'Fillings and FP checked / finished / polished',
             '2130', 'goz', NULL, NULL,
             1.00, 3.50, 2.30, ROUND(60*0.0562421,2),
             0, 0, 0, 1, 20);

-- ─────────────────────────────────────────────────────────────────────────────
-- 4. Provisorische Füllung toevoegen aan Restauration-groep (alle patiënten)
-- ─────────────────────────────────────────────────────────────────────────────
INSERT INTO treatment_items
    (group_id, name_de, name_nl, name_en, goz_code, billing_type,
     factor_min, factor_max, factor_default, fee_base,
     is_proposed, is_mandatory, motivation_required, bill_per_tooth, sort_order)
VALUES
    (@g_res, 'Provisorische Füllung',
             'Provisorische vulling',
             'Temporary filling',
             '2100', 'both',
             1.00, 3.50, 2.30, ROUND(50*0.0562421,2),
             0, 0, 0, 1, 50);

-- ─────────────────────────────────────────────────────────────────────────────
-- Verificatie
-- SELECT ti.goz_code, ti.billing_type, ti.bema_code, ti.bema_fee, tg.name_de AS groep
-- FROM treatment_items ti
-- JOIN treatment_groups tg ON tg.id = ti.group_id
-- WHERE tg.treatment_type_id = (SELECT id FROM treatment_types WHERE name_de='Füllung (Komposit)')
-- ORDER BY tg.sort_order, ti.sort_order;
-- ─────────────────────────────────────────────────────────────────────────────
