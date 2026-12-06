extends CanvasLayer

var can_bar: ProgressBar
var bilgi: Label
var gorev: Label
var mesaj: Label

func _ready() -> void:
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(root)
    bilgi = _label(root, Vector2(24, 18), 22)
    can_bar = ProgressBar.new()
    can_bar.position = Vector2(24, 54)
    can_bar.size = Vector2(250, 22)
    can_bar.max_value = 100
    can_bar.value = 100
    can_bar.show_percentage = false
    root.add_child(can_bar)
    gorev = _label(root, Vector2(24, 88), 18)
    mesaj = _label(root, Vector2(0, 140), 22)
    mesaj.anchor_left = 0.5
    mesaj.anchor_right = 0.5
    mesaj.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

    var pad_base := _circle(root, Vector2(28, -205), Vector2(176, 176), Color(0.08, 0.12, 0.18, 0.38))
    var pad_knob := _circle(root, Vector2(76, -157), Vector2(80, 80), Color(0.72, 0.8, 0.92, 0.55))
    pad_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
    pad_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE

    var attack := _button(root, "ATAK", Vector2(-145, -145), Vector2(108, 108))
    attack.pressed.connect(func(): _player_call("saldiri_yap"))
    var skill := _button(root, "ELEMENT", Vector2(-150, -270), Vector2(110, 110))
    skill.pressed.connect(func(): _player_call("yetenek_kullan"))
    var jump := _button(root, "ZIPLA", Vector2(-270, -115), Vector2(90, 70))
    jump.pressed.connect(func(): _player_jump())
    var interact := _button(root, "ETKİLEŞ", Vector2(-270, -200), Vector2(90, 70))
    interact.pressed.connect(func(): Input.action_press("etkilesim"); Input.action_release("etkilesim"))

    Oyun.esya_degisti.connect(_bilgi_guncelle)
    Oyun.can_degisti.connect(_can_guncelle)
    Oyun.mesaj_geldi.connect(_mesaj)
    Oyun.gorev_degisti.connect(func(s): gorev.text = s)
    _bilgi_guncelle()

func _player_call(method_name: String) -> void:
    var player := get_tree().get_first_node_in_group("oyuncu")
    if is_instance_valid(player):
        player.call(method_name)

func _player_jump() -> void:
    var player := get_tree().get_first_node_in_group("oyuncu")
    if is_instance_valid(player) and player.is_on_floor():
        player.velocity.y = player.ziplama_gucu

func _circle(parent: Control, offset: Vector2, size: Vector2, color: Color) -> Panel:
    var p := Panel.new()
    p.anchor_left = 0.0
    p.anchor_top = 1.0
    p.anchor_right = 0.0
    p.anchor_bottom = 1.0
    p.offset_left = offset.x
    p.offset_top = offset.y
    p.offset_right = offset.x + size.x
    p.offset_bottom = offset.y + size.y
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.corner_radius_top_left = 100
    style.corner_radius_top_right = 100
    style.corner_radius_bottom_left = 100
    style.corner_radius_bottom_right = 100
    p.add_theme_stylebox_override("panel", style)
    parent.add_child(p)
    return p

func _label(parent: Control, pos: Vector2, size: int) -> Label:
    var l := Label.new()
    l.position = pos
    l.add_theme_font_size_override("font_size", size)
    l.add_theme_color_override("font_color", Color.WHITE)
    l.add_theme_color_override("font_outline_color", Color.BLACK)
    l.add_theme_constant_override("outline_size", 5)
    parent.add_child(l)
    return l

func _button(parent: Control, title: String, offset: Vector2, size: Vector2) -> Button:
    var b := Button.new()
    b.text = title
    b.size = size
    b.anchor_left = 1.0
    b.anchor_top = 1.0
    b.anchor_right = 1.0
    b.anchor_bottom = 1.0
    b.offset_left = offset.x
    b.offset_top = offset.y
    b.offset_right = offset.x + size.x
    b.offset_bottom = offset.y + size.y
    parent.add_child(b)
    return b

func _bilgi_guncelle() -> void:
    var s := "Altın: %d" % Oyun.altin
    for k in Oyun.esyalar:
        s += "  |  %s x%d" % [k, Oyun.esyalar[k]]
    bilgi.text = s

func _can_guncelle(current: int, maximum: int) -> void:
    can_bar.max_value = maximum
    can_bar.value = current

func _mesaj(s: String) -> void:
    mesaj.text = s
    await get_tree().create_timer(2.5).timeout
    if mesaj.text == s:
        mesaj.text = ""
