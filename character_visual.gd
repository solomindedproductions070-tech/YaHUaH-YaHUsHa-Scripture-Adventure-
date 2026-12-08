extends Node3D
# Original articulated stylized traveller. Front faces -Z.
var left_leg: Node3D
var right_leg: Node3D
var left_arm: Node3D
var right_arm: Node3D
var motion_time := 0.0
var elbows: Array[Node3D] = []
var knees: Array[Node3D] = []
var materials: Dictionary = {}
var fringes: Array[Node3D] = []
var head: Node3D
var rigged_character: Node3D
var rig_animation: AnimationPlayer
var rig_clips: Dictionary = {}
var rig_current := ""
var visual_variant := "traveller"
var human_model_loaded := false
const SKIN := Color("66402c")
const ROBE := Color("35204f")
const DARK := Color("291737")
const GOLD := Color("d3a94e")
const HAIR := Color("21191b")

func _ready() -> void:
    if _try_v15_human():
        return
    if _try_v7_character():
        return
    # Fitted torso, layered fabric panels and tapered hem.
    if not _model(self,"v6_robe.glb",Vector3.ZERO):
        _robe_mesh()
    _taper(self,"Belt",Vector3(0,-0.13,0),0.29,0.31,0.10,GOLD,Vector3(1,1,0.70))
    _box(self,"Belt clasp",Vector3(0,-0.13,-0.218),Vector3(0.14,0.12,0.038),Color("f4d18a"))
    _shape(self,"Collar",Vector3(0,0.42,0),Vector3(0.35,0.08,0.30),GOLD)
    _shape(self,"Neck",Vector3(0,0.47,0),Vector3(0.18,0.22,0.17),SKIN)
    head = _joint(Vector3(0,0.055,0))
    head.scale = Vector3(0.84,0.89,0.86)
    if not _model(head,"v6_head.glb",Vector3.ZERO):
        _shape(head,"Head",Vector3(0,0.69,0),Vector3(0.42,0.49,0.40),SKIN)
        _shape(head,"Jaw",Vector3(0,0.56,-0.023),Vector3(0.32,0.24,0.32),SKIN)
        _shape(head,"Hair base",Vector3(0,0.86,0.022),Vector3(0.43,0.20,0.40),HAIR)
        for row in range(3):
            for i in range(13):
                var a := float(i)*TAU/13.0+float(row)*0.28
                var r := 0.18-float(row)*0.029
                _shape(head,"Coiled hair",Vector3(cos(a)*r,0.86+float(row)*0.043,sin(a)*r*0.9),Vector3(0.092,0.093,0.092),HAIR,10,6)
        _shape(head,"Nose",Vector3(0,0.68,-0.192),Vector3(0.075,0.10,0.085),Color("89543b"))
        for side in [-1.0,1.0]:
            _shape(head,"Ear",Vector3(side*0.208,0.69,0),Vector3(0.085,0.13,0.08),SKIN)
            _shape(head,"Eye",Vector3(side*0.086,0.734,-0.185),Vector3(0.071,0.038,0.023),Color("e6c6a5"))
            _shape(head,"Pupil",Vector3(side*0.086,0.734,-0.200),Vector3(0.032,0.032,0.015),HAIR)
            _shape(head,"Brow",Vector3(side*0.086,0.77,-0.181),Vector3(0.09,0.021,0.022),HAIR)
            _shape(head,"Beard side",Vector3(side*0.115,0.56,-0.12),Vector3(0.12,0.16,0.12),HAIR)
        _shape(head,"Beard",Vector3(0,0.49,-0.12),Vector3(0.22,0.17,0.16),HAIR)
        _shape(head,"Mouth",Vector3(0,0.59,-0.203),Vector3(0.09,0.018,0.018),Color("3a2020"))
    left_arm = _joint(Vector3(-0.30,0.30,0))
    right_arm = _joint(Vector3(0.30,0.30,0))
    for arm in [left_arm,right_arm]:
        if not _model(arm,"v6_upper_sleeve.glb",Vector3.ZERO):
            _limb(arm,"Tailored upper sleeve",Vector3(0,-0.01,0),Vector3(0,-0.235,0),0.112,0.078,ROBE)
        var elbow := Node3D.new()
        elbow.position = Vector3(0,-0.235,0)
        arm.add_child(elbow)
        elbows.append(elbow)
        _shape(elbow,"Cloth elbow",Vector3.ZERO,Vector3(0.15,0.15,0.15),ROBE)
        if not _model(elbow,"v6_fore_sleeve.glb",Vector3.ZERO):
            _limb(elbow,"Forearm sleeve",Vector3.ZERO,Vector3(0,-0.14,0),0.077,0.065,ROBE)
        _taper(elbow,"Gold cuff",Vector3(0,-0.14,0),0.076,0.075,0.052,GOLD,Vector3.ONE)
        var hand_file := "v6_hand_l.glb" if arm == left_arm else "v6_hand_r.glb"
        if not _model(elbow,hand_file,Vector3(0,-0.16,0)):
            _shape(elbow,"Hand",Vector3(0,-0.22,0),Vector3(0.115,0.16,0.10),SKIN)
            _shape(elbow,"Thumb",Vector3(-0.043,-0.195,-0.022),Vector3(0.045,0.081,0.041),SKIN,10,6)
    left_leg = _joint(Vector3(-0.14,-0.43,0))
    right_leg = _joint(Vector3(0.14,-0.43,0))
    for leg in [left_leg,right_leg]:
        _limb(leg,"Linen trousers",Vector3.ZERO,Vector3(0,-0.23,0),0.093,0.075,Color("d8c29a"))
        var knee := Node3D.new()
        knee.position = Vector3(0,-0.23,0)
        leg.add_child(knee)
        knees.append(knee)
        _shape(knee,"Linen knee",Vector3.ZERO,Vector3(0.15,0.15,0.15),Color("d8c29a"))
        _limb(knee,"Lower leg",Vector3.ZERO,Vector3(0,-0.16,0),0.072,0.053,SKIN)
        _shape(knee,"Sandal",Vector3(0,-0.18,-0.055),Vector3(0.19,0.09,0.32),Color("503225"))
        for z in [-0.12,0.02]:
            _box(knee,"Sandal strap",Vector3(0,-0.148,z),Vector3(0.18,0.024,0.044),GOLD)
    # One bundle on each of four corners, each with a separate blue strand.
    for x in [-1.0,1.0]:
        for z in [-1.0,1.0]:
            var bundle := _joint(Vector3(x*0.265,-0.54,z*0.18))
            fringes.append(bundle)
            _shape(bundle,"Knot",Vector3.ZERO,Vector3(0.044,0.055,0.043),Color("e9dec6"),10,6)
            for k in range(5):
                var strand := CylinderMesh.new()
                strand.top_radius = 0.006
                strand.bottom_radius = 0.004
                strand.height = 0.21+float(k%2)*0.02
                strand.radial_segments = 5
                var item := _attach(bundle,"Fringe",Vector3((float(k)-2.0)*0.012,-0.116,0),strand,Color("2354ae") if k==1 else Color("eee1ca"))
                item.rotation.z = (float(k)-2.0)*0.045
    # Bound Torah at the hip with gold ornaments, not a weapon.
    _box(self,"Torah pages",Vector3(0.30,-0.10,-0.17),Vector3(0.12,0.24,0.18),Color("f0d9ad"))
    for x in [0.233,0.367]:
        _box(self,"Torah cover",Vector3(x,-0.10,-0.17),Vector3(0.026,0.27,0.21),Color("553626"))
    _box(self,"Gold cover ornament",Vector3(0.384,-0.10,-0.17),Vector3(0.012,0.13,0.08),GOLD)

