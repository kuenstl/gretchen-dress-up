class_name FurView
extends RefCounted
## Shows the state of the fur as small pictures on the dog: mud, tufts, leaves, foam.

const MUD_SIZE := 118.0
const TUFT_SIZE := 92.0
const FOAM_SIZE := 118.0
const BURR_SIZE := 92.0
const BURR_PICTURES: PackedStringArray = ["blatt_1", "klette", "blatt_2", "zweigerl"]
const TUFT_PICTURES: PackedStringArray = ["zottel_dunkel", "zottel_silber", "zottel_rot", "zottel_kopf", "zottel_ohr"]
const FRINGES: PackedStringArray = ["franse_links", "franse_rechts", "franse_bart"]
## Where the scissors have to go, on the whole dog.
const FRINGE_CENTRES: PackedVector2Array = [Vector2(976, 376), Vector2(1144, 376), Vector2(1060, 684)]

## Hair that is still too long: number in FRINGES -> picture
var fringes: Dictionary[int, TextureRect] = {}

var _dog: Gretchen
var _fur: Fur
var _mud: Dictionary[int, TextureRect] = {}
var _tufts: Dictionary[int, TextureRect] = {}
var _foam: Dictionary[int, TextureRect] = {}
var _burrs: Dictionary[int, TextureRect] = {}


func _init(dog: Gretchen, fur: Fur) -> void:
	_dog = dog
	_fur = fur
	dog.show_wetness(fur.wet_texture)
	var coat := _coat_colours()
	for i in fur.cells.size():
		var chance := (i * 7919) % 100
		if fur.dirt[i] > 0.0:
			_mud[i] = _add(i, "gatsch_%d" % (1 + i % 3), MUD_SIZE * (0.8 + chance * 0.005), chance * 0.063)
		var at_edge := fur.directions[i] != Vector2.ZERO
		if at_edge or i % 2 == 0:
			var turn := fur.directions[i].angle() + PI / 2.0 if at_edge else -0.7 + chance * 0.007
			_tufts[i] = _add(i, coat[i], TUFT_SIZE * (0.85 + chance * 0.004), turn)
	for i in FRINGES.size():
		var hair := TextureRect.new()
		hair.texture = Art.texture(FRINGES[i])
		hair.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		hair.size = Gretchen.HEAD_SIZE
		hair.pivot_offset = FRINGE_CENTRES[i] - Gretchen.HEAD_POSITION
		hair.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dog.on_head.add_child(hair)
		fringes[i] = hair
	for i in fur.burrs:
		_burrs[i] = _add(i, BURR_PICTURES[_burrs.size() % BURR_PICTURES.size()], BURR_SIZE, i * 1.7)
	# Foam lies on top of everything.
	for i in fur.cells.size():
		_foam[i] = _add(i, "schaum_%d" % (1 + i % 2), FOAM_SIZE * (0.8 + (i * 31 % 50) * 0.01), i * 0.9)
	update(10.0)


## Lets the pictures follow the state of the fur.
func update(delta: float) -> void:
	var speed := delta * 9.0
	for i in _mud:
		_mud[i].modulate.a = move_toward(_mud[i].modulate.a, _fur.dirt[i], speed)
		_mud[i].visible = _mud[i].modulate.a > 0.01
	for i in _tufts:
		# Wet hair lies flat.
		_grow(_tufts[i], _fur.tangle[i] * (1.0 - 0.55 * _fur.wet[i]), speed)
		_tufts[i].modulate = Color.WHITE.lerp(Color(0.68, 0.69, 0.78), _fur.wet[i])
	for i in fringes:
		fringes[i].modulate = Color.WHITE.lerp(Color(0.68, 0.69, 0.78), _fur.share(_fur.wet))
	for i in _foam:
		_grow(_foam[i], _fur.foam[i], speed)


## A leaf or a burr falls to the ground.
func drop_burr(index: int) -> void:
	if _burrs.has(index):
		_fall(_burrs[index], 260.0)
		_burrs.erase(index)


func cut_fringe(index: int) -> void:
	if fringes.has(index):
		_fall(fringes[index], 170.0)
		fringes.erase(index)


func _grow(picture: TextureRect, goal: float, speed: float) -> void:
	var now := move_toward(picture.scale.x, goal, speed)
	picture.visible = now > 0.04
	picture.scale = Vector2(now, now)


func _fall(picture: TextureRect, depth: float) -> void:
	var tween := picture.create_tween().set_parallel()
	tween.tween_property(picture, "position", picture.position + Vector2(randf_range(-90, 90), depth), 0.7).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(picture, "rotation", picture.rotation + randf_range(-2.0, 2.0), 0.7)
	tween.tween_property(picture, "modulate:a", 0.0, 0.25).set_delay(0.45)
	tween.chain().tween_callback(picture.queue_free)


func _add(index: int, picture: String, width: float, turn: float) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = Art.texture(picture)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.size = Vector2(width, width)
	rect.pivot_offset = rect.size / 2.0
	rect.rotation = turn
	var at := _fur.centre(index)
	var parent := _dog.on_body
	if _fur.parts[index] == Fur.Part.TAIL:
		parent = _dog.on_tail
	elif _fur.parts[index] == Fur.Part.HEAD:
		parent = _dog.on_head
		at -= Gretchen.HEAD_POSITION
	rect.position = at - rect.size / 2.0
	parent.add_child(rect)
	return rect


## Tufts have the colour of the fur below them: the picture whose colour comes closest is taken.
func _coat_colours() -> PackedStringArray:
	var head_grid := Vector2i((Gretchen.HEAD_SIZE / Fur.CELL).round())
	var body := Art.pixels(Art.texture("koerper"), Fur.GRID)
	var tail := Art.pixels(Art.texture("schwanz"), Fur.GRID)
	var on_head: Array[Image] = []
	for picture: String in ["ohr_links", "ohr_rechts", "kopf"]:
		on_head.append(Art.pixels(Art.texture(picture), head_grid))
	var tuft_colours: Array[Color] = []
	for tuft in TUFT_PICTURES:
		# Low in the middle there is only fur, no outline.
		tuft_colours.append(Art.pixels(Art.texture(tuft), Vector2i(12, 12)).get_pixel(6, 10))
	var names: PackedStringArray = []
	for i in _fur.cells.size():
		var colour := Color.TRANSPARENT
		# At the edge there is mostly outline, so the colour is taken from a little further inside.
		var inside := _fur.centre(i) - _fur.directions[i] * Fur.CELL
		var cell := Vector2i((inside / Fur.CELL).floor()).clamp(Vector2i.ZERO, Fur.GRID - Vector2i.ONE)
		if _fur.parts[i] == Fur.Part.BODY:
			colour = body.get_pixelv(cell)
		elif _fur.parts[i] == Fur.Part.TAIL:
			colour = tail.get_pixelv(cell)
		else:
			var at := Vector2i(((inside - Gretchen.HEAD_POSITION) / Fur.CELL).floor()).clamp(Vector2i.ZERO, head_grid - Vector2i.ONE)
			for picture in on_head:
				if colour.a < 0.5:
					colour = picture.get_pixelv(at)
		var best := 0
		for k in tuft_colours.size():
			if _difference(colour, tuft_colours[k]) < _difference(colour, tuft_colours[best]):
				best = k
		names.append(TUFT_PICTURES[best])
	return names


func _difference(one: Color, other: Color) -> float:
	return Vector3(one.r, one.g, one.b).distance_squared_to(Vector3(other.r, other.g, other.b))
