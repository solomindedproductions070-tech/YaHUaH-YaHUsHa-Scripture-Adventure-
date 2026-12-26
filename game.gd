extends Node3D

const PASSAGES_1 := [
    "Barashyt 1:1–5 — YaHUaH schept hemel en aarde en scheidt het licht van de duisternis.",
    "Barashyt 1:6–13 — De wateren worden gescheiden. Het droge land en de planten verschijnen.",
    "Barashyt 1:14–19 — De hemellichten dienen als tekenen voor tijden, dagen en jaren.",
    "Barashyt 1:20–25 — Waterdieren, vogels en landdieren worden geschapen.",
    "Barashyt 1:26–31 — De mens wordt geschapen en krijgt verantwoordelijkheid voor de aarde."
]
const PASSAGES_2 := [
    "Barashyt 2:1–3 — YaHUaH voltooit het scheppingswerk en rust op de zevende dag; Hij zegent en heiligt die dag.",
    "Barashyt 2:4–7 — YaHUaH vormt de mens uit het stof van de aarde en blaast de levensadem in zijn neus.",
    "Barashyt 2:8–14 — YaHUaH plant een tuin in Adan; bomen groeien er en een rivier bevloeit de tuin.",
    "Barashyt 2:15–17 — De mens krijgt de opdracht de tuin te bewerken en te bewaren, en mag niet eten van de boom van kennis van goed en kwaad.",
    "Barashyt 2:18–25 — YaHUaH brengt de dieren bij de mens om ze namen te geven en maakt voor hem een passende metgezel."
]
# Each question is tied to the matching scroll (zero-based index).
const QUESTIONS_1 := [
    ["Wat scheidde YaHUaH op de eerste dag?",["Licht en duisternis","Land en zee","Vogels en vissen"],0],
    ["Wat verscheen nadat de wateren waren gescheiden?",["De maan","Droog land en planten","De mens"],1],
    ["Waarvoor dienen de hemellichten?",["Om bomen te planten","Om dieren namen te geven","Voor tijden, dagen en jaren"],2],
    ["Welke dieren werden geschapen?",["Waterdieren, vogels en landdieren","Alleen vogels","Alleen vissen"],0],
    ["Welke verantwoordelijkheid kreeg de mens?",["De hemellichten maken","Zorg voor de aarde","De zee scheiden"],1]
]
const QUESTIONS_2 := [
    ["Op welke dag rustte YaHUaH?",["De eerste dag","De zevende dag","De vierde dag"],1],
    ["Waaruit werd de mens gevormd?",["Uit water","Uit hout","Uit het stof van de aarde"],2],
    ["Wat bevloeide de tuin?",["Een rivier","Een vuur","Een wolk van stof"],0],
    ["Welke opdracht kreeg de mens in de tuin?",["Een stad bouwen","De tuin bewerken en bewaren","De hemellichten maken"],1],
    ["Wat deed de mens met de dieren?",["Hij bouwde een poort","Hij maakte de zee","Hij gaf ze namen"],2]
]
const CAMPAIGN_PATH := "user://scripture_campaign_v9.cfg"
var chapter := 1
var passages: Array = PASSAGES_1
var questions: Array = QUESTIONS_1
var question_index := 0
var quiz_title: Label
var quiz_reference: Label
var quiz_question: Label
var answer_buttons: Array[Button] = []
var review_panel: Panel
var review_text: Label
var review_reference: Label
var review_status: Label
var next_chapter_button: Button
var chapter_one_button: Button
var chapter_heading: Label
var journal_title: Label
var journal_scroll: ScrollContainer
var changing_chapter := false
var recap_seen := false
var recap_index := 0
var recap_elapsed := 0.0
var recap_panel: Panel
var recap_title: Label
var recap_reference: Label
var recap_text: Label
var recap_button: Button
var recap_finish: Button
var hud: PanelContainer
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
var journal: Panel
var journal_text: RichTextLabel
var journal_buttons: Array[Button] = []
var voice: AudioStreamPlayer
var narration_choice: OptionButton
var narration_ids: PackedStringArray = []
var narration_status: Label
var narration_mode := 0
var narration_config := "user://voice_v5.cfg"
var saved_narration_id := ""
var quiz: Panel
var gate_action: Button
const QUIZ_SIZE := Vector2(640, 400)
const JOURNAL_SIZE := Vector2(640, 450)
var quiz_result: Label
var quiz_open := false
var verse_proof: CanvasLayer
var proof_practice := false
var proof_slot := 0
var quiz_solved := false
var gate_hint_shown := false
var player: CharacterBody3D
var layer: CanvasLayer

