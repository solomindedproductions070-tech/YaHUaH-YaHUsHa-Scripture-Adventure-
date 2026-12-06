extends Node3D
# Original low-poly character assembled from Godot primitives, no external assets.
var left_leg: Node3D
var right_leg: Node3D
var left_arm: Node3D
var right_arm: Node3D
var motion_time := 0.0

func _ready() -> void:
    _part("Tunic", Vector3(0, -0.02, 0), Vector3(0.78, 0.95, 0.42), Color("64378a"))
    _part("Gold sash", Vector3(0, -0.28, 0.02), Vector3(0.81, 0.12, 0.46), Color("d9ac42"))
    _part("Neck", Vector3(0, 0.54, 0), Vector3(0.23, 0.2, 0.22), Color("70432f"))
    _sphere("Head", Vector3(0, 0.88, 0), Vector3(0.34, 0.39, 0.32), Color("70432f"))
    _sphere("Hair", Vector3(0, 1.16, -0.02), Vector3(0.35, 0.17, 0.33), Color("171317"))
    _sphere("Nose", Vector3(0, 0.87, -0.31), Vector3(0.09, 0.11, 0.1), Color("80513b"))
    for side in [-1.0, 1.0]:
        _sphere("Ear", Vector3(side * 0.34, 0.86, 0), Vector3(0.095, 0.15, 0.09), Color("70432f"))
        _sphere("Eye", Vector3(side * 0.14, 0.96, -0.295), Vector3(0.055, 0.043, 0.035), Color("171317"))
        _part("Brow", Vector3(side * 0.14, 1.04, -0.29), Vector3(0.13, 0.035, 0.035), Color("171317"))
    _part("Mouth", Vector3(0, 0.7, -0.307), Vector3(0.15, 0.026, 0.02), Color("3b2022"))
    left_arm = Node3D.new()
    left_arm.position = Vector3(-0.49, 0.34, 0)
    add_child(left_arm)
    right_arm = Node3D.new()
    right_arm.position = Vector3(0.49, 0.34, 0)
    add_child(right_arm)
    _limb(left_arm, "Sleeve", Vector3(0, -0.25, 0), Vector3(0.25, 0.52, 0.3), Color("64378a"))
    _limb(left_arm, "Hand", Vector3(0, -0.58, 0), Vector3(0.18, 0.22, 0.18), Color("70432f"))
    _limb(right_arm, "Sleeve", Vector3(0, -0.25, 0), Vector3(0.25, 0.52, 0.3), Color("64378a"))
    _limb(right_arm, "Hand", Vector3(0, -0.58, 0), Vector3(0.18, 0.22, 0.18), Color("70432f"))
    left_leg = Node3D.new()
    left_leg.position = Vector3(-0.2, -0.49, 0)
    add_child(left_leg)
    right_leg = Node3D.new()
    right_leg.position = Vector3(0.2, -0.49, 0)
    add_child(right_leg)
    _limb(left_leg, "Leg", Vector3(0, -0.33, 0), Vector3(0.28, 0.7, 0.3), Color("d9c2a0"))
    _limb(right_leg, "Leg", Vector3(0, -0.33, 0), Vector3(0.28, 0.7, 0.3), Color("d9c2a0"))
    _limb(left_leg, "Sandal", Vector3(0, -0.68, -0.09), Vector3(0.3, 0.14, 0.48), Color("493027"))
    _limb(right_leg, "Sandal", Vector3(0, -0.68, -0.09), Vector3(0.3, 0.14, 0.48), Color("493027"))
    # Layered robe, embroidered trim, face and hair details.
    _sphere("Lower robe", Vector3(0, -0.48, 0), Vector3(0.47, 0.46, 0.33), Color("563078"))
    _part("Gold robe hem", Vector3(0, -0.82, -0.08), Vector3(0.88, 0.055, 0.49), Color("e6bb59"))
    _part("Chest embroidery", Vector3(0, 0.13, -0.225), Vector3(0.11, 0.62, 0.022), Color("e6bb59"))
    _part("Collar trim", Vector3(0, 0.43, -0.20), Vector3(0.37, 0.055, 0.06), Color("dcb04d"))
    for side in [-1.0, 1.0]:
        _sphere("Cheek", Vector3(side * 0.20, 0.78, -0.20), Vector3(0.13, 0.12, 0.10), Color("70432f"))
        _sphere("Eye white", Vector3(side * 0.14, 0.96, -0.317), Vector3(0.065, 0.045, 0.022), Color("f5e8d2"))
        _sphere("Pupil", Vector3(side * 0.14, 0.96, -0.339), Vector3(0.029, 0.032, 0.012), Color("241b19"))
        _sphere("Hair curl", Vector3(side * 0.19, 1.22, -0.14), Vector3(0.13, 0.10, 0.12), Color("171317"))
        _part("Wrist cuff", Vector3(side * 0.50, -0.10, -0.02), Vector3(0.21, 0.08, 0.30), Color("d9ac42"))
    _sphere("Beard", Vector3(0, 0.64, -0.23), Vector3(0.20, 0.12, 0.10), Color("20171a"))
    _part("Torah cover", Vector3(0.37, -0.07, -0.45), Vector3(0.34, 0.48, 0.12), Color("865a2a"))
    _part("Torah gold symbol", Vector3(0.37, -0.07, -0.518), Vector3(0.18, 0.21, 0.015), Color("e8c15a"))

func animate_walk(delta: float, movement: float) -> void:
    motion_time += delta * (8.0 if movement > 0.05 else 2.0)
    var sway := sin(motion_time) * 0.48 * movement
    left_leg.rotation.x = sway
    right_leg.rotation.x = -sway
    left_arm.rotation.x = -sway * 0.55
    right_arm.rotation.x = sway * 0.55

func _material(color: Color) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.85
    return mat

func _part(part_name: String, pos: Vector3, size: Vector3, color: Color) -> void:
    _limb(self, part_name, pos, size, color)

func _limb(parent: Node3D, part_name: String, pos: Vector3, size: Vector3, color: Color) -> void:
    var item := MeshInstance3D.new()
    item.name = part_name
    var mesh := BoxMesh.new()
    mesh.size = size
    item.mesh = mesh
    item.position = pos
    item.material_override = _material(color)
    parent.add_child(item)

func _sphere(part_name: String, pos: Vector3, scale_value: Vector3, color: Color) -> void:
    var item := MeshInstance3D.new()
    item.name = part_name
    var mesh := SphereMesh.new()
    mesh.radial_segments = 12
    mesh.rings = 8
    item.mesh = mesh
    item.position = pos
    item.scale = scale_value
    item.material_override = _material(color)
    add_child(item)
