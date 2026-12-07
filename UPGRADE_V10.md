# Scripture Adventure V10 – De tuin bewaren
Made by YaHUsHa Minded Productions

## Installatie
Upload alle vier bestanden naar de hoofdmap van het bestaande V9-project. Vervang game.gd en behoud alle andere eerdere bestanden. Bouw via de bestaande Android-workflow. De nieuwe code laadt uitsluitend in Barashyt 2. Bestaande hoofdstukvoortgang blijft behouden.

## Extra activiteiten (optioneel)
- Water ophalen bij de waterbron, aan de oostkant van de tuin.
- Drie planten verzorgen: de waterinhoud daalt per plant, en de plant groeit zichtbaar.
- Schaap, geit en duif herkennen. Verkeerde antwoorden zijn opnieuw te proberen.
- Rustplaats ontdekken als verwijzing naar Barashyt 2:1–3.
- De HUD rechtsboven toont voortgang en de contextafhankelijke interactieknop. Loop dichtbij een gouden naam om de interactie te tonen.
- Voortgang wordt lokaal opgeslagen in een apart bestand; de bestaande hoofdstukreset wist ook de activiteiten van Barashyt 2.

Dit zijn spelactiviteiten geïnspireerd op Barashyt 2, geen reconstructie van de historische tuin of letterlijke Schriftvertaling. De eenvoudige nieuwe dieren zijn zelfgemaakte procedurele modellen. De bestaande vijf Schriftrollen en kennisproef blijven de voorwaarden voor de gouden poort; de activiteiten zijn aanvullend.

## Testen
Na Godot-import kan de test worden uitgevoerd op Linux met een lege tijdelijke user-data directory:

```bash
profile=$(mktemp -d)
XDG_DATA_HOME="$profile" godot --headless --path . --script res://verify_v10.gd
```

Voer deze test niet uit met bestaande spelersgegevens. De test is meegeleverd maar is niet uitgevoerd in deze omgeving. De ZIP-integriteit, aansluiting op de V9-broncode en bronverwijzingen zijn statisch gecontroleerd. De daadwerkelijke Godot-import, Android-rendering en bediening vereisen nog een build en telefoontest. Barashyt 3, professionele studiokunst en menselijke stemmen zijn nog niet toegevoegd.
