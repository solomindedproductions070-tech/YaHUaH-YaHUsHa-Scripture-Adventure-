extends Node3D

const PASSAGES := [
    "Barashyt 1:1–5 — YaHUaH schept hemel en aarde en scheidt het licht van de duisternis.",
    "Barashyt 1:6–13 — De wateren worden gescheiden. Het droge land en de planten verschijnen.",
    "Barashyt 1:14–19 — De hemellichten dienen als tekenen voor tijden, dagen en jaren.",
    "Barashyt 1:20–25 — Waterdieren, vogels en landdieren worden geschapen.",
    "Barashyt 1:26–31 — De mens wordt geschapen en krijgt verantwoordelijkheid voor de aarde."
]
# Audio is optional: never prevent the garden from loading if a file is missing.
const GOLD := Color("eac778")
const SAVE_PATH := "user://barashyt1_v4.cfg"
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
var barrier: StaticBody3D
var found: Array[int] = []
var journal: PanelContainer
var journal_text: RichTextLabel
var journal_buttons: Array[Button] = []
var voice: AudioStreamPlayer
var narration_choice: OptionButton
var narration_ids: PackedStringArray = []
var narration_status: Label
var narration_mode := 0
var narration_config := "user://voice_v5.cfg"
var quiz: Panel
var gate_action: Button
const QUIZ_SIZE := Vector2(560, 344)
var quiz_result: Label
var quiz_open := false
var quiz_solved := false
var gate_hint_shown := false
var player: CharacterBody3D
var layer: CanvasLayer

func _ready() -> void:
    player = get_node("Player") as CharacterBody3D
    var environment := Node3D.new()
    environment.name = "GardenEnvironment"
    environment.set_script(preload("res://environment.gd"))
    add_child(environment)
    var life := Node3D.new()
    life.name = "GardenLife"
    life.set_script(preload("res://garden_life.gd"))
    add_child(life)
    gold = _mat(GOLD,0.42,0.32)
    parchment = _mat(Color("f4dfae"),0.0,0.85)
    stone = _mat(Color("af9772"),0.0,0.82)
    voice = AudioStreamPlayer.new()
    voice.volume_db = -5.0
    add_child(voice)
    _load_progress()
    _make_world()
    _make_ui()
    _refresh_ui()
    _refresh_gate()

func _panel_style(bg: Color,border: Color) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = bg
    s.border_color = border
    s.set_border_width_all(2)
    s.set_corner_radius_all(13)
    s.content_margin_left = 14
    s.content_margin_right = 14
    s.content_margin_top = 9
    s.content_margin_bottom = 9
    return s

func _button(caption: String) -> Button:
    var b := Button.new()
    b.text = caption
    b.custom_minimum_size.y = 36
    b.add_theme_font_size_override("font_size",16)
    b.add_theme_stylebox_override("normal",_panel_style(Color("3b2754"),Color("a98848")))
    b.add_theme_stylebox_override("pressed",_panel_style(Color("73582f"),GOLD))
    return b

func _make_ui() -> void:
    layer = CanvasLayer.new()
    layer.layer = 2
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(16,12)
    panel.add_theme_stylebox_override("panel",_panel_style(Color(0.055,0.045,0.085,0.86),Color("a88749")))
    layer.add_child(panel)
    var stack := VBoxContainer.new()
    stack.add_theme_constant_override("separation",4)
    panel.add_child(stack)
    var credit := Label.new()
    credit.text = "Made by YaHUsHa Minded Productions"
    credit.add_theme_font_size_override("font_size",13)
    credit.add_theme_color_override("font_color",GOLD)
    stack.add_child(credit)
    var heading := Label.new()
    heading.text = "BARASHYT 1  |  In het begin"
    heading.add_theme_font_size_override("font_size",21)
    heading.add_theme_color_override("font_color",Color("fff1ce"))
    stack.add_child(heading)
    label = Label.new()
    stack.add_child(label)
    progress = ProgressBar.new()
    progress.max_value = 5
    progress.show_percentage = false
    progress.custom_minimum_size.y = 8
    var fill := StyleBoxFlat.new()
    fill.bg_color = GOLD
    fill.set_corner_radius_all(4)
    progress.add_theme_stylebox_override("fill",fill)
    stack.add_child(progress)
    message = Label.new()
    message.custom_minimum_size.x = 270
    message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    message.add_theme_font_size_override("font_size",14)
    stack.add_child(message)
    shield_button = _button("Torah • Bescherming")
    shield_button.pressed.connect(_on_protect_pressed)
    stack.add_child(shield_button)
    var book := _button("Torah • Schriftboek")
    book.pressed.connect(_open_journal)
    stack.add_child(book)
    gate_action = _button("Open kennisproef")
    gate_action.pressed.connect(_open_gate_quiz)
    stack.add_child(gate_action)
    gate_action.hide()
    _make_journal()
    _make_quiz()
    get_viewport().size_changed.connect(_layout_modals)
    _layout_modals()

