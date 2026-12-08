extends Node3D
const Art = preload("res://v14_art.gd")
# Barashyt 3: a separate story level, with explicit interpretive summaries.
const GOLD := Color("eac778")
const SAVE := "user://barashyt3_v13.cfg"
const FREE_SAVE := "user://barashyt3_free_v13.cfg"
const DATA := [
    ["Barashyt 3:1–7", "De keuze", "De slang stelt het gebod ter discussie. De mens en Chuah eten van de verboden boom. Daarna beseffen zij dat zij naakt zijn.", "Wat was de keuze in dit gedeelte?", ["Het gebod gehoorzamen of overtreden", "Een stad bouwen", "Een rivier oversteken"], 0],
    ["Barashyt 3:8–19", "Verantwoordelijkheid", "De mens en Chuah verbergen zich. YaHUaH vraagt wat er gebeurd is. De gevolgen van hun handelen worden bekendgemaakt.", "Wat deden zij toen zij YaHUaH hoorden?", ["Zij bouwden een altaar", "Zij verborgen zich", "Zij gingen vissen"], 1],
    ["Barashyt 3:20–24", "Buiten de tuin", "De mens geeft Chuah haar naam. YaHUaH geeft hun kleding. Zij verlaten de tuin; de weg naar de boom des levens wordt bewaakt.", "Wat gebeurde er met de toegang tot de tuin?", ["Iedereen mocht binnen", "De rivier verdween", "De weg naar de boom des levens werd bewaakt"], 2]
]
const POINTS := [Vector3(-5,0,7),Vector3(5,0,-2),Vector3(0,0,-13)]
@onready var player: CharacterBody3D = $Player
@onready var touch: Control = $TouchLayer/TouchControls
var rng := RandomNumberGenerator.new()
var finished: Array[int] = []
var current := -1
var panel: Panel
var hud: Panel
var title_label: Label
var detail: Label
var prompt: Label
var action: Button
var status_label: Label
var question: Label
var answers: Array[Button] = []
var listen: Button
var close: Button
var voice_choice: OptionButton
var voice_ids: PackedStringArray = []
var story_camera: Camera3D
var cinematic := false
var timer := 0.0
var reading := false
var tags: Array[Label3D] = []
var subtitle: Panel
var subtitle_text: Label
var film: CanvasLayer
var film_button: Button

func _ready() -> void:
    rng.seed = 13033
    _load_progress()
    _world()
    _ui()
    _refresh()

func _height(x: float,z: float) -> float:
    var edge := smoothstep(7.0,15.0,absf(x))
    return edge*(1.0+0.8*sin(x*0.4+z*0.18)+0.4*cos(z*0.55))

func _mat(c: Color, tex: String = "", normal: String = "") -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = c
    m.roughness = 0.86
    if tex != "" and ResourceLoader.exists(tex):
        m.albedo_texture = load(tex) as Texture2D
    if normal != "" and ResourceLoader.exists(normal):
        m.normal_texture = load(normal) as Texture2D
        m.normal_enabled = m.normal_texture != null
        m.normal_scale = 0.9
    return m

func _mesh(parent: Node3D, model: Mesh, p: Vector3, m: Material) -> MeshInstance3D:
    var n := MeshInstance3D.new()
    n.mesh = model
    n.position = p
    n.material_override = m
    parent.add_child(n)
    return n

func _branch(a: Vector3,b: Vector3,r: float,m: Material) -> void:
    var c := CylinderMesh.new()
    c.height = a.distance_to(b)
    c.bottom_radius = r
    c.top_radius = r*0.55
    c.radial_segments = 12
    var node := _mesh(self,c,(a+b)*0.5,m)
    node.quaternion = Quaternion(Vector3.UP,(b-a).normalized())

func _rock(p: Vector3,s: float,m: Material) -> void:
    var shape := SphereMesh.new()
    shape.radial_segments = 9
    shape.rings = 5
    var n := _mesh(self,shape,p+Vector3(0,s*0.19,0),m)
    n.scale = Vector3(s*1.35,s*0.62,s)
    n.rotation.y = rng.randf()*TAU

