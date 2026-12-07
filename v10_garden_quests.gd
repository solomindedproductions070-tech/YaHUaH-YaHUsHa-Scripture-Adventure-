extends Node3D
# Optional chapter-two activities, isolated from the existing gate and scroll logic.
const SAVE := "user://barashyt2_activities_v10.cfg"
const GOLD := Color("eac778")
const POSITIONS := [Vector3(10.7,0,1.8), Vector3(3.0,0,5.4), Vector3(-3.0,0,1.5), Vector3(3.0,0,-5.7), Vector3(-5.0,0,5.0), Vector3(5.2,0,-5.1), Vector3(-4.5,0,-6.8), Vector3(2.6,0,9.0)]
const NAMES := ["Waterbron", "Plant verzorgen", "Plant verzorgen", "Plant verzorgen", "Dier herkennen", "Dier herkennen", "Dier herkennen", "Rustplaats"]
const SPECIES := ["Schaap", "Geit", "Duif"]
const OPTIONS := [["Geit","Schaap","Duif"],["Duif","Schaap","Geit"],["Duif","Geit","Schaap"]]
var world: Node
var player: CharacterBody3D
var ui: CanvasLayer
var panel: Panel
var progress_label: Label
var detail: Label
var action: Button
var choices: Array[Button] = []
var markers: Array[Label3D] = []
var plants: Array[Node3D] = []
var watered: Array[int] = []
var named: Array[int] = []
var water := 0
var rested := false
var nearest := -1
var answering := -1
var feedback := ""
var mats: Dictionary = {}

func _ready() -> void:
    world = get_parent()
    player = world.get_node("Player") as CharacterBody3D
    _load()
    _build_sites()
    _build_ui()
    _update_markers()

func _material(c: Color,metal: float=0.0) -> StandardMaterial3D:
    var key := str(c)+str(metal)
    if mats.has(key):
        return mats[key] as StandardMaterial3D
    var mat := StandardMaterial3D.new()
    mat.albedo_color = c
    mat.roughness = 0.76
    mat.metallic = metal
    mats[key] = mat
    return mat

func _mesh(parent: Node3D, shape: Mesh, p: Vector3, c: Color) -> MeshInstance3D:
    var n := MeshInstance3D.new()
    n.mesh = shape
    n.position = p
    n.material_override = _material(c)
    parent.add_child(n)
    return n

func _ball(parent: Node3D,p: Vector3,s: Vector3,c: Color) -> MeshInstance3D:
    var shape := SphereMesh.new()
    shape.radial_segments = 16
    shape.rings = 8
    var n := _mesh(parent,shape,p,c)
    n.scale = s
    return n

func _box(parent: Node3D,p: Vector3,s: Vector3,c: Color) -> MeshInstance3D:
    var shape := BoxMesh.new()
    shape.size = s
    return _mesh(parent,shape,p,c)

func _cyl(parent: Node3D,p: Vector3,r: float,h: float,c: Color) -> MeshInstance3D:
    var shape := CylinderMesh.new()
    shape.top_radius = r
    shape.bottom_radius = r
    shape.height = h
    shape.radial_segments = 16
    return _mesh(parent,shape,p,c)

func _build_sites() -> void:
    for i in range(POSITIONS.size()):
        var site := Node3D.new()
        site.name = "Activity%d" % i
        add_child(site)
        site.position = POSITIONS[i]
        if i == 0:
            _cyl(site,Vector3(0,0.10,0),0.50,0.20,Color("887f69"))
            _cyl(site,Vector3(0,0.21,0),0.39,0.025,Color("55a9bb"))
            for k in range(10):
                var a := float(k)*TAU/10.0
                _ball(site,Vector3(cos(a)*0.46,0.24,sin(a)*0.46),Vector3(0.27,0.21,0.24),Color("b0a18a"))
        elif i <= 3:
            _cyl(site,Vector3(0,0.04,0),0.54,0.08,Color("77513a"))
            var plant := Node3D.new()
            site.add_child(plant)
            plants.append(plant)
            _cyl(plant,Vector3(0,0.24,0),0.035,0.48,Color("397343"))
            for k in range(6):
                var a := float(k)*TAU/6.0
                var leaf := _ball(plant,Vector3(cos(a)*0.17,0.18+0.05*float(k),sin(a)*0.17),Vector3(0.37,0.075,0.16),Color("5ba449"))
                leaf.rotation.y = -a
            _ball(plant,Vector3(0,0.49,0),Vector3(0.19,0.18,0.19),Color("e9b55b"))
        elif i <= 6:
            _animal(site,i-4)
        else:
            _cyl(site,Vector3(0,0.07,0),0.83,0.14,Color("9a8b73"))
            for x in [-0.42,0.42]:
                _box(site,Vector3(x,0.22,0),Vector3(0.19,0.30,0.43),Color("716a59"))
            _box(site,Vector3(0,0.41,0),Vector3(1.17,0.12,0.51),Color("a9997c"))
        var tag := Label3D.new()
        tag.font_size = 40
        tag.pixel_size = 0.005
        tag.modulate = GOLD
        tag.outline_size = 7
        tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
        tag.position = Vector3(0,1.30,0)
        site.add_child(tag)
        markers.append(tag)

