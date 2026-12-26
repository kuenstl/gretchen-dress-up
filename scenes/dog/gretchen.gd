class_name Gretchen
extends Control
## The dog: moving parts, a face, and whatever she wears. Everything lies in one picture of 1440x1100, so scale the
## whole control to make her smaller. Her head is its own picture and turns around the neck.

signal petted

const DOG_SIZE := Vector2(1440, 1100)
const HEAD_POSITION := Vector2(700, 0)
const HEAD_SIZE := Vector2(720, 760)
const NECK := Vector2(360, 600)
const TAIL_ROOT := Vector2(262, 672)
const EAR_ROOTS: PackedVector2Array = [Vector2(168, 280), Vector2(552, 280)]
const MOUTH := Vector2(1060, 580)
const FUR_SHADER := preload("res://scenes/dog/fur.gdshader")
const STROKES_FOR_JOY := 420.0

## Photos stand still.
var is_alive := true
## Things on the fur, for example foam. They move with the part they lie on.
var on_tail: Control
var on_body: Control
var on_head: Control
## Where the air of the hair dryer comes from: -1 to 1, 0 is no wind.
var wind := 0.0

var _all: Control
var _tail: TextureRect
var _head: Control
var _ears: Array[TextureRect] = []
var _eyes: TextureRect
var _mouth: TextureRect
var _clothes: Dictionary[StringName, TextureRect] = {}
var _fur: Array[TextureRect] = []
var _time := randf() * 10.0
var _joy := 0.0
var _blink := 2.0
var _eyes_shut := 0.0
var _stroked := 0.0
var _jump: Tween
var _shaking := 0.0


func _init() -> void:
	size = DOG_SIZE
	custom_minimum_size = DOG_SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_all = _group(self, Vector2.ZERO, DOG_SIZE)
	_all.pivot_offset = Vector2(DOG_SIZE.x / 2.0, 1010)
	_tail = _picture(_all, "schwanz", DOG_SIZE, true)
	_tail.pivot_offset = TAIL_ROOT
	on_tail = _group(_tail, Vector2.ZERO, DOG_SIZE)
	_picture(_all, "koerper", DOG_SIZE, true)
	on_body = _group(_all, Vector2.ZERO, DOG_SIZE)
	for slot: StringName in [&"koerper", &"pfoten", &"hals"]:
		_clothes[slot] = _picture(_all, "", DOG_SIZE)
	_head = _group(_all, HEAD_POSITION, HEAD_SIZE)
	_head.pivot_offset = NECK
	_picture(_head, "kopf", HEAD_SIZE, true)
	_eyes = _picture(_head, "augen_offen", HEAD_SIZE)
	_mouth = _picture(_head, "mund_zu", HEAD_SIZE)
	_clothes[&"brille"] = _picture(_head, "", HEAD_SIZE)
	_picture(_head, "brauen", HEAD_SIZE, true)
	for i in 2:
		var ear := _picture(_head, ["ohr_links", "ohr_rechts"][i] as String, HEAD_SIZE, true)
		ear.pivot_offset = EAR_ROOTS[i]
		_ears.append(ear)
	on_head = _group(_head, Vector2.ZERO, HEAD_SIZE)
	_clothes[&"kopf"] = _picture(_head, "", HEAD_SIZE)


func _process(delta: float) -> void:
	if not is_alive:
		return
	_time += delta
	_joy = move_toward(_joy, 0.0, delta * 0.35)
	_stroked = move_toward(_stroked, 0.0, delta * 160.0)
	_eyes_shut = maxf(0.0, _eyes_shut - delta)
	_shaking = maxf(0.0, _shaking - delta)
	_blink -= delta
	if _blink < -0.14:
		_blink = randf_range(2.0, 5.5)
	_set_picture(_eyes, "augen_zu" if _blink < 0.0 or _eyes_shut > 0.0 or _shaking > 0.0 else "augen_offen")
	_set_picture(_mouth, "mund_offen" if _joy > 0.25 else "mund_zu")
	_tail.rotation = sin(_time * lerpf(2.2, 17.0, minf(_joy, 1.0))) * lerpf(0.05, 0.17, minf(_joy, 1.0))
	var tilt := sin(_time * 0.9) * 0.018 + sin(_time * 7.0) * 0.02 * minf(_joy, 1.0) + wind * 0.05
	var breath := sin(_time * 1.9)
	_head.position.y = HEAD_POSITION.y + breath * 3.0
	if _shaking > 0.0:
		var swing := sin(_time * 42.0) * minf(_shaking * 3.0, 1.0)
		tilt = swing * 0.16
		_all.rotation = swing * 0.018
		_all.position.x = swing * 9.0
	else:
		_all.rotation = 0.0
		_all.position.x = 0.0
	_head.rotation = tilt
	for i in 2:
		var side := 1.0 if i == 0 else -1.0
		var flutter := wind * (0.5 + 0.14 * sin(_time * 23.0 + i))
		# Air from the right lifts the left ear outwards and presses the right one to the head.
		var lift := maxf(flutter * side, -0.07 if side * flutter < 0.0 else 0.0) * side
		_ears[i].rotation = side * (0.02 + 0.02 * breath) + side * 0.05 * minf(_joy, 1.0) * absf(sin(_time * 8.0)) + lift - tilt * 0.8
		if _shaking > 0.0:
			_ears[i].rotation = side * 0.55 * absf(sin(_time * 42.0 + i))


