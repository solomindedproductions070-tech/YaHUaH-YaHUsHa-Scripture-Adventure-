extends SceneTree
const Data = preload("res://v16_verses.gd")
func _initialize() -> void:
    call_deferred("_test")
func _test() -> void:
    for c in [1,2]:
        for i in range(5):
            var row: Dictionary = Data.entry(c,i)
            var film := load("res://v16_films/c%d_%d.ogv" % [c,i]) as VideoStream
            if film == null or not Data.matches_camera(row,"hoofdstuk 1 "+str(row.original)+" volgende tekst") or not Data.matches_camera(row,str(row.adapted)) or not Data.matches_speech(row,str(row.adapted)) or Data.matches_speech(row,"licht en duisternis") or Data.matches_camera(row,"verkeerde tekst"):
                push_error("V16_PROOF_FAIL "+str(row.reference))
                quit(1)
                return
    print("V16_PROOF_OK: ten videos, exact text matching and rejection")
    quit(0)
