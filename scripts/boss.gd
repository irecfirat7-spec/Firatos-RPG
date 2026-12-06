extends "res://scripts/dusman.gd"

var faz := 1
var ezme_sayaci := 5.0

func _ready() -> void:
    ad = "Kadim Golem"
    maks_can = 600
    hiz = 2.4
    saldiri_mesafesi = 3.2
    altin_odulu = 500
    renk = Color(0.48, 0.28, 0.72)
    super._ready()
    scale = Vector3.ONE * 2.2

func _physics_process(delta: float) -> void:
    if olu: return
    ezme_sayaci -= delta
    if can <= maks_can / 2:
        faz = 2
        hiz = 3.6
    if ezme_sayaci <= 0.0 and is_instance_valid(oyuncu):
        ezme_sayaci = 6.0 if faz == 1 else 4.0
        var ring := MeshInstance3D.new()
        var torus := TorusMesh.new()
        torus.inner_radius = 2.0
        torus.outer_radius = 2.3
        ring.mesh = torus
        var mat := StandardMaterial3D.new()
        mat.albedo_color = Color(1.0, 0.08, 0.06)
        ring.material_override = mat
        get_parent().add_child(ring)
        ring.global_position = Vector3(global_position.x, 0.08, global_position.z)
        var target := oyuncu
        await get_tree().create_timer(1.2).timeout
        if is_instance_valid(target) and target.global_position.distance_to(ring.global_position) < 7.0 and target.global_position.y < 1.0:
            target.hasar_al(30 if faz == 1 else 40)
        ring.queue_free()
    super._physics_process(delta)

func hasar_al(amount: int) -> void:
    super.hasar_al(amount)