## Puts something on, or takes it off if the name is empty.
func wear(slot: StringName, id: String) -> void:
	if _clothes.has(slot):
		_set_picture(_clothes[slot], id)


func wear_all(outfit: Dictionary) -> void:
	for slot: StringName in _clothes:
		wear(slot, str(outfit.get(slot, outfit.get(String(slot), ""))))


## A little jump of the piece that was just put on.
func bounce(slot: StringName) -> void:
	if not _clothes.has(slot):
		return
	var piece := _clothes[slot]
	piece.pivot_offset = piece.size * (Vector2(0.5, 0.5) if piece.get_parent() == _head else Vector2(0.5, 0.75))
	piece.scale = Vector2(1.12, 1.12)
	piece.create_tween().tween_property(piece, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Wags the tail and laughs for a while. 1 is a lot.
func be_happy(amount := 1.0) -> void:
	_joy = maxf(_joy, amount)


## For photos, where nothing moves.
func laugh() -> void:
	_set_picture(_mouth, "mund_offen")


func shut_eyes(seconds: float) -> void:
	_eyes_shut = maxf(_eyes_shut, seconds)


func bark() -> void:
	Sfx.play("wuff", 0.06)
	be_happy(1.0)
	hop()


func hop(height := 55.0) -> void:
	if _jump != null:
		_jump.kill()
	_all.position.y = 0.0
	_jump = create_tween()
	for h: float in [height, height * 0.6]:
		_jump.tween_property(_all, "position:y", -h, 0.15).set_ease(Tween.EASE_OUT)
		_jump.tween_property(_all, "position:y", 0.0, 0.15).set_ease(Tween.EASE_IN)


## Shakes the water out of the fur.
func shake_off(seconds := 1.1) -> void:
	_shaking = seconds
	Sfx.play("beuteln")


func eat() -> void:
	Sfx.play("mampfen")
	shut_eyes(0.9)
	be_happy(1.0)
	var tween := create_tween()
	for i in 3:
		tween.tween_property(_head, "scale", Vector2(1.03, 0.96), 0.12)
		tween.tween_property(_head, "scale", Vector2.ONE, 0.12)


## Tells her that a finger moved over the fur. Returns true when she is so happy that a heart should fly.
func stroke(distance: float) -> bool:
	be_happy(0.7)
	shut_eyes(0.35)
	_stroked += distance
	if _stroked < STROKES_FOR_JOY:
		return false
	_stroked = 0.0
	petted.emit()
	return true


## Is this point (in the 1440x1100 picture) on the dog? A generous box around body, head and tail.
func is_on_dog(at: Vector2) -> bool:
	return Rect2(170, 500, 1030, 530).has_point(at) or Rect2(730, 190, 660, 520).has_point(at) or Rect2(40, 260, 240, 420).has_point(at)


## Connects the picture that says where the fur is wet.
func show_wetness(wetness: Texture2D) -> void:
	for part in _fur:
		var shader_material := ShaderMaterial.new()
		shader_material.shader = FUR_SHADER
		shader_material.set_shader_parameter("wet", wetness)
		var corner := HEAD_POSITION if part.size.x == HEAD_SIZE.x else Vector2.ZERO
		var from := corner / DOG_SIZE
		var part_size := part.size / DOG_SIZE
		shader_material.set_shader_parameter("part", Vector4(from.x, from.y, part_size.x, part_size.y))
		part.material = shader_material


func _group(parent: Control, at: Vector2, group_size: Vector2) -> Control:
	var group := Control.new()
	group.position = at
	group.size = group_size
	group.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(group)
	return group


func _picture(parent: Control, picture: String, picture_size: Vector2, is_fur := false) -> TextureRect:
	var rect := TextureRect.new()
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.size = picture_size
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(rect)
	_set_picture(rect, picture)
	if is_fur:
		_fur.append(rect)
	return rect


func _set_picture(rect: TextureRect, picture: String) -> void:
	if rect.get_meta(&"picture", "") == picture and (rect.texture != null or picture.is_empty()):
		return
	rect.set_meta(&"picture", picture)
	rect.texture = null if picture.is_empty() else Art.texture(picture)


func worn(slot: StringName) -> String:
	return str(_clothes[slot].get_meta(&"picture", "")) if _clothes.has(slot) else ""