func _ready() -> void:
    _load_campaign()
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
    if chapter == 2:
        _make_chapter_two_landmarks()
    _make_ui()
    _refresh_ui()
    _refresh_gate()
    if chapter == 2:
        _add_garden_activities()

func _add_garden_activities() -> void:
    var path := "res://v10_garden_quests.gd"
    if not ResourceLoader.exists(path):
        return
    var script := load(path) as Script
    if script == null or not script.can_instantiate():
        push_warning("Optional garden activities could not load")
        return
    var activities := Node3D.new()
    activities.name = "GardenActivitiesV10"
    activities.set_script(script)
    add_child(activities)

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
    hud = panel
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
    chapter_heading = heading
    heading.text = "BARASHYT 1  |  In het begin" if chapter == 1 else "BARASHYT 2  |  De tuin van Adan"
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
    recap_button = _button("Hoofdstukafsluiting bekijken")
    recap_button.pressed.connect(_open_recap)
    stack.add_child(recap_button)
    recap_button.hide()
    next_chapter_button = _button("Volgende level • Barashyt 2  ▶")
    next_chapter_button.pressed.connect(_begin_chapter_two)
    stack.add_child(next_chapter_button)
    next_chapter_button.hide()
    chapter_one_button = _button("Terug naar Barashyt 1")
    chapter_one_button.pressed.connect(_change_chapter.bind(1))
    stack.add_child(chapter_one_button)
    chapter_one_button.visible = chapter == 2
    var experience := _button("Beleef Barashyt 2:15")
    experience.pressed.connect(_open_verse_experience)
    experience.visible = chapter == 2
    stack.add_child(experience)
    var practice := _button("Versfilm • camera en microfoon")
    practice.pressed.connect(_open_verse_practice)
    stack.add_child(practice)
    _make_journal()
    _make_quiz()
    _make_review()
    _make_recap()
    get_viewport().size_changed.connect(_layout_modals)
    _layout_modals()

func _make_journal() -> void:
    journal = Panel.new()
    journal.name = "TorahJournalV9"
    journal.mouse_filter = Control.MOUSE_FILTER_STOP
    journal.add_theme_stylebox_override("panel",_panel_style(Color("1c1429"),GOLD))
    layer.add_child(journal)
    var scroller := ScrollContainer.new()
    scroller.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    journal.add_child(scroller)
    journal_scroll = scroller
    scroller.position = Vector2(14,12)
    scroller.size = JOURNAL_SIZE - Vector2(28,24)
    var stack := VBoxContainer.new()
    stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    scroller.add_child(stack)
    var title := Label.new()
    journal_title = title
    title.text = "TORAH  |  Barashyt %d" % chapter
    title.add_theme_font_size_override("font_size",22)
    title.add_theme_color_override("font_color",GOLD)
    stack.add_child(title)
    journal_text = RichTextLabel.new()
    journal_text.custom_minimum_size.y = 205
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
        saved_narration_id = str(cfg.get_value("voice","id",""))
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
    quiz.name = "GateQuizV9"
    quiz.mouse_filter = Control.MOUSE_FILTER_STOP
    quiz.add_theme_stylebox_override("panel",_panel_style(Color("1c1429"),GOLD))
    layer.add_child(quiz)
    quiz.size = QUIZ_SIZE
    quiz_title = _fixed_label(quiz,"DE GOUDEN POORT",23,GOLD,Vector2(20,12),Vector2(600,32))
    quiz_reference = _fixed_label(quiz,"",15,Color("e2ce9b"),Vector2(20,45),Vector2(600,25))
    quiz_question = _fixed_label(quiz,"",19,Color("fff1ce"),Vector2(20,75),Vector2(600,52))
    for i in range(3):
        var b := _fixed_button(quiz,"",Vector2(32,132+i*48),Vector2(576,43))
        b.name = "Answer%d" % i
        b.pressed.connect(_answer.bind(i))
        answer_buttons.append(b)
    quiz_result = _fixed_label(quiz,"",15,Color("f4d18a"),Vector2(20,278),Vector2(600,42))
    var review := _fixed_button(quiz,"Lees / beluister Schriftrol",Vector2(24,337),Vector2(340,48))
    review.name = "ReviewScroll"
    review.pressed.connect(_open_review)
    var back := _fixed_button(quiz,"Terug naar tuin",Vector2(376,337),Vector2(240,48))
    back.pressed.connect(_close_quiz)
    quiz.hide()

