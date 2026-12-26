class_name Photo
extends Panel
## Never turn it: Godot only cuts off at the edge of boxes that stand straight.
## A photo of Gretchen: a white frame with the place and the clothes she wore. Drawn anew, so no picture file is saved.

## What the camera sees, on the 1920x1200 stage of the wardrobe.
const VIEW := Rect2(330, 110, 1200, 840)
const FRAME := 22.0
const Kasten := preload("res://scenes/screens/kasten.gd")


func _init(photo: Dictionary, width: float) -> void:
	var outfit := Wardrobe.clean_outfit(photo)
	var factor := (width - 2.0 * FRAME) / VIEW.size.x
	size = Vector2(width, VIEW.size.y * factor + 2.0 * FRAME)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color("fffdf6")
	style.border_color = Color("4b2a1e")
	style.set_border_width_all(6)
	style.set_corner_radius_all(14)
	add_theme_stylebox_override("panel", style)
	var window := Control.new()
	window.clip_contents = true
	window.position = Vector2(FRAME, FRAME)
	window.size = VIEW.size * factor
	window.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(window)
	var place := TextureRect.new()
	place.texture = Art.texture(outfit[Wardrobe.PLACE])
	place.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	place.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	place.position = -VIEW.position * factor
	place.size = Screen.STAGE_SIZE * factor
	place.mouse_filter = Control.MOUSE_FILTER_IGNORE
	window.add_child(place)
	var dog := Gretchen.new()
	dog.is_alive = false
	dog.laugh()
	dog.position = (Kasten.DOG_AT - VIEW.position) * factor
	dog.scale = Vector2.ONE * Kasten.DOG_SCALE * factor
	dog.wear_all(outfit)
	window.add_child(dog)
