extends Node3D
# Optional V8 scenery layer; never modifies chapter progress or existing rig.
var env_root: Node3D
var crown_count := 0
var hill: StaticBody3D
var bridge: StaticBody3D
var water: MeshInstance3D
var rng := RandomNumberGenerator.new()
var stone: StandardMaterial3D
var moss: StandardMaterial3D
var wood: StandardMaterial3D
var stream_sound: AudioStreamPlayer3D

func _ready() -> void:
    rng.seed = 80374
    env_root = get_parent().get_parent().get_node_or_null("GardenEnvironment") as Node3D
    if env_root == null:
        return
    stone = _material(Color("928777"),"res://v5_stone.png")
    moss = _material(Color("718449"),"res://v6_ground.png")
    wood = _material(Color("a58a69"),"res://v5_bark.png")
    _refine_atmosphere()
    _replace_crowns()
    _make_overlook()
    _make_stream()

func _material(color: Color, path: String = "") -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = 0.87
    if path != "" and ResourceLoader.exists(path):
        m.albedo_texture = load(path) as Texture2D
        m.uv1_scale = Vector3(1.7,1.7,1.7)
    return m

func _refine_atmosphere() -> void:
    for child in env_root.get_children():
        if child is WorldEnvironment and child.environment:
            var atmosphere: Environment = child.environment
            atmosphere.ambient_light_energy = 0.48
            atmosphere.fog_density = 0.0065
            atmosphere.fog_light_color = Color("9eafba")
            if atmosphere.sky and atmosphere.sky.sky_material is ProceduralSkyMaterial:
                var sky_mat := atmosphere.sky.sky_material as ProceduralSkyMaterial
                sky_mat.sky_top_color = Color("4e91c3")
                sky_mat.sky_horizon_color = Color("c3d6d8")
    var sun := get_parent().get_parent().get_node_or_null("Sun") as DirectionalLight3D
    if sun:
        sun.rotation_degrees = Vector3(-46,-38,0)
        sun.light_energy = 1.05
        sun.light_color = Color("fff1d2")

func _replace_crowns() -> void:
    var scenes: Array[PackedScene] = []
    for path in ["res://v8_crown_1.glb","res://v8_crown_2.glb"]:
        if not ResourceLoader.exists(path):
            return
        var scene := load(path) as PackedScene
        if scene == null:
            return
        scenes.append(scene)
    # Detect the bottom trunk segment using its actual transformed lower endpoint.
    # This leaves the original tree collisions and branches intact.
    var positions: Array[Vector3] = []
    var sizes: Array[float] = []
    for child in env_root.get_children():
        if not child is MeshInstance3D:
            continue
        var inst := child as MeshInstance3D
        var cylinder := inst.mesh as CylinderMesh
        if cylinder == null or cylinder.bottom_radius < 0.17 or cylinder.height < 1.0:
            continue
        var bottom := inst.global_transform * Vector3(0,-cylinder.height*0.5,0)
        if absf(bottom.y)>0.16:
            continue
        positions.append(to_local(bottom))
        sizes.append(cylinder.height/1.96)
    if positions.size()<10:
        return
    for i in range(positions.size()):
        var crown := scenes[i%2].instantiate() as Node3D
        if crown == null:
            continue
        if crown.find_children("*","MeshInstance3D",true,false).is_empty() and not crown is MeshInstance3D:
            crown.free()
            continue
        crown.name = "Crown_%02d" % i
        add_child(crown)
        crown.position = positions[i]
        crown.scale = Vector3(sizes[i]*1.03,sizes[i],sizes[i]*1.03)
        crown.rotation.y = rng.randf_range(0,TAU)
        crown_count += 1
    # Do not hide the old foliage unless every replacement was created.
    if crown_count != positions.size():
        for child in get_children():
            if str(child.name).begins_with("Crown_"):
                child.queue_free()
        crown_count = 0
        return
    for child in env_root.get_children():
        if child is MultiMeshInstance3D:
            var batch := child as MultiMeshInstance3D
            var mat := batch.material_override as StandardMaterial3D
            if mat != null and mat.albedo_texture != null and mat.albedo_texture.resource_path.ends_with("garden_leaves.png"):
                batch.hide()