func _fixed_label(parent: Control,caption: String,font_size: int,color: Color,p: Vector2,extent: Vector2) -> Label:
    var item := Label.new()
    item.text = caption
    item.add_theme_font_size_override("font_size",font_size)
    item.add_theme_color_override("font_color",color)
    item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    item.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(item)
    item.position = p
    item.size = extent
    item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    return item

func _fixed_button(parent: Control,caption: String,p: Vector2,extent: Vector2) -> Button:
    var b := _button(caption)
    parent.add_child(b)
    b.position = p
    b.size = extent
    return b

func _make_review() -> void:
    review_panel = Panel.new()
    review_panel.name = "ScrollReviewV9"
    review_panel.mouse_filter = Control.MOUSE_FILTER_STOP
    review_panel.add_theme_stylebox_override("panel",_panel_style(Color("1c1429"),GOLD))
    layer.add_child(review_panel)
    review_panel.size = QUIZ_SIZE
    _fixed_label(review_panel,"TORAH  |  SCHRIFTROL HERHALEN",22,GOLD,Vector2(18,14),Vector2(604,40))
    review_reference = _fixed_label(review_panel,"",17,Color("e2ce9b"),Vector2(18,60),Vector2(604,32))
    review_text = _fixed_label(review_panel,"",20,Color("fff1ce"),Vector2(28,104),Vector2(584,145))
    review_status = _fixed_label(review_panel,"Nederlandse samenvatting",14,Color("e2ce9b"),Vector2(18,254),Vector2(604,34))
    var listen := _fixed_button(review_panel,"▶ Beluister opnieuw",Vector2(26,299),Vector2(290,44))
    listen.pressed.connect(_listen_review)
    var stop := _fixed_button(review_panel,"Stop audio",Vector2(326,299),Vector2(288,44))
    stop.pressed.connect(_stop_narration)
    var back := _fixed_button(review_panel,"Terug naar dezelfde vraag",Vector2(130,352),Vector2(380,38))
    back.pressed.connect(_return_to_question)
    review_panel.hide()

func _render_question() -> void:
    var item: Array = questions[question_index]
    quiz_title.text = "DE GOUDEN POORT  |  %d / %d" % [question_index+1,questions.size()]
    quiz_reference.text = "Schriftrol %d  •  %s" % [question_index+1,str(passages[question_index]).get_slice(" — ",0)]
    quiz_question.text = str(item[0])
    for i in range(3):
        answer_buttons[i].text = str(item[1][i])
    quiz_result.text = "Kies het juiste antwoord."

func _open_review() -> void:
    if not quiz_open or not found.has(question_index):
        return
    review_reference.text = "Schriftrol %d  •  %s" % [question_index+1,str(passages[question_index]).get_slice(" — ",0)]
    review_text.text = str(passages[question_index]).get_slice(" — ",1)
    review_status.text = "Nederlandse samenvatting • Tik op beluisteren."
    quiz.hide()
    review_panel.show()
    _layout_gate_quiz()

func _listen_review() -> void:
    var previous_mode := narration_mode
    if narration_mode == 2:
        narration_mode = 0
    _play_scroll(question_index)
    narration_mode = previous_mode

func _return_to_question() -> void:
    _stop_narration()
    review_panel.hide()
    quiz.show()
    quiz_result.text = "Probeer dezelfde vraag opnieuw."

func _fit_modal(panel: Control,design_size: Vector2) -> void:
    var screen := get_viewport().get_visible_rect().size
    var factor := maxf(0.05,minf(1.7,minf((screen.x-32.0)/design_size.x,(screen.y-32.0)/design_size.y)))
    panel.size = design_size
    panel.scale = Vector2.ONE*factor
    panel.position = (screen-design_size*factor)*0.5

