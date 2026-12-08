extends SceneTree
# Run only with isolated user data. Requires the complete V12 project plus V13 files.
func _initialize() -> void:
    call_deferred("_check")

func _check() -> void:
    var menu := load("res://adventure_menu.tscn") as PackedScene
    var chapter := load("res://chapter_three.tscn") as PackedScene
    if menu == null or chapter == null:
        _fail("Missing scene")
        return
    var m := menu.instantiate()
    root.add_child(m)
    await process_frame
    if m.get("chapter_list") == null:
        _fail("Library not initialized")
        return
    m.queue_free()
    await process_frame
    var scene := chapter.instantiate()
    root.add_child(scene)
    await process_frame
    await physics_frame
    if scene.get("story_camera") == null or (scene.get("tags") as Array).size() != 3:
        _fail("Chapter world did not initialize")
        return
    for i in range(3):
        scene.set("current",i)
        scene.call("_interact")
        if not bool(scene.get("reading")):
            _fail("Story interaction failed")
            return
        scene.call("_process",4.0)
        scene.call("_answer",(i+1)%3)
        if (scene.get("finished") as Array).size() != i:
            _fail("Incorrect answer advanced progress")
            return
        scene.call("_answer",i)
        if (scene.get("finished") as Array).size() != i+1:
            _fail("Correct answer did not advance")
            return
        scene.call("_close")
    var cfg := ConfigFile.new()
    if cfg.load("user://barashyt3_v13.cfg") != OK or (cfg.get_value("chapter","finished",[]) as Array).size()!=3:
        _fail("Chapter save missing")
        return
    print("V13_SMOKE_OK: menu, scene startup, three story interactions, retry and persistence")
    quit(0)

func _fail(reason: String) -> void:
    push_error("V13_SMOKE_FAIL: "+reason)
    quit(1)
