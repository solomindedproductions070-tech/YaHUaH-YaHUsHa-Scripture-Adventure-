extends Node3D
# Additional original scenery; does not replace the existing terrain or pickups.
var birds: Array[Node3D] = []
var butterflies: Array[Node3D] = []
var elapsed := 0.0
var rng := RandomNumberGenerator.new()
var mats: Dictionary = {}

func _ready() -> void:
    rng.seed = 24819
    var env_root := get_parent().get_node_or_null("GardenEnvironment")
    if env_root:
        for child in env_root.get_children():
            if child is WorldEnvironment and child.environment:
                child.environment.fog_density = 0.0048
                child.environment.ambient_light_energy = 0.56
                child.environment.fog_light_color = Color("aac6d5")
            elif child is MeshInstance3D:
                _add_trunk_collision(child as MeshInstance3D)
    var sun := get_parent().get_node_or_null("Sun") as DirectionalLight3D
    if sun:
        sun.light_energy = 1.04
        sun.light_color = Color("ffecd0")
    _flowers()
    _spring()
    _fruit()
    for i in range(5):
        birds.append(_winged(false,i))
    for i in range(9):
        butterflies.append(_winged(true,i))

func _add_trunk_collision(inst: MeshInstance3D) -> void:
    # Match the wide lower trunk segments of the existing procedural trees.
    var cylinder := inst.mesh as CylinderMesh
    if cylinder == null or cylinder.bottom_radius < 0.17 or cylinder.height < 1.0:
        return
    var body := StaticBody3D.new()
    var collider := CollisionShape3D.new()
    var shape := CylinderShape3D.new()
    shape.radius = maxf(cylinder.top_radius,cylinder.bottom_radius)*0.92
    shape.height = cylinder.height
    collider.shape = shape
    body.add_child(collider)
    add_child(body)
    body.global_transform = inst.global_transform

func _mat(c: Color) -> StandardMaterial3D:
    if mats.has(c):
        return mats[c] as StandardMaterial3D
    var m := StandardMaterial3D.new()
    m.albedo_color = c
    m.roughness = 0.77
    mats[c] = m
    return m

func _mesh(parent: Node3D,shape: Mesh,p: Vector3,m: Material) -> MeshInstance3D:
    var inst := MeshInstance3D.new()
    inst.mesh = shape
    inst.position = p
    inst.material_override = m
    parent.add_child(inst)
    return inst

func _sphere(parent: Node3D,p: Vector3,s: Vector3,m: Material) -> MeshInstance3D:
    var shape := SphereMesh.new()
    shape.radial_segments = 12
    shape.rings = 7
    var inst := _mesh(parent,shape,p,m)
    inst.scale = s
    return inst

func _box(p: Vector3,s: Vector3,m: Material) -> MeshInstance3D:
    var shape := BoxMesh.new()
    shape.size = s
    return _mesh(self,shape,p,m)

func _batch(mesh: Mesh,transforms: Array[Transform3D],colors: Array[Color]) -> void:
    var mat := StandardMaterial3D.new()
    mat.vertex_color_use_as_albedo = true
    mat.roughness = 0.84
    var mm := MultiMesh.new()
    mm.transform_format = MultiMesh.TRANSFORM_3D
    mm.use_colors = true
    mm.mesh = mesh
    mm.instance_count = transforms.size()
    for i in range(transforms.size()):
        mm.set_instance_transform(i,transforms[i])
        mm.set_instance_color(i,colors[i])
    var inst := MultiMeshInstance3D.new()
    inst.multimesh = mm
    inst.material_override = mat
    inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(inst)

func _flowers() -> void:
    var transforms: Array[Transform3D] = []
    var colors: Array[Color] = []
    var palette := [Color("e8b44d"),Color("d383c5"),Color("fff2ca"),Color("a26adb")]
    for i in range(115):
        var side := -1.0 if i%2==0 else 1.0
        var p := Vector3(side*rng.randf_range(1.75,4.0),0,rng.randf_range(-10,6))
        var h := rng.randf_range(0.13,0.32)
        transforms.append(Transform3D(Basis.from_scale(Vector3(0.024,h*2.0,0.024)),p+Vector3(0,h*0.5,0)))
        colors.append(Color("56833d"))
        for j in range(5):
            var a := float(j)*TAU/5.0
            transforms.append(Transform3D(Basis.from_scale(Vector3(0.11,0.035,0.10)),p+Vector3(cos(a)*0.065,h,sin(a)*0.065)))
            colors.append(palette[i%4])
        transforms.append(Transform3D(Basis.from_scale(Vector3(0.07,0.06,0.07)),p+Vector3(0,h+0.02,0)))
        colors.append(Color("f1a735"))
    var mesh := SphereMesh.new()
    mesh.radial_segments = 8
    mesh.rings = 4
    _batch(mesh,transforms,colors)

