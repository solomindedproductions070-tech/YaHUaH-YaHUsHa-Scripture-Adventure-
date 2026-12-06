extends Node3D

var collected := 0
var label: Label
var message: Label
var gate: Node3D
var scrolls: Array[Node3D] = []
var completed := false

func _ready() -> void:
    var environment := Node3D.new()
    environment.name = "GardenEnvironment"
    environment.set_script(load("res://environment.gd"))
    add_child(environment)
    _make_world()
    _make_ui()

func _make_ui() -> void:
    var layer := CanvasLayer.new()
    layer.layer = 2
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(12, 12)
    layer.add_child(panel)
    var stack := VBoxContainer.new()
    panel.add_child(stack)
    var credit := Label.new()
    credit.text = "Made by YaHUsHa Minded Productions"
    credit.add_theme_color_override("font_color", Color("e5bb58"))
    credit.add_theme_font_size_override("font_size", 15)
    stack.add_child(credit)
    label = Label.new()
    label.text = "Barashyt 1 | Schriftrollen 0/5"
    label.add_theme_font_size_override("font_size", 19)
    stack.add_child(label)
    message = Label.new()
    message.text = "In het begin — ontdek de tuin en verzamel vijf Schriftrollen."
    message.add_theme_font_size_override("font_size", 15)
    stack.add_child(message)
    var protect := Button.new()
    protect.text = "Torah bescherming"
    protect.pressed.connect(_on_protect_pressed)
    stack.add_child(protect)
    var camera_hint := Label.new()
    camera_hint.text = "Sleep rechts op scherm om camera te draaien"
    stack.add_child(camera_hint)

func _on_protect_pressed() -> void:
    var player := get_node_or_null("Player")
    if player and player.has_method("activate_shield"):
        player.call("activate_shield")
        message.text = "Torah: gouden beschermingslicht geactiveerd of uitgeschakeld."

func _make_world() -> void:
    for i in range(5):
        var scroll := Node3D.new()
        scroll.position = Vector3(-8.0 + float(i) * 4.0, 1.0, -5.0)
        var mesh := MeshInstance3D.new()
        var cylinder := CylinderMesh.new()
        cylinder.top_radius = 0.32
        cylinder.bottom_radius = 0.32
        cylinder.height = 0.8
        mesh.mesh = cylinder
        var material := StandardMaterial3D.new()
        material.albedo_color = Color("efbb48")
        material.metallic = 0.55
        mesh.material_override = material
        scroll.add_child(mesh)
        add_child(scroll)
        scrolls.append(scroll)
    gate = Node3D.new()
    gate.position = Vector3(0, 0, -11)
    add_child(gate)
    for side in [-1.0, 1.0]:
        var pillar := MeshInstance3D.new()
        var pillar_mesh := CylinderMesh.new()
        pillar_mesh.top_radius = 0.32
        pillar_mesh.bottom_radius = 0.42
        pillar_mesh.height = 3.4
        pillar.mesh = pillar_mesh
        pillar.position = Vector3(side * 1.45, 1.7, 0)
        gate.add_child(pillar)
    var lintel := MeshInstance3D.new()
    var beam := BoxMesh.new()
    beam.size = Vector3(3.5, 0.5, 0.75)
    lintel.mesh = beam
    lintel.position = Vector3(0, 3.4, 0)
    gate.add_child(lintel)
    var gold := StandardMaterial3D.new()
    gold.albedo_color = Color("c49b49")
    gold.metallic = 0.4
    for part in gate.get_children():
        if part is MeshInstance3D:
            part.material_override = gold

func _process(delta: float) -> void:
    var player := get_node_or_null("Player") as Node3D
    if player == null:
        return
    for scroll in scrolls.duplicate():
        scroll.rotate_y(delta)
        if player.global_position.distance_to(scroll.global_position) < 1.45:
            scrolls.erase(scroll)
            scroll.queue_free()
            collected += 1
            label.text = "Barashyt 1 | Schriftrollen %d/5" % collected
            message.text = "Een gouden Schriftrol gevonden!"
    if collected == 5 and not completed:
        message.text = "Alle Schriftrollen verzameld! Ga naar de gouden poort."
        if player.global_position.distance_to(gate.global_position) < 2.0:
            completed = true
            message.text = "Hoofdstukproef voltooid! Made by YaHUsHa Minded Productions"
