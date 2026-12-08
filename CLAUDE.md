# Celereon (repo: EasyDent)

Webapplicatie voor tandartspraktijken: praktijkvoering en declaratie.
Eerste testcase: de Duitse markt (Dein Dental). Eigenaar: Sabine Doets.

## Taal
- Antwoord altijd in het Nederlands.
- Code-commentaar en commitberichten mogen Engels of Nederlands zijn.

## Techniek
- PHP met een MySQL-database, geen framework.
- Databaseschema via genummerde migraties in `/sql` (`001_...` t/m `028_...`).
- Installatie: `setup/install.php`.
- Taalbestanden: `config/lang/nl.php`, `config/lang/de.php`, `config/lang/en.php`.
- Belangrijkste schermen: `agenda.php`, `behandeling.php` + `behandeling.js`
  (behandelscherm), `dental_chart.js` (klikbare tandkaart, FDI-nummering, tablet),
  `admin/` (patiënten, praktijken, gebruikers, behandeltypes en -items).
- Inloggen: wachtwoord, plus pincode per behandelaar (`auth/`).
- Feedback- en testpilot-widget: `config/feedback_widget.php`,
  `config/testpilot_widget.php`, `feedback_submit.php`. Feedback wordt een GitHub-issue.

## Werkafspraken
- Databasewijziging = altijd een NIEUWE genummerde migratie in `/sql`
  (volgende nummer: 029). Bestaande migraties nooit aanpassen.
  Begin elke migratie met een commentaarregel: wat ze doet en eventuele afhankelijkheden.
- UI-teksten altijd via de taalbestanden, in alle drie de talen (nl/de/en).
  Nooit hardcoded tekst in PHP of JS.
- Geen echte patiëntgegevens: alleen testdata.
- Geen wachtwoorden, tokens of inhoud van `.env` / `config/config.php` in code,
  chats, commits of andere bestanden. Die twee bestanden staan in `.gitignore`.
- Declaratieregels (GOZ/BEMA): bij twijfel NIET invullen. Markeer het als aanname
  (commentaar `// AANNAME:` of `-- AANNAME:`) en meld het.
  Let op: de BEMA-tarieven in `023_bema_seed.sql` zijn schattingen
  (landelijk gemiddelde 2024) en nog niet geverifieerd.
- Na een PHP-wijziging: `php -l <bestand>` voor een syntaxcheck.
- Werk per GitHub-issue (repo `DoetsYoC/Easydent`) en noem het issuenummer
  in het commitbericht, bijvoorbeeld `ISSUE-73: ...`.

## Deployment
- Testomgeving: https://www.europeandentalgroup.eu/easydent/
- De upload naar de webserver gaat handmatig (geen deploy-script).
  Nieuwe migraties worden daar met de hand uitgevoerd via phpMyAdmin.
- Houd Git gelijk met wat er op de server staat: eerst committen en pushen,
  daarna uploaden.
- `setup/` (install, testbehandelaars aanmaken) hoort niet bereikbaar te zijn
  op de server na de installatie.

## Niet committen
- Tijdelijke bestanden zoals `C:Tempitems.json` en `tmp_*.pdf`.

## Stand van zaken (8 december 2026)
- Laatste commit in Git: 28 april 2026 (migraties 012–018).
- Op de webserver staat een NIEUWERE versie: geüpload op 4 mei 2026.
  `behandeling.js` op de server is identiek aan de lokale werkkopie.
- Nog niet gecommit (lokaal, versie van 4 mei): wijzigingen in `admin/`,
  `agenda.php`, `behandeling.*` en de taalbestanden; `config/testpilot_widget.php`;
  migraties 021–028 (testpilot, BEMA/verzekeringstype, vulling-workflow issue 73).
- Eerste stap: deze werkkopie committen als "versie webserver 4 mei 2026" en pushen.
- Daarna:
  - issue 73 (vulling-workflow: anesthesie/röntgen/medicatie) afronden en testen
    met een PKV- en een GKV-testpatiënt;
  - de BEMA-tarieven verifiëren.
- Nog onzeker: of de wijzigingen van 4 mei na 08:48 (taalbestanden, admin
  treatment-edit, migraties 027/028) ook op de server staan, en welke migraties
  op de serverdatabase zijn uitgevoerd.
