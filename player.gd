extends CharacterBody3D

@export var speed: float = 4.2
@export var gravity: float = 20.0
@export var jump_speed: float = 7.0
var visual: Node3D
var camera_yaw := 0.0
var camera_pitch := -0.15
var camera_distance := 3.45
var shield_active := false
var shield_mesh: MeshInstance3D
var shield_rings: Array[MeshInstance3D] = []
var ring_time := 0.0
var controls_locked := false
var current_speed := 0.0
var drag_finger := -1

func _ready() -> void:
    visual = Node3D.new()
    visual.name = "CharacterVisual"
    visual.set_script(preload("res://character_visual.gd"))
    add_child(visual)
    var camera := get_node_or_null("Camera3D") as Camera3D
    if camera:
        camera.fov = 70.0
        camera.far = 150.0
    shield_mesh = MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 1.15
    sphere.height = 2.3
    shield_mesh.mesh = sphere
    var shader := Shader.new()
    shader.code = """shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add;
void fragment(){float rim=pow(1.0-abs(dot(normalize(NORMAL),normalize(VIEW))),2.1);float bands=pow(0.5+0.5*sin(VERTEX.y*18.0+TIME*3.0),9.0);ALBEDO=vec3(1.0,0.65,0.15);ALPHA=0.035+rim*0.42+bands*0.09;}
"""
    var glow := ShaderMaterial.new()
    glow.shader = shader
    shield_mesh.material_override = glow
    shield_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    shield_mesh.position.y = 0.08
    shield_mesh.visible = false
    add_child(shield_mesh)
    var gold := StandardMaterial3D.new()
    gold.albedo_color = Color("ffd273")
    gold.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    for i in range(3):
        var ring := MeshInstance3D.new()
        var torus := TorusMesh.new()
        torus.inner_radius = 1.13
        torus.outer_radius = 1.16
        torus.rings = 12
        torus.ring_segments = 48
        ring.mesh = torus
        ring.material_override = gold
        ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        ring.hide()
        add_child(ring)
        shield_rings.append(ring)
    if not InputMap.has_action("sprint"):
        InputMap.add_action("sprint")
    var key := InputEventKey.new()
    key.physical_keycode = KEY_SHIFT
    if not InputMap.action_has_event("sprint",key):
        InputMap.action_add_event("sprint",key)

func _unhandled_input(event: InputEvent) -> void:
    if controls_locked:
        drag_finger = -1
        return
    if event is InputEventScreenTouch:
        if event.pressed and event.position.x > get_viewport().get_visible_rect().size.x*0.46 and event.position.y < get_viewport().get_visible_rect().size.y*0.73 and drag_finger == -1:
            drag_finger = event.index
        elif not event.pressed and event.index == drag_finger:
            drag_finger = -1
    if event is InputEventScreenDrag and event.index == drag_finger:
        camera_yaw -= event.relative.x*0.006
        camera_pitch = clampf(camera_pitch-event.relative.y*0.004,-0.65,0.5)
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_Q:
        activate_shield()

func activate_shield() -> void:
    shield_active = not shield_active
    shield_mesh.visible = shield_active
    for ring in shield_rings:
        ring.visible = shield_active

func _physics_process(delta: float) -> void:
    var camera := get_node_or_null("Camera3D") as Camera3D
    if camera:
        var target := Vector3(sin(camera_yaw)*camera_distance,1.65+sin(camera_pitch)*2.1,cos(camera_yaw)*camera_distance)
        var focus := global_position+Vector3(0,0.38,0)
        var query := PhysicsRayQueryParameters3D.create(focus,global_position+target)
        query.exclude = [get_rid()]
        var hit := get_world_3d().direct_space_state.intersect_ray(query)
        if not hit.is_empty():
            var hit_pos: Vector3 = hit["position"]
            var hit_normal: Vector3 = hit["normal"]
            target = to_local(hit_pos+hit_normal*0.18)
        camera.position = camera.position.lerp(target,1.0-exp(-14.0*delta))
        camera.look_at(focus,Vector3.UP)
    if not is_on_floor():
        velocity.y -= gravity*delta
    elif velocity.y < 0.0:
        velocity.y = 0.0
    if not controls_locked and is_on_floor() and Input.is_action_just_pressed("jump"):
        velocity.y = jump_speed
    var axes := Input.get_vector("ui_left","ui_right","ui_up","ui_down",0.14) if not controls_locked else Vector2.ZERO
    var direction := Vector3(axes.x,0,axes.y).rotated(Vector3.UP,camera_yaw)
    var pace := speed*1.65 if Input.is_action_pressed("sprint") and not shield_active else speed
    if shield_active:
        pace *= 0.82
    velocity.x = move_toward(velocity.x,direction.x*pace,25.0*delta)
    velocity.z = move_toward(velocity.z,direction.z*pace,25.0*delta)
    if direction.length() > 0.1:
        visual.rotation.y = lerp_angle(visual.rotation.y,atan2(-direction.x,-direction.z),minf(delta*11.0,1.0))
    current_speed = Vector2(velocity.x,velocity.z).length()
    move_and_slide()
    visual.call("animate_walk",delta,clampf(current_speed/speed,0.0,1.65),not is_on_floor())
    if global_position.y < -10.0:
        global_position = Vector3(0,1.4,4)
        velocity = Vector3.ZERO
    if shield_active:
        ring_time += delta
        for i in range(shield_rings.size()):
            shield_rings[i].rotation = Vector3(sin(ring_time*0.8+i)*0.65,ring_time*0.5+i*TAU/3.0,cos(ring_time*0.9+i)*0.75)

# Preserve movement, camera and shield while taking a different story role.
func set_character_role(role_name: String) -> void:
    if role_name not in ["traveller","adamah"]:
        return
    var facing := visual.rotation.y
    remove_child(visual)
    visual.queue_free()
    visual = Node3D.new()
    visual.name = "CharacterVisual"
    visual.set_script(preload("res://character_visual.gd"))
    visual.set("visual_variant",role_name)
    visual.rotation.y = facing
    add_child(visual)
