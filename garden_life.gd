extends Node3D
const Art = preload("res://v14_art.gd")
# Additional original scenery; does not replace the existing terrain or pickups.
var birds: Array[Node3D] = []
var butterflies: Array[Node3D] = []
var elapsed := 0.0
var rng := RandomNumberGenerator.new()
var mats: Dictionary = {}
var cliff_material: StandardMaterial3D
var bark_material: StandardMaterial3D
var water_flow: MeshInstance3D
var foam: Array[Node3D] = []

func _ready() -> void:
    rng.seed = 24819
    cliff_material = _mat(Color("b5a68b"))
    if ResourceLoader.exists("res://v5_stone.png"):
        cliff_material.albedo_texture = load("res://v5_stone.png") as Texture2D
    cliff_material.uv1_scale = Vector3(1.7,1.7,1.7)
    cliff_material.cull_mode = BaseMaterial3D.CULL_DISABLED
    bark_material = _mat(Color("bca58b"))
    if ResourceLoader.exists("res://v5_bark.png"):
        bark_material.albedo_texture = load("res://v5_bark.png") as Texture2D
    bark_material.uv1_scale = Vector3(2.0,1.0,1.0)
    Art.material(bark_material,"bark")
    Art.material(cliff_material,"rock")
    var env_root := get_parent().get_node_or_null("GardenEnvironment")
    if env_root:
        for child in env_root.get_children():
            if child is WorldEnvironment and child.environment:
                child.environment.fog_density = 0.0095
                child.environment.ambient_light_energy = 0.63
                child.environment.fog_light_color = Color("91adc1")
            elif child is MeshInstance3D:
                var existing := child as MeshInstance3D
                _add_trunk_collision(existing)
                var trunk := existing.mesh as CylinderMesh
                if trunk!=null and trunk.height>0.6 and trunk.bottom_radius>0.07:
                    existing.material_override = bark_material
    var sun := get_parent().get_node_or_null("Sun") as DirectionalLight3D
    if sun:
        sun.light_energy = 0.94
        sun.rotation_degrees = Vector3(-42,-34,0)
        sun.light_color = Color("fff1dc")
    _landscape_v6(env_root)
    _flowers()
    _v14_undergrowth()
    _spring()
    _landmarks()
    _fruit()
    for i in range(5):
        birds.append(_winged(false,i))
    for i in range(9):
        butterflies.append(_winged(true,i))
    # V8 scenery is optional; the proven V7 garden survives a missing upgrade asset.
    if ResourceLoader.exists("res://v8_world.gd"):
        var scenery_script := load("res://v8_world.gd") as Script
        if scenery_script != null:
            var scenery := Node3D.new()
            scenery.name = "V8World"
            scenery.set_script(scenery_script)
            add_child(scenery)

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

