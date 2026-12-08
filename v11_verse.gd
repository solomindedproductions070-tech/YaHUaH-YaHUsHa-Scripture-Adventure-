extends Node3D
const Art = preload("res://v14_art.gd")
# Isolated playable verse prototype: no modification of V10 chapter saves.
const VERSE := "Barashyt 2:15"
const SUMMARY := "YaHUaH plaatst de mens in de tuin om die te bewerken en te bewaren."
const SAVE := "user://verse_b2_15_v11.cfg"
const POINTS := [Vector3(-3.2,0,-2.5),Vector3(3.2,0,-5),Vector3(-3.2,0,-8)]
const SPRING := Vector3(6,0,2)
const GUIDE := Vector3(-2.6,0.9,5)
const GOLD := Color("e8c77d")
@onready var player: CharacterBody3D = $Player
@onready var touch: Control = $TouchLayer/TouchControls
var rng := RandomNumberGenerator.new()
var guide: Node3D
var plants: Array[Node3D] = []
var watered: Array[int] = []
var role := false
var story_mode := false
var water := 0
var story_done := false
var cinematic := false
var scene_time := 0.0
var camera: Camera3D
var hud: CanvasLayer
var modal: Panel
var heading: Label
var detail: Label
var action: Button
var prompt: Label
var subtitle: Label
var voice_mode: OptionButton
var voice_ids: PackedStringArray = []
var sound: AudioStreamPlayer
var choice_buttons: Array[Button] = []
var locked := false
var near := -3
var memory_step := 0
var memory_done := false
const MEMORY_PARTS := ["YaHUaH plaatst de mens in de tuin", "Om die te bewerken", "En te bewaren"]
const MEMORY_ORDERS := [[2,0,1],[1,2,0],[0,2,1]]

func _ready() -> void:
    rng.seed = 111215
    _load_progress()
    _build_world()
    _build_ui()
    sound = AudioStreamPlayer.new()
    add_child(sound)
    camera = Camera3D.new()
    camera.fov = 53.0
    add_child(camera)
    _show_menu()
    _refresh()

func _material(color: Color, texture_path: String = "") -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = 0.88
    if texture_path != "" and ResourceLoader.exists(texture_path):
        m.albedo_texture = load(texture_path) as Texture2D
    var normal_path := ""
    match texture_path:
        "res://v6_ground.png": normal_path = "res://v11_ground_normal.png"
        "res://v6_path.png": normal_path = "res://v11_path_normal.png"
        "res://v5_bark.png": normal_path = "res://v11_bark_normal.png"
    if normal_path != "" and ResourceLoader.exists(normal_path):
        m.normal_texture = load(normal_path) as Texture2D
        m.normal_enabled = m.normal_texture != null
        m.normal_scale = 0.75
    return m

func _mesh(parent: Node3D, model: Mesh, p: Vector3, m: Material) -> MeshInstance3D:
    var n := MeshInstance3D.new()
    n.mesh = model
    n.position = p
    n.material_override = m
    parent.add_child(n)
    return n

func _box(p: Vector3, size: Vector3, m: Material, collision := false) -> MeshInstance3D:
    var shape := BoxMesh.new()
    shape.size = size
    if not collision:
        return _mesh(self,shape,p,m)
    var body := StaticBody3D.new()
    body.position = p
    add_child(body)
    var c := CollisionShape3D.new()
    var b := BoxShape3D.new()
    b.size = size
    c.shape = b
    body.add_child(c)
    return _mesh(body,shape,Vector3.ZERO,m)

func _sphere(parent: Node3D, p: Vector3, scale_value: Vector3, m: Material) -> MeshInstance3D:
    var s := SphereMesh.new()
    s.radial_segments = 12
    s.rings = 8
    var n := _mesh(parent,s,p,m)
    n.scale = scale_value
    return n