func _make_journal() -> void:
    journal = PanelContainer.new()
    journal.add_theme_stylebox_override("panel",_panel_style(Color("1c1429"),GOLD))
    layer.add_child(journal)
    var scroller := ScrollContainer.new()
    scroller.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    journal.add_child(scroller)
    var stack := VBoxContainer.new()
    stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    scroller.add_child(stack)
    var title := Label.new()
    title.text = "TORAH  |  Verzamelde Schriftrollen"
    title.add_theme_font_size_override("font_size",22)
    title.add_theme_color_override("font_color",GOLD)
    stack.add_child(title)
    journal_text = RichTextLabel.new()
    journal_text.custom_minimum_size.y = 145
    journal_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
    journal_text.add_theme_font_size_override("normal_font_size",16)
    stack.add_child(journal_text)
    var row := HBoxContainer.new()
    stack.add_child(row)
    for i in range(5):
        var b := _button(str(i+1)+" ▶")
        b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        b.pressed.connect(_play_scroll.bind(i))
        row.add_child(b)
        journal_buttons.append(b)
    narration_choice = OptionButton.new()
    narration_choice.fit_to_longest_item = false
    narration_choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    narration_choice.add_item("Automatisch: Nederlandse telefoonstem")
    narration_choice.add_item("Originele offline audio")
    narration_choice.add_item("Geen gesproken audio")
    narration_choice.item_selected.connect(_choose_narration)
    stack.add_child(narration_choice)
    narration_status = Label.new()
    narration_status.add_theme_font_size_override("font_size",13)
    narration_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    narration_status.text = "Stem kiezen of offline luisteren"
    stack.add_child(narration_status)
    var cfg := ConfigFile.new()
    if cfg.load(narration_config)==OK:
        narration_mode = clampi(int(cfg.get_value("voice","mode",0)),0,2)
    narration_choice.select(narration_mode)
    var stop := _button("Stop audio")
    stop.pressed.connect(_stop_narration)
    stack.add_child(stop)
    var close := _button("Sluiten")
    close.pressed.connect(_close_journal)
    stack.add_child(close)
    var reset := _button("Opnieuw beginnen")
    reset.pressed.connect(_reset_chapter)
    stack.add_child(reset)
    journal.hide()

# Fixed-size design canvas. Avoid wrapped Labels in auto-sizing containers:
# a hidden container can calculate its minimum height at an almost zero width.
func _make_quiz() -> void:
    quiz = Panel.new()
    quiz.name = "GateQuizV81"
    quiz.mouse_filter = Control.MOUSE_FILTER_STOP
    quiz.add_theme_stylebox_override("panel",_panel_style(Color("1c1429"),GOLD))
    layer.add_child(quiz)
    quiz.size = QUIZ_SIZE
    var title := _quiz_label("DE GOUDEN POORT",22,GOLD,Vector2(18,12),Vector2(524,32))
    title.name = "QuizTitle"
    _quiz_label("Kennisproef  •  Barashyt 1:3–5",15,Color("e2ce9b"),Vector2(18,44),Vector2(524,24))
    _quiz_label("Wat scheidde YaHUaH op de eerste dag?",19,Color("fff1ce"),Vector2(18,77),Vector2(524,30))
    var answers := ["Licht en duisternis","Land en zee","Vogels en vissen"]
    for i in range(answers.size()):
        var answer := _button(answers[i])
        answer.name = "Answer%d" % i
        answer.add_theme_font_size_override("font_size",18)
        quiz.add_child(answer)
        answer.position = Vector2(32,113+float(i)*44.0)
        answer.size = Vector2(496,40)
        answer.pressed.connect(_answer.bind(i))
    quiz_result = _quiz_label("Kies het juiste antwoord.",15,Color("f4d18a"),Vector2(18,248),Vector2(524,31))
    quiz_result.name = "QuizResult"
    var back := _button("Terug naar de tuin")
    back.name = "BackToGarden"
    quiz.add_child(back)
    back.position = Vector2(110,289)
    back.size = Vector2(340,42)
    back.pressed.connect(_close_quiz)
    quiz.hide()

