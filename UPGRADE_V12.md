# V12 – Hoofdstukafsluiting
Made by YaHUsHa Minded Productions

Dit is het volledige V11-project met de V12-patch toegepast. De bestaande Android-workflow en exportinstellingen zijn ongewijzigd.

## Installatie
In GitHub hoeven alleen game.gd en verify_v9.gd vervangen te worden; UPGRADE_V12.md is documentatie. Alle andere originele bestanden blijven staan. Een commit naar main start de bestaande Android-workflow. Download na een geslaagde build het artifact ScriptureAdventure-Android-APK onder Actions.

## Nieuwe broncode
Na de vijf Schriftrollen, kennisproef en eindpoort volgt een lokale gesproken samenvatting van vijf Schriftgedeelten. De knop Volgende level verschijnt na de volledige samenvatting; onderbreken telt niet als afronding. Voortgang wordt opgeslagen. Oude saves in hoofdstuk 1 vragen de samenvatting alsnog. Hoofdstuk 2 heeft eveneens een afsluiting; hoofdstuk 3 bestaat nog niet. Optionele V10/V11-activiteiten zijn nog geen verplichte voorwaarden.

## Verificatie
Na import met Godot 4.4.1 kan de bijgewerkte logische test worden gestart (Linux, geïsoleerd gebruikersprofiel):

```bash
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --script res://verify_v9.gd
```

De test controleert de blokkade, onderbreken, opgeslagen afsluiting en overgang naar hoofdstuk 2. Niet uitgevoerd in deze omgeving: Godot-runtime-test, APK-export of Android-test. Godot/Android SDK ontbreken en netwerkdownload is niet beschikbaar.

## Resterende doelen
Realistische filmische 3D-werelden en zwarte personages zoals de referentiebeelden; alle hoofdstukken van de beoogde 120 boeken (exacte lijst nog nodig); eigen of gelicentieerde Sacred Names-hoofdstukfilms; camera-OCR met een fysiek Schriftboek, hardop voorlezen met microfoon en inhoudscontrole; Sacred Names en opgegeven transliteraties zonder niqqud; houten paal in plaats van kruis; vrije verkenning en chronologische verhaalmodus; selecteerbare stemmen en ondertiteling. Deze functies zijn niet allemaal geïmplementeerd. De huidige afsluiting is tekst en audio, geen video. 
