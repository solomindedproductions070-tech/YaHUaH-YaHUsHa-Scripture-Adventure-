extends SceneTree
# Run after Godot editor import, on a clean user profile:
# godot --headless --path . --script res://verify_v7.gd
func _initialize() -> void:
    call_deferred("_check")

func _check() -> void:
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
        if world.get_node_or_null(node_name) == null:
            _fail("Missing world node: "+node_name)
            return
    var visual := world.get_node_or_null("Player/CharacterVisual")
    if visual == null:
        _fail("Missing traveller visual")
        return
    var anim := visual.get("rig_animation") as AnimationPlayer
    if anim == null:
        _fail("New rig did not load; V6 fallback may be active")
        return
    var clips: Variant = visual.get("rig_clips")
    if not (clips is Dictionary) or clips.size() != 4:
        _fail("Expected four rig clips")
        return
    var rig := visual.get("rigged_character") as Node3D
    if rig == null:
        _fail("No V7 instance")
        return
    var skeletons := rig.find_children("*","Skeleton3D",true,false)
    if skeletons.is_empty():
        _fail("No imported skeleton")
        return
    var skeleton := skeletons[0] as Skeleton3D
    if skeleton == null or skeleton.get_bone_count() < 18:
        _fail("Incomplete skeleton")
        return
    for key in ["idle","walk","run","airborne"]:
        if not clips.has(key) or not anim.has_animation(clips[key]):
            _fail("Missing animation: "+key)
            return
    for movement in [0.0,0.8,1.5]:
        visual.call("animate_walk",0.016,movement,false)
        await process_frame
    visual.call("animate_walk",0.016,0.0,true)
    await process_frame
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
    print("V7_SMOKE_OK: rig, four clips, world, player, journal, gate and five scrolls present")
    quit(0)

func _fail(reason: String) -> void:
    push_error("V7_SMOKE_FAIL: "+reason)
    quit(1)