func _branch(a: Vector3,b: Vector3,r: float,m: Material) -> void:
    var c := CylinderMesh.new()
    c.height = a.distance_to(b)
    c.bottom_radius = r
    c.top_radius = r*0.55
    c.radial_segments = 12
    var n := _mesh(self,c,(a+b)*0.5,m)
    n.quaternion = Quaternion(Vector3.UP,(b-a).normalized())

func _marker(parent: Node3D, title: String, p: Vector3) -> void:
    var l := Label3D.new()
    l.text = title
    l.font_size = 42
    l.pixel_size = 0.006
    l.modulate = GOLD
    l.outline_size = 10
    l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    l.position = p
    parent.add_child(l)

func _build_world() -> void:
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color("4d7897")
    sky_material.sky_horizon_color = Color("e3c9a0")
    sky_material.ground_bottom_color = Color("526047")
    sky_material.ground_horizon_color = Color("b8bca1")
    var sky := Sky.new()
    sky.sky_material = sky_material
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color("d9e8ff")
    env.ambient_light_energy = 0.32
    env.fog_enabled = true
    env.fog_density = 0.006
    env.fog_light_color = Color("c4c9ac")
    env.fog_sky_affect = 0.2
    var world := WorldEnvironment.new()
    world.environment = env
    add_child(world)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-34,-55,0)
    sun.light_color = Color("ffe2b7")
    sun.light_energy = 1.08
    sun.shadow_enabled = true
    sun.directional_shadow_max_distance = 42
    add_child(sun)
    var ground := _material(Color("77865a"),"res://v6_ground.png")
    Art.material(ground,"ground")
    ground.uv1_scale = Vector3(19,19,19)
    var rock := _material(Color("a7a08a"),"res://v5_stone.png")
    var dirt := _material(Color("b5a07c"),"res://v6_path.png")
    Art.material(dirt,"path")
    dirt.uv1_scale = Vector3(2,18,1)
    var bark := _material(Color("795e44"),"res://v5_bark.png")
    Art.material(rock,"rock")
    Art.material(bark,"bark")
    var leaf := _material(Color("597b34"))
    _box(Vector3(0,-0.22,0),Vector3(44,0.44,44),ground,true)
    # Low, textured footpath; no repeated raised stepping stones in the main route.
    _box(Vector3(0,0.006,0),Vector3(2.6,0.012,30),dirt)
    var rock_asset := Art.model("rocks")
    var tree_asset := Art.model("tree")
    var fern_asset := Art.model("fern")
    var mountains := load("res://v7_mountains.glb") as PackedScene
    if mountains != null:
        add_child(mountains.instantiate())
    # Natural enclosure; reserve rocks if the imported scene is unavailable.
    for i in range(32):
        var a := float(i)*TAU/32.0
        var p := Vector3(cos(a)*20.2,0,sin(a)*20.2)
        var r := rng.randf_range(1.7,3.8)
        if rock_asset != null and i%3!=0:
            continue
        if Art.place(self,rock_asset,p,r*0.85,rng.randf()*TAU):
            continue
        var n := _sphere(self,p+Vector3(0,0.6,0),Vector3(r,r*0.85,r),rock)
        n.rotation.y = rng.randf_range(0,TAU)
    # Existing detailed crown assets, but in an irregular, taller grove composition.
    var crown_scene := load("res://v8_crown_1.glb") as PackedScene
    var crown_scene2 := load("res://v8_crown_2.glb") as PackedScene
    for i in range(24):
        var side := -1.0 if i%2==0 else 1.0
        var p := Vector3(side*rng.randf_range(8.0,17.0),0,rng.randf_range(-18,17))
        var s := rng.randf_range(1.15,1.8)
        if i%3==0 and Art.place(self,tree_asset,p,5.6*s,rng.randf()*TAU):
            continue
        _branch(p,p+Vector3(0,3.9*s,0),0.29*s,bark)
        for k in range(4):
            var a := float(k)*TAU/4.0+rng.randf()
            _branch(p+Vector3(0,2.4*s,0),p+Vector3(cos(a)*1.5*s,4.0*s,sin(a)*1.5*s),0.10*s,bark)
        var asset: PackedScene = crown_scene if i%2==0 else crown_scene2
        if asset != null:
            var crown := asset.instantiate() as Node3D
            if crown != null:
                add_child(crown)
                crown.position = p
                crown.scale = Vector3.ONE*s
                crown.rotation.y = rng.randf_range(0,TAU)
        else:
            _sphere(self,p+Vector3(0,3.9*s,0),Vector3(3*s,2*s,3*s),leaf)
    # Spring surrounded by stones; water uses a moving normal-like color pattern.
    var shader := Shader.new()
    shader.code = "shader_type spatial; void fragment(){float wave=sin(UV.x*64.0+TIME*1.6)+sin(UV.y*42.0-TIME*1.1); ALBEDO=mix(vec3(0.06,0.21,0.18),vec3(0.20,0.43,0.37),0.5+0.2*wave); ROUGHNESS=0.25; SPECULAR=0.7;}"
    var watermat := ShaderMaterial.new()
    watermat.shader = shader
    var pool := PlaneMesh.new()
    pool.size = Vector2(3.2,3.2)
    _mesh(self,pool,SPRING+Vector3(0,0.025,0),watermat)
    for i in range(14):
        var a := float(i)*TAU/14.0
        _sphere(self,SPRING+Vector3(cos(a)*1.9,0.14,sin(a)*1.9),Vector3(0.7,0.38,0.65),rock)
    _marker(self,"Waterbron",SPRING+Vector3(0,1.2,0))
    # Three living plants and an adjacent teaching marker, all within walking reach.
    for i in range(POINTS.size()):
        var plant := Node3D.new()
        add_child(plant)
        plant.position = POINTS[i]
        for j in range(7):
            var a := float(j)*TAU/7.0
            var frond := _sphere(plant,Vector3(cos(a)*0.23,0.27,sin(a)*0.23),Vector3(0.52,0.09,0.19),leaf)
            frond.rotation = Vector3(0,-a,0.35)
        _sphere(plant,Vector3(0,0.30,0),Vector3(0.12,0.55,0.12),leaf)
        plant.scale = Vector3.ONE*(1.55 if watered.has(i) else 0.8)
        plants.append(plant)
        _marker(self,"Plant %d"%(i+1),POINTS[i]+Vector3(0,1.15,0))
    # Small irregular ground-cover meshes combined in one MultiMesh for mobile.
    # Alpha-cutout cards rather than visible triangular grass blocks.
    var blade := QuadMesh.new()
    blade.size = Vector2(0.46,0.42)
    var mm := MultiMesh.new()
    mm.transform_format = MultiMesh.TRANSFORM_3D
    mm.use_colors = true
    mm.mesh = blade
    var positions: Array[Vector3] = []
    for i in range(2200):
        var p := Vector3(rng.randf_range(-18,18),0.14,rng.randf_range(-18,18))
        if absf(p.x)>1.65 and p.distance_to(SPRING)>2.3:
            positions.append(p)
    mm.instance_count = positions.size()
    for i in range(positions.size()):
        var basis := Basis(Vector3.UP,rng.randf_range(0,TAU)).scaled(Vector3.ONE*rng.randf_range(0.55,1.2))
        mm.set_instance_transform(i,Transform3D(basis,positions[i]))
        mm.set_instance_color(i,Color("496832").lerp(Color("91a35b"),rng.randf()))
    var cover_mat := _material(Color.WHITE)
    cover_mat.vertex_color_use_as_albedo = true
    cover_mat.albedo_texture = load("res://garden_grass.png") as Texture2D
    cover_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
    cover_mat.alpha_scissor_threshold = 0.42
    cover_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
    var cover := MultiMeshInstance3D.new()
    cover.multimesh = mm
    cover.material_override = cover_mat
    cover.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(cover)
    for i in range(18):
        var side := -1.0 if i%2==0 else 1.0
        var p := Vector3(side*rng.randf_range(3.5,15.0),0,rng.randf_range(-18,17))
        if p.distance_to(SPRING)>3.0 and p.distance_to(GUIDE)>3.0:
            Art.place(self,fern_asset,p,rng.randf_range(0.35,0.7),rng.randf()*TAU)
    # Separate Adamah visual asset (V15).
    guide = Node3D.new()
    guide.position = GUIDE
    guide.set_script(preload("res://character_visual.gd"))
    guide.set("visual_variant","adamah")
    add_child(guide)
    guide.rotation.y = PI
    _marker(guide,"Adamah • gesprek",Vector3(0,1.35,0))