func _mesh(parent: Node3D, model: Mesh, p: Vector3, material: Material) -> MeshInstance3D:
    var inst := MeshInstance3D.new()
    inst.mesh = model
    inst.position = p
    inst.material_override = material
    parent.add_child(inst)
    return inst

func _box(parent: Node3D, p: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
    var model := BoxMesh.new()
    model.size = size
    return _mesh(parent,model,p,material)

func _solid_box(parent: Node3D, p: Vector3, size: Vector3, material: Material) -> StaticBody3D:
    var body := StaticBody3D.new()
    parent.add_child(body)
    body.position = p
    _box(body,Vector3.ZERO,size,material)
    var shape := BoxShape3D.new()
    shape.size = size
    var col := CollisionShape3D.new()
    col.shape = shape
    body.add_child(col)
    return body

func _hill_height(x: float,z: float) -> float:
    var radial := Vector2(x/3.5,z/3.0).length()
    return 1.05*pow(maxf(0.0,1.0-radial*radial),2.0)

func _hill_vertex(st: SurfaceTool,x: float,z: float) -> void:
    st.set_uv(Vector2(x,z)*0.45)
    st.add_vertex(Vector3(x,_hill_height(x,z)-0.015,z))

func _make_overlook() -> void:
    # A gentle walkable slope, safely away from all five original pickups.
    hill = StaticBody3D.new()
    hill.name = "WestOverlook"
    add_child(hill)
    hill.position = Vector3(-9.1,0,7.3)
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    const CELLS := 32
    for iz in range(CELLS):
        for ix in range(CELLS):
            var x := -3.5+7.0*float(ix)/CELLS
            var z := -3.0+6.0*float(iz)/CELLS
            var xx := x+7.0/CELLS
            var zz := z+6.0/CELLS
            # Clockwise winding when viewed from above (Godot front face convention).
            _hill_vertex(st,x,z)
            _hill_vertex(st,xx,z)
            _hill_vertex(st,x,zz)
            _hill_vertex(st,xx,z)
            _hill_vertex(st,xx,zz)
            _hill_vertex(st,x,zz)
    st.index()
    st.generate_normals()
    var terrain := st.commit()
    var terrain_mat := ShaderMaterial.new()
    var terrain_shader := Shader.new()
    terrain_shader.code = """shader_type spatial;
uniform sampler2D grass : source_color, repeat_enable, filter_linear_mipmap;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){vec3 c=texture(grass,wp.xz*0.63).rgb;ALBEDO=c*(0.78+0.12*sin(wp.x*1.3+wp.z*0.8));ROUGHNESS=0.93;}
"""
    terrain_mat.shader = terrain_shader
    if moss.albedo_texture != null:
        terrain_mat.set_shader_parameter("grass",moss.albedo_texture)
        _mesh(hill,terrain,Vector3.ZERO,terrain_mat)
    else:
        _mesh(hill,terrain,Vector3.ZERO,moss)
    var col := CollisionShape3D.new()
    col.shape = terrain.create_trimesh_shape()
    hill.add_child(col)
    # Small irregular stone markers outline the viewpoint, not a blocking wall.
    for i in range(7):
        var a := 0.45+float(i)*0.50
        var x := cos(a)*1.3
        var z := sin(a)*1.3
        var rock := SphereMesh.new()
        rock.radial_segments = 10
        rock.rings = 6
        var item := _mesh(hill,rock,Vector3(x,_hill_height(x,z)+0.10,z),stone)
        item.scale = Vector3(0.34,0.22,0.27)
        item.rotation.y = a
    var mark := Label3D.new()
    mark.text = "Uitkijkpunt"
    mark.font_size = 34
    mark.modulate = Color("e8d9ad")
    mark.outline_size = 5
    mark.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    mark.position = Vector3(0,1.65,0)
    hill.add_child(mark)

func _river_x(z: float) -> float:
    return 12.5+sin(z*0.32)*0.95

func _river_vertex(st: SurfaceTool,z: float,side: float) -> void:
    var width := 0.76+sin(z*0.6)*0.09
    st.set_uv(Vector2(side*0.5+0.5,(z+6.0)/15.0))
    st.add_vertex(Vector3(_river_x(z)+side*width,0.036,z))

func _make_stream() -> void:
    # A shallow scenic stream on the existing terrain, with a physical bridge.
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for i in range(64):
        var z := -5.8+15.0*float(i)/64.0
        var zz := -5.8+15.0*float(i+1)/64.0
        _river_vertex(st,z,-1.0)
        _river_vertex(st,z,1.0)
        _river_vertex(st,zz,-1.0)
        _river_vertex(st,z,1.0)
        _river_vertex(st,zz,1.0)
        _river_vertex(st,zz,-1.0)
    st.generate_normals()
    var shader := Shader.new()
    shader.code = """shader_type spatial;
render_mode cull_disabled;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
 float ripple=sin(wp.z*16.0-TIME*3.2+sin(wp.x*9.0+TIME)*1.8);
 float detail=sin(wp.x*30.0+wp.z*8.0-TIME*2.0);
 float edge=pow(abs(UV.x*2.0-1.0),9.0);
 float glint=pow(max(0.0,ripple*0.55+detail*0.45),7.0);
 ALBEDO=mix(vec3(0.035,0.18,0.20),vec3(0.16,0.39,0.36),0.50+ripple*0.18+detail*0.09)+glint*0.15+edge*0.11;
 ROUGHNESS=0.25; SPECULAR=0.75;
}
"""
    var water_mat := ShaderMaterial.new()
    water_mat.shader = shader
    water = _mesh(self,st.commit(),Vector3.ZERO,water_mat)
    water.name = "ShallowStream"
    water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    # Move existing grass cards out of the water, without touching other foliage.
    for child in env_root.get_children():
        if child is MultiMeshInstance3D:
            var batch := child as MultiMeshInstance3D
            var mat := batch.material_override as StandardMaterial3D
            if mat == null or mat.albedo_texture == null or not mat.albedo_texture.resource_path.ends_with("garden_grass.png"):
                continue
            var mm := batch.multimesh
            if mm == null:
                continue
            for i in range(mm.instance_count):
                var tr := mm.get_instance_transform(i)
                var p := tr.origin
                if p.z>-5.9 and p.z<9.3 and absf(p.x-_river_x(p.z))<0.92:
                    tr.origin.y = -2.0
                    mm.set_instance_transform(i,tr)
    var bank_mesh := SphereMesh.new()
    bank_mesh.radial_segments = 9
    bank_mesh.rings = 5
    for i in range(30):
        var z := -5.6+14.5*float(i)/29.0
        for side in [-1.0,1.0]:
            var p := Vector3(_river_x(z)+side*0.85,0.035,z)
            var rock := _mesh(self,bank_mesh,p,stone)
            rock.scale = Vector3(rng.randf_range(0.25,0.48),rng.randf_range(0.12,0.25),rng.randf_range(0.30,0.56))
            rock.rotation.y = rng.randf_range(0,TAU)
    _make_bridge()
    if ResourceLoader.exists("res://v8_stream.ogg"):
        var audio := load("res://v8_stream.ogg") as AudioStreamOggVorbis
        if audio != null:
            audio.loop = true
            stream_sound = AudioStreamPlayer3D.new()
            stream_sound.stream = audio
            stream_sound.volume_db = -15.0
            stream_sound.max_distance = 13.0
            stream_sound.unit_size = 3.0
            stream_sound.position = Vector3(_river_x(1.0),0.15,1.0)
            add_child(stream_sound)
            stream_sound.play()

func _make_bridge() -> void:
    var root := Node3D.new()
    root.name = "StreamCrossing"
    root.position = Vector3(_river_x(1.0),0,1.0)
    add_child(root)
    # A level physical deck with a ramp at each end. Travel is along X.
    bridge = _solid_box(root,Vector3(0,0.18,0),Vector3(2.5,0.14,1.65),wood)
    bridge.name = "WalkableDeck"
    for i in range(11):
        _box(root,Vector3(-1.15+float(i)*0.23,0.265,0),Vector3(0.217,0.035,1.69),wood)
    for side in [-1.0,1.0]:
        var ramp := _solid_box(root,Vector3(side*1.72,0.10,0),Vector3(0.98,0.12,1.65),wood)
        ramp.rotation.z = -side*0.22
        for x in [-1.04,0.0,1.04]:
            _solid_box(root,Vector3(x,0.51,side*0.81),Vector3(0.10,0.64,0.10),wood)
        _solid_box(root,Vector3(0,0.79,side*0.81),Vector3(2.20,0.09,0.10),wood)