func _robe_mesh() -> void:
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var profiles := [Vector3(0.43,0.115,0.105),Vector3(0.40,0.19,0.135),Vector3(0.32,0.275,0.15),Vector3(0.16,0.255,0.165),Vector3(0.01,0.235,0.155),Vector3(-0.13,0.27,0.18),Vector3(-0.22,0.29,0.20),Vector3(-0.36,0.32,0.22),Vector3(-0.48,0.34,0.23),Vector3(-0.57,0.36,0.24)]
    var points: Array[Vector3] = []
    var uvs: Array[Vector2] = []
    const SEGMENTS := 40
    for row in range(profiles.size()):
        var profile: Vector3 = profiles[row]
        for j in range(SEGMENTS+1):
            var a := float(j)*TAU/float(SEGMENTS)
            var fold := 1.0+0.022*sin(a*12.0+float(row)*0.25)*(0.5+float(row)*0.12)
            points.append(Vector3(cos(a)*profile.y*fold,profile.x,sin(a)*profile.z*fold))
            uvs.append(Vector2(float(j)/float(SEGMENTS),float(row)/float(profiles.size()-1)))
    for row in range(profiles.size()-1):
        for j in range(SEGMENTS):
            var k := row*(SEGMENTS+1)+j
            for idx in [k,k+1,k+SEGMENTS+1,k+1,k+SEGMENTS+2,k+SEGMENTS+1]:
                st.set_uv(uvs[idx])
                st.add_vertex(points[idx])
    st.index()
    st.generate_normals()
    var cloth := ShaderMaterial.new()
    var sh := Shader.new()
    sh.code = """shader_type spatial;
render_mode cull_disabled;
void fragment(){float thread=sin(UV.x*420.0)*sin(UV.y*620.0);float fold=0.86+0.14*sin(UV.x*75.398);vec3 purple=vec3(0.22,0.095,0.34)*fold+thread*0.013;float hem=smoothstep(0.93,0.945,UV.y);float seam=1.0-smoothstep(0.008,0.017,abs(fract(UV.x*4.0+0.5)-0.5));float diamond=1.0-smoothstep(0.08,0.13,abs(fract(UV.x*16.0)-0.5)+abs(fract(UV.y*8.0)-0.5));float ornament=max(hem,max(seam*0.85,diamond));ALBEDO=mix(purple,vec3(0.73,0.48,0.15),ornament);METALLIC=ornament*0.32;ROUGHNESS=mix(0.87,0.4,ornament);}
"""
    cloth.shader = sh
    var mesh := MeshInstance3D.new()
    mesh.name = "Woven robe"
    mesh.mesh = st.commit()
    mesh.material_override = cloth
    add_child(mesh)
    _taper(self,"Hem",Vector3(0,-0.56,0),0.35,0.36,0.035,GOLD,Vector3(1,1,0.67))

