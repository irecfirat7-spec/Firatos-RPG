extends CanvasLayer
class_name MobileHUD

const VirtualJoystickScript = preload("res://scripts/virtual_joystick.gd")

@export var player_path: NodePath
var joystick: VirtualJoystick
var attack_button: Button

func _ready() -> void:
    add_to_group("mobile_hud")
    var player := get_node_or_null(player_path)
    joystick = VirtualJoystickScript.new()
    joystick.name = "VirtualJoystick"
    joystick.anchor_left = 0.0
    joystick.anchor_top = 1.0
    joystick.anchor_right = 0.0
    joystick.anchor_bottom = 1.0
    joystick.offset_left = 28.0
    joystick.offset_top = -204.0
    joystick.offset_right = 204.0
    joystick.offset_bottom = -28.0
    add_child(joystick)

    attack_button = Button.new()
    attack_button.name = "AttackButton"
    attack_button.text = "SALDIR"
    attack_button.custom_minimum_size = Vector2(116, 116)
    attack_button.anchor_left = 1.0
    attack_button.anchor_top = 1.0
    attack_button.anchor_right = 1.0
    attack_button.anchor_bottom = 1.0
    attack_button.offset_left = -150.0
    attack_button.offset_top = -174.0
    attack_button.offset_right = -34.0
    attack_button.offset_bottom = -58.0
    attack_button.add_theme_font_size_override("font_size", 20)
    attack_button.add_theme_color_override("font_color", Color.WHITE)
    attack_button.add_theme_stylebox_override("normal", _button_style(Color(0.62, 0.12, 0.12, 0.88)))
    attack_button.add_theme_stylebox_override("hover", _button_style(Color(0.78, 0.18, 0.16, 0.96)))
    attack_button.add_theme_stylebox_override("pressed", _button_style(Color(0.42, 0.08, 0.08, 1.0)))
    add_child(attack_button)
    if player != null:
        attack_button.pressed.connect(player.attack)

func _button_style(color: Color) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.corner_radius_top_left = 58
    style.corner_radius_top_right = 58
    style.corner_radius_bottom_left = 58
    style.corner_radius_bottom_right = 58
    style.border_width_left = 2
    style.border_width_top = 2
    style.border_width_right = 2
    style.border_width_bottom = 2
    style.border_color = Color(1, 1, 1, 0.75)
    return style
