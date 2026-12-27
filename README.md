# Scheurkalender

Een iPhone-app voor een digitale scheurkalender met verjaardagen, artiesten en historische Top 40-hits.

## Functionaliteit

- Blader per dag met **Vorige** en **Scheur af**, met een korte pagina-animatie.
- Bekijk verjaardagen op maand en dag, zodat ze elk jaar terugkomen.
- Toon artiesten met een foto, fotonaamsvermelding, licentie en bronnen.
- Kies een kalenderjaar en toon op zaterdag de nummer 1-hit van die exacte datum. Top 40-gegevens zijn bedoeld voor 1965 tot en met 1989.
- Gebruik **Vandaag** om terug te keren naar de huidige datum.

De negen opgegeven verjaardagen staan in `Scheurkalender/Resources/birthdays.json`. De bestanden `artists.json` en `top40hits.json` zijn bewust nog leeg: er zijn nog geen ongeverifieerde geboortegegevens, hitnoteringen of foto's zonder gebruiksrechten toegevoegd.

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

Elk object in `top40hits.json` heeft de velden `id`, `year`, `month`, `day`, `title`, `artist` en `sourceURL`. De datum is de exacte kalenderdag waarop het nummer op 1 stond. De jaarkeuze verplaatst de kalender naar dat jaar. Op een zaterdag zoekt de app uitsluitend een hit met exact dezelfde datum; gegevens buiten 1965–1989 worden niet getoond. De bron moet de notering in de Nederlandse Top 40 bevestigen.

## Openen in Xcode

1. Open `Scheurkalender.xcodeproj` in Xcode 16 of nieuwer.
2. Kies een iPhone-simulator en start de app.
3. Kies **Product > Test** om de unit tests uit te voeren.

De app gebruikt SwiftUI, heeft geen externe dependencies en ondersteunt iOS 17 of nieuwer. Voor installatie op een fysieke iPhone is een Apple-ontwikkelteam in de signing-instellingen nodig.

## Webversie

De map `docs/` bevat dezelfde kalender als webapp, zonder dependencies of buildstap. Op een iPhone zet je hem via Safari met **Deel > Zet op beginscherm** als app op het beginscherm. Na het eerste bezoek werkt hij ook offline.

Lokaal bekijken: `python3 -m http.server 8765 --directory docs` en open `http://localhost:8765`.

De gegevens in `docs/data/` zijn een kopie van `Scheurkalender/Resources/`. Werk na een wijziging beide bij:

```bash
cp Scheurkalender/Resources/*.json docs/data/
```