func _layout_modals() -> void:
    _fit_modal(journal,JOURNAL_SIZE)
    _layout_gate_quiz()

func _layout_gate_quiz() -> void:
    _fit_modal(quiz,QUIZ_SIZE)
    _fit_modal(review_panel,QUIZ_SIZE)
    if is_instance_valid(recap_panel):
        _fit_modal(recap_panel,QUIZ_SIZE)

func _near_gate() -> bool:
    return player.global_position.distance_to(gate.global_position)<2.7

func _open_gate_quiz() -> void:
    if quiz_solved or quiz_open or collected!=5 or journal.visible or not _near_gate():
        return
    gate_hint_shown = true
    proof_practice = false
    proof_slot = question_index
    _start_verse_proof()

func _lock_controls(locked: bool) -> void:
    player.set("controls_locked",locked)
    if locked:
        player.velocity.x = 0.0
        player.velocity.z = 0.0
    var touch := get_node_or_null("TouchLayer/TouchControls") as Control
    if touch != null:
        if locked and touch.has_method("_release_stick"):
            touch.call("_release_stick")
        touch.set_process_input(not locked)
        touch.visible = not locked

func _open_journal() -> void:
    if quiz_open:
        return
    _refresh_journal()
    _refresh_voice_choices()
    _layout_modals()
    journal.show()
    _lock_controls(true)

func _close_journal() -> void:
    journal.hide()
    _lock_controls(false)

func _refresh_journal() -> void:
    journal_text.clear()
    journal_text.add_text("Nederlandse samenvattingen — geen letterlijke Schriftvertaling.\n\n")
    for i in range(5):
        journal_buttons[i].disabled = not found.has(i)
        journal_text.add_text((passages[i] if found.has(i) else "Schriftrol %d — Nog te ontdekken"%(i+1))+"\n\n")

func _refresh_voice_choices() -> void:
    if not DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
        narration_status.text = "Geen systeemstem beschikbaar; offline audio blijft mogelijk."
        return
    var chosen_id := saved_narration_id
    if narration_mode>=3 and narration_mode-3<narration_ids.size():
        chosen_id = narration_ids[narration_mode-3]
    narration_ids = DisplayServer.tts_get_voices_for_language("nl")
    while narration_choice.item_count>3:
        narration_choice.remove_item(3)
    if narration_ids.is_empty():
        narration_mode = 0 if narration_mode >= 3 else narration_mode
        narration_choice.select(clampi(narration_mode,0,narration_choice.item_count-1))
        narration_status.text = "Geen Nederlandse stem beschikbaar; offline audio blijft mogelijk. / No Dutch voice available; offline audio remains available."
        return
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
    if not chosen_id.is_empty() and (narration_mode == 0 or narration_mode >= 3):
        var idx := narration_ids.find(chosen_id)
        narration_mode = idx+3 if idx>=0 else 0
    narration_choice.select(clampi(narration_mode,0,narration_choice.item_count-1))
    narration_status.text = "%d Nederlandse stemmen gevonden" % narration_ids.size() if not narration_ids.is_empty() else "Installeer een Nederlandse TTS-stem in Android."

