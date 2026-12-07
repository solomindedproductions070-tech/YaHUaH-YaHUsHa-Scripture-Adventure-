extends SceneTree
# Run only with an isolated user-data directory (see UPGRADE_V11.md).
func _initialize() -> void:
    call_deferred("_test")

func _test() -> void:
    var packed := load("res://v11_verse.tscn") as PackedScene
    if packed == null:
        _fail("Missing verse scene")
        return
    var world := packed.instantiate()
    root.add_child(world)
    await process_frame
    if not is_instance_valid(world.get("guide")) or (world.get("plants") as Array).size()!=3:
        _fail("Missing character or plants")
        return
    world.call("_show_dialogue")
    world.call("_choose",0)
    if not bool(world.get("cinematic")):
        _fail("Cinematic did not start")
        return
    world.call("_finish_scene")
    if not bool(world.get("role")):
        _fail("Role not transferred")
        return
    world.set("near",-1)
    world.call("_interact")
    for i in range(3):
        world.set("near",i)
        world.call("_interact")
    if not bool(world.get("story_done")) or int(world.get("water"))!=0:
        _fail("Plant activity did not complete")
        return
    world.call("_start_memory")
    world.call("_memory_answer",1)
    world.call("_memory_answer",0)
    world.call("_memory_answer",1)
    if not bool(world.get("memory_done")):
        _fail("Memory puzzle did not complete")
        return
    print("V11_SMOKE_OK: role transfer, three plants, memory puzzle")
    quit(0)

func _fail(reason: String) -> void:
    push_error("V11_SMOKE_FAIL: "+reason)
    quit(1)