func _style(bg: Color) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = bg
    s.border_color = GOLD
    s.set_border_width_all(1)
    s.set_corner_radius_all(10)
    return s

func _text(parent: Control, value: String, p: Vector2, dimensions: Vector2, font_size: int) -> Label:
    var l := Label.new()
    l.text = value
    l.add_theme_font_size_override("font_size",font_size)
    l.add_theme_color_override("font_color",Color("fff2d6"))
    l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    l.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(l)
    l.position = p
    l.size = dimensions
    l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    return l

func _button(parent: Control, title: String, p: Vector2, dimensions: Vector2) -> Button:
    var b := Button.new()
    b.text = title
    b.add_theme_font_size_override("font_size",17)
    b.add_theme_stylebox_override("normal",_style(Color("38264d")))
    b.add_theme_stylebox_override("pressed",_style(Color("725833")))
    parent.add_child(b)
    b.position = p
    b.size = dimensions
    return b

func _build_ui() -> void:
    hud = CanvasLayer.new()
    hud.layer = 5
    add_child(hud)
    var top := Panel.new()
    top.name = "StoryHUD"
    top.add_theme_stylebox_override("panel",_style(Color(0.06,0.04,0.09,0.88)))
    hud.add_child(top)
    top.size = Vector2(365,170)
    heading = _text(top,"BARASHYT 2:15",Vector2(8,5),Vector2(349,26),20)
    detail = _text(top,"",Vector2(10,36),Vector2(345,49),16)
    var book := _button(top,"Schrifttekst / verhaal",Vector2(10,91),Vector2(345,32))
    book.pressed.connect(_show_dialogue)
    var back := _button(top,"Terug naar avontuur",Vector2(10,130),Vector2(345,31))
    back.pressed.connect(_return_to_main)
    var bottom := Panel.new()
    bottom.name = "ActionHUD"
    bottom.add_theme_stylebox_override("panel",_style(Color(0.06,0.04,0.09,0.82)))
    hud.add_child(bottom)
    bottom.size = Vector2(430,92)
    prompt = _text(bottom,"",Vector2(10,3),Vector2(410,40),16)
    action = _button(bottom,"Interactie",Vector2(65,46),Vector2(300,38))
    action.pressed.connect(_interact)
    subtitle = Label.new()
    subtitle.name = "CinematicSubtitle"
    subtitle.text = ""
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    subtitle.add_theme_font_size_override("font_size",20)
    subtitle.add_theme_color_override("font_color",Color("fff3d4"))
    subtitle.add_theme_color_override("font_shadow_color",Color.BLACK)
    subtitle.add_theme_constant_override("shadow_outline_size",6)
    subtitle.mouse_filter = Control.MOUSE_FILTER_IGNORE
    subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    hud.add_child(subtitle)
    modal = Panel.new()
    modal.name = "VerseModal"
    modal.add_theme_stylebox_override("panel",_style(Color("1c1429")))
    hud.add_child(modal)
    modal.size = Vector2(660,408)
    _text(modal,"BELEEF DE SCHRIFT • "+VERSE,Vector2(18,10),Vector2(540,38),23).name = "Title"
    var cancel := _button(modal,"Sluit",Vector2(565,12),Vector2(78,36))
    cancel.pressed.connect(_dismiss_modal)
    _text(modal,"",Vector2(24,52),Vector2(612,112),20).name = "Body"
    _text(modal,"Spelscène en Nederlandse samenvatting, geen letterlijke vertaling.",Vector2(24,167),Vector2(612,38),13)
    voice_mode = OptionButton.new()
    voice_mode.fit_to_longest_item = false
    modal.add_child(voice_mode)
    voice_mode.position = Vector2(24,209)
    voice_mode.size = Vector2(390,38)
    voice_mode.add_item("Offline vertelstem (synthetisch)",0)
    voice_mode.add_item("Alleen ondertiteling",1)
    if DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
        voice_ids = DisplayServer.tts_get_voices_for_language("nl")
        for id in voice_ids:
            voice_mode.add_item("NL-stem: "+id)
    var listen := _button(modal,"Beluister",Vector2(430,209),Vector2(206,38))
    listen.pressed.connect(_narrate)
    for i in range(3):
        var b := _button(modal,"",Vector2(24,258+i*46),Vector2(612,41))
        b.pressed.connect(_choose.bind(i))
        choice_buttons.append(b)
    get_viewport().size_changed.connect(_layout)
    _layout()