func _spring() -> void:
    var origin := Vector3(10.3,0,-8.4)
    for i in range(10):
        var a := float(i)*PI/9.0
        var rock := _sphere(self,origin+Vector3(cos(a)*1.25,0.35+sin(a)*0.45,sin(a)*0.65),Vector3(0.95,1.05,0.85),_mat(Color("817c69").lerp(Color("a7a48a"),rng.randf())))
        rock.rotation.y = a
    var shader := Shader.new()
    shader.code = """shader_type spatial;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){float s=sin(wp.x*41.0+sin(wp.y*9.0+TIME*4.0)*2.0);float f=pow(max(0.0,sin(wp.y*25.0+TIME*8.0+wp.x*6.0)),5.0);ALBEDO=mix(vec3(0.12,0.42,0.48),vec3(0.79,0.91,0.94),clamp(s*0.22+f*0.6+0.28,0.0,1.0));ROUGHNESS=0.36;}
"""
    var water := ShaderMaterial.new()
    water.shader = shader
    _box(origin+Vector3(-0.25,0.65,-0.36),Vector3(0.65,1.2,0.075),water)
    for i in range(12):
        var a := float(i)*TAU/12.0
        var p := Vector3(8+cos(a)*1.9,0.12,-7+sin(a)*1.3)
        _sphere(self,p,Vector3(0.30,0.038,0.23),_mat(Color("568a44")))
        if i%3==0:
            _sphere(self,p+Vector3(0,0.065,0),Vector3(0.15,0.10,0.15),_mat(Color("d48fbf")))

func _fruit() -> void:
    # Fruit on original nearby trees, grouped as small, visible clusters.
    var t: Array[Transform3D] = []
    var c: Array[Color] = []
    for base in [Vector3(-6,0,2),Vector3(6,0,3),Vector3(-7,0,-8),Vector3(5,0,-10)]:
        for i in range(13):
            var a := float(i)*TAU/13.0
            var pos: Vector3 = base+Vector3(cos(a)*rng.randf_range(0.55,1.1),rng.randf_range(2.5,3.35),sin(a)*rng.randf_range(0.55,1.1))
            t.append(Transform3D(Basis.from_scale(Vector3(0.17,0.19,0.17)),pos))
            c.append(Color("e2a543").lerp(Color("af5033"),rng.randf()))
    var mesh := SphereMesh.new()
    mesh.radial_segments = 10
    mesh.rings = 5
    _batch(mesh,t,c)

func _winged(small: bool,i: int) -> Node3D:
    var root := Node3D.new()
    add_child(root)
    var s := 0.28 if small else 0.64
    root.scale = Vector3.ONE*s
    root.set_meta("phase",float(i)*1.73)
    var body_color := Color("352548") if small else Color("eee0c2")
    var wing_color := Color("d5a24c") if small else Color("b7ab91")
    _sphere(root,Vector3.ZERO,Vector3(0.20,0.16,0.55),_mat(body_color))
    _sphere(root,Vector3(0,0.08,-0.24),Vector3(0.17,0.17,0.20),_mat(body_color))
    for side in [-1,1]:
        var joint := Node3D.new()
        joint.name = "LeftWing" if side<0 else "RightWing"
        root.add_child(joint)
        var wing := _sphere(joint,Vector3(side*0.34,0,0),Vector3(0.74,0.06,0.43),_mat(wing_color))
        wing.rotation.y = side*0.18
        if small:
            _sphere(joint,Vector3(side*0.25,0,0.24),Vector3(0.45,0.06,0.32),_mat(Color("b26b4a")))
    return root

func _process(delta: float) -> void:
    elapsed += delta
    for i in range(birds.size()):
        var bird := birds[i]
        var a := elapsed*0.26+float(bird.get_meta("phase"))
        bird.position = Vector3(cos(a)*11.5,5.5+sin(a*1.7)*0.65,sin(a)*10.0)
        bird.rotation.y = atan2(sin(a)*11.5,-cos(a)*10.0)
        _flap(bird,elapsed*9.0+float(i),0.52)
    for i in range(butterflies.size()):
        var butterfly := butterflies[i]
        var a := elapsed*0.9+float(butterfly.get_meta("phase"))
        var side := -1.0 if i%2==0 else 1.0
        butterfly.position = Vector3(side*(2.5+sin(a)*0.7),0.8+sin(a*1.8)*0.45,-8.0+float(i)*1.55+cos(a)*0.75)
        butterfly.rotation.y = -a
        _flap(butterfly,elapsed*18.0+float(i),0.92)

func _flap(root: Node3D,t: float,amplitude: float) -> void:
    var left := root.get_node("LeftWing") as Node3D
    var right := root.get_node("RightWing") as Node3D
    left.rotation.z = sin(t)*amplitude
    right.rotation.z = -sin(t)*amplitude
