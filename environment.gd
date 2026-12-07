extends Node3D
# Original procedural art, designed for the Godot 4.4 Compatibility renderer.
var rng := RandomNumberGenerator.new()
var mats: Dictionary = {}
var grass_material: ShaderMaterial
var water_material: ShaderMaterial

func _ready() -> void:
    rng.seed = 73452
    _atmosphere()
    _terrain()
    for i in range(24):
        var a := float(i) * TAU / 24.0
        var r := 13.0 + rng.randf_range(-1.5, 5.0)
        var p := Vector3(cos(a) * r, 0, sin(a) * r)
        if abs(p.x) > 3.2:
            _tree(p, rng.randf_range(0.8, 1.35), i % 4 == 0)
    for p in [Vector3(-6,0,2), Vector3(6,0,3), Vector3(-7,0,-8), Vector3(5,0,-10)]:
        _tree(p, 1.25, false)
    _pond(Vector3(8,0,-7))
    _meadow()
    for i in range(18):
        var a := rng.randf_range(0, TAU)
        var r := rng.randf_range(10, 17)
        var p := Vector3(cos(a)*r,0,sin(a)*r)
        if abs(p.x) > 2.5 and p.distance_to(Vector3(8,0,-7)) > 4:
            _rock(p, rng.randf_range(0.35,1.1))
    for i in range(16):
        var a := float(i) * TAU / 16.0
        var r := rng.randf_range(30, 43)
        var h := rng.randf_range(8, 17)
        _ellipsoid(Vector3(cos(a)*r,-2,sin(a)*r), Vector3(rng.randf_range(13,25),h*2, rng.randf_range(13,24)), _mat(Color("718d82").lerp(Color("a7b49b"),rng.randf()*0.5)), 12, 6)

func _atmosphere() -> void:
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color("3989c5")
    sky_mat.sky_horizon_color = Color("f1d7a4")
    sky_mat.ground_bottom_color = Color("789b7c")
    sky_mat.ground_horizon_color = Color("d6d9af")
    sky_mat.sun_angle_max = 20.0
    var sky := Sky.new()
    sky.sky_material = sky_mat
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color("dce9ff")
    env.ambient_light_energy = 0.62
    var world := WorldEnvironment.new()
    world.environment = env
    add_child(world)
    var sun := get_parent().get_node_or_null("Sun") as DirectionalLight3D
    if sun:
        sun.rotation_degrees = Vector3(-43,-40,0)
        sun.light_color = Color("fff0cd")
        sun.light_energy = 1.15
        sun.shadow_enabled = true
        sun.directional_shadow_max_distance = 43.0

func _mat(c: Color, metal: float = 0.0, rough: float = 0.85) -> StandardMaterial3D:
    var key := str(c) + str(metal) + str(rough)
    if mats.has(key):
        return mats[key] as StandardMaterial3D
    var m := StandardMaterial3D.new()
    m.albedo_color = c
    m.metallic = metal
    m.roughness = rough
    mats[key] = m
    return m

func _mesh(mesh: Mesh, pos: Vector3, material: Material) -> MeshInstance3D:
    var n := MeshInstance3D.new()
    n.mesh = mesh
    n.position = pos
    n.material_override = material
    add_child(n)
    return n

func _box(p: Vector3, size: Vector3, m: Material) -> MeshInstance3D:
    var shape := BoxMesh.new()
    shape.size = size
    return _mesh(shape,p,m)

func _ellipsoid(p: Vector3, size: Vector3, m: Material, segments: int = 12, rings: int = 7) -> MeshInstance3D:
    var shape := SphereMesh.new()
    shape.radial_segments = segments
    shape.rings = rings
    var n := _mesh(shape,p,m)
    n.scale = size
    return n

func _branch(a: Vector3,b: Vector3,r1: float,r2: float,m: Material) -> void:
    var shape := CylinderMesh.new()
    shape.height = a.distance_to(b)
    shape.bottom_radius = r1
    shape.top_radius = r2
    shape.radial_segments = 8
    var n := _mesh(shape,(a+b)*0.5,m)
    n.quaternion = Quaternion(Vector3.UP,(b-a).normalized())

func _terrain() -> void:
    var shader := Shader.new()
    shader.code = """shader_type spatial;
varying vec3 world_pos;
void vertex(){world_pos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise2(vec2 p){vec2 i=floor(p);vec2 f=fract(p);vec2 u=f*f*(3.0-2.0*f);return mix(mix(hash(i),hash(i+vec2(1,0)),u.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),u.x),u.y);}
void fragment(){vec2 p=world_pos.xz;float n=noise2(p*0.65)*0.65+noise2(p*5.0)*0.35;float edge=abs(p.x+sin(p.y*0.22)*0.32);float path=(1.0-smoothstep(1.0,1.55,edge))*smoothstep(-15.0,-13.0,p.y);vec3 grass=mix(vec3(0.12,0.28,0.08),vec3(0.43,0.58,0.19),n);vec3 dirt=mix(vec3(0.47,0.30,0.15),vec3(0.82,0.66,0.39),n);ALBEDO=mix(grass,dirt,path);ROUGHNESS=0.93;}
"""
    grass_material = ShaderMaterial.new()
    grass_material.shader = shader
    _box(Vector3(0,-0.15,0),Vector3(36,0.3,36),grass_material)
    var body := StaticBody3D.new()
    var collision := CollisionShape3D.new()
    var ground := BoxShape3D.new()
    ground.size = Vector3(36,0.3,36)
    collision.shape = ground
    collision.position.y = -0.15
    body.add_child(collision)
    add_child(body)
    for i in range(19):
        var p := Vector3(sin(float(i)*0.45)*0.25,0.012,8-float(i)*1.0)
        var stone := _ellipsoid(p,Vector3(1.4,0.075,0.65),_mat(Color("bda780").lerp(Color("947b58"),rng.randf()*0.7)),9,4)
        stone.rotation.y = rng.randf_range(-0.2,0.2)