func _vert(st: SurfaceTool,x: float,z: float) -> void:
    st.set_uv(Vector2(x,z)*0.3)
    st.set_color(Color.WHITE.lerp(Color("b8bf9d"),0.4+0.4*sin(x*0.41+z*0.23)))
    st.add_vertex(Vector3(x,_height(x,z),z))

func _world() -> void:
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color("466c88")
    sky_material.sky_horizon_color = Color("d0b38b")
    sky_material.ground_bottom_color = Color("4d5040")
    sky_material.ground_horizon_color = Color("a0a18a")
    var sky := Sky.new()
    sky.sky_material = sky_material
    var e := Environment.new()
    e.background_mode = Environment.BG_SKY
    e.sky = sky
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color("c4d2e0")
    e.ambient_light_energy = 0.35
    e.fog_enabled = true
    e.fog_density = 0.007
    e.fog_light_color = Color("b8b7a3")
    var w := WorldEnvironment.new()
    w.environment = e
    add_child(w)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-25,-65,0)
    sun.light_color = Color("ffe2b6")
    sun.light_energy = 1.15
    sun.shadow_enabled = true
    sun.directional_shadow_max_distance = 55.0
    add_child(sun)
    var ground := _mat(Color("89916f"),"res://v6_ground.png","res://v11_ground_normal.png")
    Art.material(ground,"ground")
    ground.vertex_color_use_as_albedo = true
    ground.cull_mode = BaseMaterial3D.CULL_DISABLED
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for xi in range(-24,24):
        for zi in range(-24,24):
            var x := float(xi)
            var z := float(zi)
            _vert(st,x,z)
            _vert(st,x+1,z)
            _vert(st,x,z+1)
            _vert(st,x+1,z)
            _vert(st,x+1,z+1)
            _vert(st,x,z+1)
    st.generate_normals()
    st.generate_tangents()
    var mesh := st.commit()
    var ground_node := _mesh(self,mesh,Vector3.ZERO,ground)
    ground_node.create_trimesh_collision()
    var dirt := _mat(Color("b9a17c"),"res://v6_path.png","res://v11_path_normal.png")
    Art.material(dirt,"path")
    dirt.uv1_scale = Vector3(2,18,1)
    var path := PlaneMesh.new()
    path.size = Vector2(2.7,37)
    _mesh(self,path,Vector3(0,0.015,-1),dirt)
    var bark := _mat(Color("8a7158"),"res://v5_bark.png","res://v11_bark_normal.png")
    var stone := _mat(Color("c0b49a"),"res://v5_stone.png")
    Art.material(bark,"bark")
    Art.material(stone,"rock")
    var tree_asset := Art.model("tree")
    var fern_asset := Art.model("fern")
    var rock_asset := Art.model("rocks")
    var crown_a := load("res://v8_crown_1.glb") as PackedScene
    var crown_b := load("res://v8_crown_2.glb") as PackedScene
    for i in range(32):
        var side := -1.0 if i%2==0 else 1.0
        var x := side*rng.randf_range(9,21)
        var z := rng.randf_range(-22,22)
        var p := Vector3(x,_height(x,z),z)
        var scale_factor := rng.randf_range(1.1,1.85)
        if i%4==0 and Art.place(self,tree_asset,p,5.6*scale_factor,rng.randf()*TAU):
            continue
        _branch(p,p+Vector3(0,4.0*scale_factor,0),0.28*scale_factor,bark)
        var asset: PackedScene = crown_a if i%2==0 else crown_b
        if asset != null:
            var crown := asset.instantiate() as Node3D
            if crown != null:
                add_child(crown)
                crown.position = p
                crown.scale = Vector3.ONE*scale_factor
                crown.rotation.y = rng.randf()*TAU
        if i%5!=0 or not Art.place(self,rock_asset,p+Vector3(side*0.9,0,1.1),rng.randf_range(0.7,1.5),rng.randf()*TAU):
            _rock(p+Vector3(side*0.9,0,1.1),rng.randf_range(0.7,2.1),stone)
    for i in range(18):
        var x := (-1.0 if i%2==0 else 1.0)*rng.randf_range(3.5,17)
        var z := rng.randf_range(-20,20)
        Art.place(self,fern_asset,Vector3(x,_height(x,z),z),rng.randf_range(0.35,0.7),rng.randf()*TAU)
    var mountains := load("res://v7_mountains.glb") as PackedScene
    if mountains != null:
        var peaks := mountains.instantiate() as Node3D
        if peaks != null:
            add_child(peaks)
    # Tree as a teaching landmark, not a reconstruction of its historical form.
    var tree_p: Vector3 = POINTS[0]
    _branch(tree_p,tree_p+Vector3(0,5.4,0),0.45,bark)
    if crown_b != null:
        var crown := crown_b.instantiate() as Node3D
        if crown != null:
            add_child(crown)
            crown.position = tree_p
            crown.scale = Vector3.ONE*1.4
    # A distant pair of stone markers indicate the boundary, not a depiction of YaHUaH.
    for side in [-1.0,1.0]:
        for i in range(5):
            _rock(POINTS[2]+Vector3(side*(2.5+i*0.45),0,-1),1.2,stone)
    # Three interpretive story stations. No invented dialogue attributed to YaHUaH.
    for i in range(POINTS.size()):
        var t := Label3D.new()
        t.font_size = 46
        t.pixel_size = 0.007
        t.outline_size = 10
        t.modulate = GOLD
        t.billboard = BaseMaterial3D.BILLBOARD_ENABLED
        t.position = POINTS[i]+Vector3(0,2.1,0)
        add_child(t)
        tags.append(t)
        var ring := TorusMesh.new()
        ring.inner_radius = 0.65
        ring.outer_radius = 0.73
        var g := _mat(GOLD)
        g.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        _mesh(self,ring,POINTS[i]+Vector3(0,0.055,0),g)
    var guide := Node3D.new()
    guide.position = POINTS[1]+Vector3(-1.0,0.9,0)
    guide.set_script(preload("res://character_visual.gd"))
    add_child(guide)
    guide.rotation.y = PI
    story_camera = Camera3D.new()
    story_camera.fov = 52.0
    add_child(story_camera)

