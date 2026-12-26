extends Screen
## The wardrobe. Tap a piece or pull it onto Gretchen, tap it again to take it off. The camera makes a photo for the album.

const DOG_AT := Vector2(420, 196)
const DOG_SCALE := 0.7
const SHELF := Rect2(214, 930, 1490, 258)
const ON_A_PAGE := 5
const PULLED := 60.0
const BEHIND_PHOTO := Color(0.42, 0.4, 0.48)

var dog: Gretchen
var slot: StringName = &"kopf"
var outfit: Dictionary[StringName, String] = {}

var _page := 0
var _slots: Dictionary[StringName, BigButton] = {}
var _places: Array[BigButton] = []
var _row: Control
var _back: BigButton
var _forward: BigButton
var _finger := -1
var _finger_from := Vector2.ZERO
var _pulled: Garment
var _ghost: TextureRect
var _is_stroking := false
var _is_taking_photo := false


func _open() -> void:
	outfit = Wardrobe.clean_outfit(SaveGame.outfit)
	background.texture = Art.texture(outfit[Wardrobe.PLACE])
	banner.offset_right = 1480
	banner_text.size.x = 1200
	%Speaker.position = Vector2(24, 226)
	dog = add_dog(DOG_AT, DOG_SCALE)
	dog.wear_all(outfit)
	add_button("symbol_foto", Rect2(1500, 36, 196, 196), take_photo)
	add_button("symbol_ausziehen", Rect2(24, 416, 170, 170), undress).theme_type_variation = &"CardButton"
	add_button("symbol_album", Rect2(24, 606, 170, 170), go.bind(&"album")).theme_type_variation = &"CardButton"
	for i in Wardrobe.SLOTS.size():
		var name_of_slot := Wardrobe.SLOTS[i]
		_slots[name_of_slot] = add_button("symbol_" + name_of_slot, Rect2(1722, 14 + i * 197, 184, 184), _choose_slot.bind(name_of_slot))
	var board := Panel.new()
	board.position = SHELF.position
	board.size = SHELF.size
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(board)
	_row = Control.new()
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(_row)
	_back = add_button("symbol_zurueck", Rect2(SHELF.position.x + 14, SHELF.position.y + 40, 170, 180), _turn_page.bind(-1))
	_forward = add_button("symbol_weiter", Rect2(SHELF.end.x - 184, SHELF.position.y + 40, 170, 180), _turn_page.bind(1))
	_ghost = add_picture("schein", Rect2(0, 0, 260, 260))
	_ghost.z_index = 10
	_ghost.hide()
	var newest := Wardrobe.find(SaveGame.newest)
	SaveGame.newest = ""
	if newest != null:
		_choose_slot(newest.slot)
		_page = _page_of(Wardrobe.in_slot(slot).find(newest))
		_show_page()
	else:
		_choose_slot(slot)


func _choose_slot(new_slot: StringName) -> void:
	slot = new_slot
	_page = 0
	# Starts on the page with the piece she wears.
	var pieces := Wardrobe.in_slot(slot)
	for i in pieces.size():
		if pieces[i].id == outfit.get(slot, ""):
			_page = _page_of(i)
	for key in _slots:
		_slots[key].theme_type_variation = &"" if key == slot else &"CardButton"
	_show_page()
	tell("kasten_ort" if slot == Wardrobe.PLACE else "kasten_begruessung")


func _page_of(index: int) -> int:
	return floori(index / float(ON_A_PAGE)) if Wardrobe.in_slot(slot).size() > ON_A_PAGE + 1 else 0


func _turn_page(way: int) -> void:
	_page += way
	_show_page()


func _show_page() -> void:
	for place in _places:
		place.queue_free()
	_places.clear()
	var pieces := Wardrobe.in_slot(slot)
	var is_one_page := pieces.size() <= ON_A_PAGE + 1
	var many := pieces.size() if is_one_page else ON_A_PAGE
	_back.visible = not is_one_page and _page > 0
	_forward.visible = not is_one_page and (_page + 1) * many < pieces.size()
	var width := 232.0 if is_one_page else 216.0
	var gap := 10.0
	var left := SHELF.get_center().x - (many * (width + gap) - gap) / 2.0
	for i in range(_page * many, mini((_page + 1) * many, pieces.size())):
		var place := _make_place(pieces[i], Rect2(left + (i - _page * many) * (width + gap), SHELF.position.y + 16, width, 226))
		_places.append(place)


func _make_place(garment: Garment, area: Rect2) -> BigButton:
	var place := BigButton.new()
	place.position = area.position
	place.size = area.size
	place.set_meta(&"garment", garment)
	place.theme_type_variation = &"" if outfit.get(slot, "") == garment.id else &"CardButton"
	_row.add_child(place)
	var picture := add_picture("schein", Rect2(20, 18, area.size.x - 40, area.size.y - 48), place)
	if Wardrobe.is_open(garment):
		picture.texture = Art.texture(garment.id) if garment.slot == Wardrobe.PLACE else Art.cut_out(garment.id)
		place.pressed.connect(_tap_piece.bind(garment))
	else:
		picture.texture = Art.texture("packerl")
		var lid := add_picture("packerl_deckel", Rect2(Vector2.ZERO, picture.size), picture)
		lid.name = "Deckel"
		place.pressed.connect(_say_wrapped)
	return place


