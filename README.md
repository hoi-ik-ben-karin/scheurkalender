# Scheurkalender

Een iPhone-app voor een digitale scheurkalender met verjaardagen, artiesten en historische Top 40-hits.

## Functionaliteit

- Blader per dag met **Vorige** en **Scheur af**, met een korte pagina-animatie.
- Bekijk verjaardagen op maand en dag, zodat ze elk jaar terugkomen.
- Toon artiesten met een foto, fotonaamsvermelding, licentie en bronnen.
- Kies een kalenderjaar en toon op elke dag alle historische nummer 1-hits met dezelfde maand en dag uit 1965–1989, elk met de volledige historische datum. Dit werkt dus ook voor dagen in 2027.
- Gebruik **Vandaag** om terug te keren naar de huidige datum.

De negen opgegeven verjaardagen staan in `Scheurkalender/Resources/birthdays.json`. Het bestand `artists.json` is bewust nog leeg: er zijn nog geen ongeverifieerde geboortegegevens of foto's zonder gebruiksrechten toegevoegd. `top40hits.json` bevat de volledige weekreeks voor 1965–1989.

## Gegevens toevoegen

### Artiesten

Elk object in `artists.json` heeft deze velden:

| Veld | Betekenis |
| --- | --- |
| `id` | Unieke, stabiele identificatie |
| `name` | Naam van de artiest |
| `month` en `day` | Geboortedatum zonder jaar |
| `sourceURL` | Betrouwbare bron voor de geboortedatum |
| `imageURL` | Directe URL naar de foto |
| `imageCredit` | Vereiste naamsvermelding van de foto |
| `imageLicense` | Naam van de licentie |
| `imageSourceURL` | Pagina met de foto en licentievoorwaarden |

Gebruik alleen foto's waarvan de licentie hergebruik in deze app toestaat en neem de voorgeschreven naamsvermelding over.

### Top 40-hits

`top40hits.json` bevat 1.305 opeenvolgende zaterdagen van 1965 tot en met 1989: 1.292 weken met een nummer 1 en 13 weken waarin geen Top 40 verscheen. Een gewone hit heeft de velden `id`, `year`, `month`, `day`, `kind` (`number-one`), `title`, `artist` en `sourceURL`. Een week zonder lijst heeft `kind` (`no-chart`) en `note` in plaats van `title` en `artist`, zodat die week niet als ontbrekende gegevens of als hit wordt getoond.

De datum is de exacte kalenderdag van de weeklijst. De app zoekt op maand en dag, onafhankelijk van het gekozen kalenderjaar en de weekdag. Alle passende items met `kind` `number-one` uit 1965–1989 worden getoond, met hun eigen historische datum. Weken met `kind` `no-chart` worden niet als hit getoond. Hitnoteringen linken naar de officiële weekpagina op `top40.nl`; weken zonder lijst linken naar de Nederlandse Wikipedia-jaarlijst die expliciet “Geen Top 40 verschenen” vermeldt.

De Nederlandse Wikipedia-jaarlijsten vormden de basis voor de volledige namen. Afwijkende noteringen en jaargrenzen zijn gericht gecontroleerd tegen de officiële Top 40-weekpagina’s. Daarbij zijn onder meer de noteringen van 5 en 12 oktober 1974 en 28 januari 1978 gecorrigeerd en het typfoutje in `Orinoco Flow (Sail Away)` hersteld. De weeknummers in de bronlinks zijn de officiële Top 40-weeknummers, niet de ISO-weeknummers.

## Openen in Xcode

1. Open `Scheurkalender.xcodeproj` in Xcode 16 of nieuwer.
2. Kies een iPhone-simulator en start de app.
3. Kies **Product > Test** om de unit tests uit te voeren.

De app gebruikt SwiftUI, heeft geen externe dependencies en ondersteunt iOS 17 of nieuwer. Voor installatie op een fysieke iPhone is een Apple-ontwikkelteam in de signing-instellingen nodig.

## Webversie

De map `docs/` bevat dezelfde kalender als webapp, zonder dependencies of buildstap. Op een iPhone zet je hem via Safari met **Deel > Zet op beginscherm** als app op het beginscherm. Na het eerste bezoek werkt hij ook offline.

Lokaal bekijken: `python3 -m http.server 8765 --directory docs` en open `http://localhost:8765`.

De gegevens in `docs/data/` zijn een kopie van `Scheurkalender/Resources/`. Werk na een wijziging beide bij. De serviceworker gebruikt een nieuwe cacheversie wanneer de gegevens of de app veranderen, zodat ook de offline webapp de update krijgt:

```bash
cp Scheurkalender/Resources/*.json docs/data/
```