func _style(bg: Color) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = bg
    s.border_color = GOLD
    s.set_border_width_all(2)
    s.set_corner_radius_all(10)
    return s

func _text(parent: Control,t: String,p: Vector2,s: Vector2,fs: int) -> Label:
    var l := Label.new()
    l.text = t
    l.add_theme_color_override("font_color",Color("fff1d2"))
    l.add_theme_font_size_override("font_size",fs)
    parent.add_child(l)
    l.position = p
    l.size = s
    l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    return l

func _btn(parent: Control,t: String,p: Vector2,s: Vector2,fn: Callable) -> Button:
    var b := Button.new()
    b.text = t
    b.add_theme_font_size_override("font_size",17)
    b.add_theme_stylebox_override("normal",_style(Color("38284d")))
    parent.add_child(b)
    b.position = p
    b.size = s
    b.pressed.connect(fn)
    return b

func _ui() -> void:
    var layer := CanvasLayer.new()
    layer.layer = 4
    add_child(layer)
    hud = Panel.new()
    hud.add_theme_stylebox_override("panel",_style(Color(0.08,0.06,0.12,0.90)))
    layer.add_child(hud)
    hud.size = Vector2(350,240)
    _text(hud,"BARASHYT 3  |  De keuze",Vector2(12,6),Vector2(326,32),21)
    status_label = _text(hud,"",Vector2(12,40),Vector2(326,40),15)
    prompt = _text(hud,"",Vector2(12,82),Vector2(326,44),15)
    action = _btn(hud,"Gesprek / Schriftgedeelte",Vector2(12,130),Vector2(326,38),_interact)
    _btn(hud,"Torah • Bescherming",Vector2(12,174),Vector2(160,42),_shield)
    _btn(hud,"Hoofdmenu",Vector2(180,174),Vector2(158,42),_leave)
    film_button = _btn(hud,"Hoofdstukfilm",Vector2(12,219),Vector2(326,38),_open_film)
    hud.size.y = 268
    film_button.hide()
    film = preload("res://v14_film.gd").new()
    add_child(film)
    film.call("configure",self,3,_film_closed)
    panel = Panel.new()
    layer.add_child(panel)
    panel.add_theme_stylebox_override("panel",_style(Color("211a2d")))
    panel.size = Vector2(700,452)
    title_label = _text(panel,"",Vector2(20,12),Vector2(660,35),24)
    detail = _text(panel,"",Vector2(24,56),Vector2(652,104),18)
    question = _text(panel,"",Vector2(24,164),Vector2(652,48),18)
    for i in range(3):
        var b := _btn(panel,"",Vector2(32,220+i*42),Vector2(636,38),_answer.bind(i))
        answers.append(b)
    voice_choice = OptionButton.new()
    panel.add_child(voice_choice)
    voice_choice.position = Vector2(24,353)
    voice_choice.size = Vector2(320,35)
    voice_choice.add_item("Zonder gesproken audio")
    if DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
        voice_ids = DisplayServer.tts_get_voices_for_language("nl")
        for i in range(voice_ids.size()):
            voice_choice.add_item("Nederlandse systeemstem %d"%(i+1))
        if not voice_ids.is_empty():
            voice_choice.select(1)
    listen = _btn(panel,"Beluister opnieuw",Vector2(354,353),Vector2(322,35),_speak)
    close = _btn(panel,"Terug naar avontuur",Vector2(150,399),Vector2(400,42),_close)
    panel.hide()
    subtitle = Panel.new()
    layer.add_child(subtitle)
    subtitle.size = Vector2(700,110)
    subtitle.add_theme_stylebox_override("panel",_style(Color(0.06,0.04,0.09,0.92)))
    subtitle_text = _text(subtitle,"",Vector2(12,6),Vector2(676,98),18)
    subtitle.hide()
    get_viewport().size_changed.connect(_layout)
    _layout()

