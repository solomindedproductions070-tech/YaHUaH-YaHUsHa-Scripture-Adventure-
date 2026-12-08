extends SceneTree
const Art = preload("res://v14_art.gd")
func _initialize() -> void:
    call_deferred("_check")
func _check() -> void:
    for slot in ["ground","path","rock","bark"]:
        for kind in ["diff","nor_gl","rough"]:
            if Art.texture(str(slot),str(kind)) == null:
                push_error("V14_ART_FAIL: missing texture %s %s" % [slot,kind])
                quit(1)
                return
    var stage := Node3D.new()
    root.add_child(stage)
    for slot in ["tree","fern","rocks"]:
        if not Art.place(stage,Art.model(str(slot)),Vector3.ZERO,2.0,0.0):
            push_error("V14_ART_FAIL: model " + str(slot))
            quit(1)
            return
    print("V14_ART_OK")
    quit(0)
