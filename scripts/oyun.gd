extends Node

signal esya_degisti
signal can_degisti(can: int, maks_can: int)
signal mesaj_geldi(metin: String)
signal dusman_oldu(ad: String)
signal gorev_degisti(metin: String)

var altin := 0
var esyalar: Dictionary = {}
var gorev_aktif := false
var gorev_hedef_ad := "Slime"
var gorev_hedef_sayi := 3
var gorev_ilerleme := 0
var gorev_odul := 200

func _ready() -> void:
    _add_key("etkilesim", KEY_E)
    _add_key("yetenek", KEY_Q)
    _add_key("kacis", KEY_SHIFT)
    _add_key("kos", KEY_CTRL)
    _add_key("ziplama", KEY_SPACE)
    dusman_oldu.connect(_on_enemy_killed)

func _add_key(action: String, key: Key) -> void:
    if not InputMap.has_action(action):
        InputMap.add_action(action)
    var ev := InputEventKey.new()
    ev.physical_keycode = key
    InputMap.action_add_event(action, ev)

func altin_ekle(amount: int) -> void:
    altin += amount
    esya_degisti.emit()
    mesaj_geldi.emit("%d altın kazandın" % amount)

func esya_ekle(item: String, count: int = 1) -> void:
    esyalar[item] = int(esyalar.get(item, 0)) + count
    esya_degisti.emit()
    mesaj_geldi.emit("%s x%d alındı" % [item, count])

func gorev_baslat() -> void:
    gorev_aktif = true
    gorev_ilerleme = 0
    gorev_degisti.emit("Görev: 3 Slime avla (0 / 3)")
    mesaj_geldi.emit("Yeni görev: Slime avla!")

func _on_enemy_killed(enemy_name: String) -> void:
    if gorev_aktif and enemy_name == gorev_hedef_ad:
        gorev_ilerleme = mini(gorev_ilerleme + 1, gorev_hedef_sayi)
        if gorev_ilerleme >= gorev_hedef_sayi:
            gorev_degisti.emit("Görev tamamlandı! NPC'ye dön.")
        else:
            gorev_degisti.emit("Görev: 3 Slime avla (%d / 3)" % gorev_ilerleme)

func gorev_teslim_et() -> void:
    if gorev_aktif and gorev_ilerleme >= gorev_hedef_sayi:
        gorev_aktif = false
        altin_ekle(gorev_odul)
        gorev_degisti.emit("")
        mesaj_geldi.emit("Görev ödülü: 200 altın!")