func animate_walk(delta: float,movement: float,airborne: bool=false) -> void:
    if is_instance_valid(rig_animation):
        _animate_v7(movement,airborne)
        return
    motion_time += delta*(2.0+minf(movement,1.65)*7.0)
    var sway := sin(motion_time)*0.43*movement
    left_leg.rotation.x = sway
    right_leg.rotation.x = -sway
    left_arm.rotation.x = -sway*0.73
    right_arm.rotation.x = sway*0.73
    if airborne:
        left_leg.rotation.x = -0.32
        right_leg.rotation.x = 0.22
        left_arm.rotation.x = -0.38
        right_arm.rotation.x = -0.28
    for i in range(elbows.size()):
        var swing := sin(motion_time+float(i)*PI)
        elbows[i].rotation.x = lerpf(elbows[i].rotation.x,-0.12-0.48*maxf(0.0,swing)*movement, minf(delta*13.0,1.0))
        knees[i].rotation.x = lerpf(knees[i].rotation.x,0.42 if airborne else maxf(0.0,-swing)*0.75*movement,minf(delta*15.0,1.0))
    position.y = 0.0 if airborne else sin(motion_time*2.0)*0.024*movement
    rotation.z = sin(motion_time)*0.025*minf(movement,1.0)
    head.rotation.z = -sin(motion_time)*0.018*movement
    for i in range(fringes.size()):
        fringes[i].rotation.x = sin(motion_time+float(i))*0.23*movement
        fringes[i].rotation.z = cos(motion_time+float(i))*0.07*movement

