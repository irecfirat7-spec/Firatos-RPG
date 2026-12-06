extends Area3D

var acildi := false
var yakin := false
var kapak: MeshInstance3D

func _ready() -> void:
    var collision := CollisionShape3D.new()
    var shape := SphereShape3D.new()
    shape.radius = 2.2
    collision.shape = shape
    add_child(collision)
    var body := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(1.3, 0.8, 1.0)
    body.mesh = box
    var wood := StandardMaterial3D.new()
    wood.albedo_color = Color(0.38, 0.2, 0.08)
    body.material_override = wood
    body.position.y = 0.4
    add_child(body)
    kapak = MeshInstance3D.new()
    var lid := BoxMesh.new()
    lid.size = Vector3(1.35, 0.2, 1.05)
    kapak.mesh = lid
    var gold := StandardMaterial3D.new()
    gold.albedo_color = Color(0.9, 0.65, 0.12)
    kapak.material_override = gold
    kapak.position.y = 0.9
    add_child(kapak)
    body_entered.connect(_body_entered)
    body_exited.connect(_body_exited)

func _body_entered(body: Node3D) -> void:
    if body.is_in_group("oyuncu"):
        yakin = true

func _body_exited(body: Node3D) -> void:
    if body.is_in_group("oyuncu"):
        yakin = false

func _process(_delta: float) -> void:
    if yakin and not acildi and Input.is_action_just_pressed("etkilesim"):
        acildi = true
        Oyun.altin_ekle(100)
        Oyun.esya_ekle("İksir", 2)
        Oyun.esya_ekle("Parlak Taş", 1)
        var tw := create_tween()
        tw.tween_property(kapak, "rotation:x", -1.5, 0.4)
        Oyun.mesaj_geldi.emit("Sandık açıldı!")
