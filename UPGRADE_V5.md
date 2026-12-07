# YaHUaH YaHUsHa Scripture Adventure — V5 development upgrade
Made by YaHUsHa Minded Productions

## Installatie
Pak de ZIP uit en upload alle bestanden rechtstreeks naar de hoofdmap van de bestaande GitHub-repository. Vervang de gelijknamige bestanden. Laat environment.gd, main.tscn, touch_controls.gd, export_presets.cfg, de V4.1 scroll_1.ogg t/m scroll_5.ogg, de bestaande PNG's en .github/workflows/android.yml staan. Er is geen nieuwe audio-map vereist. De vijf opnames uit V4.1 worden niet verwijderd.

## Wat is nieuw
- Doorlopende gewaadmesh met meer profielringen, minder overlappende geometrie, gebogen ellebogen/knieën, smallere hoofdverhoudingen, bestaande vier tzitzit en Torah-boek behouden.
- Eigen verweerde rotsmesh, twee 512×512 materiaaltextures, grotere waterval met bewegende waterstrepen en rimpels, varens en versierde gouden poort. Nog procedurele art, geen professioneel door kunstenaars gerigged model.
- Nieuw paars-gouden Android-appicoon.
- Torah-Schriftboek: kies Nederlandse systeemstem van Android, afzonderlijke beschikbare Nederlandse stemmen, offline V4.1-audio of geen gesproken audio. Stopknop. Nederlandse stemkwaliteit hangt af van de geïnstalleerde TTS-engine en stem; een menselijke opname is niet meegeleverd. Bij ontbreken van systeemstemmen blijft offline audio beschikbaar. Voor echte ingesproken teksten kan de eigenaar later voice_1.ogg t/m voice_5.ogg in de hoofdmap zetten; deze worden in automatische/telefoonstemmodus als eerste gebruikt. De teksten zijn nog Nederlandse samenvattingen, geen letterlijke Schriftvertaling.
- Bestaande joystick, sprint, sprong, schild, vijf Schriftrollen, kennisproef en voortgangsbestand behouden.

## Testen
De bestanden zijn statisch gecontroleerd op aanwezigheid van de bekende resources en ZIP-integriteit. Godot 4.4.1 en Android SDK zijn niet beschikbaar in de huidige ontwikkelcontainer. De V5-upgrade is daarom niet gecompileerd of op telefoon getest. De vorige V4.1 is de laatste bevestigde werkende versie. Bekijk na export de log op SCRIPT ERROR / Parse Error / Failed to load script. verify_v5.gd kan worden uitgevoerd in een schoon CI-profiel met `godot --headless --path . --script res://verify_v5.gd` nadat de editorimport is voltooid. Deze optionele test zit nog niet in de bestaande workflow. De test verwacht vijf nog niet verzamelde rollen.

## Nog niet klaar
Professioneel gemodelleerde en gerigged personages, volledige open wereld, alle 120+ Schriftboeken, echte menselijke voice-over, klimmechaniek, dorpen, gesprekken en uitgebreide hoofdstukken. Deze ZIP is een ontwikkelupgrade, geen APK of eindversie.