func _choose_narration(index: int) -> void:
    narration_mode = index
    _stop_narration()
    var cfg := ConfigFile.new()
    saved_narration_id = narration_ids[index-3] if index>=3 and index-3<narration_ids.size() else ""
    cfg.set_value("voice","mode",index if index<3 else 0)
    cfg.set_value("voice","id",saved_narration_id)
    var save_error := cfg.save(narration_config)
    if save_error != OK:
        narration_status.text = "Stemkeuze kon niet worden opgeslagen. / Voice preference could not be saved."
        push_warning("Voice preference save failed: %s" % error_string(save_error))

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
        var recorded_path := ("res://voice_%d.ogg" if chapter == 1 else "res://voice_b2_%d.ogg") % (i+1)
        if narration_mode == 0 and ResourceLoader.exists(recorded_path):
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
                var full_text: String = str(passages[i])
                var separator := full_text.find(" — ")
                var spoken: String = full_text.substr(separator + 3) if separator >= 0 else full_text
                DisplayServer.tts_speak(spoken,narration_ids[index],90,1.0,0.94,i,true)
                return
    # Always retain the working bundled narration as a fallback.
    var path := ("res://scroll_%d.ogg" if chapter == 1 else "res://b2_scroll_%d.ogg") % (i+1)
    if chapter == 1 and not ResourceLoader.exists(path):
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
    if quiz_open or journal.visible or changing_chapter:
        return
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
    if chapter == 2:
        locations = [Vector3(-3.5,1.05,7),Vector3(-5,1.05,-1),Vector3(10,1.05,-3),Vector3(4,1.05,3),Vector3(0,1.05,-8)]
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
    plaque.text = "BARASHYT %d" % chapter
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
    recap_button.visible = completed
    recap_button.text = "Hoofdstukafsluiting opnieuw bekijken" if recap_seen else "Hoofdstukafsluiting bekijken"
    next_chapter_button.visible = chapter == 1 and completed and recap_seen
    if completed:
        if not recap_seen:
            message.text = "Barashyt 1 voltooid. Bekijk eerst de gesproken afsluiting." if chapter == 1 else "Barashyt 2 voltooid. Bekijk eerst de gesproken afsluiting."
        else:
            message.text = "Barashyt 1 voltooid! Kies Volgende level." if chapter == 1 else "Barashyt 2 voltooid! Je kunt verder verkennen."
    elif quiz_solved:
        message.text = "De poort is geopend. Loop erdoorheen."
    elif collected == 5:
        message.text = "Alle vijf gevonden! Ga naar de gouden poort."
    else:
        message.text = "Ontdek de schepping. Vind vijf gouden Schriftrollen." if chapter == 1 else "Ontdek de tuin van Adan. Vind vijf gouden Schriftrollen."
    _refresh_journal()

func _refresh_gate() -> void:
    unlocked_light.visible = not quiz_solved
    barrier.set_deferred("collision_layer",0 if quiz_solved else 1)
    barrier.set_deferred("collision_mask",0 if quiz_solved else 1)

func _process(delta: float) -> void:
    if changing_chapter or not is_instance_valid(player) or not is_instance_valid(gate) or not is_instance_valid(journal):
        return
    if quiz_open:
        return
    if is_instance_valid(recap_panel) and recap_panel.visible:
        _tick_recap(delta)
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
    if quiz_solved and not completed and not journal.visible and absf(player.global_position.x)<1.3 and player.global_position.z < -11.3:
        completed = true
        _refresh_ui()
        _save_progress()
        _open_recap()

func _answer(i: int) -> void:
    if not quiz_open or collected != 5 or quiz_solved or review_panel.visible:
        return
    var item: Array = questions[question_index]
    if i != int(item[2]):
        quiz_result.text = "Nog niet juist. Lees of beluister Schriftrol %d." % (question_index+1)
        return
    question_index += 1
    if question_index < questions.size():
        _save_progress()
        _render_question()
        quiz_result.text = "Correct! Beantwoord de volgende vraag."
        return
    quiz_solved = true
    _close_quiz()
    _refresh_gate()
    _refresh_ui()
    _save_progress()

func _close_quiz() -> void:
    quiz_open = false
    quiz.hide()
    review_panel.hide()
    _stop_narration()
    _lock_controls(false)
    gate_action.visible = not quiz_solved and collected == 5 and _near_gate()

func _chapter_save_path() -> String:
    return SAVE_PATH if chapter == 1 else "user://barashyt2_v9.cfg"

func _load_campaign() -> void:
    var cfg := ConfigFile.new()
    if cfg.load(CAMPAIGN_PATH) == OK:
        chapter = clampi(int(cfg.get_value("campaign","chapter",1)),1,2)
    passages = PASSAGES_1 if chapter == 1 else PASSAGES_2
    questions = QUESTIONS_1 if chapter == 1 else QUESTIONS_2

func _begin_chapter_two() -> void:
    if chapter == 1 and completed and recap_seen:
        _change_chapter(2)

func _change_chapter(target: int) -> void:
    if changing_chapter or quiz_open or journal.visible or target == chapter or target < 1 or target > 2:
        return
    if target == 2 and (not completed or not recap_seen):
        return
    var cfg := ConfigFile.new()
    cfg.set_value("campaign","chapter",target)
    if cfg.save(CAMPAIGN_PATH) != OK:
        message.text = "Hoofdstuk kon niet worden opgeslagen. Probeer opnieuw."
        return
    changing_chapter = true
    _stop_narration()
    _lock_controls(true)
    call_deferred("_reload_for_chapter")

