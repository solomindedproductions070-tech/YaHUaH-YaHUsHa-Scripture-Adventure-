extends Node3D
# Original articulated stylized traveller. Front faces -Z.
var left_leg: Node3D
var right_leg: Node3D
var left_arm: Node3D
var right_arm: Node3D
var motion_time := 0.0
var materials: Dictionary = {}
var fringes: Array[Node3D] = []
var head: Node3D
const SKIN := Color("66402c")
const ROBE := Color("35204f")
const DARK := Color("291737")
const GOLD := Color("d3a94e")
const HAIR := Color("21191b")

func _ready() -> void:
    # Fitted torso, layered fabric panels and tapered hem.
    _shape(self,"Body",Vector3(0,0.12,0),Vector3(0.52,0.72,0.34),ROBE)
    _robe_mesh()
    _taper(self,"Belt",Vector3(0,-0.13,0),0.29,0.31,0.10,GOLD,Vector3(1,1,0.70))
    _box(self,"Belt clasp",Vector3(0,-0.13,-0.218),Vector3(0.14,0.12,0.038),Color("f4d18a"))
    _shape(self,"Collar",Vector3(0,0.42,0),Vector3(0.35,0.08,0.30),GOLD)
    _shape(self,"Neck",Vector3(0,0.47,0),Vector3(0.18,0.22,0.17),SKIN)
    head = _joint(Vector3(0,0.055,0))
    head.scale = Vector3(0.79,0.87,0.81)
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
        _shape(arm,"Shoulder",Vector3(0,-0.055,0),Vector3(0.19,0.25,0.23),ROBE)
        _taper(arm,"Sleeve",Vector3(0,-0.21,0),0.095,0.078,0.30,ROBE,Vector3.ONE)
        _taper(arm,"Cuff",Vector3(0,-0.36,0),0.087,0.087,0.062,GOLD,Vector3.ONE)
        _shape(arm,"Hand",Vector3(0,-0.44,0),Vector3(0.13,0.17,0.12),SKIN)
        _shape(arm,"Thumb",Vector3(-0.055,-0.42,-0.024),Vector3(0.055,0.10,0.045),SKIN,10,6)
    left_leg = _joint(Vector3(-0.14,-0.43,0))
    right_leg = _joint(Vector3(0.14,-0.43,0))
    for leg in [left_leg,right_leg]:
        _shape(leg,"Linen",Vector3(0,-0.13,0),Vector3(0.19,0.34,0.20),Color("d8c29a"))
        _shape(leg,"Ankle",Vector3(0,-0.31,0),Vector3(0.13,0.19,0.14),SKIN)
        _shape(leg,"Sandal",Vector3(0,-0.41,-0.055),Vector3(0.20,0.10,0.33),Color("503225"))
        for z in [-0.12,0.02]:
            _box(leg,"Sandal strap",Vector3(0,-0.38,z),Vector3(0.19,0.027,0.045),GOLD)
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
    var profiles := [Vector3(0.36,0.20,0.14),Vector3(0.17,0.26,0.17),Vector3(-0.13,0.28,0.19),Vector3(-0.30,0.32,0.21),Vector3(-0.57,0.36,0.24)]
    var points: Array[Vector3] = []
    var uvs: Array[Vector2] = []
    const SEGMENTS := 40
    for row in range(profiles.size()):
        var profile: Vector3 = profiles[row]
        for j in range(SEGMENTS+1):
            var a := float(j)*TAU/float(SEGMENTS)
            var fold := 1.0+0.035*sin(a*12.0+float(row)*0.6)*(0.4+float(row)*0.2)
            points.append(Vector3(cos(a)*profile.y*fold,profile.x,sin(a)*profile.z*fold))
            uvs.append(Vector2(float(j)/float(SEGMENTS),float(row)/float(profiles.size()-1)))
    for row in range(profiles.size()-1):
        for j in range(SEGMENTS):
            var k := row*(SEGMENTS+1)+j
            for idx in [k,k+1,k+SEGMENTS+1,k+1,k+SEGMENTS+2,k+SEGMENTS+1]:
                st.set_uv(uvs[idx])
                st.add_vertex(points[idx])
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
    position.y = 0.0 if airborne else sin(motion_time*2.0)*0.024*movement
    head.rotation.z = sin(motion_time)*0.018*movement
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
