extends SceneTree
# Run only with an isolated user-data directory (see UPGRADE_V10.md).
class TestWorld extends Node3D:
    var quiz_open := false
    var changing_chapter := false
    var journal: Control

func _initialize() -> void:
    call_deferred("_check")

func _check() -> void:
    var path := "user://barashyt2_activities_v10.cfg"
    if FileAccess.file_exists(path):
        _fail("Use isolated, empty user data for the test")
        return
    var world := TestWorld.new()
    root.add_child(world)
    var p := CharacterBody3D.new()
    p.name = "Player"
    world.add_child(p)
    var q := Node3D.new()
    var script := load("res://v10_garden_quests.gd") as Script
    if script == null or not script.can_instantiate():
        _fail("Activity script not loadable")
        return
    q.set_script(script)
    world.add_child(q)
    await process_frame
    if (q.get("markers") as Array).size()!=8:
        _fail("Eight activity stations expected")
        return
    q.set("nearest",0)
    q.call("_interact")
    if int(q.get("water"))!=3:
        _fail("Water source did not fill inventory")
        return
    for i in range(1,4):
        q.set("nearest",i)
        q.call("_interact")
    if (q.get("watered") as Array).size()!=3 or int(q.get("water"))!=0:
        _fail("Plant watering did not work")
        return
    q.set("nearest",4)
    q.call("_interact")
    q.call("_choose",0)
    if not (q.get("named") as Array).is_empty():
        _fail("Wrong animal answer accepted")
        return
    q.call("_choose",1)
    for i in range(5,7):
        q.set("nearest",i)
        q.call("_interact")
        q.call("_choose",2 if i==5 else 0)
    q.set("nearest",7)
    q.call("_interact")
    if (q.get("named") as Array).size()!=3 or not bool(q.get("rested")):
        _fail("Animal or rest progress failed")
        return
    var saved := ConfigFile.new()
    if saved.load(path)!=OK or not bool(saved.get_value("garden","rested",false)):
        _fail("Progress not saved")
        return
    DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
    print("V10_SMOKE_OK: eight stations, watering, wrong/correct animal answers, rest and save")
    quit(0)

func _fail(reason: String) -> void:
    push_error("V10_SMOKE_FAIL: "+reason)
    quit(1)
