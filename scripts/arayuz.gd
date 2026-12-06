extends CanvasLayer

var can_bar: ProgressBar
var bilgi: Label
var gorev: Label
var mesaj: Label

func _ready() -> void:
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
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
    var attack := _button(root, "SALDIRI", Vector2(-150, -150), Vector2(112, 112))
    attack.pressed.connect(func(): get_tree().get_first_node_in_group("oyuncu").saldiri_yap())
    var skill := _button(root, "YETENEK", Vector2(-145, -275), Vector2(105, 105))
    skill.pressed.connect(func(): get_tree().get_first_node_in_group("oyuncu").yetenek_kullan())
    var jump := _button(root, "ZIPLA", Vector2(-270, -120), Vector2(90, 70))
    jump.pressed.connect(func(): Input.action_press("ziplama"); Input.action_release("ziplama"))
    Oyun.esya_degisti.connect(_bilgi_guncelle)
    Oyun.can_degisti.connect(_can_guncelle)
    Oyun.mesaj_geldi.connect(_mesaj)
    Oyun.gorev_degisti.connect(func(s): gorev.text = s)
    _bilgi_guncelle()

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
    for k in Oyun.esyalar: s += "  |  %s x%d" % [k, Oyun.esyalar[k]]
    bilgi.text = s

func _can_guncelle(current: int, maximum: int) -> void:
    can_bar.max_value = maximum
    can_bar.value = current

func _mesaj(s: String) -> void:
    mesaj.text = s
    await get_tree().create_timer(2.5).timeout
    if mesaj.text == s: mesaj.text = ""
