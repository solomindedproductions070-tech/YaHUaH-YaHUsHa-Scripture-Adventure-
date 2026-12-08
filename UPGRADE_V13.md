# Scripture Adventure — V13 productiefundament
Made by YaHUsHa Minded Productions

## Installatie
Upload de zeven hoofdmapbestanden (project.godot, adventure_route.gd, adventure_menu.gd, adventure_menu.tscn, chapter_three.gd, chapter_three.tscn, verify_v13.gd) naar de hoofdmap van het bestaande V12-project. Behoud alle andere bestanden, in het bijzonder game.gd, bestaande modellen, export_presets.cfg en de Android-workflow. De optionele testworkflow staat in .github/workflows/verify-v13.yml; zet die op precies dat pad. Dit is een upgrade, geen standalone project of APK.

## Nieuwe functies
- Hoofdmenu met chronologische campagne, vrije verkenning en een Schriftbibliotheek met de 21 opgegeven boeknamen (nog niet de complete canon).
- Barashyt 1/2 en de V11-versscène blijven bereikbaar. De V12-afsluiting blijft intact. Na het afronden van de afsluiting van hoofdstuk 2 verschijnt in de HUD een knop naar hoofdstuk 3.
- Barashyt 3 is een nieuwe zelfstandige 48 x 48 meter wereld met reliëf, bestaande materialen, bomen, bergen, drie verhaallocaties, camera-overgangen, ondertitels, kennisvragen, opnieuw lezen en optionele Nederlandse systeemstemmen. Geen weergave van YaHUaH als mens. Tekst is een Nederlandse samenvatting, niet een letterlijke Schrifteditie. Geen unieke Chuah- of Adamah-modellen, geen filmvideo, geen volledige reconstructie van de gebeurtenissen.
- Vrije verkenning kan hoofdstuk 3 openen zonder de campagne te voltooien en gebruikt daar een apart opslagbestand. Voor hoofdstukken 1/2 wordt hun bestaande voortgang gebruikt en de laatst geselecteerde campagnepagina bijgewerkt. V12-savebestanden worden niet gewist. Het spel heeft nog geen vierde hoofdstuk.

## Test en grenzen
De ZIP, resourceverwijzingen en tekstbestanden zijn statisch gecontroleerd. De nieuwe test is niet uitgevoerd: Godot/Android SDK zijn niet beschikbaar in deze omgeving, en netwerkdownload is geblokkeerd. Na upload controleer zowel de nieuwe testworkflow als de Android-build. De test is een logische headless test, geen grafische kwaliteits- of telefoontest. Gebruik voor lokale tests een leeg gebruikersprofiel: `XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --script res://verify_v13.gd` na import. Test nooit met echte saves.

## Nog nodig voor het eindproduct
De kwaliteit van de referentiebeelden vraagt professioneel gemaakte of correct gelicentieerde realistische 3D-personages, gezichtsanimaties, natuur- en dorpsassets, PBR-materialen, professionele stemmen, films en mobiele optimalisatie. Deze upgrade gebruikt nog de bestaande ontwikkelassets; geen fotorealisme bereikt. De volledige canon, goedgekeurde Schrifteditie met gebruiksrechten, alle verzen, alle personages, OCR/microfoonfunctionaliteit en verdere werelden ontbreken. Geen volledige productiegame of releaseclaim.
