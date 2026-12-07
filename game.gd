extends Node3D

var collected := 0
var label: Label
var message: Label
var gate: Node3D
var scrolls: Array[Node3D] = []
var completed := false
var elapsed := 0.0
var shield_button: Button
var progress: ProgressBar
var gold: StandardMaterial3D
var parchment: StandardMaterial3D
var stone: StandardMaterial3D
var unlocked_light: MeshInstance3D

func _ready() -> void:
    var environment := Node3D.new()
    environment.name = "GardenEnvironment"
    environment.set_script(load("res://environment.gd"))
    add_child(environment)
    gold = _mat(Color("e3b857"),0.45,0.32)
    parchment = _mat(Color("f4dfae"),0.0,0.85)
    stone = _mat(Color("af9772"),0.0,0.82)
    _make_world()
    _make_ui()

func _panel_style(bg: Color,border: Color) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = bg
    s.border_color = border
    s.set_border_width_all(2)
    s.set_corner_radius_all(13)
    s.content_margin_left = 15
    s.content_margin_right = 15
    s.content_margin_top = 9
    s.content_margin_bottom = 9
    return s

func _make_ui() -> void:
    var layer := CanvasLayer.new()
    layer.layer = 2
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(18,16)
    panel.add_theme_stylebox_override("panel",_panel_style(Color(0.055,0.045,0.085,0.85),Color("a88749")))
    layer.add_child(panel)
    var stack := VBoxContainer.new()
    stack.add_theme_constant_override("separation",5)
    panel.add_child(stack)
    var credit := Label.new()
    credit.text = "Made by YaHUsHa Minded Productions"
    credit.add_theme_color_override("font_color",Color("e5bb58"))
    credit.add_theme_font_size_override("font_size",14)
    stack.add_child(credit)
    var heading := Label.new()
    heading.text = "BARASHYT 1  |  In het begin"
    heading.add_theme_font_size_override("font_size",23)
    heading.add_theme_color_override("font_color",Color("fff1ce"))
    stack.add_child(heading)
    label = Label.new()
    label.text = "Schriftrollen  0 / 5"
    label.add_theme_font_size_override("font_size",18)
    stack.add_child(label)
    progress = ProgressBar.new()
    progress.max_value = 5
    progress.show_percentage = false
    progress.custom_minimum_size = Vector2(0,9)
    var base := StyleBoxFlat.new()
    base.bg_color = Color("352b42")
    base.set_corner_radius_all(4)
    var fill := StyleBoxFlat.new()
    fill.bg_color = Color("e5bb58")
    fill.set_corner_radius_all(4)
    progress.add_theme_stylebox_override("background",base)
    progress.add_theme_stylebox_override("fill",fill)
    stack.add_child(progress)
    message = Label.new()
    message.custom_minimum_size.x = 275
    message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    message.text = "Ontdek de tuin. Vind vijf gouden Schriftrollen."
    message.add_theme_font_size_override("font_size",15)
    stack.add_child(message)
    shield_button = Button.new()
    shield_button.text = "Torah • Bescherming"
    shield_button.add_theme_font_size_override("font_size",17)
    shield_button.add_theme_stylebox_override("normal",_panel_style(Color("3e285c"),Color("b18a43")))
    shield_button.add_theme_stylebox_override("pressed",_panel_style(Color("72532b"),Color("f1d08b")))
    shield_button.pressed.connect(_on_protect_pressed)
    stack.add_child(shield_button)
    var hint := Label.new()
    hint.text = "Sleep rechts om rond te kijken."
    hint.add_theme_font_size_override("font_size",13)
    hint.add_theme_color_override("font_color",Color("c3b9ce"))
    stack.add_child(hint)

func _on_protect_pressed() -> void:
    var player := get_node_or_null("Player")
    if player and player.has_method("activate_shield"):
        player.call("activate_shield")
        var active: bool = player.get("shield_active")
        shield_button.text = "Torah • Actief" if active else "Torah • Bescherming"
        message.text = "Gouden beschermingslicht actief." if active else "Beschermingslicht uitgeschakeld."

func _mat(c: Color,metal: float,rough: float) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = c
    m.metallic = metal
    m.roughness = rough
    return m

func _mesh(parent: Node3D,shape: Mesh,p: Vector3,m: Material) -> MeshInstance3D:
    var n := MeshInstance3D.new()
    n.mesh = shape
    n.position = p
    n.material_override = m
    parent.add_child(n)
    return n