func _layout() -> void:
    var s := get_viewport().get_visible_rect().size
    var f := maxf(0.05,minf(1.45,minf((s.x-26)/660.0,(s.y-26)/408.0)))
    modal.scale = Vector2.ONE*f
    modal.position = (s-modal.size*f)*0.5
    var top := hud.get_node("StoryHUD") as Panel
    var hscale := clampf(s.y/760.0,0.42,1.15)
    top.scale = Vector2.ONE*hscale
    top.position = Vector2(12,10)
    var bottom := hud.get_node("ActionHUD") as Panel
    bottom.scale = Vector2.ONE*hscale
    bottom.position = Vector2((s.x-bottom.size.x*hscale)*0.5,s.y-bottom.size.y*hscale-18)
    subtitle.position = Vector2(s.x*0.15,s.y*0.74)
    subtitle.size = Vector2(s.x*0.7,s.y*0.16)

var menu_kind := 0
func _show_menu() -> void:
    menu_kind = 0
    var body := modal.get_node("Body") as Label
    body.text = "Ontmoet Adamah, beleef de opdracht om de tuin te bewaren, of verken dit gebied vrij."
    choice_buttons[0].text = "Verhaalmodus • ontmoet Adamah"
    choice_buttons[1].text = "Vrij verkennen"
    choice_buttons[2].text = "Terug naar Barashyt"
    _modal_visible(true)