# Original weathered geometry: a rocky waterfall visible from the path, with textured
# cliffs, a continuous water sheet, a pool and moving surface foam.
func _spring() -> void:
    var origin := Vector3(8.7,0,-9.6)
    for i in range(11):
        var a := float(i)*PI/10.0
        var p := origin+Vector3(cos(a)*2.65,0.70+sin(a)*0.70,-0.65-sin(a)*0.50)
        _weathered_rock(p,Vector3(rng.randf_range(0.9,1.5),rng.randf_range(1.3,2.1),rng.randf_range(0.65,1.1)),float(i))
    for i in range(6):
        var p := origin+Vector3((float(i)-2.5)*0.72,2.1+sin(float(i))*0.22,-0.92)
        _weathered_rock(p,Vector3(1.35,1.75,1.25),float(i)+19.0)
    var shader := Shader.new()
    shader.code = """shader_type spatial;
render_mode cull_disabled;
void fragment(){float v=UV.y*6.0-TIME*1.9;float streak=sin(UV.x*128.0+sin(v*3.0)*2.0);float ribbon=sin(UV.x*35.0+v*0.9);float foam=pow(max(0.0,sin(v*12.0+UV.x*25.0)),6.0);vec3 deep=vec3(0.06,0.26,0.31);vec3 whitewater=vec3(0.80,0.94,0.94);float f=clamp(0.42+streak*0.22+ribbon*0.14+foam*0.34+smoothstep(0.78,1.0,UV.y)*0.20,0.0,1.0);ALBEDO=mix(deep,whitewater,f);ROUGHNESS=0.28;SPECULAR=0.6;}
"""
    var water := ShaderMaterial.new()
    water.shader = shader
    var sheet := QuadMesh.new()
    sheet.size = Vector2(1.24,2.64)
    water_flow = _mesh(self,sheet,origin+Vector3(-0.15,1.35,-0.17),water)
    water_flow.rotation.x = -0.07
    var pool := _sphere(self,Vector3(8.35,0.105,-8.60),Vector3(2.4,0.05,2.0),_mat(Color("326c70")))
    pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    for i in range(16):
        var a := float(i)*TAU/16.0
        var p := Vector3(8+cos(a)*1.8,0.13,-7+sin(a)*1.26)
        _sphere(self,p,Vector3(0.30,0.038,0.23),_mat(Color("568a44")))
        if i%3==0:
            _sphere(self,p+Vector3(0,0.065,0),Vector3(0.15,0.10,0.15),_mat(Color("d48fbf")))
    for i in range(9):
        var ring := TorusMesh.new()
        ring.inner_radius = 0.17
        ring.outer_radius = 0.20
        ring.rings = 8
        ring.ring_segments = 24
        var mat := _mat(Color("c7e0d9"))
        var n := _mesh(self,ring,Vector3(8.55,0.155,-8.95),mat)
        n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        foam.append(n)

func _weathered_rock(p: Vector3,s: Vector3,phase: float) -> void:
    # Distorted latitude mesh with shared vertices and UVs, no imported stock models.
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var verts: Array[Vector3] = []
    var uv: Array[Vector2] = []
    const LAT := 10
    const LON := 16
    for j in range(LAT+1):
        var v := float(j)/float(LAT)
        var phi := PI*v
        for k in range(LON+1):
            var u := float(k)/float(LON)
            var a := TAU*u
            var r := 1.0+0.12*sin(a*3.0+phi*2.0+phase)+0.08*cos(a*5.0-phi*3.0+phase)
            var q := Vector3(sin(phi)*cos(a),cos(phi),sin(phi)*sin(a))
            verts.append(q*r*0.5*s)
            uv.append(Vector2(u,v))
    for j in range(LAT):
        for k in range(LON):
            var i := j*(LON+1)+k
            for index in [i,i+LON+1,i+1,i+1,i+LON+1,i+LON+2]:
                st.set_uv(uv[index])
                st.add_vertex(verts[index])
    st.index()
    st.generate_normals()
    var rock := _mesh(self,st.commit(),p,cliff_material)
    rock.rotation.y = phase*0.9

func _landmarks() -> void:
    # Asymmetric boulders and dense fern beds create depth at the sides of the route.
    for i in range(19):
        var side := -1.0 if i%2==0 else 1.0
        var p := Vector3(side*rng.randf_range(10.0,15.3),0.55,rng.randf_range(-12.0,11.0))
        if p.distance_to(Vector3(8.7,0,-9.6))<3.6:
            continue
        _weathered_rock(p,Vector3(rng.randf_range(0.7,2.2),rng.randf_range(1.0,2.6),rng.randf_range(0.8,1.8)),float(i)+30.0)
    var tr: Array[Transform3D] = []
    var co: Array[Color] = []
    for i in range(36):
        var side := -1.0 if i%2==0 else 1.0
        var p := Vector3(side*rng.randf_range(3.0,8.0),0,rng.randf_range(-11,11))
        if p.distance_to(Vector3(8,0,-7))<3.4:
            continue
        for j in range(7):
            var a := float(j)*TAU/7.0+rng.randf_range(-0.16,0.16)
            for k in range(4):
                var d := float(k)*0.10+0.13
                var b := Basis.from_euler(Vector3(0,-a,0.48-float(k)*0.12))*Basis.from_scale(Vector3(0.29-float(k)*0.04,0.045,0.12-float(k)*0.014))
                tr.append(Transform3D(b,p+Vector3(cos(a)*d,0.12+float(k)*0.065,sin(a)*d)))
                co.append(Color("456c2b").lerp(Color("8db74b"),rng.randf()))
    var leaf := SphereMesh.new()
    leaf.radial_segments = 8
    leaf.rings = 4
    _batch(leaf,tr,co)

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
    for i in range(foam.size()):
        var phase := fposmod(elapsed*0.67+float(i)/float(foam.size()),1.0)
        foam[i].scale = Vector3(0.4+phase*2.5,0.25,0.4+phase*2.5)
        foam[i].position = Vector3(8.55,0.155,-8.95+phase*1.1)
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

