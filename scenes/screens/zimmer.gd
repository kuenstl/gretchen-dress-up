extends Screen
## Start screen: Gretchen in her room, in the clothes she wears right now. Stroke her, or choose what to do.

const DOG_AT := Vector2(170, 330)
const DOG_SCALE := 0.74
const DOORS: Array[Array] = [["symbol_wanne", "schild_baden", &"bad"], ["symbol_kasten", "schild_anziehen", &"kasten"], ["symbol_album", "schild_album", &"album"]]

var dog: Gretchen
var _finger := -1
var _moved := 0.0


func _open() -> void:
	background.texture = Art.texture("ort_zimmer")
	%Home.hide()
	banner.position.x = 60
	banner.size.x = 1640
	banner_text.size.x = 1580
	dog = add_dog(DOG_AT, DOG_SCALE)
	dog.wear_all(Wardrobe.clean_outfit(SaveGame.outfit))
	dog.be_happy(1.2)
	for i in DOORS.size():
		_add_door(DOORS[i], Rect2(1466, 252 + i * 312, 420, 292))
	tell("zimmer_begruessung")


func _add_door(door: Array, area: Rect2) -> void:
	var button := add_button("", area, go.bind(door[2] as StringName))
	button.theme_type_variation = &"CardButton"
	add_picture(door[0] as String, Rect2(110, 22, 200, 160), button)
	var row := CenterContainer.new()
	row.position = Vector2(0, 182)
	row.size = Vector2(area.size.x, 84)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(row)
	var label := Label.new()
	label.text = Phrases.text(door[1] as String)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(label)
	FitText.apply(label, 56, area.size.x - 60)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch := make_input_local(event) as InputEventScreenTouch
		if touch.pressed and _finger < 0 and dog.is_on_dog(_on_dog(touch.position)):
			_finger = touch.index
			_moved = 0.0
		elif not touch.pressed and touch.index == _finger:
			_finger = -1
			if _moved < 40.0 and not touch.canceled:
				dog.bark()
	elif event is InputEventScreenDrag:
		var drag := make_input_local(event) as InputEventScreenDrag
		if drag.index == _finger:
			_moved += drag.relative.length()
			if dog.is_on_dog(_on_dog(drag.position)) and dog.stroke(drag.relative.length()):
				fly_heart(drag.position - stage.position)


func _on_dog(at: Vector2) -> Vector2:
	return (at - stage.position - dog.position) / dog.scale
