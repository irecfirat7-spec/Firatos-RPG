extends Area3D

var yakin := false

func _ready() -> void:
    var col := CollisionShape3D.new()
    var sphere := SphereShape3D.new()
    sphere.radius = 2.5
    col.shape = sphere
    add_child(col)
    var mesh := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    mesh.mesh = capsule
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.18, 0.55, 0.95)
    mesh.material_override = mat
    add_child(mesh)
    var label := Label3D.new()
    label.text = "Köylü\n[E] Konuş"
    label.position.y = 1.6
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(label)
    body_entered.connect(_body_entered)
    body_exited.connect(_body_exited)

func _body_entered(body: Node3D) -> void:
    if body.is_in_group("oyuncu"):
        yakin = true

func _body_exited(body: Node3D) -> void:
    if body.is_in_group("oyuncu"):
        yakin = false

func _process(_delta: float) -> void:
    if yakin and Input.is_action_just_pressed("etkilesim"):
        if not Oyun.gorev_aktif:
            Oyun.gorev_baslat()
        elif Oyun.gorev_ilerleme >= Oyun.gorev_hedef_sayi:
            Oyun.gorev_teslim_et()
        else:
            Oyun.mesaj_geldi.emit("Önce 3 Slime avla!")
