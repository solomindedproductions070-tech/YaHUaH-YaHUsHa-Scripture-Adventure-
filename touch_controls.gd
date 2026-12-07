extends Control
# Analog virtual joystick plus separate jump and run buttons. Keyboard remains supported.
var stick_finger := -1
var stick_axis := Vector2.ZERO
var stick_center := Vector2.ZERO
var radius := 72.0
var jump_button: TouchScreenButton
var run_button: TouchScreenButton
const ACTIONS := ["ui_left","ui_right","ui_up","ui_down"]

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    if not InputMap.has_action("sprint"):
        InputMap.add_action("sprint")
    jump_button = _make_button("jump",false)
    run_button = _make_button("sprint",true)
    get_viewport().size_changed.connect(_layout)
    _layout()

func _make_button(action: String,run: bool) -> TouchScreenButton:
    var b := TouchScreenButton.new()
    b.texture_normal = _texture(run,false)
    b.texture_pressed = _texture(run,true)
    b.action = action
    b.visibility_mode = TouchScreenButton.VISIBILITY_TOUCHSCREEN_ONLY
    add_child(b)
    return b

func _layout() -> void:
    var screen := get_viewport_rect().size
    radius = clampf(screen.y*0.115,50.0,94.0)
    stick_center = Vector2(radius*1.45,screen.y-radius*1.45)
    var size := radius*0.94
    jump_button.scale = Vector2.ONE*size/96.0
    run_button.scale = jump_button.scale
    jump_button.position = Vector2(screen.x-size*1.28,screen.y-size*1.68)
    run_button.position = Vector2(screen.x-size*2.52,screen.y-size*1.12)
    queue_redraw()

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and stick_finger == -1 and event.position.distance_to(stick_center)<radius*1.3:
            stick_finger = event.index
            _move_stick(event.position)
            get_viewport().set_input_as_handled()
        elif not event.pressed and event.index==stick_finger:
            _release_stick()
            get_viewport().set_input_as_handled()
    elif event is InputEventScreenDrag and event.index==stick_finger:
        _move_stick(event.position)
        get_viewport().set_input_as_handled()

func _move_stick(p: Vector2) -> void:
    stick_axis = ((p-stick_center)/radius).limit_length(1.0)
    var raw := stick_axis
    if raw.length()<0.16:
        raw = Vector2.ZERO
    var strengths := [maxf(0,-raw.x),maxf(0,raw.x),maxf(0,-raw.y),maxf(0,raw.y)]
    for i in range(ACTIONS.size()):
        if strengths[i]>0.0:
            Input.action_press(ACTIONS[i],strengths[i])
        else:
            Input.action_release(ACTIONS[i])
    queue_redraw()

func _release_stick() -> void:
    stick_finger = -1
    stick_axis = Vector2.ZERO
    for action in ACTIONS:
        Input.action_release(action)
    queue_redraw()

func _notification(what: int) -> void:
    if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
        _release_stick()

func _draw() -> void:
    if not DisplayServer.is_touchscreen_available():
        return
    var gold := Color(0.89,0.74,0.42,0.9)
    draw_circle(stick_center,radius,Color(0.07,0.045,0.12,0.58))
    draw_arc(stick_center,radius,0,TAU,64,gold,2.5,true)
    draw_arc(stick_center,radius*0.65,0,TAU,48,Color(0.89,0.74,0.42,0.28),1.5,true)
    var knob := stick_center+stick_axis*radius*0.62
    draw_circle(knob,radius*0.37,Color(0.30,0.17,0.41,0.92))
    draw_arc(knob,radius*0.37,0,TAU,40,gold,2.5,true)
    for i in range(4):
        var a := float(i)*PI/2.0
        var v := Vector2(cos(a),sin(a))
        draw_line(stick_center+v*radius*0.76,stick_center+v*radius*0.89,gold,2.0,true)
    var font := ThemeDB.fallback_font
    if jump_button and run_button:
        var jp := jump_button.position+Vector2(0,-5)
        var rp := run_button.position+Vector2(0,-5)
        draw_string(font,jp,"SPRING",HORIZONTAL_ALIGNMENT_LEFT,-1,15,gold)
        draw_string(font,rp,"REN",HORIZONTAL_ALIGNMENT_LEFT,-1,15,gold)

func _texture(run: bool,pressed: bool) -> ImageTexture:
    var img := Image.create(96,96,false,Image.FORMAT_RGBA8)
    img.fill(Color.TRANSPARENT)
    var gold := Color("eac778")
    for y in range(96):
        for x in range(96):
            var p := Vector2(x-47.5,y-47.5)
            var d := p.length()
            if d>45:
                continue
            var c := Color(0.24,0.13,0.34,0.85) if not pressed else Color(0.53,0.34,0.16,0.96)
            if d>41:
                c = gold
            if run:
                if abs(p.y+8.0-abs(p.x)*0.65)<3.5 and abs(p.x)<19 or abs(p.y-8.0-abs(p.x)*0.65)<3.5 and abs(p.x)<19:
                    c = gold
            elif (abs(p.x)<4 and p.y>-17 and p.y<19) or (abs(p.x)<17 and abs(p.y+17-abs(p.x))<4):
                c = gold
            img.set_pixel(x,y,c)
    return ImageTexture.create_from_image(img)
