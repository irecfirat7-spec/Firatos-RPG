extends Node3D

@export var harita_boyutu := 160.0
@export var agac_sayisi := 180
@export var dusman_sayisi := 12
var rng := RandomNumberGenerator.new()

func _ready() -> void:
    rng.seed = 1234
    _gokyuzu_ve_isik()
    _arazi()
    _gol()
    _agaclar()
    _nesneler()

func _gokyuzu_ve_isik() -> void:
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_SKY
    e.sky = Sky.new()
    e.sky.sky_material = ProceduralSkyMaterial.new()
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color(0.55, 0.62, 0.78)
    e.ambient_light_energy = 0.7
    env.environment = e
    add_child(env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.shadow_enabled = true
    add_child(sun)

func _arazi() -> void:
    var body := StaticBody3D.new()
    body.name = "Arazi"
    add_child(body)
    var mesh := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(harita_boyutu, harita_boyutu)
    plane.subdivide_width = 64
    plane.subdivide_depth = 64
    mesh.mesh = plane
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.22, 0.43, 0.2)
    mat.roughness = 1.0
    mesh.material_override = mat
    body.add_child(mesh)
    var col := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(harita_boyutu, 1.0, harita_boyutu)
    col.shape = shape
    col.position.y = -0.5
    body.add_child(col)

func _gol() -> void:
    var water := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(25, 0.12, 16)
    water.mesh = box
    water.position = Vector3(-28, 0.05, 25)
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.08, 0.42, 0.72, 0.82)
    mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    water.material_override = mat
    add_child(water)

func _agaclar() -> void:
    for i in agac_sayisi:
        var x := rng.randf_range(-harita_boyutu * 0.47, harita_boyutu * 0.47)
        var z := rng.randf_range(-harita_boyutu * 0.47, harita_boyutu * 0.47)
        if Vector2(x, z).length() < 12.0 or (Vector2(x + 28, z - 25).length() < 14.0): continue
        var tree := Node3D.new()
        tree.position = Vector3(x, 0, z)
        add_child(tree)
        var trunk := MeshInstance3D.new()
        var trunk_mesh := CylinderMesh.new()
        trunk_mesh.top_radius = 0.18
        trunk_mesh.bottom_radius = 0.28
        trunk_mesh.height = 2.0
        trunk.mesh = trunk_mesh
        var bark := StandardMaterial3D.new()
        bark.albedo_color = Color(0.28, 0.16, 0.08)
        trunk.material_override = bark
        trunk.position.y = 1.0
        tree.add_child(trunk)
        var crown := MeshInstance3D.new()
        var crown_mesh := SphereMesh.new()
        crown_mesh.radius = 1.2
        crown_mesh.height = 2.4
        crown.mesh = crown_mesh
        var leaves := StandardMaterial3D.new()
        leaves.albedo_color = Color(0.12, rng.randf_range(0.28, 0.42), 0.16)
        crown.material_override = leaves
        crown.position.y = 2.5
        tree.add_child(crown)

func _nesneler() -> void:
    var player := get_node("Oyuncu")
    player.position = Vector3(0, 2, 0)
    var npc := preload("res://scripts/npc.gd").new()
    npc.position = Vector3(5, 0.9, 4)
    add_child(npc)
    for i in 10:
        var chest := preload("res://scripts/sandik.gd").new()
        chest.position = Vector3(rng.randf_range(-65, 65), 0.5, rng.randf_range(-65, 65))
        add_child(chest)
    for i in dusman_sayisi:
        var enemy := preload("res://scripts/dusman.gd").new()
        enemy.position = Vector3(rng.randf_range(-55, 55), 1, rng.randf_range(-55, 55))
        if enemy.position.length() < 12: enemy.position.x += 18
        add_child(enemy)
    var boss := preload("res://scripts/boss.gd").new()
    boss.position = Vector3(55, 2, 55)
    add_child(boss)
