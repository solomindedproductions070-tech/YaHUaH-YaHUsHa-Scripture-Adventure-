# YaHUaH YaHUsHa Scripture Adventure — Barashyt 1, V4
Made by YaHUsHa Minded Productions

## Installatie over V3
Dit is een broncode-overlay, geen APK en geen zelfstandig project. Uitgangspunt:
`solomindedproductions070-tech/YaHUaH-YaHUsHa-Scripture-Adventure-`, de V3-versie
met `environment.gd`, `main.tscn`, `project.godot`, `garden_grass.png`,
`garden_leaves.png`, `export_presets.cfg` en de bestaande Android-workflow.

1. Maak een kopie van de werkende versie (V3).
2. Pak deze ZIP uit. Plaats de vijf `.gd`-bestanden en de complete map `audio`
   in de hoofdmap van het bestaande project. Vervang de vier bestaande scripts
   `game.gd`, `player.gd`, `touch_controls.gd`, `character_visual.gd`; voeg
   `garden_life.gd` toe. Laat `environment.gd` en de andere bestanden staan.
3. Open in Godot 4.4.1 en importeer; controleer op script- en shaderfouten.
4. Test alle onderdelen hieronder. Commit/push de uitgepakte bestanden (niet
   de ZIP zelf) naar GitHub. De bestaande Android-workflow start op push naar main.
5. Download het APK-artifact alleen als de build geslaagd is. Als de debug-signature
   niet overeenkomt met de huidige APK, maak eerst een backup van voortgang;
   Android kan anders een herinstallatie vereisen.

## Toegevoegd in de broncode
- Geweven paarse 3D-robe met goudkleurige motieven; vier aparte blauwe/witte
  tzitzit-bundels met beweging; aangepaste verhoudingen, krullend haar en sandalen.
- Analoge joystick, aparte ren- en springknoppen, camera-obstakeltest,
  aangepaste springpose en bewegend gouden beschermingsschild.
- Extra bloemen, fruit, waterval, waterlelies en bewegende vogels en vlinders;
  helderdere verlichting; botsing bij brede boomstammen.
- Vijf oorspronkelijke Schriftrollen met Nederlandse samenvattingen van Barashyt 1;
  een Torah-journaal, offline voorleesbestanden, kennisvraag en poortproef;
  lokaal opgeslagen voortgang, opnieuw beginnen vanuit het journaal.
- Geen zwaarden of fysieke gevechten.

## Teststatus / beperkingen
Deze broncode is niet in Godot of Android uitgevoerd; Godot is niet beschikbaar
in de huidige omgeving en GitHub-schrijven was geblokkeerd. Alleen bestands- en
resourcepaden en de vijf afspeelbare Ogg Vorbis-bestanden zijn gecontroleerd.
De audio is computergegenereerde Nederlandse spraak (eSpeak), geen menselijke
stem; de tekst is een samenvatting, niet de exacte Schriftvertaling van de gebruiker.
De uitspraak van de Namen is niet door de gebruiker gevalideerd.
De 3D-kunst is procedureel en voorlopig. Er zijn nog geen professioneel
gerigde personages, uitgebreide dorpen, klimmen, echte gesproken gebeden,
volledig beschermings-/countermechanisme of campagne van 120+ boeken.

## Handmatige testlijst
- Start de APK in liggende stand en controleer framerate en leesbaarheid.
- Beweeg in alle richtingen, ren, spring, draai de camera en raak bomen.
- Controleer de vier tzitzit, kleding, bloemen, vogels, vlinders en waterval.
- Activeer en deactiveer Torah-bescherming.
- Verzamel de vijf rollen; luister en open het Schriftboek; herstart het spel.
- Loop naar de poort, geef eerst een fout antwoord, dan het correcte antwoord.
- Loop door de poort; controleer voltooiing en herstart / reset.