func _layout() -> void:
    var screen := get_viewport().get_visible_rect().size
    var hscale := minf(1.0,minf(screen.x/900.0,screen.y/480.0))
    hud.scale = Vector2.ONE*hscale
    hud.position = Vector2(10,10)
    var f := maxf(0.05,minf(1.6,minf((screen.x-30)/700.0,(screen.y-30)/452.0)))
    panel.scale = Vector2.ONE*f
    panel.position = (screen-Vector2(700,452)*f)*0.5
    subtitle.scale = Vector2.ONE*f
    subtitle.position = Vector2((screen.x-700*f)*0.5,screen.y-110*f-14)

func _refresh() -> void:
    status_label.text = "%d / 3 Schriftgedeelten beleefd"%finished.size()
    for i in range(tags.size()):
        tags[i].text = ("✓ " if finished.has(i) else "%d • "%(i+1))+str(DATA[i][1])
    film_button.visible = finished.size()==3
    film_button.disabled = not ResourceLoader.exists("res://films/barashyt_03.ogv")
    film_button.text = "Film nog niet beschikbaar" if film_button.disabled else "Hoofdstukfilm bekijken"
    if finished.size()==3:
        status_label.text = "Barashyt 3 voltooid • opnieuw lezen blijft mogelijk"

func _process(delta: float) -> void:
    if panel == null or (film != null and bool(film.get("active"))):
        return
    if cinematic:
        timer += delta
        var p: Vector3 = POINTS[current]
        var a := 0.45+timer*0.16
        story_camera.global_position = p+Vector3(sin(a)*4.7,2.5,cos(a)*4.7)
        story_camera.look_at(p+Vector3(0,1.1,0),Vector3.UP)
        if timer >= 3.5:
            cinematic = false
            subtitle.hide()
            ($Player/Camera3D as Camera3D).make_current()
            panel.show()
        return
    if reading:
        return
    current = -1
    var best := 2.8
    for i in range(POINTS.size()):
        var d := player.global_position.distance_to(POINTS[i])
        if d < best:
            current = i
            best = d
    action.disabled = current < 0
    prompt.text = "Loop naar een gouden markering." if current < 0 else str(DATA[current][0])+" • "+str(DATA[current][1])
    if absf(player.global_position.x)>23.5 or absf(player.global_position.z)>23.5:
        player.global_position = Vector3(0,1.4,14)
        player.velocity = Vector3.ZERO

