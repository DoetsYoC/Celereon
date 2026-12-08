-- Migratie 026: Korte knoplabels voor BEMA-vullingen + Provisorische vulling apart

SET @t_fil = (SELECT id FROM treatment_types WHERE name_de='Füllung (Komposit)' LIMIT 1);
SET @g_res = (SELECT id FROM treatment_groups WHERE treatment_type_id=@t_fil AND name_de='Restauration (Füllung wählen)' LIMIT 1);

-- Korte labels voor de segmentknopppen
UPDATE treatment_items SET
    button_label_de='1 Fläche',   button_label_nl='1 vlak',    button_label_en='1 surface'
WHERE group_id=@g_res AND goz_code='13a';

UPDATE treatment_items SET
    button_label_de='2 Flächen',  button_label_nl='2 vlakken', button_label_en='2 surfaces'
WHERE group_id=@g_res AND goz_code='13b';

UPDATE treatment_items SET
    button_label_de='3 Flächen',  button_label_nl='3 vlakken', button_label_en='3 surfaces'
WHERE group_id=@g_res AND goz_code='13c';

UPDATE treatment_items SET
    button_label_de='4+ Flächen', button_label_nl='4+ vlakken', button_label_en='4+ surfaces'
WHERE group_id=@g_res AND goz_code='13d';

-- Provisorische vulling naar eigen groep verplaatsen
INSERT INTO treatment_groups (treatment_type_id, name_de, name_nl, name_en, sort_order)
VALUES (@t_fil, 'Provisorium', 'Provisorium', 'Provisional', 25);

SET @g_prov = LAST_INSERT_ID();

UPDATE treatment_items
SET group_id = @g_prov
WHERE group_id = @g_res AND goz_code = '2100';
