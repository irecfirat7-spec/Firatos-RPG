extends CharacterBody3D
class_name Oyuncu

@export var yurume_hizi := 5.0
@export var kosma_hizi := 8.5
@export var ziplama_gucu := 8.0
@export var saldiri_hasari := 25
@export var yetenek_hasari := 65
@export var maks_can := 100
var can := 100
var saldiri_sayaci := 0.0
var yetenek_sayaci := 0.0
var kacis_sayaci := 0.0
var kamera_yaw := 0.0
var kamera_pitch := -0.22
var hareket_girdisi := Vector2.ZERO
var kamera_dokunma := -1
var joystick_merkez := Vector2.ZERO
var joystick_aktif := false
@onready var kamera_kolu: Node3D = $KameraKolu
@onready var yay: SpringArm3D = $KameraKolu/SpringArm3D
@onready var govde: MeshInstance3D = $MeshInstance3D

func _ready() -> void:
    add_to_group("oyuncu")
    can = maks_can
    kamera_kolu.top_level = true
    kamera_kolu.global_position = global_position + Vector3(0, 1.5, 0)
    yay.add_excluded_object(get_rid())
    Oyun.can_degisti.emit(can, maks_can)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        var t := event as InputEventScreenTouch
        if t.pressed and t.position.x < get_viewport_rect().size.x * 0.42:
            joystick_aktif = true
            joystick_merkez = t.position
            hareket_girdisi = Vector2.ZERO
        elif not t.pressed and joystick_aktif:
            joystick_aktif = false
            hareket_girdisi = Vector2.ZERO
        elif t.pressed and t.position.x >= get_viewport_rect().size.x * 0.42 and kamera_dokunma == -1:
            kamera_dokunma = t.index
        elif not t.pressed and t.index == kamera_dokunma:
            kamera_dokunma = -1
    elif event is InputEventScreenDrag:
        var d := event as InputEventScreenDrag
        if d.index == kamera_dokunma:
            _kamera_dondur(d.relative)
        elif joystick_aktif:
            hareket_girdisi = (d.position - joystick_merkez) / 85.0
            hareket_girdisi = hareket_girdisi.limit_length(1.0)
    elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
        _kamera_dondur(event.relative)

func _kamera_dondur(relative: Vector2) -> void:
    kamera_yaw -= relative.x * 0.006
    kamera_pitch = clampf(kamera_pitch - relative.y * 0.006, -0.9, 0.35)
    kamera_kolu.rotation.y = kamera_yaw
    yay.rotation.x = kamera_pitch

func _physics_process(delta: float) -> void:
    saldiri_sayaci = maxf(0.0, saldiri_sayaci - delta)
    yetenek_sayaci = maxf(0.0, yetenek_sayaci - delta)
    kacis_sayaci = maxf(0.0, kacis_sayaci - delta)
    if not is_on_floor():
        velocity.y -= float(ProjectSettings.get_setting("physics/3d/default_gravity")) * delta
    elif Input.is_action_just_pressed("ziplama"):
        velocity.y = ziplama_gucu
    var input_vec := hareket_girdisi if joystick_aktif else Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    var basis := kamera_kolu.global_transform.basis
    var yon := (basis * Vector3(input_vec.x, 0, input_vec.y))
    yon.y = 0
    yon = yon.normalized()
    var hiz := kosma_hizi if Input.is_action_pressed("kos") else yurume_hizi
    if Input.is_action_just_pressed("kacis") and kacis_sayaci <= 0.0:
        kacis_sayaci = 0.8
        velocity.x = (yon if yon != Vector3.ZERO else -global_transform.basis.z).x * 20.0
        velocity.z = (yon if yon != Vector3.ZERO else -global_transform.basis.z).z * 20.0
    elif yon != Vector3.ZERO:
        velocity.x = yon.x * hiz
        velocity.z = yon.z * hiz
        rotation.y = lerp_angle(rotation.y, atan2(-yon.x, -yon.z), 12.0 * delta)
    else:
        velocity.x = move_toward(velocity.x, 0.0, 18.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, 18.0 * delta)
    move_and_slide()
    kamera_kolu.global_position = kamera_kolu.global_position.lerp(global_position + Vector3(0, 1.5, 0), 12.0 * delta)

func saldiri_yap() -> void:
    if saldiri_sayaci > 0.0: return
    saldiri_sayaci = 0.42
    for enemy in get_tree().get_nodes_in_group("dusman"):
        if global_position.distance_to(enemy.global_position) < 3.0 and (enemy.global_position - global_position).dot(-global_transform.basis.z) > -0.2:
            enemy.hasar_al(saldiri_hasari)
    var tw := create_tween()
    tw.tween_property(govde, "scale", Vector3(1.15, 0.85, 1.15), 0.07)
    tw.tween_property(govde, "scale", Vector3.ONE, 0.1)

func yetenek_kullan() -> void:
    if yetenek_sayaci > 0.0: return
    yetenek_sayaci = 7.0
    Oyun.mesaj_geldi.emit("Element patlaması!")
    for enemy in get_tree().get_nodes_in_group("dusman"):
        if global_position.distance_to(enemy.global_position) <= 7.0:
            enemy.hasar_al(yetenek_hasari)
    var fx := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 1.0
    sphere.height = 2.0
    fx.mesh = sphere
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.2, 0.75, 1.0, 0.35)
    mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    fx.material_override = mat
    get_parent().add_child(fx)
    fx.global_position = global_position
    var tw := fx.create_tween()
    tw.tween_property(fx, "scale", Vector3.ONE * 7.0, 0.3)
    tw.tween_callback(fx.queue_free)

func hasar_al(amount: int) -> void:
    can = maxi(0, can - amount)
    Oyun.can_degisti.emit(can, maks_can)
    if can == 0:
        Oyun.mesaj_geldi.emit("Yenildin! Yeniden doğuyorsun.")
        await get_tree().create_timer(2.0).timeout
        can = maks_can
        global_position = Vector3(0, 3, 0)
        Oyun.can_degisti.emit(can, maks_can)