func _quiz_label(caption: String,font_size: int,color: Color,p: Vector2,extent: Vector2) -> Label:
    var item := Label.new()
    item.text = caption
    item.add_theme_font_size_override("font_size",font_size)
    item.add_theme_color_override("font_color",color)
    item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    item.mouse_filter = Control.MOUSE_FILTER_IGNORE
    quiz.add_child(item)
    item.position = p
    item.size = extent
    return item

func _layout_modals() -> void:
    var screen := get_viewport().get_visible_rect().size
    var panel_size := Vector2(minf(screen.x-24,610),minf(screen.y-24,430))
    journal.size = panel_size
    journal.position = (screen-journal.size)*0.5
    _layout_gate_quiz()

func _layout_gate_quiz() -> void:
    var screen := get_viewport().get_visible_rect().size
    var factor := maxf(0.05,minf(1.7,minf((screen.x-32.0)/QUIZ_SIZE.x,(screen.y-32.0)/QUIZ_SIZE.y)))
    quiz.size = QUIZ_SIZE
    quiz.scale = Vector2.ONE*factor
    quiz.position = (screen-QUIZ_SIZE*factor)*0.5

func _near_gate() -> bool:
    return player.global_position.distance_to(gate.global_position)<2.7

func _open_gate_quiz() -> void:
    if quiz_solved or quiz_open or collected!=5 or journal.visible or not _near_gate():
        return
    gate_hint_shown = true
    quiz_open = true
    _stop_narration()
    quiz_result.text = "Kies het juiste antwoord."
    _layout_gate_quiz()
    quiz.show()
    gate_action.hide()
    player.set("controls_locked",true)
    player.velocity.x = 0.0
    player.velocity.z = 0.0
    var touch := get_node_or_null("TouchLayer/TouchControls") as Control
    if touch != null:
        if touch.has_method("_release_stick"):
            touch.call("_release_stick")
        touch.set_process_input(false)
        touch.hide()

func _open_journal() -> void:
    if quiz_open:
        return
    _refresh_journal()
    _refresh_voice_choices()
    journal.show()
    player.set("controls_locked",true)

func _close_journal() -> void:
    journal.hide()
    player.set("controls_locked",false)

func _refresh_journal() -> void:
    journal_text.clear()
    journal_text.add_text("Nederlandse samenvattingen — geen letterlijke Schriftvertaling.\n\n")
    for i in range(5):
        journal_buttons[i].disabled = not found.has(i)
        journal_text.add_text((PASSAGES[i] if found.has(i) else "Schriftrol %d — Nog te ontdekken"%(i+1))+"\n\n")

func _refresh_voice_choices() -> void:
    if not DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
        narration_status.text = "Geen systeemstem beschikbaar; offline audio blijft mogelijk."
        return
    var chosen_id := ""
    if narration_mode>=3 and narration_mode-3<narration_ids.size():
        chosen_id = narration_ids[narration_mode-3]
    narration_ids = DisplayServer.tts_get_voices_for_language("nl")
    while narration_choice.item_count>3:
        narration_choice.remove_item(3)
    var names: Dictionary = {}
    for entry in DisplayServer.tts_get_voices():
        var info: Dictionary = entry
        names[str(info.get("id",""))] = str(info.get("name",""))
    for i in range(narration_ids.size()):
        var voice_id := narration_ids[i]
        var voice_name := str(names.get(voice_id,voice_id))
        if voice_name.is_empty():
            voice_name = voice_id
        narration_choice.add_item("NL: " + voice_name)
    if not chosen_id.is_empty():
        var idx := narration_ids.find(chosen_id)
        narration_mode = idx+3 if idx>=0 else 0
    narration_choice.select(clampi(narration_mode,0,narration_choice.item_count-1))
    narration_status.text = "%d Nederlandse stemmen gevonden" % narration_ids.size() if not narration_ids.is_empty() else "Installeer een Nederlandse TTS-stem in Android."

