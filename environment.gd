extends Node3D
# Original procedural art, designed for the Godot 4.4 Compatibility renderer.
var rng := RandomNumberGenerator.new()
var mats: Dictionary = {}
var grass_material: ShaderMaterial
var water_material: ShaderMaterial
var leaf_material: StandardMaterial3D
var grass_cards: StandardMaterial3D
var leaf_transforms: Array[Transform3D] = []
var leaf_colors: Array[Color] = []

func _ready() -> void:
    rng.seed = 73452
    _atmosphere()
    leaf_material = _cutout(preload("res://garden_leaves.png"))
    grass_cards = _cutout(preload("res://garden_grass.png"))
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
    _batch_cards(leaf_transforms,leaf_colors,leaf_material,false)
    _ridge(24.0,47.0,7.0,Color("596f57"),0.4)
    _ridge(46.0,85.0,16.0,Color("657d7e"),1.9)
    _ridge(81.0,125.0,23.0,Color("81969c"),3.1)

func _atmosphere() -> void:
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color("4e83a5")
    sky_mat.sky_horizon_color = Color("e5c7a2")
    sky_mat.ground_bottom_color = Color("789b7c")
    sky_mat.ground_horizon_color = Color("bcc7ab")
    sky_mat.sun_angle_max = 20.0
    var sky := Sky.new()
    sky.sky_material = sky_mat
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = sky
    env.fog_enabled = true
    env.fog_light_color = Color("b7c8c0")
    env.fog_density = 0.012
    env.fog_sky_affect = 0.16
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color("dce9ff")
    env.ambient_light_energy = 0.43
    var world := WorldEnvironment.new()
    world.environment = env
    add_child(world)
    var sun := get_parent().get_node_or_null("Sun") as DirectionalLight3D
    if sun:
        sun.rotation_degrees = Vector3(-29,-40,0)
        sun.light_color = Color("fff0cd")
        sun.light_energy = 0.88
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
void fragment(){vec2 p=world_pos.xz;float n=noise2(p*0.65)*0.65+noise2(p*17.0)*0.35;float edge=abs(p.x+sin(p.y*0.22)*0.32);float path=(1.0-smoothstep(1.0,1.55,edge))*smoothstep(-15.0,-13.0,p.y);vec3 grass=mix(vec3(0.075,0.13,0.037),vec3(0.24,0.32,0.10),n);vec3 dirt=mix(vec3(0.29,0.18,0.09),vec3(0.53,0.39,0.23),n);ALBEDO=mix(grass,dirt,path);ROUGHNESS=0.93;}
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
    for i in range(37):
        var p := Vector3(sin(float(i)*0.45)*0.25,0.012,8-float(i)*0.54)
        var stone := _ellipsoid(p,Vector3(rng.randf_range(0.48,1.14),0.075,rng.randf_range(0.24,0.48)),_mat(Color("8f816b").lerp(Color("655949"),rng.randf()*0.7)),9,4)
        stone.rotation.y = rng.randf_range(-0.2,0.2)

func _cutout(tex: Texture2D) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_texture = tex
    m.vertex_color_use_as_albedo = true
    m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
    m.alpha_scissor_threshold = 0.42
    m.cull_mode = BaseMaterial3D.CULL_DISABLED
    m.roughness = 1.0
    return m

func _batch_cards(transforms: Array[Transform3D], colors: Array[Color], material: Material, no_shadow: bool) -> void:
    var quad := QuadMesh.new()
    quad.size = Vector2.ONE
    var batch := MultiMesh.new()
    batch.transform_format = MultiMesh.TRANSFORM_3D
    batch.use_colors = true
    batch.mesh = quad
    batch.instance_count = transforms.size()
    for i in range(transforms.size()):
        batch.set_instance_transform(i,transforms[i])
        batch.set_instance_color(i,colors[i])
    var inst := MultiMeshInstance3D.new()
    inst.multimesh = batch
    inst.material_override = material
    if no_shadow:
        inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(inst)

func _leaf_spray(p: Vector3, size: float) -> void:
    for k in range(6):
        var b := Basis.from_euler(Vector3(rng.randf_range(-1.3,1.3),rng.randf_range(0,TAU),rng.randf_range(-1.0,1.0)))
        var pos := p+Vector3(rng.randf_range(-0.45,0.45),rng.randf_range(-0.38,0.38),rng.randf_range(-0.45,0.45))*size
        leaf_transforms.append(Transform3D(b * Basis.from_scale(Vector3(size,size,1)),pos))
        leaf_colors.append(Color(0.80,0.91,0.70).lerp(Color(1.0,1.0,0.93),rng.randf()))