func _box(parent: Node3D,p: Vector3,size: Vector3,m: Material) -> MeshInstance3D:
    var shape := BoxMesh.new()
    shape.size = size
    return _mesh(parent,shape,p,m)

func _cylinder(parent: Node3D,p: Vector3,r: float,h: float,m: Material) -> MeshInstance3D:
    var shape := CylinderMesh.new()
    shape.top_radius = r
    shape.bottom_radius = r
    shape.height = h
    shape.radial_segments = 20
    return _mesh(parent,shape,p,m)

func _make_world() -> void:
    # Spread the original five pickups around the playable garden.
    var locations := [Vector3(-5,1.05,4),Vector3(5,1.05,0),Vector3(-8,1.05,-5),Vector3(8,1.05,-3),Vector3(0,1.05,-8)]
    var ink := _mat(Color("866b47"),0,1)
    for i in range(5):
        var scroll := Node3D.new()
        scroll.position = locations[i]
        scroll.set_meta("base_y",scroll.position.y)
        scroll.set_meta("phase",float(i)*1.3)
        add_child(scroll)
        _box(scroll,Vector3.ZERO,Vector3(0.54,0.65,0.055),parchment)
        for y in [-0.32,0.32]:
            var rod := _cylinder(scroll,Vector3(0,y,0),0.065,0.72,gold)
            rod.rotation.z = PI/2
        for y in [-0.14,-0.05,0.04,0.13]:
            _box(scroll,Vector3(0,y,-0.031),Vector3(0.36,0.012,0.008),ink)
            _box(scroll,Vector3(0,y,0.031),Vector3(0.36,0.012,0.008),ink)
        var ring := TorusMesh.new()
        ring.inner_radius = 0.36
        ring.outer_radius = 0.39
        ring.rings = 12
        ring.ring_segments = 24
        var glow := _mat(Color("ffe1a0"),0,0.4)
        glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        _mesh(scroll,ring,Vector3(0,-0.46,0),glow)
        scrolls.append(scroll)
    gate = Node3D.new()
    gate.position = Vector3(0,0,-11)
    add_child(gate)
    for side in [-1.0,1.0]:
        var x: float = side*1.65
        _box(gate,Vector3(x,0.14,0),Vector3(1.0,0.28,1.05),stone)
        _box(gate,Vector3(x,0.37,0),Vector3(0.78,0.18,0.83),gold)
        _cylinder(gate,Vector3(x,1.95,0),0.36,3.0,stone)
        for k in range(9):
            var a := float(k)*TAU/9.0
            _cylinder(gate,Vector3(x+cos(a)*0.35,1.95,sin(a)*0.35),0.035,2.7,gold)
        _box(gate,Vector3(x,3.48,0),Vector3(0.92,0.23,0.90),gold)
    # Individually carved arch stones, with the original open passage.
    for j in range(11):
        var a := float(j)*PI/10.0
        var block := _box(gate,Vector3(cos(a)*1.65,3.48+sin(a)*1.65,0),Vector3(0.65,0.52,0.77),stone if j!=5 else gold)
        block.rotation.z = a
    _box(gate,Vector3(0,0.06,0),Vector3(2.4,0.12,1.15),stone)
    var light_mat := _mat(Color("ffe3a2"),0,0.4)
    light_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    light_mat.albedo_color = Color(1.0,0.89,0.64,0.28)
    light_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    unlocked_light = _box(gate,Vector3(0,1.8,0),Vector3(2.4,3.6,0.025),light_mat)
    unlocked_light.visible = false

func _process(delta: float) -> void:
    var player := get_node_or_null("Player") as Node3D
    if player == null:
        return
    elapsed += delta
    for scroll in scrolls.duplicate():
        scroll.rotate_y(delta*0.9)
        scroll.position.y = float(scroll.get_meta("base_y"))+sin(elapsed*2.0+float(scroll.get_meta("phase")))*0.15
        if player.global_position.distance_to(scroll.global_position)<1.45:
            scrolls.erase(scroll)
            scroll.queue_free()
            collected += 1
            label.text = "Schriftrollen  %d / 5" % collected
            progress.value = collected
            message.text = "Een gouden Schriftrol gevonden!"
    if collected == 5 and not completed:
        unlocked_light.visible = true
        message.text = "Alle vijf gevonden! Ga naar de gouden poort."
        if player.global_position.distance_to(gate.global_position)<2.0:
            completed = true
            message.text = "Hoofdstukproef voltooid!"