func _animal(site: Node3D,kind: int) -> void:
    if kind == 2:
        var feather := Color("e7dfd0")
        _ball(site,Vector3(0,0.27,0),Vector3(0.29,0.26,0.43),feather)
        _ball(site,Vector3(0,0.43,-0.13),Vector3(0.20,0.20,0.19),feather)
        _ball(site,Vector3(0,0.42,-0.245),Vector3(0.075,0.06,0.11),Color("a77d43"))
        for side in [-1.0,1.0]:
            _ball(site,Vector3(side*0.105,0.45,-0.13),Vector3(0.036,0.036,0.035),Color("24201e"))
            _ball(site,Vector3(side*0.11,0.28,0.03),Vector3(0.13,0.16,0.35),Color("b9b4ae"))
            _cyl(site,Vector3(side*0.06,0.09,0),0.015,0.15,Color("aa735d"))
        return
    var fur := Color("e5d8bf") if kind == 0 else Color("967454")
    var face := Color("625345") if kind == 0 else Color("79543d")
    _ball(site,Vector3(0,0.52,0),Vector3(0.63,0.62,0.88),fur)
    for side in [-1.0,1.0]:
        for z in [-0.25,0.25]:
            _cyl(site,Vector3(side*0.19,0.22,z),0.062,0.40,face)
            _ball(site,Vector3(side*0.19,0.045,z),Vector3(0.14,0.09,0.16),Color("39312a"))
        _ball(site,Vector3(side*0.19,0.79,-0.42),Vector3(0.23,0.10,0.10),face)
        _ball(site,Vector3(side*0.125,0.80,-0.50),Vector3(0.04,0.04,0.04),Color("211b18"))
        if kind == 1:
            var horn := _cyl(site,Vector3(side*0.09,0.97,-0.37),0.033,0.25,Color("c7b394"))
            horn.rotation.x = 0.35
            horn.rotation.z = side*0.25
    _ball(site,Vector3(0,0.76,-0.39),Vector3(0.29,0.39,0.36),face)
    _ball(site,Vector3(0,0.67,-0.56),Vector3(0.22,0.18,0.19),face)
    if kind == 0:
        for k in range(10):
            var a := float(k)*TAU/10.0
            _ball(site,Vector3(cos(a)*0.23,0.60+sin(a)*0.18,0.06),Vector3(0.25,0.24,0.62),fur)
    else:
        _ball(site,Vector3(0,0.56,-0.51),Vector3(0.095,0.24,0.10),face)
    _ball(site,Vector3(0,0.58,0.48),Vector3(0.14,0.22,0.20),fur)

func _style(bg: Color) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = bg
    s.border_color = GOLD
    s.set_border_width_all(1)
    s.set_corner_radius_all(10)
    return s

func _label(text: String,p: Vector2,extent: Vector2,font_size: int) -> Label:
    var n := Label.new()
    n.text = text
    n.add_theme_font_size_override("font_size",font_size)
    n.add_theme_color_override("font_color",Color("fff1ce"))
    n.mouse_filter = Control.MOUSE_FILTER_IGNORE
    panel.add_child(n)
    n.position = p
    n.size = extent
    n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    return n

func _button(text: String,p: Vector2,extent: Vector2) -> Button:
    var b := Button.new()
    b.text = text
    b.add_theme_font_size_override("font_size",16)
    b.add_theme_stylebox_override("normal",_style(Color("3b2754")))
    b.add_theme_stylebox_override("pressed",_style(Color("765a37")))
    panel.add_child(b)
    b.position = p
    b.size = extent
    return b

func _build_ui() -> void:
    ui = CanvasLayer.new()
    ui.layer = 1
    add_child(ui)
    panel = Panel.new()
    panel.add_theme_stylebox_override("panel",_style(Color("171021e8")))
    ui.add_child(panel)
    _label("DE TUIN BEWAREN",Vector2(12,7),Vector2(276,25),19).add_theme_color_override("font_color",GOLD)
    progress_label = _label("",Vector2(12,35),Vector2(276,50),15)
    detail = _label("",Vector2(12,88),Vector2(276,58),15)
    action = _button("Interactie",Vector2(12,151),Vector2(276,40))
    action.pressed.connect(_interact)
    for i in range(3):
        var b := _button("",Vector2(12+92*i,151),Vector2(88,40))
        b.pressed.connect(_choose.bind(i))
        choices.append(b)
        b.hide()
    get_viewport().size_changed.connect(_layout)
    _layout()

