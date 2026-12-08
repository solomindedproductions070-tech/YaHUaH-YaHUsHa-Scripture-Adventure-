extends CanvasLayer
# Only local, rights-cleared Ogg Theora videos. No browser watch-time guesses.
const FILM_SIZE := Vector2(960,540)
var parent_scene: Node
var chapter := 0
var panel: Panel
var screen: VideoStreamPlayer
var note: Label
var watched := false
var active := false
var next_button: Button
var back_button: Button
var restore: Callable

func configure(host: Node, n: int, on_close: Callable) -> void:
    parent_scene = host
    chapter = n
    restore = on_close
    layer = 20
    panel = Panel.new()
    add_child(panel)
    panel.size = FILM_SIZE
    var style := StyleBoxFlat.new()
    style.bg_color = Color("111019")
    panel.add_theme_stylebox_override("panel",style)
    screen = VideoStreamPlayer.new()
    panel.add_child(screen)
    screen.position = Vector2(0,0)
    screen.size = Vector2(960,460)
    screen.expand = true
    screen.finished.connect(_finished)
    note = Label.new()
    panel.add_child(note)
    note.position = Vector2(10,461)
    note.size = Vector2(940,30)
    note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    back_button = Button.new()
    panel.add_child(back_button)
    back_button.position = Vector2(12,497)
    back_button.size = Vector2(455,35)
    back_button.text = "Terug naar avontuur"
    back_button.pressed.connect(_close)
    next_button = Button.new()
    panel.add_child(next_button)
    next_button.position = Vector2(493,497)
    next_button.size = Vector2(455,35)
    next_button.text = "Film opnieuw bekijken"
    next_button.pressed.connect(_replay)
    next_button.disabled = true
    panel.hide()
    get_viewport().size_changed.connect(_layout)
    _layout()

func _layout() -> void:
    var extent := get_viewport().get_visible_rect().size
    var factor := minf(extent.x/FILM_SIZE.x,extent.y/FILM_SIZE.y)
    panel.scale = Vector2.ONE*factor
    panel.position = (extent-FILM_SIZE*factor)*0.5

func open() -> bool:
    if active:
        return false
    var path := "res://films/barashyt_%02d.ogv" % chapter
    if not ResourceLoader.exists(path):
        return false
    var video := load(path) as VideoStream
    if video == null:
        return false
    active = true
    panel.show()
    screen.stream = video
    note.text = "Barashyt %d • Hoofdstukfilm" % chapter
    next_button.disabled = true
    screen.play()
    return true

func _finished() -> void:
    if not active:
        return
    watched = true
    var cfg := ConfigFile.new()
    cfg.load("user://chapter_films_v14.cfg")
    cfg.set_value("barashyt",str(chapter),true)
    if cfg.save("user://chapter_films_v14.cfg") != OK:
        note.text = "Film afgespeeld, maar opslaan is mislukt."
    else:
        note.text = "Hoofdstukfilm voltooid."
    next_button.disabled = false

func _replay() -> void:
    if active and screen.stream != null:
        next_button.disabled = true
        screen.play()

func _close() -> void:
    screen.stop()
    active = false
    panel.hide()
    if restore.is_valid():
        restore.call()
