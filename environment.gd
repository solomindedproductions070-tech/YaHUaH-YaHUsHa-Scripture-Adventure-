extends Node3D
# Procedural first-pass garden environment. All meshes are original primitives.

func _ready() -> void:
    _ground()
    for i in range(24):
        var angle := float(i) * TAU / 24.0
        var radius := 10.0 + float(i % 3) * 2.8
        _tree(Vector3(cos(angle) * radius, 0, sin(angle) * radius))
    for i in range(16):
        var angle := float(i) * 2.39996
        var radius := 4.0 + float(i % 5) * 1.0
        _flower(Vector3(cos(angle) * radius, 0, sin(angle) * radius))
    _rock(Vector3(-5, 0, -8), 1.4)
    _rock(Vector3(6, 0, 7), 1.1)
    _pond(Vector3(8, 0.02, -7))

func _mat(c: Color, metallic: float = 0.0) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = c
    m.metallic = metallic
    m.roughness = 0.8
    return m

func _box(pos: Vector3, size: Vector3, c: Color) -> void:
    var item := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    item.mesh = mesh
    item.position = pos
    item.material_override = _mat(c)
    add_child(item)

func _ball(pos: Vector3, size: Vector3, c: Color) -> void:
    var item := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radial_segments = 10
    mesh.rings = 6
    item.mesh = mesh
    item.position = pos
    item.scale = size
    item.material_override = _mat(c)
    add_child(item)

func _ground() -> void:
    _box(Vector3(0, -0.15, 0), Vector3(36, 0.3, 36), Color("5d9650"))
    _box(Vector3(0, 0.018, -2.0), Vector3(2.4, 0.035, 27), Color("c4a26b"))
    var body := StaticBody3D.new()
    add_child(body)
    var shape := CollisionShape3D.new()
    var ground_shape := BoxShape3D.new()
    ground_shape.size = Vector3(36, 0.3, 36)
    shape.shape = ground_shape
    shape.position = Vector3(0, -0.15, 0)
    body.add_child(shape)

func _tree(pos: Vector3) -> void:
    _box(pos + Vector3(0, 1.15, 0), Vector3(0.55, 2.3, 0.55), Color("725032"))
    _ball(pos + Vector3(0, 2.75, 0), Vector3(1.3, 1.15, 1.3), Color("2e713f"))
    _ball(pos + Vector3(-0.55, 2.5, 0.2), Vector3(0.85, 0.85, 0.85), Color("41854a"))
    _ball(pos + Vector3(0.5, 2.55, -0.3), Vector3(0.85, 0.85, 0.85), Color("347b43"))

func _flower(pos: Vector3) -> void:
    _box(pos + Vector3(0, 0.18, 0), Vector3(0.07, 0.36, 0.07), Color("376e38"))
    _ball(pos + Vector3(0, 0.39, 0), Vector3(0.17, 0.13, 0.17), Color("edbd57"))

func _rock(pos: Vector3, size_value: float) -> void:
    _ball(pos + Vector3(0, size_value * 0.38, 0), Vector3(size_value, size_value * 0.6, size_value * 0.8), Color("86847c"))

func _pond(pos: Vector3) -> void:
    _box(pos, Vector3(4.5, 0.045, 3.2), Color("4dabc4"))
