extends CharacterBody3D
class_name Dusman

@export var ad := "Slime"
@export var maks_can := 60
@export var hiz := 3.0
@export var saldiri_mesafesi := 2.0
@export var altin_odulu := 25
@export var renk := Color(0.25, 0.8, 0.42)
var can := 60
var saldiri_sayaci := 0.0
var oyuncu: Node3D
var olu := false
var govde: MeshInstance3D

func _ready() -> void:
    can = maks_can
    add_to_group("dusman")
    oyuncu = get_tree().get_first_node_in_group("oyuncu")
    var shape := CapsuleShape3D.new()
    shape.radius = 0.55
    shape.height = 1.5
    var col := CollisionShape3D.new()
    col.shape = shape
    add_child(col)
    govde = MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = 0.55
    mesh.height = 1.5
    govde.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = renk
    govde.material_override = mat
    add_child(govde)
    var label := Label3D.new()
    label.text = "%s %d" % [ad, can]
    label.position.y = 1.3
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(label)
    set_meta("health_label", label)

func _physics_process(delta: float) -> void:
    if olu: return
    saldiri_sayaci = maxf(0.0, saldiri_sayaci - delta)
    if not is_instance_valid(oyuncu):
        oyuncu = get_tree().get_first_node_in_group("oyuncu")
        return
    var diff := oyuncu.global_position - global_position
    diff.y = 0
    var distance := diff.length()
    if distance < 13.0 and distance > saldiri_mesafesi:
        var dir := diff.normalized()
        velocity.x = dir.x * hiz
        velocity.z = dir.z * hiz
        rotation.y = lerp_angle(rotation.y, atan2(-dir.x, -dir.z), 7.0 * delta)
    else:
        velocity.x = move_toward(velocity.x, 0.0, 10.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, 10.0 * delta)
        if distance <= saldiri_mesafesi and saldiri_sayaci <= 0.0:
            saldiri_sayaci = 1.3
            oyuncu.hasar_al(8)
    if not is_on_floor():
        velocity.y -= 18.0 * delta
    move_and_slide()

func hasar_al(amount: int) -> void:
    if olu: return
    can = maxi(0, can - amount)
    var label: Label3D = get_meta("health_label")
    label.text = "%s %d" % [ad, can]
    if can <= 0:
        olu = true
        remove_from_group("dusman")
        Oyun.dusman_oldu.emit(ad)
        Oyun.altin_ekle(altin_odulu)
        Oyun.esya_ekle("Slime Jölesi")
        var tw := create_tween()
        tw.tween_property(self, "scale", Vector3.ONE * 0.01, 0.35)
        tw.tween_callback(queue_free)
