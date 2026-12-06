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
var joystick_dokunma := -1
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
        if t.pressed:
            if t.position.x < get_viewport_rect().size.x * 0.42 and joystick_dokunma == -1:
                joystick_aktif = true
                joystick_dokunma = t.index
                joystick_merkez = t.position
                hareket_girdisi = Vector2.ZERO
            elif t.position.x >= get_viewport_rect().size.x * 0.42 and kamera_dokunma == -1:
                kamera_dokunma = t.index
        else:
            if t.index == joystick_dokunma:
                joystick_aktif = false
                joystick_dokunma = -1
                hareket_girdisi = Vector2.ZERO
            if t.index == kamera_dokunma:
                kamera_dokunma = -1
    elif event is InputEventScreenDrag:
        var d := event as InputEventScreenDrag
        if d.index == kamera_dokunma:
            _kamera_dondur(d.relative)
        elif d.index == joystick_dokunma:
            hareket_girdisi = ((d.position - joystick_merkez) / 85.0).limit_length(1.0)
    elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
        _kamera_dondur(event.relative)

