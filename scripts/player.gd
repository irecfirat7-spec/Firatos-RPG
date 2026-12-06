extends CharacterBody3D
class_name RPGPlayer

@export var move_speed: float = 5.0
@export var acceleration: float = 18.0
@export var gravity: float = 18.0
@export var attack_cooldown: float = 0.45

var attack_timer: float = 0.0

func _physics_process(delta: float) -> void:
    attack_timer = maxf(0.0, attack_timer - delta)
    var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var direction := Vector3(input_dir.x, 0.0, input_dir.y).normalized()

    velocity.x = move_toward(velocity.x, direction.x * move_speed, acceleration * delta)
    velocity.z = move_toward(velocity.z, direction.z * move_speed, acceleration * delta)

    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0

    if direction.length_squared() > 0.001:
        $Visual.rotation.y = lerp_angle($Visual.rotation.y, atan2(-direction.x, -direction.z), 10.0 * delta)

    move_and_slide()

    if Input.is_action_just_pressed("attack"):
        attack()

func attack() -> void:
    if attack_timer > 0.0:
        return
    attack_timer = attack_cooldown
    print("Saldırı!")
