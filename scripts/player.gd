extends CharacterBody3D
class_name RPGPlayer

@export var move_speed: float = 5.0
@export var acceleration: float = 20.0
@export var gravity: float = 18.0
@export var attack_cooldown: float = 0.45
@export var camera_sensitivity: float = 0.006
@export var min_camera_pitch: float = -0.85
@export var max_camera_pitch: float = 0.35

var attack_timer: float = 0.0
var _camera_touch_index: int = -1
var _camera_yaw: float = 0.0
var _camera_pitch: float = -0.22
var _hud: MobileHUD

@onready var visual: Node3D = $Visual
@onready var camera_pivot: Node3D = $CameraPivot

func _ready() -> void:
    camera_pivot.rotation = Vector3(_camera_pitch, _camera_yaw, 0.0)
    call_deferred("_bind_hud")

func _bind_hud() -> void:
    _hud = get_tree().get_first_node_in_group("mobile_hud") as MobileHUD

func _physics_process(delta: float) -> void:
    attack_timer = maxf(0.0, attack_timer - delta)
    var input_2d := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    if _hud != null and _hud.joystick != null and _hud.joystick.output.length() > 0.0:
        input_2d = _hud.joystick.output

    var basis := camera_pivot.global_transform.basis
    var forward := -basis.z
    var right := basis.x
    forward.y = 0.0
    right.y = 0.0
    forward = forward.normalized()
    right = right.normalized()
    var direction := (right * input_2d.x + forward * -input_2d.y).normalized()

    velocity.x = move_toward(velocity.x, direction.x * move_speed, acceleration * delta)
    velocity.z = move_toward(velocity.z, direction.z * move_speed, acceleration * delta)
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0

    if direction.length_squared() > 0.001:
        visual.rotation.y = lerp_angle(visual.rotation.y, atan2(-direction.x, -direction.z), 12.0 * delta)
    move_and_slide()

    if Input.is_action_just_pressed("attack"):
        attack()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        var touch := event as InputEventScreenTouch
        var screen_width := get_viewport_rect().size.x
        var is_camera_side := touch.position.x > screen_width * 0.42
        if touch.pressed and is_camera_side and _camera_touch_index == -1:
            _camera_touch_index = touch.index
        elif not touch.pressed and touch.index == _camera_touch_index:
            _camera_touch_index = -1
    elif event is InputEventScreenDrag:
        var drag := event as InputEventScreenDrag
        if drag.index == _camera_touch_index:
            _rotate_camera(drag.relative)
    elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
        var motion := event as InputEventMouseMotion
        _rotate_camera(motion.relative)

func _rotate_camera(relative: Vector2) -> void:
    _camera_yaw -= relative.x * camera_sensitivity
    _camera_pitch = clampf(_camera_pitch - relative.y * camera_sensitivity, min_camera_pitch, max_camera_pitch)
    camera_pivot.rotation = Vector3(_camera_pitch, _camera_yaw, 0.0)

func attack() -> void:
    if attack_timer > 0.0:
        return
    attack_timer = attack_cooldown
    print("Saldırı!")
