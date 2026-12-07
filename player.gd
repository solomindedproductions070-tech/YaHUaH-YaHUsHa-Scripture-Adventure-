extends CharacterBody3D

@export var speed: float = 5.0
@export var gravity: float = 20.0
@export var jump_speed: float = 7.0
var visual: Node3D
var camera_yaw := 0.0
var camera_pitch := -0.20
var camera_distance := 4.7
var shield_active := false
var shield_mesh: MeshInstance3D

func _ready() -> void:
    visual = Node3D.new()
    visual.name = "CharacterVisual"
    visual.set_script(load("res://character_visual.gd"))
    add_child(visual)
    var camera := get_node_or_null("Camera3D") as Camera3D
    if camera:
        camera.fov = 64.0
        camera.far = 150.0
    shield_mesh = MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 1.25
    sphere.height = 2.5
    shield_mesh.mesh = sphere
    var glow := StandardMaterial3D.new()
    glow.albedo_color = Color(1.0, 0.78, 0.24, 0.23)
    glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    glow.cull_mode = BaseMaterial3D.CULL_DISABLED
    shield_mesh.material_override = glow
    shield_mesh.position.y = 0.1
    shield_mesh.visible = false
    add_child(shield_mesh)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventScreenDrag and event.position.x > get_viewport().get_visible_rect().size.x * 0.45:
        camera_yaw -= event.relative.x * 0.006
        camera_pitch = clamp(camera_pitch - event.relative.y * 0.004, -0.55, 0.35)
    if event is InputEventKey and event.pressed and event.keycode == KEY_Q:
        activate_shield()

func activate_shield() -> void:
    shield_active = not shield_active
    shield_mesh.visible = shield_active

func _physics_process(delta: float) -> void:
    var camera := get_node_or_null("Camera3D") as Camera3D
    if camera:
        var target := Vector3(sin(camera_yaw) * camera_distance, 1.95 + sin(camera_pitch) * 2.0, cos(camera_yaw) * camera_distance)
        camera.position = camera.position.lerp(target,1.0-exp(-12.0*delta))
        camera.look_at(Vector3(0, 0.38, 0), Vector3.UP)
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
    direction = direction.rotated(Vector3.UP, camera_yaw)
    velocity.x = move_toward(velocity.x,direction.x*speed,30.0*delta)
    velocity.z = move_toward(velocity.z,direction.z*speed,30.0*delta)
    if direction.length() > 0.1:
        visual.rotation.y = lerp_angle(visual.rotation.y, atan2(-direction.x, -direction.z), minf(delta * 9.0,1.0))
    visual.call("animate_walk", delta, clampf(Vector2(velocity.x,velocity.z).length()/speed,0.0,1.0))
    move_and_slide()
    if global_position.y < -12.0:
        global_position = Vector3(0, 1.4, 4)
        velocity = Vector3.ZERO