func _reload_for_chapter() -> void:
    var result := get_tree().reload_current_scene()
    if result != OK:
        changing_chapter = false
        _lock_controls(false)
        message.text = "Hoofdstuk kon niet worden geopend. Probeer opnieuw."

func _make_chapter_two_landmarks() -> void:
    # Reuse the V8 terrain; give the chapter five separate teaching locations.
    var points := [Vector3(-3.5,0,7),Vector3(-5,0,-1),Vector3(10,0,-3),Vector3(4,0,3),Vector3(0,0,-8)]
    var names := ["De zevende dag","Stof en levensadem","De rivier van Adan","De tuin bewaren","De dieren een naam geven"]
    var marker_mat := _mat(Color("a68a62"),0.0,0.78)
    for i in range(points.size()):
        var p: Vector3 = points[i]
        var base := Node3D.new()
        add_child(base)
        base.position = p
        _cylinder(base,Vector3(0,0.045,0),0.65,0.09,marker_mat)
        var tag := Label3D.new()
        tag.text = names[i]
        tag.font_size = 40
        tag.pixel_size = 0.007
        tag.outline_size = 8
        tag.modulate = GOLD
        tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
        tag.position = Vector3(0,2.0,0)
        base.add_child(tag)

func _save_progress() -> void:
    var cfg := ConfigFile.new()
    cfg.set_value("chapter","found",found)
    cfg.set_value("chapter","quiz_solved",quiz_solved)
    cfg.set_value("chapter","completed",completed)
    cfg.set_value("chapter","recap_seen",recap_seen)
    cfg.set_value("chapter","question_index",question_index)
    cfg.set_value("chapter","proof_version",16)
    cfg.save(_chapter_save_path())

func _load_progress() -> void:
    var cfg := ConfigFile.new()
    if cfg.load(_chapter_save_path())!=OK:
        return
    var ids: Variant = cfg.get_value("chapter","found",[])
    if ids is Array:
        for id in ids:
            if id is int and id>=0 and id<5 and not found.has(id):
                found.append(id)
    quiz_solved = found.size()==5 and bool(cfg.get_value("chapter","quiz_solved",false))
    completed = quiz_solved and bool(cfg.get_value("chapter","completed",false))
    recap_seen = completed and bool(cfg.get_value("chapter","recap_seen",false))
    question_index = clampi(int(cfg.get_value("chapter","question_index",0)),0,questions.size()-1) if found.size()==5 and not quiz_solved and int(cfg.get_value("chapter","proof_version",0))==16 else 0

func _reset_chapter() -> void:
    if chapter == 2 and FileAccess.file_exists("user://barashyt2_activities_v10.cfg"):
        DirAccess.remove_absolute(ProjectSettings.globalize_path("user://barashyt2_activities_v10.cfg"))
    var path := _chapter_save_path()
    if FileAccess.file_exists(path):
        DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
    get_tree().reload_current_scene()


# Optional verse scene. Existing campaign data stays intact.
func _open_verse_experience() -> void:
    if changing_chapter or quiz_open or journal.visible:
        return
    var path := "res://v11_verse.tscn"
    if not ResourceLoader.exists(path):
        message.text = "De nieuwe spelscène ontbreekt."
        return
    var scene := load(path) as PackedScene
    if scene == null:
        message.text = "De nieuwe spelscène kon niet laden."
        return
    _save_progress()
    _stop_narration()
    var result := get_tree().change_scene_to_packed(scene)
    if result != OK:
        message.text = "De nieuwe spelscène kon niet openen."

# V12 local narrated recap; not a licensed video.
func _make_recap() -> void:
    recap_panel = Panel.new()
    recap_panel.name = "ChapterRecapV12"
    recap_panel.mouse_filter = Control.MOUSE_FILTER_STOP
    recap_panel.add_theme_stylebox_override("panel",_panel_style(Color("1c1429"),GOLD))
    layer.add_child(recap_panel)
    recap_panel.size = QUIZ_SIZE
    recap_title = _fixed_label(recap_panel,"",23,GOLD,Vector2(20,14),Vector2(600,42))
    recap_reference = _fixed_label(recap_panel,"",18,Color("e2ce9b"),Vector2(20,66),Vector2(600,38))
    recap_text = _fixed_label(recap_panel,"",23,Color("fff1ce"),Vector2(30,112),Vector2(580,170))
    _fixed_label(recap_panel,"Gesproken samenvatting / Spoken summary",14,Color("e2ce9b"),Vector2(20,285),Vector2(600,35))
    recap_finish = _fixed_button(recap_panel,"Terug naar avontuur",Vector2(150,337),Vector2(340,48))
    recap_finish.pressed.connect(_close_recap)
    recap_panel.hide()

