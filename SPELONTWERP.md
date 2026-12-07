# YaHUaH YaHUsHa Scripture Adventure
## Definitief ontwerpdoel – Android 3D
Made by YaHUsHa Minded Productions

### Visuele richting
De vijf door de maker aangeleverde referenties bepalen de richting: gedetailleerd natuurlijk landschap met stenen, water en gevarieerde begroeiing; zonlicht en natuurlijke schaduwen; antieke stenen dorpen met palmbomen; volwassen zwarte personages met natuurlijke anatomie, paarse gewaden en goud; een camera achter de speler met een filmische compositie. De voorbeelden zijn kwaliteits- en sfeerreferenties, geen direct te gebruiken game-assets. Originele of correct gelicentieerde modellen, texturen, animaties en audio zijn vereist. Geen kopie van Zelda-personages, werelden, muziek of interface.

### Spelervaring
1. Open het Torah/Schriftboek en kies boek, hoofdstuk en vers. Toon de brontekst, uitleg en beschikbare speelbare scènes. Niet geïmplementeerde verzen blijven zichtbaar als niet beschikbaar, niet als voltooid.
2. Reis in de wereld naar de betreffende plaats. Chronologische modus ontgrendelt scènes op volgorde; vrije modus laat afgeronde en beschikbare locaties verkennen.
3. Ontmoet en spreek met relevante personages; kies een vers en hoor de uitleg met ondertiteling.
4. Bekijk een realtime 3D-scène of een afzonderlijk gemaakte video. De scène maakt duidelijk welke elementen rechtstreeks uit de tekst komen en welke verhalende reconstructie zijn.
5. Neem waar passend de rol van een Bijbels personage over en voer een betekenisvolle opdracht uit. YaHUaH en YaHUsHa worden eerbiedig weergegeven: geen zichtbaar gezicht of handen, zo nodig alleen licht of stem; de speler bestuurt hen niet rechtstreeks zonder verdere ontwerpbeslissing.
6. Oefen de tekst met memorisatie, volgordepuzzels en opdrachten. De speler kan elke gevonden tekst steeds teruglezen of afspelen. Geef bij een fout antwoord directe toegang tot de juiste passage; geen herhaling van verzamelen verplicht.
7. Sla hoofdstuk, versevent, memorisatie en ontgrendelde scènes apart op. Bij de poort volgt een werkelijk volgend hoofdstuk zodra dit beschikbaar is.

### Taal en terminologie
Sacred Names exact volgens de aangeleverde voorkeur; geen J, E, W, I, O of F in transliteraties, geen niqqud of klinkerpunten. Gewone Nederlandse en Engelse tekst valt niet onder dit verbod. Bij botsing tussen een algemene letterregel en een expliciet gegeven spelling blijft de expliciete spelling leidend totdat de maker een wijziging goedkeurt. De gegeven spellingen zijn projectconventies, niet een claim dat zij historisch of taalkundig bewezen zijn. Nog ontbrekende namen worden niet gegokt; eerst vastleggen in een woordenlijst. Kruisiconografie vervangen door een houten staak waar relevant.

Personages: YaHUaH, YaHUsHa, Yashayahu, Yarmayahu, Mashah, Dauad, adamah, Chuah. De hoofdlettervariant Adamah wordt in de V11-interface gebruikt; de gegeven spelling adamah is de vastgelegde bronvorm.

Boeken: Barashyt, Shamuth, UYaHqara, Bamadabar, Dabarym, YaHUsua, Shuphatym, Shamu'AL, Malak'ym, Thalym, Myshla, Yashayahu, Yarmayahu, Yachazqa'al, Dany'al, Matathyahu, Marqus, Luqas, Ma'asym, Yahuchanan, Chazayu. De opgegeven spellingen worden behouden. De resterende boeknamen, volumes en nummering moeten worden vastgesteld voordat de catalogus wordt uitgebreid.

### Schriftcollectie en tekstbronnen
66 boeken plus aanvullende apocriefe boeken. De eerdere ambitie van meer dan 120 boeken is een uitbreidingsdoel; de definitieve aanvullende lijst en nummering zijn nog niet gekozen. Gebruik een door de maker goedgekeurde Schrifteditie, waarvoor de nodige gebruiksrechten beschikbaar zijn. Scheid letterlijke tekst, vertaling, samenvatting en fictieve dialogen. Een databestand per vers bevat stabiele boek-/hoofdstuk-/vers-ID, bron, vertaling, Sacred Name-weergave, personages, scène-ID, audio-ID, puzzel-ID en voortgang. De catalogus mag geen ontbrekende content als af presenteren.

### Eerste speelbare verticale proef
Doel: één representatief vers volledig van tekst naar belevenis, interactie en herinnering. De V11-broncode bouwt daarop voort met Barashyt 2:15. Het bestaande V10 hoofdstuk 1 en 2 blijven behouden. De proef gebruikt het bestaande reizigersmodel voor de rol van Adamah; er is nog geen afzonderlijk professioneel Adamah-model. De 3D-scène is interactief, maar de graphics en audio halen de referentiekwaliteit niet. De tekst is een samenvatting en de memorisatie betreft die samenvatting, niet een letterlijke versvertaling.

### Productieroute naar de referentiekwaliteit
- Eerst één goed afgewerkte scène: natuurlijke, asymmetrische terreincompositie, PBR-materialen met albedo/normal/roughness, geloofwaardige rotsen en vegetatie, water, zonlicht, schaduw en niveaugebonden audiomix. Uniek volledig gerigged personage, kledingplooien en geloofwaardige animaties, facial rig en lip-sync.
- Godot 4.4.1 Android: behoud Compatibility als terugvaloptie. Test Mobile-renderer afzonderlijk op geschikte Vulkan-apparaten; geen ongecontroleerde switch in de werkende build. Maak kwaliteitsprofielen, LODs, occlusion/afstandsculling en texturebudgetten. Meet prestaties op een echte telefoon en tablet; streef naar minstens 30 fps op het afgesproken doelapparaat, niet een onbewezen garantie.
- Voeg professioneel opgenomen stemmen en ondertiteling toe, met selecteerbare stemmen. Nederlands eerst voor de huidige test; Engelse ondersteuning is een ontwerpkeuze voor latere uitbreiding, geen reeds geleverd taalpakket.
- Bouw contentdata los van scènes zodat de volgende hoofdstukken geen duplicatie van de spelcode vragen. Maak later unieke werelden en scènes voor dorpen, bergen, rivieren, woestijnen en relevante Schriftgebeurtenissen. Geen dorpen plaatsen in een hoofdstuk dat dit niet ondersteunt.
- Kwaliteitspoort: succesvolle APK-export is niet voldoende. CI moet scriptfouten, scene-start en functionele test controleren; voer daarna echte mobiele tests uit op grafische kwaliteit, gameplay, save/load, geluidskwaliteit, touch, verschillende schermformaten en prestaties. Vergelijk screenshots rechtstreeks met de aangeleverde visuele referenties.

### Afbakening
Dit ontwerp is het productie-einddoel, geen verklaring dat de volledige game al bestaat. V11 is broncode voor een beperkte proef, niet gecompileerd of op Android getest. Er zijn geen nieuwe professioneel gemodelleerde menselijke personages, menselijke opnamen, volledige versvideo's, volledige open wereld of complete canon meegeleverd.