func _joint(p: Vector3) -> Node3D:
    var joint := Node3D.new()
    joint.position = p
    add_child(joint)
    return joint

func _mat(c: Color) -> StandardMaterial3D:
    if materials.has(c):
        return materials[c] as StandardMaterial3D
    var mat := StandardMaterial3D.new()
    mat.albedo_color = c
    mat.roughness = 0.74
    if c == GOLD:
        mat.metallic = 0.48
        mat.roughness = 0.35
    materials[c] = mat
    return mat

func _attach(parent: Node3D,n: String,p: Vector3,mesh: Mesh,c: Color) -> MeshInstance3D:
    var item := MeshInstance3D.new()
    item.name = n
    item.mesh = mesh
    item.position = p
    item.material_override = _mat(c)
    parent.add_child(item)
    return item

func _shape(parent: Node3D,n: String,p: Vector3,s: Vector3,c: Color,segments: int=20,rings: int=12) -> void:
    var mesh := SphereMesh.new()
    mesh.radial_segments = segments
    mesh.rings = rings
    _attach(parent,n,p,mesh,c).scale = s

func _box(parent: Node3D,n: String,p: Vector3,s: Vector3,c: Color) -> void:
    var mesh := BoxMesh.new()
    mesh.size = s
    _attach(parent,n,p,mesh,c)

func _taper(parent: Node3D,n: String,p: Vector3,r1: float,r2: float,h: float,c: Color,s: Vector3) -> void:
    var mesh := CylinderMesh.new()
    mesh.top_radius = r1
    mesh.bottom_radius = r2
    mesh.height = h
    mesh.radial_segments = 20
    _attach(parent,n,p,mesh,c).scale = s

func _limb(parent: Node3D,part_name: String,a: Vector3,b: Vector3,r1: float,r2: float,c: Color) -> void:
    var mesh := CylinderMesh.new()
    mesh.top_radius = r1
    mesh.bottom_radius = r2
    mesh.height = a.distance_to(b)
    mesh.radial_segments = 24
    mesh.rings = 4
    var item := _attach(parent,part_name,(a+b)*0.5,mesh,c)
    item.quaternion = Quaternion(Vector3.UP,(a-b).normalized())

# GLB files are optional and have fallback visuals. Keep scene boot safe even when
# a phone upload accidentally omits a model.
func _model(parent: Node3D,filename: String,offset: Vector3) -> bool:
    var path := "res://"+filename
    if not ResourceLoader.exists(path):
        return false
    var packed := load(path) as PackedScene
    if packed == null:
        return false
    var instance := packed.instantiate() as Node3D
    if instance == null:
        return false
    instance.position = offset
    parent.add_child(instance)
    return true

# V7 uses a single skinned body, with four embedded animation clips. If the
# asset or a clip fails to load, leave the original V6 character untouched.
func _try_v7_character() -> bool:
    var path := "res://v7_traveller.glb"
    if not ResourceLoader.exists(path):
        return false
    var packed := load(path) as PackedScene
    if packed == null:
        return false
    var instance := packed.instantiate() as Node3D
    if instance == null:
        return false
    var animation := instance.find_child("AnimationPlayer",true,false) as AnimationPlayer
    if animation == null:
        instance.free()
        return false
    var skeletons := instance.find_children("*","Skeleton3D",true,false)
    if skeletons.is_empty():
        instance.free()
        return false
    var clips: Dictionary = {}
    for key in ["idle","walk","run","airborne"]:
        for clip in animation.get_animation_list():
            if str(clip).get_slice("/",str(clip).get_slice_count("/")-1).to_lower() == key:
                clips[key] = clip
                break
        if not clips.has(key):
            instance.free()
            return false
    rigged_character = instance
    rig_animation = animation
    rig_clips = clips
    add_child(rigged_character)
    for key in rig_clips:
        var anim := rig_animation.get_animation(rig_clips[key])
        if anim != null:
            anim.loop_mode = Animation.LOOP_LINEAR
    _animate_v7(0.0,false)
    return true