func _open_recap() -> void:
    if not completed or quiz_open or journal.visible or recap_panel.visible or changing_chapter:
        return
    _stop_narration()
    recap_index = 0
    hud.hide()
    recap_panel.show()
    _fit_modal(recap_panel,QUIZ_SIZE)
    _lock_controls(true)
    _render_recap()

func _render_recap() -> void:
    recap_elapsed = 0.0
    recap_title.text = "BARASHYT %d  |  %d / %d" % [chapter,recap_index+1,passages.size()]
    var full_text: String = str(passages[recap_index])
    var separator := full_text.find(" — ")
    recap_reference.text = full_text.substr(0, separator) if separator >= 0 else "Barashyt %d" % chapter
    recap_text.text = full_text.substr(separator + 3) if separator >= 0 else full_text
    _play_scroll(recap_index)

func _tick_recap(delta: float) -> void:
    if recap_index >= passages.size():
        return
    recap_elapsed += delta
    var speaking := false
    if DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
        speaking = DisplayServer.tts_is_speaking()
    var minimum := maxf(6.0,float(recap_text.text.length()) / 15.0)
    if recap_elapsed >= 45.0 or (recap_elapsed >= minimum and not voice.playing and not speaking):
        _advance_recap()

func _advance_recap() -> void:
    if not recap_panel.visible or recap_index >= passages.size():
        return
    recap_index += 1
    if recap_index < passages.size():
        _render_recap()
        return
    _stop_narration()
    recap_seen = true
    _save_progress()
    recap_title.text = "BARASHYT %d  |  VOLTOOID" % chapter
    recap_reference.text = "Alle vijf Schriftgedeelten behandeld"
    recap_text.text = ("Je kunt nu terug naar het avontuur en Barashyt 2 kiezen." if chapter == 1 else "Je kunt nu terug naar het avontuur en verder verkennen. Barashyt 3 is nog niet beschikbaar.") + "\n\nMade by YaHUsHa Minded Productions"
    recap_finish.text = "Terug • hoofdstuk voltooid"

func _close_recap() -> void:
    _stop_narration()
    recap_panel.hide()
    hud.show()
    recap_finish.text = "Terug naar avontuur"
    _lock_controls(false)
    _refresh_ui()

func _open_verse_practice() -> void:
    if quiz_open or journal.visible or recap_panel.visible or changing_chapter:
        return
    proof_practice = true
    proof_slot = 0
    _start_verse_proof()

func _start_verse_proof() -> void:
    quiz_open = true
    _stop_narration()
    hud.hide()
    quiz.hide()
    gate_action.hide()
    _lock_controls(true)
    if not is_instance_valid(verse_proof):
        verse_proof = CanvasLayer.new()
        verse_proof.set_script(preload("res://v16_proof.gd"))
        add_child(verse_proof)
        verse_proof.connect("passed",_verse_proof_passed)
        verse_proof.connect("closed",_verse_proof_closed)
    verse_proof.call("open_verse",chapter,proof_slot)

func _verse_proof_passed() -> void:
    if not quiz_open:
        return
    if not proof_practice:
        question_index = proof_slot + 1
        if question_index >= questions.size():
            quiz_solved = true
            _save_progress()
            _verse_proof_closed()
            _refresh_gate()
            _refresh_ui()
            return
        _save_progress()
    proof_slot += 1
    if proof_slot >= 5:
        _verse_proof_closed()
        return
    verse_proof.call_deferred("open_verse",chapter,proof_slot)

func _verse_proof_closed() -> void:
    if is_instance_valid(verse_proof):
        verse_proof.call("dismiss")
    quiz_open = false
    hud.show()
    _close_quiz()
    _refresh_ui()
