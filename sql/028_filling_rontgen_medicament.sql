-- Migratie 028: Röntgen-groep + Medicament toevoegen aan Füllung (issue 73)
--
-- Röntgen:   bitewing/periapicaal en OPG worden regelmatig gemaakt
--            tijdens een vullingsafspraak om cariësdiepte te beoordelen.
-- Medicament: GOZ 4020 / BEMA 105 bij toevallige vondst (aphte, drukplek).
--
-- Röntgen-groep als segmentgroep: keuze tussen Zahnfilm en OPG.
-- Tarieven zijn schattingen — aanpasbaar via Beheer → Behandeltypen.

SET @t_fil = (SELECT id FROM treatment_types WHERE name_de = 'Füllung (Komposit)' LIMIT 1);
SET @g_bef = (SELECT id FROM treatment_groups WHERE treatment_type_id = @t_fil AND name_de = 'Befund & Diagnose' LIMIT 1);

-- ─────────────────────────────────────────────────────────────────────────────
-- 1. Röntgen-groep (sort_order 12, tussen Befund=10 en Anästhesie=15)
-- ─────────────────────────────────────────────────────────────────────────────
INSERT INTO treatment_groups
    (treatment_type_id, name_de, name_nl, name_en, sort_order,
     is_segment, segment_label_de, segment_label_nl, segment_label_en)
VALUES
    (@t_fil,
     'Röntgen', 'Röntgen', 'X-ray',
     12,
     1,
     'Art der Aufnahme', 'Soort opname', 'Type of X-ray');

SET @g_rtg = LAST_INSERT_ID();

-- Zahnfilm / Bissflügel (1-2 Aufnahmen) — meest gebruikelijk bij vulling
INSERT INTO treatment_items
    (group_id, name_de, name_nl, name_en, goz_code, billing_type, bema_code, bema_fee,
     factor_min, factor_max, factor_default, fee_base,
     button_label_de, button_label_nl, button_label_en,
     is_proposed, is_mandatory, motivation_required, bill_per_tooth, sort_order,
     suggestion_de, suggestion_nl, suggestion_en)
VALUES
    (@g_rtg,
     'Zahnfilm / Bissflügel (1–2 Aufnahmen)',
     'Röntgenfoto / bitewing (1–2 opnamen)',
     'Periapical / bitewing film (1–2 exposures)',
     'Ä5000', 'both', 'Ä925a', 9.00,
     1.00, 3.50, 2.30, 5.00,
     'Zahnfilm', 'Röntgenfoto', 'X-ray film',
     1, 0, 0, 0, 10,
     'Periapikaler Film oder Bissflügel, 1–2 Aufnahmen (BEMA Ä925a).',
     'Periapicale film of bitewing, 1–2 opnamen (BEMA Ä925a).',
     'Periapical or bitewing film, 1–2 exposures (BEMA Ä925a).');

-- Zahnfilm (3–5 Aufnahmen) — bij uitgebreidere situatie
INSERT INTO treatment_items
    (group_id, name_de, name_nl, name_en, goz_code, billing_type, bema_code, bema_fee,
     factor_min, factor_max, factor_default, fee_base,
     button_label_de, button_label_nl, button_label_en,
     is_proposed, is_mandatory, motivation_required, bill_per_tooth, sort_order,
     suggestion_de, suggestion_nl, suggestion_en)
VALUES
    (@g_rtg,
     'Zahnfilm / Bissflügel (3–5 Aufnahmen)',
     'Röntgenfoto / bitewing (3–5 opnamen)',
     'Periapical / bitewing film (3–5 exposures)',
     'Ä5000', 'both', 'Ä925b', 14.50,
     1.00, 3.50, 2.30, 5.00,
     '3–5 Aufn.', '3–5 opn.', '3–5 exp.',
     0, 0, 0, 0, 20,
     'Bis 5 periapikale Filme oder Bissflügel in einer Sitzung (BEMA Ä925b).',
     'Tot 5 periapicale films of bitewings in één zitting (BEMA Ä925b).',
     'Up to 5 periapical or bitewing films in one session (BEMA Ä925b).');

-- OPG — panoramafoto
INSERT INTO treatment_items
    (group_id, name_de, name_nl, name_en, goz_code, billing_type, bema_code, bema_fee,
     factor_min, factor_max, factor_default, fee_base,
     button_label_de, button_label_nl, button_label_en,
     is_proposed, is_mandatory, motivation_required, bill_per_tooth, sort_order,
     suggestion_de, suggestion_nl, suggestion_en)
VALUES
    (@g_rtg,
     'Orthopantomogramm (OPG)',
     'Panoramafoto (OPG)',
     'Panoramic X-ray (OPG)',
     'Ä5004', 'both', 'Ä935d', 24.00,
     1.00, 3.50, 2.30, 12.00,
     'OPG', 'OPG', 'OPG',
     0, 0, 0, 0, 30,
     'Panoramaaufnahme des gesamten Kiefers (BEMA Ä935d / GOZ Ä5004).',
     'Panoramafoto van het volledige gebit (BEMA Ä935d / GOZ Ä5004).',
     'Full jaw panoramic X-ray (BEMA Ä935d / GOZ Ä5004).');

-- Uitsluitingsregels: Zahnfilm 1-2 en 3-5 sluiten elkaar uit
SET @i_rtg1 = (SELECT id FROM treatment_items WHERE group_id = @g_rtg AND bema_code = 'Ä925a' LIMIT 1);
SET @i_rtg2 = (SELECT id FROM treatment_items WHERE group_id = @g_rtg AND bema_code = 'Ä925b' LIMIT 1);
SET @i_rtg3 = (SELECT id FROM treatment_items WHERE group_id = @g_rtg AND bema_code = 'Ä935d' LIMIT 1);

INSERT INTO treatment_exclusions (item_id, excludes_item_id) VALUES
    (@i_rtg1, @i_rtg2), (@i_rtg1, @i_rtg3),
    (@i_rtg2, @i_rtg1), (@i_rtg2, @i_rtg3),
    (@i_rtg3, @i_rtg1), (@i_rtg3, @i_rtg2);

-- ─────────────────────────────────────────────────────────────────────────────
-- 2. Medicament slijmvlies toevoegen aan Befund & Diagnose
-- ─────────────────────────────────────────────────────────────────────────────
INSERT INTO treatment_items
    (group_id, name_de, name_nl, name_en, goz_code, billing_type, bema_code, bema_fee,
     factor_min, factor_max, factor_default, fee_base,
     is_proposed, is_mandatory, motivation_required, bill_per_tooth, sort_order,
     suggestion_de, suggestion_nl, suggestion_en)
VALUES
    (@g_bef,
     'Medikamentöse Behandlung der Mundschleimhaut',
     'Medicamenteuze behandeling mondslijmvlies',
     'Medicinal treatment of oral mucosa',
     '4020', 'both', '105', 4.20,
     1.00, 3.50, 2.30, ROUND(50 * 0.0562421, 2),
     0, 0, 1, 0, 50,
     'Medikament auftragen oder einbringen, z.B. bei Aphthe oder Druckstelle. Mittel dokumentieren.',
     'Medicament aanbrengen of inbrengen, bijv. bij aphte of drukplek. Middel documenteren.',
     'Apply or introduce medication, e.g. for aphtha or pressure sore. Document the agent used.');
