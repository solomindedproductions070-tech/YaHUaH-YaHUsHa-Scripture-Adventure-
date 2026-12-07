extends Node3D
# Original stylized traveller: purple woven robe, gold trim and four tassels.
var left_leg: Node3D
var right_leg: Node3D
var left_arm: Node3D
var right_arm: Node3D
var motion_time := 0.0
var materials: Dictionary = {}
const SKIN := Color("66402c")
const ROBE := Color("44265f")
const DARK := Color("40265d")
const GOLD := Color("b79046")
const HAIR := Color("21191b")

func _ready() -> void:
    # The collision body is 1.8 m high; the visual's feet match its base.
    _shape(self,"Body",Vector3(0,0.12,0),Vector3(0.60,0.73,0.40),ROBE)
    _taper(self,"Robe skirt",Vector3(0,-0.36,0),0.29,0.41,0.46,ROBE,Vector3(1,1,0.68))
    _taper(self,"Hem",Vector3(0,-0.57,0),0.395,0.41,0.055,GOLD,Vector3(1,1,0.68))
    _taper(self,"Belt",Vector3(0,-0.12,0),0.315,0.33,0.10,GOLD,Vector3(1,1,0.72))
    _box(self,"Belt clasp",Vector3(0,-0.12,-0.245),Vector3(0.14,0.12,0.045),Color("f4d18a"))
    _box(self,"Front braid",Vector3(0,0.15,-0.20),Vector3(0.055,0.40,0.018),GOLD)
    _box(self,"Back braid",Vector3(0,0.13,0.20),Vector3(0.065,0.42,0.018),GOLD)
    _shape(self,"Collar",Vector3(0,0.42,0),Vector3(0.35,0.08,0.30),GOLD)
    _shape(self,"Neck",Vector3(0,0.48,0),Vector3(0.19,0.24,0.18),SKIN)
    var head := Node3D.new()
    add_child(head)
    head.scale = Vector3(0.83,0.89,0.85)
    head.position.y = 0.075
    _shape(head,"Head",Vector3(0,0.69,0),Vector3(0.43,0.49,0.40),SKIN)
    _shape(head,"Hair base",Vector3(0,0.86,0.025),Vector3(0.45,0.24,0.41),HAIR)
    for i in range(12):
        var a := float(i)*TAU/12.0
        _shape(head,"Curl",Vector3(cos(a)*0.17,0.88,sin(a)*0.16),Vector3(0.13,0.15,0.13),HAIR)
    _shape(head,"Nose",Vector3(0,0.68,-0.192),Vector3(0.075,0.10,0.085),Color("89543b"))
    for side in [-1.0,1.0]:
        _shape(head,"Ear",Vector3(side*0.215,0.69,0),Vector3(0.09,0.13,0.08),SKIN)
        _shape(head,"Eye",Vector3(side*0.086,0.734,-0.185),Vector3(0.075,0.044,0.025),Color("f0d9b7"))
        _shape(head,"Pupil",Vector3(side*0.086,0.734,-0.200),Vector3(0.033,0.035,0.015),HAIR)
        _box(head,"Brow",Vector3(side*0.086,0.775,-0.183),Vector3(0.085,0.023,0.02),HAIR)
        _shape(head,"Beard side",Vector3(side*0.115,0.56,-0.12),Vector3(0.13,0.16,0.12),HAIR)
    _shape(head,"Beard",Vector3(0,0.49,-0.12),Vector3(0.22,0.18,0.16),HAIR)
    _box(head,"Mouth",Vector3(0,0.59,-0.203),Vector3(0.09,0.016,0.016),Color("3a2020"))
    left_arm = _joint(Vector3(-0.34,0.30,0))
    right_arm = _joint(Vector3(0.34,0.30,0))
    for arm in [left_arm,right_arm]:
        _shape(arm,"Shoulder",Vector3(0,-0.06,0),Vector3(0.25,0.27,0.28),ROBE)
        _taper(arm,"Sleeve",Vector3(0,-0.21,0),0.105,0.09,0.30,ROBE,Vector3(1,1,1))
        _taper(arm,"Cuff",Vector3(0,-0.36,0),0.105,0.105,0.055,GOLD,Vector3.ONE)
        _shape(arm,"Hand",Vector3(0,-0.44,0),Vector3(0.16,0.19,0.15),SKIN)
    left_leg = _joint(Vector3(-0.15,-0.48,0))
    right_leg = _joint(Vector3(0.15,-0.48,0))
    for leg in [left_leg,right_leg]:
        _shape(leg,"Linen",Vector3(0,-0.12,0),Vector3(0.20,0.33,0.21),Color("d8c29a"))
        _shape(leg,"Ankle",Vector3(0,-0.29,0),Vector3(0.15,0.17,0.15),SKIN)
        _shape(leg,"Sandal",Vector3(0,-0.36,-0.06),Vector3(0.22,0.10,0.37),Color("503225"))
        _box(leg,"Sandal strap",Vector3(0,-0.32,-0.08),Vector3(0.21,0.045,0.09),GOLD)
    for x in [-1.0,1.0]:
        for z in [-1.0,1.0]:
            _box(self,"Tzitzit",Vector3(x*0.28,-0.58,z*0.20),Vector3(0.035,0.20,0.035),Color("e9dec6"))
            _box(self,"Blue cord",Vector3(x*0.28,-0.51,z*0.20),Vector3(0.045,0.035,0.045),Color("315cab"))
    for side in [-1.0,1.0]:
        for k in range(8):
            var y := -0.02-float(k)*0.065
            _box(self,"Woven trim",Vector3(side*0.11,y,0.19+float(k)*0.008),Vector3(0.05,0.025,0.012),GOLD)
        _shape(self,"Robe fold",Vector3(side*0.20,-0.36,0.17),Vector3(0.085,0.40,0.075),DARK)
    # Small bound Torah book on the traveller's hip, not a weapon.
    _box(self,"Torah pages",Vector3(0.30,-0.05,-0.28),Vector3(0.22,0.29,0.09),Color("f0d9ad"))
    for z in [-0.337,-0.222]:
        _box(self,"Torah cover",Vector3(0.30,-0.05,z),Vector3(0.25,0.32,0.024),Color("6c4225"))
    _box(self,"Gold cover ornament",Vector3(0.30,-0.05,-0.353),Vector3(0.10,0.14,0.012),GOLD)

func animate_walk(delta: float,movement: float) -> void:
    motion_time += delta*(8.0 if movement>0.05 else 2.0)
    var sway := sin(motion_time)*0.55*movement
    left_leg.rotation.x = sway
    right_leg.rotation.x = -sway
    left_arm.rotation.x = -sway*0.58
    right_arm.rotation.x = sway*0.58
    position.y = sin(motion_time*2.0)*0.024*movement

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
        mat.metallic = 0.35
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

func _shape(parent: Node3D,n: String,p: Vector3,s: Vector3,c: Color) -> void:
    var mesh := SphereMesh.new()
    mesh.radial_segments = 24
    mesh.rings = 16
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
    mesh.radial_segments = 16
    _attach(parent,n,p,mesh,c).scale = s
