extends Control
const GOLD := Color("eac778")
const INK := Color("171420")
const BOOKS := ["Barashyt", "Shamuth", "UYaHqara", "Bamadabar", "Dabarym", "YaHUsua", "Shuphatym", "Shamu'AL", "Malak'ym", "Thalym", "Myshla", "Yashayahu", "Yarmayahu", "Yachazqa'al", "Dany'al", "Matathyahu", "Marqus", "Luqas", "Ma'asym", "Yahuchanan", "Chazayu"]
var canvas: Control
var info: Label
var chapter_list: VBoxContainer
var free_mode := false
var selected_book := 0

func _ready() -> void:
    var bg := ColorRect.new()
    bg.color = INK
    add_child(bg)
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    canvas = Control.new()
    add_child(canvas)
    canvas.size = Vector2(960,540)
    var border := Panel.new()
    canvas.add_child(border)
    border.position = Vector2(18,18)
    border.size = Vector2(924,504)
    var style := StyleBoxFlat.new()
    style.bg_color = Color("242031")
    style.border_color = GOLD
    style.set_border_width_all(2)
    style.set_corner_radius_all(18)
    border.add_theme_stylebox_override("panel",style)
    _label("YaHUaH YaHUsHa",Vector2(45,28),Vector2(870,49),38)
    _label("SCRIPTURE ADVENTURE",Vector2(45,79),Vector2(870,35),24)
    _label("Made by YaHUsHa Minded Productions • Nature assets: Poly Haven (CC0)",Vector2(45,118),Vector2(870,25),13)
    _btn("Verder met chronologisch verhaal",Vector2(48,158),Vector2(380,49),_resume)
    _btn("Vrije verkenning / hoofdstukken",Vector2(48,217),Vector2(380,49),_toggle_mode)
    _btn("Beleef Barashyt 2:15",Vector2(48,276),Vector2(380,49),_verse)
    _label("SCHRIFTBIBLIOTHEEK",Vector2(450,154),Vector2(460,32),22)
    var selector := OptionButton.new()
    canvas.add_child(selector)
    selector.position = Vector2(460,195)
    selector.size = Vector2(440,44)
    for name in BOOKS:
        selector.add_item(name)
    selector.item_selected.connect(_book)
    var scroll := ScrollContainer.new()
    canvas.add_child(scroll)
    scroll.position = Vector2(460,249)
    scroll.size = Vector2(440,180)
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    chapter_list = VBoxContainer.new()
    chapter_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    scroll.add_child(chapter_list)
    info = _label("Verhaalmodus • hoofdstukken worden op volgorde geopend.",Vector2(52,448),Vector2(856,60),17)
    info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    _book(0)
    get_viewport().size_changed.connect(_layout)
    _layout()

func _label(t: String,p: Vector2,s: Vector2,fs: int) -> Label:
    var l := Label.new()
    l.text = t
    l.add_theme_color_override("font_color",GOLD)
    l.add_theme_font_size_override("font_size",fs)
    l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    canvas.add_child(l)
    l.position = p
    l.size = s
    return l

func _btn(t: String,p: Vector2,s: Vector2,action: Callable) -> void:
    var b := Button.new()
    b.text = t
    b.add_theme_font_size_override("font_size",19)
    canvas.add_child(b)
    b.position = p
    b.size = s
    b.pressed.connect(action)

func _layout() -> void:
    var screen := get_viewport_rect().size
    var f := minf(screen.x/960.0,screen.y/540.0)
    canvas.scale = Vector2.ONE*f
    canvas.position = (screen-Vector2(960,540)*f)*0.5

func _book(index: int) -> void:
    selected_book = index
    for c in chapter_list.get_children():
        chapter_list.remove_child(c)
        c.queue_free()
    if index != 0:
        var l := Label.new()
        l.text = "Nog niet speelbaar — inhoud in ontwikkeling."
        chapter_list.add_child(l)
        return
    var titles := ["1 • In het begin","2 • De tuin van Adan","3 • De keuze"]
    for i in range(3):
        var b := Button.new()
        b.text = titles[i]
        b.custom_minimum_size.y = 48
        b.disabled = not free_mode and i > 0 and not AdventureRoute.chapter_done(i)
        b.pressed.connect(_chapter.bind(i+1))
        chapter_list.add_child(b)
    var note := Label.new()
    note.text = "4–50: nog niet beschikbaar"
    chapter_list.add_child(note)

func _toggle_mode() -> void:
    free_mode = not free_mode
    info.text = "Vrije verkenning • beschikbare scènes zonder verhaalblokkade.\nBarashyt 1/2 gebruiken hun bestaande voortgang." if free_mode else "Verhaalmodus • hoofdstukken worden op volgorde geopend."
    _book(selected_book)

func _chapter(n: int) -> void:
    if not AdventureRoute.launch(n,free_mode):
        info.text = "Hoofdstuk nog vergrendeld of kon niet laden."

func _resume() -> void:
    if not AdventureRoute.resume_campaign():
        info.text = "Het verhaal kon niet worden geopend. Kies Barashyt 1."

func _verse() -> void:
    get_tree().change_scene_to_file("res://v11_verse.tscn")
