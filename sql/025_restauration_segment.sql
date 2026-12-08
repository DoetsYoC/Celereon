-- Migratie 025: Restauration (Füllung wählen) als segmentgroep instellen
-- Hierdoor worden de vulling-opties als radiobuttons weergegeven
-- zodat je makkelijk van keuze kunt wisselen (klik gewoon een ander vlak aan).

SET @t_fil = (SELECT id FROM treatment_types WHERE name_de='Füllung (Komposit)' LIMIT 1);

UPDATE treatment_groups
SET is_segment        = 1,
    segment_label_de  = 'Anzahl Flächen',
    segment_label_nl  = 'Aantal vlakken',
    segment_label_en  = 'Number of surfaces'
WHERE treatment_type_id = @t_fil
  AND name_de = 'Restauration (Füllung wählen)';