func _show_dialogue() -> void:
    if cinematic:
        return
    if story_done:
        menu_kind = 3
        var done_body := modal.get_node("Body") as Label
        done_body.text = SUMMARY + "\nJe hebt de tuin verzorgd. Herhaal de samenvatting."
        choice_buttons[0].text = "Memoriseer de samenvatting"
        choice_buttons[1].text = "Blijf vrij verkennen"
        choice_buttons[2].text = "Terug naar Barashyt"
        _modal_visible(true)
        return
    menu_kind = 1
    var body := modal.get_node("Body") as Label
    body.text = SUMMARY + "\nSpeluitleg: draag zorg voor de planten."
    choice_buttons[0].text = "Beleef de scène • speel als Adamah"
    choice_buttons[1].text = "Terug naar de tuin"
    choice_buttons[2].text = "Terug naar Barashyt"
    _modal_visible(true)

func _choose(i: int) -> void:
    _stop_audio()
    if menu_kind == 2:
        _memory_answer(i)
        return
    if menu_kind == 3:
        if i == 0:
            _start_memory()
        elif i == 1:
            _modal_visible(false)
        else:
            _return_to_main()
        return
    if i == 2:
        _return_to_main()
        return
    if menu_kind == 0:
        story_mode = i == 0
        _modal_visible(false)
        if i == 0:
            prompt.text = "Loop naar Adamah om zijn opdracht te beleven."
        else:
            prompt.text = "Verken de tuin; open de Schrifttekst wanneer je wilt."
    elif i == 0:
        _modal_visible(false)
        _start_scene()
    else:
        _modal_visible(false)

