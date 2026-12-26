extends Screen
## After the bath there is a present with something new for the wardrobe. Tap it to open it.

const PRESENT := Rect2(1130, 520, 500, 500)
const SHOWN := Rect2(1080, 300, 600, 520)

var dog: Gretchen
var is_unpacked := false
var _garment: Garment
var _box: BigButton
var _lid: TextureRect
var _to_wardrobe: BigButton


func _open() -> void:
	background.texture = Art.texture("ort_zimmer")
	dog = add_dog(Vector2(90, 330), 0.74)
	dog.wear_all(Wardrobe.clean_outfit(SaveGame.outfit))
	dog.be_happy(1.5)
	_garment = Wardrobe.find(SaveGame.waiting_present)
	SaveGame.newest = SaveGame.waiting_present
	SaveGame.waiting_present = ""
	_box = add_button("", PRESENT, _unpack)
	_box.theme_type_variation = &"PlainButton"
	add_picture("packerl", Rect2(Vector2.ZERO, PRESENT.size), _box)
	_lid = add_picture("packerl_deckel", Rect2(Vector2.ZERO, PRESENT.size), _box)
	_lid.pivot_offset = PRESENT.size / 2.0
	_to_wardrobe = add_button("symbol_kasten", Rect2(1660, 900, 236, 236), go.bind(&"kasten"))
	_to_wardrobe.hide()
	_box.pulse()
	tell("packerl_zu")


func _unpack() -> void:
	if is_unpacked:
		return
	is_unpacked = true
	Sfx.play("reissen")
	Sfx.play("pickerl")
	dog.hop()
	dog.be_happy(1.5)
	var lid := _lid.create_tween().set_parallel()
	lid.tween_property(_lid, "position", Vector2(330, -420), 0.7).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	lid.tween_property(_lid, "rotation", 2.2, 0.7)
	lid.tween_property(_lid, "modulate:a", 0.0, 0.3).set_delay(0.4)
	if _garment != null:
		_show_garment()
	else:
		tell("packerl_offen")
	var tween := create_tween()
	tween.tween_interval(2.4)
	tween.tween_callback(tell.bind("packerl_offen"))
	tween.tween_callback(func() -> void:
		_to_wardrobe.show()
		_to_wardrobe.pulse())


func _show_garment() -> void:
	tell_text(_garment.title + "!", _garment.id)
	Sparkles.burst(stage, SHOWN.get_center(), 18, 460.0)
	var picture := add_picture("schein", SHOWN)
	picture.texture = Art.cut_out(_garment.id)
	picture.pivot_offset = SHOWN.size / 2.0
	picture.scale = Vector2(0.2, 0.2)
	picture.position = PRESENT.position + PRESENT.size / 2.0 - SHOWN.size / 2.0
	var tween := picture.create_tween().set_parallel()
	tween.tween_property(picture, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(picture, "position", SHOWN.position, 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