func _animate_v7(movement: float,airborne: bool) -> void:
    var desired := "airborne" if airborne else ("idle" if movement<0.08 else ("run" if movement>1.16 else "walk"))
    if desired != rig_current:
        rig_current = desired
        rig_animation.play(rig_clips[desired],0.18)
    if desired == "walk":
        rig_animation.speed_scale = clampf(movement,0.38,1.15)
    elif desired == "run":
        rig_animation.speed_scale = clampf(movement/1.45,0.8,1.25)
    else:
        rig_animation.speed_scale = 1.0

# V15 uses a separately generated MakeHuman-based skinned character.
# Keep the old V7 as a development fallback; CI refuses to ship that fallback.
func _try_v15_human() -> bool:
    var path := "res://v15_characters/" + visual_variant + ".glb"
    if not ResourceLoader.exists(path):
        return false
    var packed := load(path) as PackedScene
    if packed == null:
        return false
    var model := packed.instantiate() as Node3D
    if model == null:
        return false
    var animators := model.find_children("*","AnimationPlayer",true,false)
    var bones := model.find_children("*","Skeleton3D",true,false)
    if animators.is_empty() or bones.is_empty():
        model.free()
        return false
    var anim := animators[0] as AnimationPlayer
    var skeleton := bones[0] as Skeleton3D
    if skeleton.get_bone_count() < 25:
        model.free()
        return false
    var clips: Dictionary = {}
    for clip in anim.get_animation_list():
        var name_lower := str(clip).get_file().to_lower()
        if name_lower in ["idle","walk","run"]:
            clips[name_lower] = clip
        elif name_lower == "jump" or name_lower == "airborne":
            clips["airborne"] = clip
    for required in ["idle","walk","run","airborne"]:
        if not clips.has(required):
            model.free()
            return false
    var art = preload("res://v14_art.gd")
    var bounds: AABB = art.bounds(model,model.transform)
    if bounds.size.y < 0.1:
        model.free()
        return false
    var wrapper := Node3D.new()
    wrapper.name = "HumanV15"
    add_child(wrapper)
    wrapper.add_child(model)
    var factor := 1.80 / bounds.size.y
    wrapper.scale = Vector3.ONE * factor
    # Godot controller expects the character facing -Z. Infer facing from anatomical left/right.
    var left := -1
    var right := -1
    for i in range(skeleton.get_bone_count()):
        var n := skeleton.get_bone_name(i).to_lower().replace("_","").replace(":","")
        if n.ends_with("leftarm") or n.ends_with("leftupperarm"):
            left = i
        if n.ends_with("rightarm") or n.ends_with("rightupperarm"):
            right = i
    if left >= 0 and right >= 0:
        var lp := skeleton.to_global(skeleton.get_bone_global_rest(left).origin)
        var rp := skeleton.to_global(skeleton.get_bone_global_rest(right).origin)
        if lp.x > rp.x:
            wrapper.rotation.y = PI
    else:
        wrapper.rotation.y = PI
    var centre := bounds.get_center()
    var offset := Vector3(-centre.x,-bounds.position.y,-centre.z)*factor
    wrapper.position = offset.rotated(Vector3.UP,wrapper.rotation.y) + Vector3(0,-0.90,0)
    rigged_character = model
    rig_animation = anim
    rig_clips = clips
    rig_current = ""
    for k in ["idle","walk","run"]:
        var a := anim.get_animation(clips[k])
        a.loop_mode = Animation.LOOP_LINEAR
    human_model_loaded = true
    _animate_v7(0.0,false)
    return true
