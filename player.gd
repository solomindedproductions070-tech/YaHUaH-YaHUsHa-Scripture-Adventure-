
extends CharacterBody3D

@export var speed: float = 5.0

func _physics_process(delta: float) -> void:
    var direction := Vector3.ZERO

    if Input.is_action_pressed("ui_up"):
        direction.z -= 1
    if Input.is_action_pressed("ui_down"):
        direction.z += 1
    if Input.is_action_pressed("ui_left"):
        direction.x -= 1
    if Input.is_action_pressed("ui_right"):
        direction.x += 1

    direction = direction.normalized()
    velocity.x = direction.x * speed
    velocity.z = direction.z * speed
    velocity.y = 0.0

    move_and_slide()
