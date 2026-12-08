# V14 – Art Production Upgrade
Made by YaHUsHa Minded Productions

## Installatie vanaf Android
1. Pak de upgrade-ZIP uit. Upload de bestanden in de hoofdmap (de acht codebestanden plus dit document) naar de hoofdmap van het bestaande V13-project. Vervang de gelijknamige bestanden; laat alle overige bestanden staan. De verborgen `.github`-map in de ZIP bevat de nieuwe workflow.
2. Vervang daarnaast `.github/workflows/android.yml` in GitHub met het meegeleverde `android.yml` (apart aangeboden). Dit is noodzakelijk: de oude workflow downloadt de echte modellen niet. Open in GitHub de bestaande workflow, kies bewerken via het potlood, vervang de volledige inhoud door de nieuwe YAML, commit. Of upload de YAML rechtstreeks in de map `.github/workflows`.
3. Open Actions en kies **Build Scripture Adventure Android APK V14**. Alleen als de asset-download, Godot-import, `V14_ART_OK`, `V13_SMOKE_OK`, APK-export en ondertekening zijn geslaagd, verschijnt `ScriptureAdventure-V14-Android-APK`. De oude workflow of een oude APK is niet V14.
4. Test op telefoon de tuin, Adamah-scène en Barashyt 3. Behoud de eerdere APK als reserve. Maak zo mogelijk een back-up van de voortgang voordat je een app verwijdert. V14 verandert de bestaande savepaden niet.

## Werkelijke codewijzigingen
- Vier PBR-materialen: forest_leaves_02, forest_floor, bark_brown_01, mossy_rock. Per materiaal diffuse, normal en roughness, 1K.
- Drie echte Poly Haven glTF-modelbronnen: island_tree_02, fern_02, rock_moss_set_01. CI haalt de modellen en afhankelijkheden op, verifieert de beschikbare checksums en importeert ze. De bronbestanden zijn **niet** in dit ZIP-bestand aanwezig: de lokale omgeving kan de CDN niet bereiken.
- Integratie in de Barashyt 1/2-tuin, de afzonderlijke Barashyt 2:15-scène en Barashyt 3. De Adamah-scène krijgt tevens bergen, minder zichtbare ronde grensstenen en getextureerde graskaarten in plaats van driehoekige blokjes. In de tuin blijven bestaande gameplay-colliders, brug, opdrachten en Schriftrollen behouden.
- Lokale Ogg Theora videospeler in Barashyt 3, pas zichtbaar nadat de drie bestaande verhaallocaties voltooid zijn. De knop blijft uitgeschakeld zolang `films/barashyt_03.ogv` ontbreekt. De echte `finished`-melding wordt afzonderlijk opgeslagen; geen externe browserknop of tijdslimiet geldt als film voltooid. Er zijn geen films meegeleverd; de V12-afsluitingen van hoofdstuk 1/2 blijven voorlopig tekst en audio. Barashyt 4 en volgende-level na hoofdstuk 3 bestaan nog niet.
- CI controleert echte asset-import plus de bestaande V13 logische gameplaytest. De bestaande Compatibility-renderer blijft behouden; prestaties op Android moeten worden gemeten. 1K-textures zijn gekozen vanwege het mobiele budget; dit garandeert geen acceptabele framerate of fotorealisme.

## Licenties
Poly Haven assets: CC0, https://polyhaven.com/license. Gebruikte bronnen: https://polyhaven.com/a/forest_leaves_02, https://polyhaven.com/a/forest_floor, https://polyhaven.com/a/bark_brown_01, https://polyhaven.com/a/mossy_rock, https://polyhaven.com/a/island_tree_02, https://polyhaven.com/a/fern_02, https://polyhaven.com/a/rock_moss_set_01. Geen referentieafbeeldingen of Zelda-assets gekopieerd. Alleen rechtengecontroleerde films en eigen of toegestane Sacred Names-dubbing gebruiken. YouTube-link is geen videolicentie, geen download of dubbing zonder toestemming.

## Niet gerealiseerd / niet getest
Geen professioneel nieuw mensmodel, dorp, volledige open wereld, menselijke stemopnamen, 120 boeken of Android camera-OCR/microfoonvalidatie. De ontwerpregels blijven behouden. De lokale omgeving heeft geen Godot, Android SDK of bereikbare asset-CDN. De Python downloader is met gesimuleerde metadata getest, de ZIP en bronverwijzingen zijn gecontroleerd, maar echte downloads, Godot-import, build, beeldkwaliteit en speltest zijn niet uitgevoerd. De eerstvolgende build kan een fout zichtbaar maken; die moet worden opgelost voordat deze versie als werkend geldt.