func _tree(p: Vector3,s: float,palm: bool) -> void:
    var bark := _mat(Color("594333"))
    var dark := _mat(Color("3e3025"))
    var h := rng.randf_range(3.2,4.6)*s
    var middle := p+Vector3(rng.randf_range(-0.25,0.25),h*0.49,rng.randf_range(-0.25,0.25))
    var top := middle+Vector3(rng.randf_range(-0.50,0.50),h*0.51,rng.randf_range(-0.50,0.50))
    _branch(p,middle,0.24*s,0.15*s,bark)
    _branch(middle,top,0.15*s,0.055*s,bark)
    for j in range(5):
        var a := float(j)*TAU/5.0
        _branch(p+Vector3(0,0.30,0),p+Vector3(cos(a)*0.58*s,0.04,sin(a)*0.58*s),0.095*s,0.024*s,dark)
    var count := 8 if palm else 6
    for j in range(count):
        var a := float(j)*TAU/float(count)+rng.randf_range(-0.3,0.3)
        var end := top+Vector3(cos(a)*rng.randf_range(0.9,1.65)*s,rng.randf_range(-0.7,0.35)*s,sin(a)*rng.randf_range(0.9,1.65)*s)
        var start := middle.lerp(top,rng.randf_range(0.05,0.62))
        var elbow := start.lerp(end,0.55)+Vector3(0,0.18*s,0)
        _branch(start,elbow,0.085*s,0.047*s,bark)
        _branch(elbow,end,0.047*s,0.013*s,bark)
        _leaf_spray(end,2.45*s)
        _leaf_spray(elbow.lerp(end,0.6)+Vector3(0,0.37*s,0),1.85*s)
    _leaf_spray(top+Vector3(0,0.4*s,0),2.6*s)

func _ridge(inner: float,outer: float,height: float,color: Color,phase: float) -> void:
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var points: Array[Vector3] = []
    var slices := 96
    for ring in range(5):
        var t := float(ring)/4.0
        var radius := lerpf(inner,outer,t)
        for j in range(slices+1):
            var a := float(j)*TAU/float(slices)
            var shape := 0.60+0.20*sin(a*5.0+phase)+0.13*sin(a*11.0+phase)+0.07*cos(a*19.0)
            var y := -1.0+pow(maxf(0.0,sin(t*PI)),1.2)*height*shape
            points.append(Vector3(cos(a)*radius,y,sin(a)*radius))
    for ring in range(4):
        for j in range(slices):
            var k := ring*(slices+1)+j
            for idx in [k,k+slices+1,k+1,k+1,k+slices+1,k+slices+2]:
                var v: Vector3 = points[idx]
                st.set_color(color.lerp(Color("a6a99a"),clampf(v.y/height,0,1)*0.26))
                st.add_vertex(v)
    st.generate_normals()
    var m := StandardMaterial3D.new()
    m.vertex_color_use_as_albedo = true
    m.cull_mode = BaseMaterial3D.CULL_DISABLED
    m.roughness = 1.0
    _mesh(st.commit(),Vector3.ZERO,m)

func _rock(p: Vector3,s: float) -> void:
    var n := _ellipsoid(p+Vector3(0,s*0.18,0),Vector3(s*1.35,s*0.7,s),_mat(Color("8c8a77").lerp(Color("b7b29a"),rng.randf())),8,4)
    n.rotation.y = rng.randf_range(0,TAU)

func _meadow() -> void:
    var transforms: Array[Transform3D] = []
    var colors: Array[Color] = []
    for i in range(2500):
        var p := Vector3(rng.randf_range(-17,17),0,rng.randf_range(-17,17))
        if abs(p.x)<1.70 or p.distance_to(Vector3(8,0,-7))<3.1:
            continue
        var size := rng.randf_range(0.25,0.65)
        for j in range(2):
            var b := Basis(Vector3.UP,rng.randf_range(0,TAU))
            transforms.append(Transform3D(b * Basis.from_scale(Vector3(size,size,1)),p+Vector3(0,size*0.43,0)))
            colors.append(Color(0.76,0.84,0.65).lerp(Color.WHITE,rng.randf()))
    _batch_cards(transforms,colors,grass_cards,true)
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
void fragment(){float wave=sin(wp.x*8.0+wp.z*5.0+TIME*1.5)*sin(wp.z*10.0-wp.x*3.0-TIME);float glint=pow(max(0.0,wave),10.0);ALBEDO=mix(vec3(0.015,0.13,0.14),vec3(0.065,0.30,0.29),wave*0.5+0.5)+glint*0.055;ROUGHNESS=0.24;SPECULAR=0.65;}
"""
    water_material = ShaderMaterial.new()
    water_material.shader = shader
    _ellipsoid(p+Vector3(0,0.068,0),Vector3(4.95,0.055,3.6),water_material,36,8)
    for i in range(16):
        var a := float(i)*TAU/16.0
        _rock(p+Vector3(cos(a)*2.65,0,sin(a)*1.95),rng.randf_range(0.25,0.55))
