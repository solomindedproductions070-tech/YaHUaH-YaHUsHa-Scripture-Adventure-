extends Node3D

var collected := 0
var label: Label
var gate: MeshInstance3D
var scrolls: Array[Node3D] = []

func _ready() -> void:
    _make_world()
    var layer := CanvasLayer.new()
    add_child(layer)
    label = Label.new()
    label.position = Vector2(16, 16)
    label.add_theme_font_size_override("font_size", 24)
    label.text = "YaHUaH YaHUsHa Scripture Adventure | Schriftrollen: 0/5"
    layer.add_child(label)

func _make_world() -> void:
    for i in range(5):
        var scroll := Node3D.new()
        scroll.position = Vector3(-8.0 + float(i) * 4.0, 1.0, -5.0)
        var mesh := MeshInstance3D.new()
        var cylinder := CylinderMesh.new()
        cylinder.top_radius = 0.35
        cylinder.bottom_radius = 0.35
        cylinder.height = 0.9
        mesh.mesh = cylinder
        var material := StandardMaterial3D.new()
        material.albedo_color = Color(1.0, 0.75, 0.08)
        mesh.material_override = material
        scroll.add_child(mesh)
        add_child(scroll)
        scrolls.append(scroll)
    gate = MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(2.5, 3.0, 0.5)
    gate.mesh = box
    gate.position = Vector3(0, 1.5, -11)
    var gold := StandardMaterial3D.new()
    gold.albedo_color = Color(0.8, 0.5, 0.06)
    gate.material_override = gold
    add_child(gate)

func _process(delta: float) -> void:
    var player := get_node_or_null("Player") as Node3D
    if player == null:
        return
    for scroll in scrolls.duplicate():
        scroll.rotate_y(delta)
        if player.global_position.distance_to(scroll.global_position) < 1.4:
            scrolls.erase(scroll)
            scroll.queue_free()
            collected += 1
            label.text = "Schriftrollen: %d/5 — Barashyt: In het begin" % collected
    if collected == 5 and player.global_position.distance_to(gate.global_position) < 2.0:
        label.text = "Voltooid! Alle vijf Schriftrollen verzameld."
