extends RefCounted
# Photogrammetry/PBR assets imported by CI; no network access at runtime.
static func texture(slot: String, kind: String) -> Texture2D:
    for ext in [".jpg", ".png", ".jpeg"]:
        var path := "res://v14_assets/" + slot + "_" + kind + str(ext)
        if ResourceLoader.exists(path):
            return load(path) as Texture2D
    return null

static func material(mat: StandardMaterial3D, slot: String) -> StandardMaterial3D:
    var diffuse := texture(slot,"diff")
    if diffuse == null:
        return mat
    mat.albedo_color = Color.WHITE
    mat.albedo_texture = diffuse
    var normal := texture(slot,"nor_gl")
    if normal != null:
        mat.normal_enabled = true
        mat.normal_texture = normal
        mat.normal_scale = 1.0
    var rough := texture(slot,"rough")
    if rough != null:
        mat.roughness_texture = rough
        mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
    mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
    return mat

static func model(slot: String) -> PackedScene:
    for ext in [".gltf", ".glb"]:
        var path := "res://v14_assets/" + slot + "/model" + str(ext)
        if ResourceLoader.exists(path):
            return load(path) as PackedScene
    return null

static func bounds(node: Node3D, base: Transform3D) -> AABB:
    var box := AABB()
    var any := false
    if node is MeshInstance3D:
        var mesh_node := node as MeshInstance3D
        if mesh_node.mesh != null:
            box = base * mesh_node.get_aabb()
            any = true
    for child in node.get_children():
        if child is Node3D:
            var spatial := child as Node3D
            var b := bounds(spatial,base * spatial.transform)
            if b.size.length_squared() > 0.00001:
                box = box.merge(b) if any else b
                any = true
    return box

static func place(parent: Node3D, asset: PackedScene, p: Vector3, height: float, angle: float) -> bool:
    if asset == null:
        return false
    var n := asset.instantiate() as Node3D
    if n == null:
        return false
    var box := bounds(n,n.transform)
    if box.size.y <= 0.01:
        n.free()
        return false
    var root := Node3D.new()
    root.position = p
    root.rotation.y = angle
    parent.add_child(root)
    var pivot := Node3D.new()
    root.add_child(pivot)
    var factor := height / box.size.y
    pivot.scale = Vector3.ONE * factor
    pivot.position = -Vector3(box.get_center().x,box.position.y,box.get_center().z)*factor
    pivot.add_child(n)
    return true
