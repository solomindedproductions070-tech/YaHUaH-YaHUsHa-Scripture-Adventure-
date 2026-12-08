extends RefCounted
const VERSES := [
  {
    "chapter": 1,
    "slot": 0,
    "reference": "Barashyt 1:4",
    "original": "En God zag het licht, dat het goed was; en God maakte scheiding tussen het licht en tussen de duisternis.",
    "adapted": "En YaHUaH zag het licht, dat het goed was; en YaHUaH maakte scheiding tussen het licht en tussen de duisternis.",
    "question": "Wat scheidde YaHUaH op de eerste dag?",
    "topic": "Licht en duisternis"
  },
  {
    "chapter": 1,
    "slot": 1,
    "reference": "Barashyt 1:11",
    "original": "En God zeide: Dat de aarde uitschiete grasscheutjes, kruid zaadzaaiende, vruchtbaar geboomte, dragende vrucht naar zijn aard, welks zaad daarin zij op de aarde! En het was alzo.",
    "adapted": "En YaHUaH zeide: Dat de aarde uitschiete grasscheutjes, kruid zaadzaaiende, vruchtbaar geboomte, dragende vrucht naar zijn aard, welks zaad daarin zij op de aarde! En het was alzo.",
    "question": "Wat moest de aarde voortbrengen?",
    "topic": "Planten en vruchtbomen"
  },
  {
    "chapter": 1,
    "slot": 2,
    "reference": "Barashyt 1:14",
    "original": "En God zeide: Dat er lichten zijn in het uitspansel des hemels, om scheiding te maken tussen den dag en tussen den nacht; en dat zij zijn tot tekenen en tot gezette tijden, en tot dagen en jaren!",
    "adapted": "En YaHUaH zeide: Dat er lichten zijn in het uitspansel des hemels, om scheiding te maken tussen den dag en tussen den nacht; en dat zij zijn tot tekenen en tot gezette tijden, en tot dagen en jaren!",
    "question": "Waarvoor dienen de hemellichten?",
    "topic": "Hemellichten"
  },
  {
    "chapter": 1,
    "slot": 3,
    "reference": "Barashyt 1:20",
    "original": "En God zeide: Dat de wateren overvloediglijk voortbrengen een gewemel van levende zielen; en het gevogelte vliege boven de aarde, in het uitspansel des hemels!",
    "adapted": "En YaHUaH zeide: Dat de wateren overvloediglijk voortbrengen een gewemel van levende zielen; en het gevogelte vliege boven de aarde, in het uitspansel des hemels!",
    "question": "Welke levende wezens worden hier genoemd?",
    "topic": "Waterdieren en vogels"
  },
  {
    "chapter": 1,
    "slot": 4,
    "reference": "Barashyt 1:28",
    "original": "En God zegende hen, en God zeide tot hen: Weest vruchtbaar, en vermenigvuldigt, en vervult de aarde, en onderwerpt haar, en hebt heerschappij over de vissen der zee, en over het gevogelte des hemels, en over al het gedierte, dat op de aarde kruipt!",
    "adapted": "En YaHUaH zegende hen, en YaHUaH zeide tot hen: Weest vruchtbaar, en vermenigvuldigt, en vervult de aarde, en onderwerpt haar, en hebt heerschappij over de vissen der zee, en over het gevogelte des hemels, en over al het gedierte, dat op de aarde kruipt!",
    "question": "Welke opdracht kregen de mensen?",
    "topic": "De opdracht aan de mens"
  },
  {
    "chapter": 2,
    "slot": 0,
    "reference": "Barashyt 2:2",
    "original": "Als nu God op den zevenden dag volbracht had Zijn werk, dat Hij gemaakt had, heeft Hij gerust op den zevenden dag van al Zijn werk, dat Hij gemaakt had.",
    "adapted": "Als nu YaHUaH op den zevenden dag volbracht had Zijn werk, dat Hij gemaakt had, heeft Hij gerust op den zevenden dag van al Zijn werk, dat Hij gemaakt had.",
    "question": "Op welke dag rustte YaHUaH?",
    "topic": "De zevende dag"
  },
  {
    "chapter": 2,
    "slot": 1,
    "reference": "Barashyt 2:7",
    "original": "En de Heere God had den mens geformeerd uit het stof der aarde, en in zijn neusgaten geblazen den adem des levens; alzo werd de mens tot een levende ziel.",
    "adapted": "En YaHUaH had den mens geformeerd uit het stof der aarde, en in zijn neusgaten geblazen den adem des levens; alzo werd de mens tot een levende ziel.",
    "question": "Waaruit werd de mens gevormd?",
    "topic": "Stof en levensadem"
  },
  {
    "chapter": 2,
    "slot": 2,
    "reference": "Barashyt 2:10",
    "original": "En een rivier was voortgaande uit Eden, om dezen hof te bewateren; en werd van daar verdeeld, en werd tot vier hoofden.",
    "adapted": "En een rivier was voortgaande uit Adan, om dezen hof te bewateren; en werd van daar verdeeld, en werd tot vier hoofden.",
    "question": "Wat bevloeide de tuin?",
    "topic": "De rivier van Adan"
  },
  {
    "chapter": 2,
    "slot": 3,
    "reference": "Barashyt 2:15",
    "original": "Zo nam de Heere God den mens, en zette hem in den hof van Eden, om dien te bouwen, en dien te bewaren.",
    "adapted": "Zo nam YaHUaH den mens, en zette hem in den hof van Adan, om dien te bouwen, en dien te bewaren.",
    "question": "Welke opdracht kreeg de mens in de tuin?",
    "topic": "De tuin bewaren"
  },
  {
    "chapter": 2,
    "slot": 4,
    "reference": "Barashyt 2:19",
    "original": "Want als de Heere God uit de aarde al het gedierte des velds, en al het gevogelte des hemels gemaakt had, zo bracht Hij die tot Adam, om te zien, hoe hij ze noemen zou; en zo als Adam alle levende ziel noemen zoude, dat zou haar naam zijn.",
    "adapted": "Want als YaHUaH uit de aarde al het gedierte des velds, en al het gevogelte des hemels gemaakt had, zo bracht Hij die tot Adamah, om te zien, hoe hij ze noemen zou; en zo als Adamah alle levende ziel noemen zoude, dat zou haar naam zijn.",
    "question": "Waarom werden de dieren bij Adamah gebracht?",
    "topic": "De dieren een naam geven"
  }
]
static func entry(chapter: int, slot: int) -> Dictionary:
    return VERSES[(clampi(chapter,1,2)-1)*5+clampi(slot,0,4)]
static func normalized(value: String) -> String:
    var s := value.to_lower()
    for pair in [["de heere god","yah uah"],["heere god","yah uah"],["yahuah","yah uah"],["jahweh","yah uah"],["jahwe","yah uah"],["god","yah uah"],["adamah","adam"],["adan","eden"],["ë","e"],["é","e"],["ï","i"]]:
        # Word boundaries prevent replacing parts of unrelated words.
        var alias := RegEx.new()
        if pair[0] in ["ë","é","ï"]:
            s = s.replace(pair[0],pair[1])
        else:
            alias.compile("\\b"+pair[0]+"\\b")
            s = alias.sub(s,pair[1],true)
    var rx := RegEx.new()
    rx.compile("[^a-z]+")
    return rx.sub(s," ",true).strip_edges()
static func matches_camera(row: Dictionary, value: String) -> bool:
    var expected := normalized(str(row.original))
    var actual := normalized(value)
    return not expected.is_empty() and (" "+actual+" ").contains(" "+expected+" ")
static func matches_speech(row: Dictionary, value: String) -> bool:
    var expected := normalized(str(row.original))
    if expected.is_empty():
        return false
    for candidate in value.split("\n",false):
        if normalized(candidate)==expected:
            return true
    return false
