extends Screen
## The photo album. Tap a photo and Gretchen wears these clothes again.

const COLUMNS := 3
const ON_A_PAGE := 6
const PHOTO_WIDTH := 484.0

var _page := 0
var _pictures: Array[BigButton] = []
var _back: BigButton
var _forward: BigButton


func _open() -> void:
	background.texture = Art.texture("ort_zimmer")
	background.modulate = Color(1.0, 0.94, 0.86)
	_back = add_button("symbol_zurueck", Rect2(24, 600, 170, 190), _turn_page.bind(-1))
	_forward = add_button("symbol_weiter", Rect2(1726, 600, 170, 190), _turn_page.bind(1))
	add_button("symbol_kasten", Rect2(24, 226, 170, 170), go.bind(&"kasten")).theme_type_variation = &"CardButton"
	_show_page()
	if SaveGame.photos.is_empty():
		var dog := add_dog(Vector2(420, 300), 0.74)
		dog.wear_all(Wardrobe.clean_outfit(SaveGame.outfit))
		tell("album_leer")
	else:
		tell("album_offen")


func _turn_page(way: int) -> void:
	_page += way
	_show_page()


func _show_page() -> void:
	for picture in _pictures:
		picture.queue_free()
	_pictures.clear()
	var photos := SaveGame.photos
	for i in range(_page * ON_A_PAGE, mini((_page + 1) * ON_A_PAGE, photos.size())):
		var photo := Photo.new(photos[i], PHOTO_WIDTH)
		var place := i - _page * ON_A_PAGE
		var at := Vector2(218 + (place % COLUMNS) * 500, 236 + floori(place / float(COLUMNS)) * 478)
		var button := add_button("", Rect2(at, Vector2(PHOTO_WIDTH, 456)), _wear_again.bind(photos[i]))
		button.theme_type_variation = &"PlainButton"
		photo.position.y = (456.0 - photo.size.y) / 2.0
		button.add_child(photo)
		_pictures.append(button)
	_back.visible = _page > 0
	_forward.visible = (_page + 1) * ON_A_PAGE < photos.size()


func _wear_again(photo: Dictionary) -> void:
	SaveGame.set_outfit(Wardrobe.clean_outfit(photo))
	go(&"kasten")
