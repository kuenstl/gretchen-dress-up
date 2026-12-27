extends Screen
## The photo album. Tap a photo and Gretchen wears these clothes again.
## With the bin switched on, a tap on a photo asks whether it should go. Only a second tap throws it away.

const COLUMNS := 3
const ON_A_PAGE := 6
const PHOTO_WIDTH := 484.0
const BIN := Rect2(1726, 980, 170, 190)
const BIG_PHOTO_WIDTH := 900.0
const ANSWER_DELAY := 0.6

var _page := 0
var _pictures: Array[BigButton] = []
var _back: BigButton
var _forward: BigButton
var _closet: BigButton
var _bin: BigButton
var _is_throwing := false
## The big photo and the two answers. Empty while nothing is asked.
var _question: Array[Control] = []


func _open() -> void:
	background.texture = Art.texture("ort_zimmer")
	background.modulate = Color(1.0, 0.94, 0.86)
	_back = add_button("symbol_zurueck", Rect2(24, 600, 170, 190), _turn_page.bind(-1))
	_forward = add_button("symbol_weiter", Rect2(1726, 600, 170, 190), _turn_page.bind(1))
	_closet = add_button("symbol_kasten", Rect2(24, 226, 170, 170), go.bind(&"kasten"))
	_closet.theme_type_variation = &"CardButton"
	_bin = add_button("symbol_kuebel", BIN, _switch_bin)
	_bin.theme_type_variation = &"CardButton"
	_show_page()
	if SaveGame.photos.is_empty():
		_show_empty()
	else:
		tell("album_offen")


func _show_empty() -> void:
	var dog := add_dog(Vector2(420, 300), 0.74)
	dog.wear_all(Wardrobe.clean_outfit(SaveGame.outfit))
	tell("album_leer")


func _turn_page(way: int) -> void:
	_page += way
	_show_page()


func _show_page() -> void:
	for picture in _pictures:
		picture.queue_free()
	_pictures.clear()
	var photos := SaveGame.photos
	# The last page may have gone with its last photo.
	_page = clampi(_page, 0, floori(maxi(photos.size() - 1, 0) / float(ON_A_PAGE)))
	for i in range(_page * ON_A_PAGE, mini((_page + 1) * ON_A_PAGE, photos.size())):
		var photo := Photo.new(photos[i], PHOTO_WIDTH)
		var place := i - _page * ON_A_PAGE
		var at := Vector2(218 + (place % COLUMNS) * 500, 236 + floori(place / float(COLUMNS)) * 478)
		var button := add_button("", Rect2(at, Vector2(PHOTO_WIDTH, 456)), _tap_photo.bind(i))
		button.theme_type_variation = &"PlainButton"
		photo.position.y = (456.0 - photo.size.y) / 2.0
		button.add_child(photo)
		if _is_throwing:
			add_picture("symbol_kuebel", Rect2(PHOTO_WIDTH - 148, 456 - 190, 110, 110), button)
		_pictures.append(button)
	_back.visible = _page > 0
	_forward.visible = (_page + 1) * ON_A_PAGE < photos.size()
	_closet.show()
	_bin.visible = not photos.is_empty()


func _tap_photo(index: int) -> void:
	if not _question.is_empty():
		return
	if _is_throwing:
		_ask(index)
	else:
		SaveGame.set_outfit(Wardrobe.clean_outfit(SaveGame.photos[index]))
		go(&"kasten")


# --- Throwing photos away ---

func _switch_bin() -> void:
	_is_throwing = not _is_throwing
	_bin.theme_type_variation = &"" if _is_throwing else &"CardButton"
	_show_page()
	tell("album_kuebel" if _is_throwing else "album_offen")


func _ask(index: int) -> void:
	for button: BigButton in _pictures + [_back, _forward, _closet, _bin]:
		button.hide()
	var photo := Photo.new(SaveGame.photos[index], BIG_PHOTO_WIDTH)
	photo.position = Vector2((STAGE_SIZE.x - BIG_PHOTO_WIDTH) / 2.0, 226)
	photo.pivot_offset = photo.size / 2.0
	stage.add_child(photo)
	_question = [photo, _add_answer("symbol_album", "schild_behalten", 510, _keep), _add_answer("symbol_kuebel", "schild_wegwerfen", 990, _throw_away.bind(index))]
	tell("album_frage")


func _add_answer(picture: String, key: String, left: float, pressed: Callable) -> BigButton:
	var button := add_button("", Rect2(left, 900, 420, 280), pressed)
	button.theme_type_variation = &"CardButton"
	add_picture(picture, Rect2(110, 22, 200, 150), button)
	var label := Label.new()
	label.text = Phrases.text(key)
	label.position = Vector2(30, 172)
	label.size = Vector2(360, 84)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(label)
	FitText.apply(label, 56, 360)
	# The answers lie where the photos were. A quick second tap on a photo must not throw it away.
	button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.modulate.a = 0.0
	var tween := button.create_tween()
	tween.tween_property(button, "modulate:a", 1.0, ANSWER_DELAY)
	tween.tween_callback(button.set_mouse_filter.bind(Control.MOUSE_FILTER_STOP))
	return button


func _keep() -> void:
	_close_question()
	_show_page()
	tell("album_kuebel")


func _throw_away(index: int) -> void:
	var photo := _question[0]
	_question.remove_at(0)
	_close_question()
	SaveGame.remove_photo(index)
	_show_page()
	_fly_into_bin(photo)
	if SaveGame.photos.is_empty():
		_is_throwing = false
		_show_empty()
	else:
		tell("foto_weg")


func _close_question() -> void:
	for thing in _question:
		thing.hide()
		thing.queue_free()
	_question.clear()


func _fly_into_bin(photo: Control) -> void:
	photo.z_index = 25
	Sfx.play("schwupp")
	var tween := photo.create_tween().set_parallel().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(photo, "scale", Vector2(0.1, 0.1), 0.5)
	tween.tween_property(photo, "position", BIN.get_center() - photo.size / 2.0, 0.5)
	tween.chain().tween_callback(photo.queue_free)
