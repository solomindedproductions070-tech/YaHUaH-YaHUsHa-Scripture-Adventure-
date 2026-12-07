extends Control
# Round, high-contrast multi-touch controls; retains existing Input actions.
var controls: Dictionary = {}

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    for action in ["ui_up","ui_down","ui_left","ui_right","jump"]:
        var button := TouchScreenButton.new()
        button.texture_normal = _texture(action,false)
        button.texture_pressed = _texture(action,true)
        button.action = action
        button.visibility_mode = TouchScreenButton.VISIBILITY_TOUCHSCREEN_ONLY
        add_child(button)
        controls[action] = button
    get_viewport().size_changed.connect(_layout)
    _layout()

func _layout() -> void:
    var screen := get_viewport_rect().size
    var side := clampf(screen.y/7.5,65.0,110.0)
    var center := Vector2(side*1.65,screen.y-side*1.65)
    var offsets := {"ui_up":Vector2(0,-1),"ui_down":Vector2(0,1),"ui_left":Vector2(-1,0),"ui_right":Vector2(1,0)}
    for action in controls:
        var button := controls[action] as TouchScreenButton
        button.scale = Vector2.ONE*(side/96.0)
        var p := Vector2(screen.x-side*1.1,screen.y-side*1.3)
        if offsets.has(action):
            var offset: Vector2 = offsets[action]
            p = center + offset*side*0.82
        button.position = p-Vector2.ONE*side*0.5

func _texture(action: String,pressed: bool) -> ImageTexture:
    var img := Image.create(96,96,false,Image.FORMAT_RGBA8)
    img.fill(Color.TRANSPARENT)
    var fill := Color(0.42,0.29,0.08,0.94) if pressed else Color(0.055,0.045,0.09,0.77)
    var gold := Color(0.97,0.80,0.39,0.95)
    for y in range(96):
        for x in range(96):
            var p := Vector2(float(x)-47.5,float(y)-47.5)
            var d := p.length()
            if d>45:
                continue
            var c := fill if d<40 else gold
            var arrow := p
            match action:
                "ui_down": arrow = p.rotated(PI)
                "ui_left": arrow = p.rotated(PI/2)
                "ui_right": arrow = p.rotated(-PI/2)
            if action=="jump":
                if (abs(p.x)<4 and p.y>-15 and p.y<18) or (abs(p.x)<19 and abs(p.y+14+abs(p.x)*0.75)<4) or (abs(p.x)<19 and abs(p.y-23)<3):
                    c = gold
            elif (arrow.y>=-20 and arrow.y<=1 and abs(arrow.x)<(arrow.y+20)*0.88+2) or (abs(arrow.x)<7 and arrow.y>0 and arrow.y<20):
                c = gold
            img.set_pixel(x,y,c)
    return ImageTexture.create_from_image(img)
