-- Migratie 027: Füllung-workflow compleet maken (issue 73)
-- Voegt ontbrekend item toe uit klinische werkwijze PDF:
--   GOZ 2030 / BEMA 12 — Matritze + Keile (Besondere Maßnahmen)

SET @t_fil = (SELECT id FROM treatment_types WHERE name_de='Füllung (Komposit)' LIMIT 1);
SET @g_vor = (SELECT id FROM treatment_groups WHERE treatment_type_id=@t_fil AND name_de='Vorbereitung' LIMIT 1);

INSERT INTO treatment_items
    (group_id, name_de, name_nl, name_en, goz_code, billing_type, bema_code, bema_fee,
     factor_min, factor_max, factor_default, fee_base,
     is_proposed, is_mandatory, motivation_required, bill_per_tooth, sort_order,
     suggestion_de, suggestion_nl, suggestion_en)
VALUES
    (@g_vor,
     'Besondere Maßnahmen beim Präparieren (Matritze, Keile)',
     'Bijzondere maatregelen bij prepareren (matrix, wiggen)',
     'Special measures during cavity preparation (matrix, wedges)',
     '2030', 'both', '12', 6.50,
     1.00, 3.50, 2.30, ROUND(50 * 0.0562421, 2),
     0, 0, 0, 1, 15,
     'Matritze und Keile als Formgebungshilfe; auch Beseitigung störenden Gewebes (BEMA 12).',
     'Matrix en wiggen als vormmiddel; ook verwijdering storend weefsel (BEMA 12).',
     'Matrix and wedges for form; also removal of interfering tissue (BEMA 12).');
