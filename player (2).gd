extends CharacterBody3D

@export var speed: float = 5.0
@export var gravity: float = 20.0
@export var jump_speed: float = 7.0
var visual: Node3D

func _ready() -> void:
    visual = Node3D.new()
    visual.name = "CharacterVisual"
    visual.set_script(load("res://character_visual.gd"))
    add_child(visual)

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta
    elif velocity.y < 0.0:
        velocity.y = 0.0
    if is_on_floor() and Input.is_action_just_pressed("jump"):
        velocity.y = jump_speed
    var direction := Vector3.ZERO
    if Input.is_action_pressed("ui_up"):
        direction.z -= 1.0
    if Input.is_action_pressed("ui_down"):
        direction.z += 1.0
    if Input.is_action_pressed("ui_left"):
        direction.x -= 1.0
    if Input.is_action_pressed("ui_right"):
        direction.x += 1.0
    direction = direction.normalized()
    velocity.x = direction.x * speed
    velocity.z = direction.z * speed
    if direction.length() > 0.1:
        visual.rotation.y = lerp_angle(visual.rotation.y, atan2(-direction.x, -direction.z), delta * 9.0)
    visual.call("animate_walk", delta, direction.length())
    move_and_slide()
    if global_position.y < -12.0:
        global_position = Vector3(0, 1.4, 4)
        velocity = Vector3.ZERO
