extends SceneTree
# Optional CI verification on a clean profile after the normal Godot import.
# godot --headless --path . --script res://verify_v8.gd
func _initialize() -> void:
    call_deferred("_check")

func _check() -> void:
    var packed := load("res://main.tscn") as PackedScene
    if packed == null:
        _fail("Main scene missing")
        return
    var world := packed.instantiate()
    root.add_child(world)
    await process_frame
    await physics_frame
    await process_frame
    var scenery := world.get_node_or_null("GardenLife/V8World")
    if scenery == null:
        _fail("V8 scene missing")
        return
    if int(scenery.get("crown_count")) < 10:
        _fail("New tree crowns not imported/placed")
        return
    for path in ["WestOverlook/CollisionShape3D","StreamCrossing/WalkableDeck/CollisionShape3D","ShallowStream"]:
        if scenery.get_node_or_null(path) == null:
            _fail("Missing scenery component: "+path)
            return
    var visual := world.get_node_or_null("Player/CharacterVisual")
    if visual == null or visual.get("rig_animation") == null:
        _fail("V7 character rig missing")
        return
    if not is_instance_valid(world.get("gate")) or not is_instance_valid(world.get("journal")):
        _fail("Missing gameplay components")
        return
    if (world.get("scrolls") as Array).size() != 5:
        _fail("Expected five scrolls on clean profile")
        return
    print("V8_SMOKE_OK: ",scenery.get("crown_count")," crowns; walkable hill and bridge; V7 rig and five scrolls")
    quit(0)

func _fail(reason: String) -> void:
    push_error("V8_SMOKE_FAIL: "+reason)
    quit(1)