func _say_wrapped() -> void:
	tell("noch_eingepackt")


func _tap_piece(garment: Garment) -> void:
	if outfit.get(garment.slot, "") == garment.id and garment.slot != Wardrobe.PLACE:
		_take_off(garment.slot)
		_after_change()
	else:
		put_on(garment)


func put_on(garment: Garment) -> void:
	outfit[garment.slot] = garment.id
	if garment.slot == Wardrobe.PLACE:
		background.texture = Art.texture(garment.id)
		Sfx.play("schwupp")
	else:
		dog.wear(garment.slot, garment.id)
		dog.bounce(garment.slot)
		Sfx.play("schwupp", 0.08)
	dog.be_happy(1.0)
	tell_text(garment.title, garment.id)
	_after_change()


func undress() -> void:
	for key in Wardrobe.SLOTS:
		if key != Wardrobe.PLACE:
			_take_off(key)
	_after_change()


func _take_off(from_slot: StringName) -> void:
	if outfit.erase(from_slot):
		Sfx.play("schwupp", 0.12)
	dog.wear(from_slot, "")


func _after_change() -> void:
	SaveGame.set_outfit(outfit)
	for place in _places:
		var garment := place.get_meta(&"garment") as Garment
		place.theme_type_variation = &"" if outfit.get(garment.slot, "") == garment.id else &"CardButton"


func take_photo() -> void:
	if _is_taking_photo:
		return
	_is_taking_photo = true
	Sfx.play("kamera")
	SaveGame.add_photo(outfit)
	var flash := ColorRect.new()
	flash.color = Color.WHITE
	flash.position = Vector2(-2000, -2000)
	flash.size = Vector2(6000, 6000)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.z_index = 30
	stage.add_child(flash)
	flash.create_tween().tween_property(flash, "modulate:a", 0.0, 0.45)
	var photo := Photo.new(outfit, 900.0)
	photo.position = Vector2(960, 560) - photo.size / 2.0
	photo.pivot_offset = photo.size / 2.0
	photo.z_index = 25
	stage.add_child(photo)
	tell("foto_gemacht")
	# Everything behind the photo gets darker, so that it stands out from the real Gretchen.
	_dim(BEHIND_PHOTO, 0.2)
	var tween := photo.create_tween()
	tween.tween_interval(1.7)
	tween.tween_callback(_dim.bind(Color.WHITE, 0.5))
	tween.tween_property(photo, "scale", Vector2(0.12, 0.12), 0.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.parallel().tween_property(photo, "position", Vector2(109, 691) - photo.size / 2.0, 0.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(func() -> void:
		_is_taking_photo = false
		Sfx.play("fertig")
		dog.bark()
		photo.queue_free())


func _dim(colour: Color, seconds: float) -> void:
	for thing: CanvasItem in [background, dog]:
		thing.create_tween().tween_property(thing, "modulate", colour, seconds)


# --- Pulling a piece onto the dog, and stroking her ---

func _input(event: InputEvent) -> void:
	if dog == null:
		return
	if event is InputEventScreenTouch:
		var touch := make_input_local(event) as InputEventScreenTouch
		var at := touch.position - stage.position
		if touch.pressed and not touch.canceled:
			if _finger < 0:
				_touch_down(touch.index, at)
		elif touch.index == _finger:
			_touch_up(at)
	elif event is InputEventScreenDrag:
		var drag := make_input_local(event) as InputEventScreenDrag
		if drag.index != _finger:
			return
		var at := drag.position - stage.position
		if _pulled != null:
			if not _ghost.visible and at.distance_to(_finger_from) > PULLED:
				_ghost.texture = Art.cut_out(_pulled.id)
				_ghost.show()
			_ghost.position = at - _ghost.size / 2.0
		elif _is_stroking and dog.is_on_dog((at - dog.position) / dog.scale) and dog.stroke(drag.relative.length()):
			fly_heart(at)


func _touch_down(finger: int, at: Vector2) -> void:
	_finger = finger
	_finger_from = at
	_pulled = null
	_is_stroking = at.y < SHELF.position.y and dog.is_on_dog((at - dog.position) / dog.scale)
	for place in _places:
		if place.get_rect().has_point(at):
			var garment := place.get_meta(&"garment") as Garment
			if Wardrobe.is_open(garment) and garment.slot != Wardrobe.PLACE:
				_pulled = garment


func _touch_up(at: Vector2) -> void:
	_finger = -1
	var pulled := _pulled
	_pulled = null
	if _ghost.visible:
		_ghost.hide()
		# Anywhere above the shelf is good enough.
		if at.y < SHELF.position.y:
			put_on(pulled)


func _notification(what: int) -> void:
	if (what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED) and _ghost != null:
		_finger = -1
		_pulled = null
		_ghost.hide()
