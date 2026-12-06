extends Control
class_name VirtualJoystick

@export var deadzone: float = 0.12
@export var knob_radius: float = 30.0
@export var base_radius: float = 76.0

var output: Vector2 = Vector2.ZERO
var _touch_index: int = -1
var _mouse_active: bool = false
var _knob_position: Vector2 = Vector2.ZERO

func _ready() -> void:
    custom_minimum_size = Vector2(176, 176)
    mouse_filter = Control.MOUSE_FILTER_STOP
    _knob_position = size * 0.5
    queue_redraw()

func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and _touch_index == -1:
            _touch_index = event.index
            _update_from_position(event.position)
            accept_event()
        elif not event.pressed and event.index == _touch_index:
            _release()
            accept_event()
    elif event is InputEventScreenDrag and event.index == _touch_index:
        _update_from_position(event.position)
        accept_event()
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        _mouse_active = event.pressed
        if _mouse_active:
            _update_from_position(event.position)
        else:
            _release()
        accept_event()
    elif event is InputEventMouseMotion and _mouse_active:
        _update_from_position(event.position)
        accept_event()

func _update_from_position(position: Vector2) -> void:
    var center := size * 0.5
    var offset := position - center
    if offset.length() > base_radius:
        offset = offset.normalized() * base_radius
    _knob_position = center + offset
    output = offset / maxf(1.0, base_radius)
    if output.length() < deadzone:
        output = Vector2.ZERO
    queue_redraw()

func _release() -> void:
    _touch_index = -1
    _mouse_active = false
    output = Vector2.ZERO
    _knob_position = size * 0.5
    queue_redraw()

func _draw() -> void:
    var center := size * 0.5
    draw_circle(center, base_radius, Color(0.04, 0.06, 0.09, 0.48))
    draw_arc(center, base_radius, 0.0, TAU, 64, Color(0.75, 0.82, 0.92, 0.65), 3.0, true)
    draw_circle(_knob_position, knob_radius, Color(0.78, 0.86, 0.98, 0.78))
    draw_arc(_knob_position, knob_radius, 0.0, TAU, 48, Color(1, 1, 1, 0.9), 2.0, true)
