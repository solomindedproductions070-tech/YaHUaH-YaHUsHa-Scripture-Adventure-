extends Control

func _ready() -> void:
    var screen := get_viewport_rect().size
    _make_button("ui_up", Vector2(105, screen.y - 215))
    _make_button("ui_down", Vector2(105, screen.y - 85))
    _make_button("ui_left", Vector2(35, screen.y - 150))
    _make_button("ui_right", Vector2(175, screen.y - 150))
    _make_button("jump", Vector2(screen.x - 105, screen.y - 135))

func _make_button(action: String, pos: Vector2) -> void:
    var button := TouchScreenButton.new()
    var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
    img.fill(Color(0.85, 0.65, 0.15, 0.85))
    button.texture_normal = ImageTexture.create_from_image(img)
    button.action = action
    button.position = pos
    button.visibility_mode = TouchScreenButton.VISIBILITY_TOUCHSCREEN_ONLY
    add_child(button)
