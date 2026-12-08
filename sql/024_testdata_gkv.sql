-- Testdata: helft van de patiënten instellen als GKV
-- Alleen patiënten zonder afgesloten afspraken worden aangepast.

UPDATE patients
SET insurance_type = 'gkv'
WHERE id % 2 = 0
  AND NOT EXISTS (
      SELECT 1 FROM appointments a
      WHERE a.patient_id = patients.id
        AND a.status = 'completed'
  );
