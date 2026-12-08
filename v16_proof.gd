extends CanvasLayer
signal passed
signal closed
const DATA = preload("res://v16_verses.gd")
var bridge: Object
var panel: PanelContainer
var stack: VBoxContainer
var title_label: Label
var movie: VideoStreamPlayer
var question: Label
var status: Label
var camera_button: Button
var mic_button: Button
var replay: Button
var next_button: Button
var current: Dictionary = {}
var film_ok := false
var camera_ok := false
var speech_ok := false
var request_id := 0
var pending := ""
var active := false
func _ready() -> void:
    layer = 30
    panel = PanelContainer.new()
    add_child(panel)
    var style := StyleBoxFlat.new()
    style.bg_color = Color("181321")
    style.set_border_width_all(2)
    style.border_color = Color("d3b46b")
    style.set_corner_radius_all(12)
    panel.add_theme_stylebox_override("panel",style)
    var margin := MarginContainer.new()
    for side in ["left","right","top","bottom"]:
        margin.add_theme_constant_override("margin_"+side,14)
    panel.add_child(margin)
    stack = VBoxContainer.new()
    stack.add_theme_constant_override("separation",8)
    margin.add_child(stack)
    title_label = Label.new()
    title_label.add_theme_font_size_override("font_size",24)
    title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    stack.add_child(title_label)
    movie = VideoStreamPlayer.new()
    movie.expand = true
    movie.custom_minimum_size = Vector2(640,350)
    movie.size_flags_vertical = Control.SIZE_EXPAND_FILL
    stack.add_child(movie)
    movie.finished.connect(_film_finished)
    question = Label.new()
    question.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    question.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    question.add_theme_font_size_override("font_size",22)
    stack.add_child(question)
    status = Label.new()
    status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    status.add_theme_font_size_override("font_size",16)
    stack.add_child(status)
    camera_button = _button("1. Camera • fotografeer het gevraagde vers",_camera)
    mic_button = _button("2. Microfoon • lees het hele vers hardop",_speech)
    next_button = _button("Antwoord bevestigd • volgende",_advance)
    replay = _button("Versfilm opnieuw afspelen",_play)
    _button("Terug naar avontuur",_close)
    if Engine.has_singleton("ScriptureProof"):
        bridge = Engine.get_singleton("ScriptureProof")
        bridge.connect("proof_result",_native_result)
    get_viewport().size_changed.connect(_layout)
    _layout()
    panel.hide()
func _button(caption: String, action: Callable) -> Button:
    var b := Button.new()
    b.text = caption
    b.custom_minimum_size.y = 42
    b.pressed.connect(action)
    stack.add_child(b)
    return b
func _layout() -> void:
    var ext := get_viewport().get_visible_rect().size
    var design := Vector2(740,640)
    var scale_factor := minf(ext.x/design.x,ext.y/design.y)
    panel.size = design
    panel.scale = Vector2.ONE*scale_factor
    panel.position = (ext-design*scale_factor)*0.5
func open_verse(chapter: int, slot: int) -> void:
    current = DATA.entry(chapter,slot)
    active = true
    camera_ok = false
    speech_ok = false
    pending = ""
    request_id += 1
    panel.show()
    _play()
func _play() -> void:
    if not active or not pending.is_empty():
        return
    film_ok = false
    movie.stop()
    title_label.text = str(current.get("reference",""))
    question.hide()
    camera_button.hide()
    mic_button.hide()
    next_button.hide()
    replay.hide()
    movie.show()
    status.text = "Bekijk eerst de versvideo. Daarna verschijnt de vraag."
    var path := "res://v16_films/c%d_%d.ogv" % [int(current.chapter),int(current.slot)]
    if not ResourceLoader.exists(path):
        status.text = "De versvideo ontbreekt. Deze vraag kan nog niet worden afgerond."
        replay.show()
        return
    movie.stream = load(path) as VideoStream
    if movie.stream == null:
        status.text = "De versvideo kon niet worden geopend."
        replay.show()
        return
    movie.play()
func _film_finished() -> void:
    if not active:
        return
    film_ok = true
    movie.hide()
    question.text = str(current.question)+"\nZoek "+str(current.reference)+" in je fysieke Schriftboek."
    question.show()
    camera_button.show()
    mic_button.show()
    next_button.show()
    replay.show()
    status.text = "Toon het volledige vers. Ondersteund: Statenvertaling met Sacred Names of oorspronkelijke naamvormen."
    _refresh()
func _refresh() -> void:
    camera_button.disabled = not film_ok or not pending.is_empty() or bridge == null
    mic_button.disabled = not film_ok or not camera_ok or not pending.is_empty() or bridge == null
    next_button.disabled = not (film_ok and camera_ok and speech_ok) or not pending.is_empty()
    replay.disabled = not pending.is_empty()
    if bridge == null:
        status.text = "Camera en microfoon zijn alleen beschikbaar in de nieuwe Android-build."
func _camera() -> void:
    if bridge == null or not film_ok or not pending.is_empty():
        return
    camera_ok = false
    speech_ok = false
    request_id += 1
    pending = "camera"
    status.text = "Fotografeer het volledige vers, scherp en goed belicht."
    _refresh()
    bridge.call("captureVerse",request_id)
func _speech() -> void:
    if bridge == null or not camera_ok or not pending.is_empty():
        return
    speech_ok = false
    request_id += 1
    pending = "speech"
    status.text = "Lees het volledige vers hardop. Spreek rustig en duidelijk."
    _refresh()
    bridge.call("recognizeVerse",request_id)
func _native_result(id: int, kind: String, value: String, error: String) -> void:
    if not active or id != request_id or kind != pending:
        return
    pending = ""
    if not error.is_empty():
        status.text = error+" • Probeer opnieuw."
    elif kind == "camera":
        camera_ok = DATA.matches_camera(current,value)
        status.text = "Juiste vers herkend. Lees het nu hardop." if camera_ok else "Niet het volledige juiste vers herkend. Fotografeer opnieuw; controleer de vertaling."
    else:
        speech_ok = DATA.matches_speech(current,value)
        status.text = "Juist! Het gefotografeerde en gesproken vers zijn bevestigd." if speech_ok else "De volledige tekst is niet herkend. Lees hetzelfde vers opnieuw."
    _refresh()
func _advance() -> void:
    if active and film_ok and camera_ok and speech_ok and pending.is_empty():
        active = false
        panel.hide()
        passed.emit()
func _close() -> void:
    dismiss()
    closed.emit()
func dismiss() -> void:
    active = false
    request_id += 1
    pending = ""
    movie.stop()
    panel.hide()