func _dismiss_modal() -> void:
    _stop_audio()
    _modal_visible(false)

func _modal_visible(value: bool) -> void:
    modal.visible = value
    _lock(value)

func _lock(value: bool) -> void:
    locked = value
    player.set("controls_locked",value)
    if value:
        player.velocity = Vector3.ZERO
        touch.call("_release_stick")
        for a in ["jump","sprint"]:
            Input.action_release(a)
    touch.set_process_input(not value)
    touch.visible = not value
    (hud.get_node("ActionHUD") as Panel).visible = not value
    (hud.get_node("StoryHUD") as Panel).visible = not value

func _narrate() -> void:
    _stop_audio()
    var selection := voice_mode.selected
    if selection == 1:
        return
    if selection >= 2 and selection-2 < voice_ids.size():
        DisplayServer.tts_speak(SUMMARY,voice_ids[selection-2],90,1.0,0.93,111,true)
        return
    var path := "res://b2_scroll_4.ogg"
    if ResourceLoader.exists(path):
        sound.stream = load(path) as AudioStream
        if sound.stream != null:
            sound.play()

func _stop_audio() -> void:
    if is_instance_valid(sound):
        sound.stop()
    if DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
        DisplayServer.tts_stop()

func _start_scene() -> void:
    cinematic = true
    scene_time = 0.0
    _lock(true)
    camera.make_current()
    camera.position = Vector3(7,3.8,10)
    camera.look_at(Vector3(-2,1.1,4),Vector3.UP)
    subtitle.text = SUMMARY
    _narrate()

func _finish_scene() -> void:
    cinematic = false
    subtitle.text = ""
    role = true
    player.call("set_character_role","adamah")
    guide.hide()
    player.global_position = GUIDE+Vector3(0,0.35,0)
    player.velocity = Vector3.ZERO
    var pc := player.get_node("Camera3D") as Camera3D
    pc.make_current()
    _lock(false)
    _refresh()

func _process(delta: float) -> void:
    if is_instance_valid(guide) and guide.visible:
        guide.call("animate_walk",delta,0.0,false)
    if cinematic:
        scene_time += delta
        var t := clampf(scene_time/8.0,0,1)
        camera.position = Vector3(7,3.8,10).lerp(Vector3(1.5,2.1,8),smoothstep(0,1,t))
        camera.look_at(Vector3(-2,1.1,4),Vector3.UP)
        if scene_time >= 8.0:
            _finish_scene()
        return
    if locked:
        return
    if player.global_position.y < -3 or absf(player.global_position.x)>21 or absf(player.global_position.z)>21:
        player.global_position = Vector3(0,1.3,10)
        player.velocity = Vector3.ZERO
    near = -3
    var p := player.global_position
    if not role and p.distance_to(GUIDE)<2.6:
        near = -2
        prompt.text = "Adamah • ontdek zijn opdracht"
        action.text = "Gesprek openen"
    elif role and p.distance_to(SPRING+Vector3(0,1,0))<2.8:
        near = -1
        prompt.text = "De waterbron"
        action.text = "Vul water (3)"
    elif role:
        for i in range(POINTS.size()):
            if p.distance_to(POINTS[i]+Vector3(0,1,0))<2.0:
                near = i
                prompt.text = "Plant %d"%(i+1)
                action.text = "Al verzorgd" if watered.has(i) else "Geef water"
                break
    if near == -3:
        prompt.text = "Zoek de waterbron en drie planten." if role else ("Loop naar Adamah voor de volgende scène." if story_mode else "Vrij verkennen • open de Schrifttekst wanneer je wilt.")
        if story_done:
            prompt.text = "Opdracht voltooid • blijf vrij verkennen."
    action.visible = near != -3
    action.disabled = near >= 0 and watered.has(near)