func _layout() -> void:
    var screen := get_viewport().get_visible_rect().size
    var factor := clampf(minf(screen.x/1000.0,screen.y/410.0),0.35,1.25)
    panel.size = Vector2(300,202)
    panel.scale = Vector2.ONE*factor
    panel.position = Vector2(screen.x-300*factor-12,12)

func _done(i: int) -> bool:
    if i == 0:
        return false
    if i <= 3:
        return watered.has(i)
    if i <= 6:
        return named.has(i)
    return rested

func _update_markers() -> void:
    for i in range(markers.size()):
        markers[i].text = (SPECIES[i-4] if i>=4 and i<=6 and _done(i) else str(NAMES[i]))+ (" ✓" if _done(i) else "")
    for i in range(plants.size()):
        plants[i].scale = Vector3.ONE*(1.55 if watered.has(i+1) else 0.78)

func _process(_delta: float) -> void:
    if not is_instance_valid(player) or not is_instance_valid(panel):
        return
    var modal := bool(world.get("quiz_open")) or bool(world.get("changing_chapter"))
    var journal := world.get("journal") as Control
    if journal != null:
        modal = modal or journal.visible
    panel.visible = not modal
    if modal:
        answering = -1
        return
    var candidate := -1
    var best := 1.65
    for i in range(POSITIONS.size()):
        var p: Vector3 = POSITIONS[i]
        var distance := Vector2(player.global_position.x-p.x,player.global_position.z-p.z).length()
        if distance < best:
            candidate = i
            best = distance
    if candidate != nearest:
        answering = -1
        feedback = ""
        nearest = candidate
    progress_label.text = "Planten %d/3  •  Dieren %d/3\nRust %d/1  •  Water %d/3" % [watered.size(),named.size(),int(rested),water]
    for i in range(3):
        choices[i].visible = answering >= 4 and answering <= 6
        if choices[i].visible:
            choices[i].text = str(OPTIONS[answering-4][i])
    action.visible = nearest >= 0 and not _done(nearest) and answering == -1
    if nearest == 0:
        action.text = "Water halen"
    elif nearest >= 1 and nearest <= 3:
        action.text = "Geef water"
        action.disabled = water == 0
    elif nearest >= 4 and nearest <= 6:
        action.text = "Herken het dier"
    elif nearest == 7:
        action.text = "Neem rust"
    if nearest < 1 or nearest > 3:
        action.disabled = false
    if not feedback.is_empty():
        detail.text = feedback
    elif watered.size()==3 and named.size()==3 and rested:
        detail.text = "Alle tuinactiviteiten voltooid!"
    elif nearest < 0:
        detail.text = "Zoek de gouden namen in de tuin."
    elif _done(nearest):
        detail.text = "Deze activiteit is voltooid."
    elif nearest >= 1 and nearest <= 3 and water == 0:
        detail.text = "Haal eerst water bij de bron."
    else:
        detail.text = str(NAMES[nearest])

func _interact() -> void:
    if not panel.visible or nearest < 0 or _done(nearest):
        return
    if nearest == 0:
        water = 3
        feedback = "Water verzameld. Verzorg de drie planten."
    elif nearest <= 3:
        if water <= 0:
            return
        water -= 1
        watered.append(nearest)
        feedback = "Plant verzorgd. Zie Barashyt 2:15."
    elif nearest <= 6:
        answering = nearest
        feedback = "Welk dier zie je?"
        return
    else:
        rested = true
        feedback = "Rustdag: Barashyt 2:1–3."
    _update_markers()
    _save()

func _choose(i: int) -> void:
    if not panel.visible or answering < 4 or answering > 6 or answering != nearest:
        return
    if str(OPTIONS[answering-4][i]) != SPECIES[answering-4]:
        feedback = "Kijk goed naar het dier en probeer opnieuw."
        return
    named.append(answering)
    answering = -1
    feedback = "Goed herkend. Zie Barashyt 2:19–20."
    _update_markers()
    _save()

func _save() -> void:
    var cfg := ConfigFile.new()
    cfg.set_value("garden","watered",watered)
    cfg.set_value("garden","named",named)
    cfg.set_value("garden","water",water)
    cfg.set_value("garden","rested",rested)
    if cfg.save(SAVE) != OK:
        push_warning("Garden activity save failed")

func _load() -> void:
    var cfg := ConfigFile.new()
    if cfg.load(SAVE)!=OK:
        return
    var w: Variant = cfg.get_value("garden","watered",[])
    var n: Variant = cfg.get_value("garden","named",[])
    if w is Array:
        for i in w:
            if i is int and i>=1 and i<=3 and not watered.has(i):
                watered.append(i)
    if n is Array:
        for i in n:
            if i is int and i>=4 and i<=6 and not named.has(i):
                named.append(i)
    water = clampi(int(cfg.get_value("garden","water",0)),0,3)
    rested = bool(cfg.get_value("garden","rested",false))