func _lock(on: bool) -> void:
    player.set("controls_locked",on)
    if on:
        player.velocity = Vector3.ZERO
        if touch.has_method("_release_stick"):
            touch.call("_release_stick")
    touch.set_process_input(not on)
    touch.visible = not on
    hud.visible = not on

func _interact() -> void:
    if current < 0 or reading:
        return
    if not AdventureRoute.free_exploration and current > 0 and not finished.has(current-1):
        prompt.text = "Beleef eerst het vorige Schriftgedeelte."
        return
    reading = true
    _lock(true)
    var row: Array = DATA[current]
    title_label.text = str(row[0])+"  |  "+str(row[1])
    detail.text = "Samenvatting: "+str(row[2])
    question.text = str(row[3])
    for i in range(3):
        answers[i].text = str(row[4][i])
        answers[i].disabled = false
    timer = 0.0
    cinematic = true
    story_camera.global_position = POINTS[current]+Vector3(2,2.5,4)
    story_camera.look_at(POINTS[current]+Vector3(0,1,0),Vector3.UP)
    story_camera.make_current()
    subtitle_text.text = str(row[0])+" • "+str(row[2])
    subtitle.show()
    _speak()

func _speak() -> void:
    if current < 0 or not DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
        return
    DisplayServer.tts_stop()
    var idx := voice_choice.selected-1
    if idx >= 0 and idx < voice_ids.size():
        DisplayServer.tts_speak(str(DATA[current][2]),voice_ids[idx],90,1.0,0.94,current,true)

func _answer(i: int) -> void:
    if not reading or current < 0 or not panel.visible:
        return
    if i != int(DATA[current][5]):
        question.text = "Nog niet juist. Lees de samenvatting of beluister opnieuw."
        return
    if not finished.has(current):
        finished.append(current)
        _save_progress()
    for b in answers:
        b.disabled = true
    question.text = "Correct! Dit Schriftgedeelte is onthouden."
    _refresh()

func _close() -> void:
    if DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
        DisplayServer.tts_stop()
    panel.hide()
    subtitle.hide()
    cinematic = false
    reading = false
    ($Player/Camera3D as Camera3D).make_current()
    _lock(false)

func _shield() -> void:
    player.call("activate_shield")

func _leave() -> void:
    _save_progress()
    AdventureRoute.open_menu()

func _save_path() -> String:
    return FREE_SAVE if AdventureRoute.free_exploration else SAVE

func _save_progress() -> void:
    var cfg := ConfigFile.new()
    cfg.set_value("chapter","finished",finished)
    cfg.save(_save_path())

func _load_progress() -> void:
    var cfg := ConfigFile.new()
    if cfg.load(_save_path()) == OK:
        var items: Variant = cfg.get_value("chapter","finished",[])
        if items is Array:
            for i in items:
                if i is int and i>=0 and i<DATA.size() and not finished.has(i):
                    finished.append(i)

func _exit_tree() -> void:
    if DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
        DisplayServer.tts_stop()

func _open_film() -> void:
    if finished.size()!=3 or reading:
        return
    if not bool(film.call("open")):
        prompt.text = "Nog geen goedgekeurde hoofdstukfilm beschikbaar."
        return
    _lock(true)

func _film_closed() -> void:
    _lock(false)
    _refresh()
