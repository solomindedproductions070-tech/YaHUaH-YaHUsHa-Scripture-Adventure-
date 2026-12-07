extends SceneTree
# Run with: godot --headless --path . --script res://verify_v6.gd
# This does not save progress or test Android rendering; it catches failed scene setup.
func _initialize() -> void:
    call_deferred("_check")

func _check() -> void:
    for asset in ["v6_head.glb","v6_robe.glb","v6_upper_sleeve.glb","v6_fore_sleeve.glb","v6_hand_l.glb","v6_hand_r.glb","v6_mountains.glb"]:
        var path: String = "res://"+asset
        if not ResourceLoader.exists(path) or not (load(path) is PackedScene):
            _fail("Missing or invalid GLB: "+path)
            return
    var packed := load("res://main.tscn") as PackedScene
    if packed == null:
        _fail("Main scene could not load")
        return
    var world := packed.instantiate()
    root.add_child(world)
    await process_frame
    await physics_frame
    await process_frame
    for node_name in ["Player","GardenEnvironment","GardenLife"]:
        if world.get_node_or_null(node_name)==null:
            _fail("Missing world node: "+node_name)
            return
    if world.get_script()==null or not world.has_method("_refresh_gate"):
        _fail("Main game script did not load")
        return
    var gate: Variant = world.get("gate")
    var journal: Variant = world.get("journal")
    var scrolls: Variant = world.get("scrolls")
    if not is_instance_valid(gate) or not is_instance_valid(journal) or not (scrolls is Array):
        _fail("World initialization incomplete")
        return
    if scrolls.size()!=5:
        _fail("Expected five scrolls in a clean CI profile")
        return
    print("V6_SMOKE_OK: world, player, journal, gate and five scrolls present")
    quit(0)

func _fail(reason: String) -> void:
    push_error("V6_SMOKE_FAIL: "+reason)
    quit(1)
