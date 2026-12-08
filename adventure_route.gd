extends Node
# Does not replace V12 campaign code or save files.
const MENU := "res://adventure_menu.tscn"
const CAMPAIGN := "user://scripture_campaign_v9.cfg"
const SAVES := ["user://barashyt1_v4.cfg","user://barashyt2_v9.cfg"]
var free_exploration := false
var menu_button: Button
var chapter_button: Button
var attached: Node

func chapter_done(n: int) -> bool:
    if n < 1 or n > 2:
        return false
    var cfg := ConfigFile.new()
    return cfg.load(SAVES[n-1]) == OK and bool(cfg.get_value("chapter","completed",false)) and bool(cfg.get_value("chapter","recap_seen",false))

func open_menu() -> void:
    get_tree().change_scene_to_file(MENU)

func launch(n: int, free: bool = false) -> bool:
    if n < 1 or n > 3:
        return false
    if not free and n > 1 and not chapter_done(n-1):
        return false
    free_exploration = free
    if n == 3:
        return get_tree().change_scene_to_file("res://chapter_three.tscn") == OK
    var cfg := ConfigFile.new()
    cfg.load(CAMPAIGN)
    cfg.set_value("campaign","chapter",n)
    if cfg.save(CAMPAIGN) != OK:
        return false
    return get_tree().change_scene_to_file("res://main.tscn") == OK

func resume_campaign() -> bool:
    var cfg := ConfigFile.new()
    cfg.load(CAMPAIGN)
    var n := clampi(int(cfg.get_value("campaign","chapter",1)),1,2)
    if chapter_done(2):
        n = 3
    elif chapter_done(1):
        n = 2
    elif n == 2:
        n = 1
    return launch(n)

func _process(_delta: float) -> void:
    var scene := get_tree().current_scene
    if scene == null or scene.scene_file_path != "res://main.tscn":
        attached = null
        return
    if attached != scene:
        var panel := scene.get("hud") as PanelContainer
        if panel == null or panel.get_child_count() == 0:
            return
        attached = scene
        var stack := panel.get_child(0)
        menu_button = Button.new()
        menu_button.text = "Hoofdmenu / Schriftbibliotheek"
        menu_button.pressed.connect(open_menu)
        stack.add_child(menu_button)
        chapter_button = Button.new()
        chapter_button.text = "Volgende level • Barashyt 3"
        chapter_button.pressed.connect(launch.bind(3,false))
        stack.add_child(chapter_button)
    if is_instance_valid(chapter_button):
        chapter_button.visible = int(scene.get("chapter")) == 2 and bool(scene.get("completed")) and bool(scene.get("recap_seen"))
    if is_instance_valid(menu_button):
        menu_button.disabled = bool(scene.get("quiz_open")) or (scene.get("journal") as Control).visible or (scene.get("recap_panel") as Control).visible