func _landscape_v6(env_root: Node) -> void:
    if env_root == null:
        return
    var mountain_path := "res://v7_mountains.glb"
    if not ResourceLoader.exists(mountain_path):
        mountain_path = "res://v6_mountains.glb"
    var mountain_scene: PackedScene = null
    if ResourceLoader.exists(mountain_path):
        mountain_scene = load(mountain_path) as PackedScene
    if mountain_scene != null:
        var mountains := mountain_scene.instantiate() as Node3D
        if mountains != null:
            add_child(mountains)
            # Old distant ridges are the only ArrayMesh children of the base garden.
            for child in env_root.get_children():
                if child is MeshInstance3D and child.mesh is ArrayMesh:
                    child.hide()
    if not ResourceLoader.exists("res://v6_ground.png") or not ResourceLoader.exists("res://v6_path.png"):
        return
    var ground_tex := load("res://v6_ground.png") as Texture2D
    var path_tex := load("res://v6_path.png") as Texture2D
    if ground_tex == null or path_tex == null:
        return
    var real_ground := Art.texture("ground","diff")
    var real_path := Art.texture("path","diff")
    if real_ground != null:
        ground_tex = real_ground
    if real_path != null:
        path_tex = real_path
    var shader := Shader.new()
    shader.code = """shader_type spatial;
uniform sampler2D ground_tex : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D path_tex : source_color, repeat_enable, filter_linear_mipmap;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float n2(vec2 p){vec2 i=floor(p);vec2 f=fract(p);vec2 u=f*f*(3.0-2.0*f);return mix(mix(hash(i),hash(i+vec2(1,0)),u.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),u.x),u.y);}
void fragment(){vec2 p=wp.xz;float n=n2(p*0.7);float edge=abs(p.x+sin(p.y*0.22)*0.32)+(n-0.5)*0.44;float path=(1.0-smoothstep(1.05,1.66,edge))*smoothstep(-15.0,-13.0,p.y);vec3 grass=texture(ground_tex,p*0.63).rgb*mix(0.66,0.98,n);vec3 soil=texture(path_tex,p*0.75).rgb*mix(0.72,1.02,n2(p*1.1));float pebble=smoothstep(0.88,0.98,n2(p*19.0));soil=mix(soil,vec3(0.41,0.34,0.25),pebble*0.42);ALBEDO=mix(grass,soil,path);ROUGHNESS=0.93;}
"""
    var material := ShaderMaterial.new()
    material.shader = shader
    material.set_shader_parameter("ground_tex",ground_tex)
    material.set_shader_parameter("path_tex",path_tex)
    for child in env_root.get_children():
        if child is MeshInstance3D and child.mesh is BoxMesh:
            var box := child.mesh as BoxMesh
            if box.size.x > 25.0 and box.size.z > 25.0:
                child.material_override = material

func _v14_undergrowth() -> void:
    var fern := Art.model("fern")
    var rocks := Art.model("rocks")
    for i in range(14):
        var side := -1.0 if i%2==0 else 1.0
        var p := Vector3(side*rng.randf_range(3.2,12.0),0,rng.randf_range(-7,10))
        if p.distance_to(Vector3(8,0,-7))>3.0 and p.distance_to(Vector3(-9,0,7))>3.5:
            Art.place(self,fern,p,rng.randf_range(0.35,0.65),rng.randf()*TAU)
    for i in range(4):
        var p := Vector3(-12.0+float(i)*7.0,0,13.2)
        Art.place(self,rocks,p,0.9,rng.randf()*TAU)