func _tree(p: Vector3,s: float,palm: bool) -> void:
    var bark := _mat(Color("725039"))
    var dark := _mat(Color("4b372a"))
    var top := p+Vector3(0,3.8*s,0)
    _branch(p, p+Vector3(0,2*s,0),0.34*s,0.23*s,bark)
    _branch(p+Vector3(0,1.9*s,0),top,0.23*s,0.11*s,bark)
    for j in range(4):
        var a := float(j)*TAU/4.0
        _branch(p+Vector3(0,0.36,0),p+Vector3(cos(a)*0.75*s,0.04,sin(a)*0.75*s),0.12*s,0.045*s,dark)
    if palm:
        for j in range(7):
            var a := float(j)*TAU/7.0
            var leaf := _ellipsoid(top+Vector3(cos(a)*0.95*s,-0.13,sin(a)*0.95*s),Vector3(2.5*s,0.24*s,0.56*s),_mat(Color("538044")),10,5)
            leaf.rotation.y = -a
            leaf.rotation.z = -0.22
        return
    var shades := [Color("315b30"),Color("477b36"),Color("699a42"),Color("8ba94c")]
    for j in range(5):
        var a := float(j)*TAU/5.0+rng.randf_range(-0.3,0.3)
        var branch_end := top+Vector3(cos(a)*1.05*s,-0.55*s,sin(a)*1.05*s)
        _branch(p+Vector3(0,2.1*s,0),branch_end,0.13*s,0.035*s,bark)
        _ellipsoid(branch_end,Vector3(2.2*s,1.55*s,2.0*s),_mat(shades[j%4]))
    _ellipsoid(top+Vector3(0,0.45*s,0),Vector3(2.5*s,1.8*s,2.4*s),_mat(shades[2]))

func _rock(p: Vector3,s: float) -> void:
    var n := _ellipsoid(p+Vector3(0,s*0.18,0),Vector3(s*1.35,s*0.7,s),_mat(Color("8c8a77").lerp(Color("b7b29a"),rng.randf())),8,4)
    n.rotation.y = rng.randf_range(0,TAU)

func _meadow() -> void:
    # One instanced draw call for hundreds of grass tufts.
    var blade := PrismMesh.new()
    blade.size = Vector3(0.16,0.48,0.10)
    var multi := MultiMesh.new()
    multi.transform_format = MultiMesh.TRANSFORM_3D
    multi.use_colors = true
    multi.mesh = blade
    var positions: Array[Vector3] = []
    for i in range(1500):
        var p := Vector3(rng.randf_range(-17,17),0.11,rng.randf_range(-17,17))
        if abs(p.x)>1.65 and p.distance_to(Vector3(8,0,-7))>3.1:
            positions.append(p)
    multi.instance_count = positions.size()
    for i in range(positions.size()):
        var s := rng.randf_range(0.45,1.1)
        multi.set_instance_transform(i,Transform3D(Basis(Vector3.UP,rng.randf_range(0,TAU)).scaled(Vector3(s,s,s)),positions[i]))
        multi.set_instance_color(i,Color("779a3c").lerp(Color("bdc86a"),rng.randf()))
    var gm := StandardMaterial3D.new()
    gm.vertex_color_use_as_albedo = true
    gm.roughness = 1.0
    var inst := MultiMeshInstance3D.new()
    inst.multimesh = multi
    inst.material_override = gm
    inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(inst)
    for i in range(18):
        var p := Vector3(rng.randf_range(2,15)*(1 if i%2==0 else -1),0,rng.randf_range(-14,14))
        if p.distance_to(Vector3(8,0,-7))<3.0:
            continue
        var c := Color("f6d46e") if i%3==0 else Color("e5b3e3") if i%3==1 else Color("fff1dc")
        _branch(p,p+Vector3(0,0.32,0),0.022,0.013,_mat(Color("477d38")))
        for j in range(5):
            var a := float(j)*TAU/5.0
            _ellipsoid(p+Vector3(cos(a)*0.075,0.34,sin(a)*0.075),Vector3(0.13,0.055,0.13),_mat(c),7,4)
        _ellipsoid(p+Vector3(0,0.37,0),Vector3(0.10,0.07,0.10),_mat(Color("d49c35")),7,4)

func _pond(p: Vector3) -> void:
    _ellipsoid(p+Vector3(0,0.018,0),Vector3(5.4,0.10,4.0),_mat(Color("b7a481")),32,8)
    var shader := Shader.new()
    shader.code = """shader_type spatial;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){float wave=sin(wp.x*8.0+wp.z*5.0+TIME*1.5)*sin(wp.z*10.0-wp.x*3.0-TIME);float glint=pow(max(0.0,wave),10.0);ALBEDO=mix(vec3(0.025,0.34,0.36),vec3(0.16,0.63,0.65),wave*0.5+0.5)+glint*0.16;ROUGHNESS=0.24;SPECULAR=0.65;}
"""
    water_material = ShaderMaterial.new()
    water_material.shader = shader
    _ellipsoid(p+Vector3(0,0.068,0),Vector3(4.95,0.055,3.6),water_material,36,8)
    for i in range(16):
        var a := float(i)*TAU/16.0
        _rock(p+Vector3(cos(a)*2.65,0,sin(a)*1.95),rng.randf_range(0.25,0.55))
