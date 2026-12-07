extends SceneTree
# Run only with an isolated user data directory: test changes local save files.
# Linux: XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --script res://verify_v9.gd
func _initialize() -> void:
    call_deferred("_check")

func _check() -> void:
    var packed := load("res://main.tscn") as PackedScene
    if packed == null:
        _fail("Missing main scene")
        return
    var world := packed.instantiate()
    root.add_child(world)
    current_scene = world
    await process_frame
    if int(world.get("chapter")) != 1 or int(world.get("collected")) != 0:
        _fail("Test requires a clean profile")
        return
    var ids: Array[int] = [0,1,2,3,4]
    world.set("found",ids)
    world.call("_refresh_ui")
    world.set("narration_mode",2)
    var player := world.get_node("Player") as CharacterBody3D
    player.position = Vector3(0,0.9,-9.6)
    world.call("_open_gate_quiz")
    if not bool(world.get("quiz_open")):
        _fail("Quiz did not open")
        return
    world.call("_answer",1)
    world.call("_open_review")
    var review := world.get("review_panel") as Panel
    if not review.visible or int(world.get("question_index")) != 0:
        _fail("Wrong answer review unavailable")
        return
    world.call("_return_to_question")
    for answer in [0,1,2,0,1]:
        world.call("_answer",answer)
    if not bool(world.get("quiz_solved")) or bool(world.get("quiz_open")):
        _fail("Five answers did not unlock the gate")
        return
    await process_frame
    var barrier := world.get("barrier") as StaticBody3D
    if barrier.collision_layer != 0:
        _fail("Gate collision remains enabled")
        return
    player.position = Vector3(0,0.9,-11.8)
    world.call("_process",0.0)
    if not bool(world.get("completed")) or not (world.get("recap_panel") as Panel).visible:
        _fail("Chapter recap did not open")
        return
    world.call("_begin_chapter_two")
    if bool(world.get("changing_chapter")):
        _fail("Next level unlocked before recap")
        return
    world.call("_advance_recap")
    world.call("_close_recap")
    if bool(world.get("recap_seen")):
        _fail("Interrupted recap unlocked next level")
        return
    world.call("_open_recap")
    for step in range(5):
        world.call("_advance_recap")
    if not bool(world.get("recap_seen")):
        _fail("Completed recap not registered")
        return
    var saved := ConfigFile.new()
    if saved.load("user://barashyt1_v4.cfg") != OK or not bool(saved.get_value("chapter","recap_seen",false)):
        _fail("Recap progress was not saved")
        return
    world.call("_close_recap")
    world.call("_begin_chapter_two")
    for frame in range(10):
        await process_frame
        if current_scene != null and current_scene != world:
            break
    var next := current_scene
    if next == null or int(next.get("chapter")) != 2 or int(next.get("collected")) != 0:
        _fail("Barashyt 2 did not load")
        return
    for i in range(1,6):
        if not ResourceLoader.exists("res://b2_scroll_%d.ogg" % i):
            _fail("Missing chapter 2 audio")
            return
    print("V9_SMOKE_OK: review, five questions, gate, chapter transition, audio resources")
    quit(0)

func _fail(reason: String) -> void:
    push_error("V9_SMOKE_FAIL: "+reason)
    quit(1)