func _choose_narration(index: int) -> void:
    narration_mode = index
    _stop_narration()
    var cfg := ConfigFile.new()
    cfg.set_value("voice","mode",index if index<3 else 0)
    cfg.save(narration_config)

func _stop_narration() -> void:
    if is_instance_valid(voice):
        voice.stop()
    if DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
        DisplayServer.tts_stop()

func _exit_tree() -> void:
    _stop_narration()

func _play_scroll(i: int) -> void:
    if not found.has(i):
        return
    _stop_narration()
    if narration_mode==2:
        return
    # Prefer individually recorded narration files if the owner adds them later.
    if narration_mode!=1:
        var recorded_path := "res://voice_%d.ogg" % (i+1)
        if ResourceLoader.exists(recorded_path):
            var recording := load(recorded_path) as AudioStream
            if recording!=null:
                voice.stream = recording
                voice.play()
                return
        if DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
            if narration_ids.is_empty():
                _refresh_voice_choices()
            if not narration_ids.is_empty():
                var index := clampi(narration_mode-3,0,narration_ids.size()-1)
                var spoken: String = str(PASSAGES[i]).get_slice(" — ",1)
                DisplayServer.tts_speak(spoken,narration_ids[index],90,1.0,0.94,i,true)
                return
    # Always retain the working bundled narration as a fallback.
    var path := "res://scroll_%d.ogg" % (i+1)
    if not ResourceLoader.exists(path):
        path = "res://audio/scroll_%d.ogg" % (i+1)
    if not ResourceLoader.exists(path):
        push_warning("Scroll audio not found: " + path)
        return
    var stream := load(path) as AudioStream
    if stream == null:
        push_warning("Scroll audio could not be loaded: " + path)
        return
    voice.stream = stream
    voice.play()

func _on_protect_pressed() -> void:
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
    var locations := [Vector3(-5,1.05,4),Vector3(5,1.05,0),Vector3(-8,1.05,-5),Vector3(8,1.05,-3),Vector3(0,1.05,-8)]
    var ink := _mat(Color("866b47"),0,1)
    var glow := _mat(Color("ffe1a0"),0,0.4)
    glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    for i in range(5):
        if found.has(i):
            continue
        var scroll := Node3D.new()
        scroll.position = locations[i]
        scroll.set_meta("base_y",scroll.position.y)
        scroll.set_meta("phase",float(i)*1.3)
        scroll.set_meta("passage_id",i)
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
        _mesh(scroll,ring,Vector3(0,-0.46,0),glow)
        var badge := Label3D.new()
        badge.text = str(i+1)
        badge.font_size = 48
        badge.modulate = GOLD
        badge.outline_size = 8
        badge.billboard = BaseMaterial3D.BILLBOARD_ENABLED
        badge.position.y = 0.62
        scroll.add_child(badge)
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
    for j in range(11):
        var a := float(j)*PI/10.0
        var block := _box(gate,Vector3(cos(a)*1.65,3.48+sin(a)*1.65,0),Vector3(0.65,0.52,0.77),stone if j!=5 else gold)
        block.rotation.z = a
    _box(gate,Vector3(0,0.06,0),Vector3(2.4,0.12,1.15),stone)
    _decorate_gate()
    var light_mat := _mat(Color("ffe3a2"),0,0.4)
    light_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    light_mat.albedo_color = Color(1.0,0.89,0.64,0.24)
    light_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    unlocked_light = _box(gate,Vector3(0,1.8,0),Vector3(2.4,3.6,0.025),light_mat)
    barrier = StaticBody3D.new()
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(2.5,3.6,0.25)
    collision.shape = shape
    collision.position.y = 1.8
    barrier.add_child(collision)
    gate.add_child(barrier)

func _decorate_gate() -> void:
    var dark_gold := _mat(Color("967139"),0.40,0.38)
    var ivory := _mat(Color("e3cda4"),0.0,0.72)
    for side in [-1.0,1.0]:
        var x: float = side*1.65
        for y in [0.59,0.74,3.15,3.30]:
            _cylinder(gate,Vector3(x,y,0),0.42,0.06,dark_gold)
        for face in [-1.0,1.0]:
            for k in range(5):
                var lozenge := _box(gate,Vector3(x,0.99+float(k)*0.43,face*0.365),Vector3(0.14,0.14,0.06),gold)
                lozenge.rotation.z = PI*0.25
    for j in range(19):
        var a := float(j)*PI/18.0
        var jewel := _box(gate,Vector3(cos(a)*1.88,3.48+sin(a)*1.88,0.40),Vector3(0.11,0.13,0.09),dark_gold if j%2==0 else ivory)
        jewel.rotation.z = a
    var plaque := Label3D.new()
    plaque.text = "BARASHYT"
    plaque.font_size = 70
    plaque.pixel_size = 0.005
    plaque.modulate = Color("fff0b5")
    plaque.outline_size = 8
    plaque.position = Vector3(0,4.52,0.46)
    gate.add_child(plaque)

