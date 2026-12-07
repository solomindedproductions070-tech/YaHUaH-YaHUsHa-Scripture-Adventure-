# V11 – Beleef de Schrift | Barashyt 2:15
Made by YaHUsHa Minded Productions

## Installatie
Upload alle bestanden in deze ZIP in de hoofdmap van het bestaande V10-project. Vervang uitsluitend het bestaande game.gd; de overige bestanden zijn nieuw. Laat alle oudere bestanden staan. Bouw met de bestaande Android-workflow. De knop 'Beleef Barashyt 2:15' verschijnt in Barashyt 2. Het nieuwe gedeelte is een afzonderlijke scène. Gebruik 'Terug naar avontuur' om terug te keren. De bestaande campagne blijft behouden. Deze versie vereist de eerder geïnstalleerde V7/V8/V9/V10-bestanden.

## Wat de broncode biedt
- Eigen 44 × 44 meter proefgebied, onregelmatige boomplaatsing, getextureerde grond, pad en boomschors, drie nieuwe normal maps, bewegend water, eigen licht en mist. Bestaande kroon- en personagemodellen worden hergebruikt.
- Keuze tussen verhaal en vrij verkennen in de proefscène; beide kunnen de interactie met Adamah openen.
- Een korte cameraovergang van acht seconden met ondertiteling en vertelstem. Daarna bestuur je de rol van Adamah, voorlopig weergegeven met het bestaande reizigersmodel. Geen afbeelding van YaHUaH of YaHUsHa.
- Water ophalen en drie planten verzorgen, met opgeslagen voortgang.
- Een driedelige volgordepuzzel om de Nederlandse samenvatting te memoriseren, ook afzonderlijk opgeslagen.
- Selectie van beschikbare Nederlandse systeemstemmen, bestaande synthetische offline audio of alleen tekst. Geen nieuwe menselijke opnamen of videobestanden. De scène is realtime 3D, geen gerenderde film.
- Tekst is een Nederlandse samenvatting; geen letterlijke Schriftvertaling of historisch bewezen reconstructie. Er wordt geen dialoog als letterlijk Schriftcitaat voorgesteld.

## Testen
Na Godot-import kan de meegeleverde logische test op Linux worden gestart met een schone, tijdelijke user-data directory:

```bash
profile=$(mktemp -d)
XDG_DATA_HOME="$profile" godot --headless --path . --script res://verify_v11.gd
```

Gebruik voor deze test geen bestaande spelersgegevens. De test is niet uitgevoerd in deze omgeving; Godot is niet geïnstalleerd en netwerktoegang voor installatie ontbreekt. De ZIP, bronverwijzingen en aansluiting op de V10-broncode zijn statisch gecontroleerd. De grafische weergave, bediening, Android-build en TTS moeten nog echt worden getest. De beoogde fotorealistische kwaliteit, nieuwe professionele personagemodellen, volledig open wereld, menselijke stemopnamen, volledige Schriftcollectie en het volgende hoofdstuk zijn niet geleverd.