func _interact() -> void:
    if locked or cinematic:
        return
    if near == -2:
        _show_dialogue()
    elif near == -1:
        water = 3
        _save_progress()
        _refresh()
    elif near >= 0 and near < plants.size() and not watered.has(near):
        if water == 0:
            prompt.text = "Haal eerst water bij de bron."
            return
        water -= 1
        watered.append(near)
        var tween := create_tween()
        tween.tween_property(plants[near],"scale",Vector3.ONE*1.55,0.65)
        story_done = watered.size() == 3
        _save_progress()
        _refresh()
        if story_done:
            menu_kind = 3
            var body := modal.get_node("Body") as Label
            body.text = "Goed gedaan. Je hebt de drie planten verzorgd.\n"+SUMMARY
            choice_buttons[0].text = "Memoriseer de samenvatting"
            choice_buttons[1].text = "Blijf vrij verkennen"
            choice_buttons[2].text = "Terug naar Barashyt"
            _modal_visible(true)

func _refresh() -> void:
    heading.text = "BARASHYT 2:15 • Adamah" if role else "BARASHYT 2:15 • Reiziger"
    detail.text = "Water: %d / 3  |  Planten: %d / 3" % [water,watered.size()]
    if story_done:
        detail.text += " • Voltooid"
    if memory_done:
        detail.text += " • Geleerd"

func _save_progress() -> void:
    var cfg := ConfigFile.new()
    cfg.set_value("verse","water",water)
    cfg.set_value("verse","plants",watered)
    cfg.set_value("verse","memory_done",memory_done)
    cfg.save(SAVE)

func _load_progress() -> void:
    var cfg := ConfigFile.new()
    if cfg.load(SAVE)!=OK:
        return
    water = clampi(int(cfg.get_value("verse","water",0)),0,3)
    var values: Variant = cfg.get_value("verse","plants",[])
    if values is Array:
        for value in values:
            if value is int and value>=0 and value<3 and not watered.has(value):
                watered.append(value)
    story_done = watered.size()==3
    memory_done = story_done and bool(cfg.get_value("verse","memory_done",false))

func _return_to_main() -> void:
    _stop_audio()
    get_tree().change_scene_to_file("res://main.tscn")

func _exit_tree() -> void:
    _stop_audio()


func _start_memory() -> void:
    menu_kind = 2
    memory_step = 0
    _render_memory("")
    _modal_visible(true)

func _render_memory(feedback: String) -> void:
    var body := modal.get_node("Body") as Label
    body.text = feedback + "\nMemorisatie: kies deel %d van 3 in de juiste volgorde." % (memory_step+1)
    var order: Array = MEMORY_ORDERS[memory_step]
    for i in range(3):
        choice_buttons[i].text = str(MEMORY_PARTS[int(order[i])])

func _memory_answer(i: int) -> void:
    var order: Array = MEMORY_ORDERS[memory_step]
    if int(order[i]) != memory_step:
        _render_memory("Nog niet juist. Beluister de samenvatting opnieuw.")
        return
    memory_step += 1
    if memory_step < 3:
        _render_memory("Correct!")
        return
    memory_done = true
    _save_progress()
    _refresh()
    menu_kind = 3
    var body := modal.get_node("Body") as Label
    body.text = "Memorisatie voltooid!\n" + SUMMARY
    choice_buttons[0].text = "Oefen opnieuw"
    choice_buttons[1].text = "Blijf vrij verkennen"
    choice_buttons[2].text = "Terug naar Barashyt"


func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("ui_cancel"):
        if cinematic:
            _finish_scene()
        elif modal.visible:
            _stop_audio()
            _modal_visible(false)
        else:
            _show_menu()