func _refresh_ui() -> void:
    collected = found.size()
    label.text = "Schriftrollen  %d / 5" % collected
    progress.value = collected
    if completed:
        message.text = "Barashyt 1 voltooid. Je kunt de tuin blijven verkennen."
    elif quiz_solved:
        message.text = "De poort is geopend. Loop erdoorheen."
    elif collected == 5:
        message.text = "Alle vijf gevonden! Ga naar de gouden poort."
    else:
        message.text = "Ontdek de tuin. Vind vijf gouden Schriftrollen."
    _refresh_journal()

func _refresh_gate() -> void:
    unlocked_light.visible = not quiz_solved
    barrier.set_deferred("collision_layer",0 if quiz_solved else 1)
    barrier.set_deferred("collision_mask",0 if quiz_solved else 1)

func _process(delta: float) -> void:
    if not is_instance_valid(player) or not is_instance_valid(gate) or not is_instance_valid(journal):
        return
    elapsed += delta
    for scroll in scrolls.duplicate():
        scroll.rotate_y(delta*0.9)
        scroll.position.y = float(scroll.get_meta("base_y"))+sin(elapsed*2.0+float(scroll.get_meta("phase")))*0.15
        if player.global_position.distance_to(scroll.global_position)<1.45:
            var id := int(scroll.get_meta("passage_id"))
            found.append(id)
            scrolls.erase(scroll)
            scroll.queue_free()
            _refresh_ui()
            _save_progress()
            _play_scroll(id)
            if collected<5:
                message.text = "Schriftrol %d gevonden. Lees of luister in je Torah."%(id+1)
    var near_gate := _near_gate()
    if not near_gate:
        gate_hint_shown = false
    var can_open := near_gate and not journal.visible and not quiz_open and collected==5 and not quiz_solved
    gate_action.visible = can_open
    if can_open and not gate_hint_shown:
        _open_gate_quiz()
    if quiz_solved and not completed and absf(player.global_position.x)<1.3 and player.global_position.z < -11.3 and player.global_position.z > -13.0:
        completed = true
        _refresh_ui()
        _save_progress()

func _answer(i: int) -> void:
    if not quiz_open or collected!=5 or quiz_solved:
        return
    if i != 0:
        quiz_result.text = "Lees Schriftrol 1 opnieuw en probeer nog eens."
        return
    quiz_solved = true
    _close_quiz()
    _refresh_gate()
    _refresh_ui()
    _save_progress()

func _close_quiz() -> void:
    quiz_open = false
    quiz.hide()
    player.set("controls_locked",false)
    var touch := get_node_or_null("TouchLayer/TouchControls") as Control
    if touch != null:
        touch.set_process_input(true)
        touch.show()
    gate_action.visible = not quiz_solved and collected==5 and _near_gate()

func _save_progress() -> void:
    var cfg := ConfigFile.new()
    cfg.set_value("chapter","found",found)
    cfg.set_value("chapter","quiz_solved",quiz_solved)
    cfg.set_value("chapter","completed",completed)
    cfg.save(SAVE_PATH)

func _load_progress() -> void:
    var cfg := ConfigFile.new()
    if cfg.load(SAVE_PATH)!=OK:
        return
    var ids: Variant = cfg.get_value("chapter","found",[])
    if ids is Array:
        for id in ids:
            if id is int and id>=0 and id<5 and not found.has(id):
                found.append(id)
    quiz_solved = found.size()==5 and bool(cfg.get_value("chapter","quiz_solved",false))
    completed = quiz_solved and bool(cfg.get_value("chapter","completed",false))

func _reset_chapter() -> void:
    if FileAccess.file_exists(SAVE_PATH):
        DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
    get_tree().reload_current_scene()
