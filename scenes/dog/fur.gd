class_name Fur
extends RefCounted
## What is going on in her fur. The dog is divided into small cells, and every cell knows how wet, foamy, dirty and
## tangled it is (0 to 1). Pictures of any shape work, because the cells are found by looking at the pictures.

enum Part { NONE, TAIL, BODY, HEAD }

const GRID := Vector2i(28, 22)
const CELL := Vector2(1440.0 / 28.0, 1100.0 / 22.0)
## Eyes, nose and mouth stay free of foam and mud.
const FACE := Rect2(935, 320, 250, 270)
## Below this line she stands in the tub.
const TUB_EDGE := 935.0
const DIRTY_CELLS := 26
const BURRS := 7
## Without foam, water takes away only some of the mud.
const MUD_WITHOUT_FOAM := 0.6
const WET_AFTER_TOWEL := 0.4

## Only these cells are real fur. All lists below have the same order.
var cells: Array[Vector2i] = []
var parts: PackedInt32Array = []
## Points away from the dog at the edge, otherwise upwards.
var directions: PackedVector2Array = []
var wet: PackedFloat32Array = []
var foam: PackedFloat32Array = []
var dirt: PackedFloat32Array = []
var tangle: PackedFloat32Array = []
## Cells with leaves or burrs that still hang in the fur.
var burrs: Array[int] = []
var wet_texture: ImageTexture

var _dirt_at_start := 1.0
var _wet_changed := false


func _init(random_seed := 0) -> void:
	_find_cells()
	var count := cells.size()
	wet.resize(count)
	foam.resize(count)
	dirt.resize(count)
	tangle.resize(count)
	_make_dirty(random_seed)
	wet_texture = ImageTexture.create_from_image(_wet_image())


func centre(index: int) -> Vector2:
	return (Vector2(cells[index]) + Vector2(0.5, 0.5)) * CELL


## 0 to 1 over the whole fur.
func share(list: PackedFloat32Array) -> float:
	var sum := 0.0
	for value in list:
		sum += value
	return sum / maxf(list.size(), 1.0)


func dirt_left() -> float:
	return share(dirt) / _dirt_at_start


func is_dirty() -> bool:
	return dirt_left() > 0.001


## Cells inside the circle, with 1 in the middle and 0.35 at the edge.
func near(at: Vector2, radius: float) -> Dictionary[int, float]:
	var found: Dictionary[int, float] = {}
	for i in cells.size():
		var distance := centre(i).distance_to(at)
		if distance < radius:
			found[i] = 1.0 - 0.65 * distance / radius
	return found


## Water makes wet, washes foam away, and takes the mud with the foam.
func shower(at: Vector2, radius: float, power: float) -> void:
	var touched := near(at, radius)
	for i in touched:
		var p := power * touched[i]
		if foam[i] > 0.3:
			dirt[i] = maxf(0.0, dirt[i] - p)
		elif dirt[i] > MUD_WITHOUT_FOAM:
			dirt[i] = maxf(MUD_WITHOUT_FOAM, dirt[i] - p * 0.5)
		foam[i] = maxf(0.0, foam[i] - p)
		if foam[i] == 0.0 and dirt[i] < MUD_WITHOUT_FOAM:
			dirt[i] = 0.0
		wet[i] = minf(1.0, wet[i] + p)
		_wet_changed = true


## Shampoo only foams well on wet fur.
func soap(at: Vector2, radius: float, power: float) -> void:
	var touched := near(at, radius)
	for i in touched:
		var most := 1.0 if wet[i] > 0.3 else 0.35
		foam[i] = maxf(foam[i], minf(most, foam[i] + power * touched[i]))


func rub(at: Vector2, radius: float, power: float) -> void:
	var touched := near(at, radius)
	for i in touched:
		foam[i] = maxf(0.0, foam[i] - power * touched[i])
		if wet[i] > WET_AFTER_TOWEL:
			wet[i] = maxf(WET_AFTER_TOWEL, wet[i] - power * touched[i])
			_wet_changed = true


## Warm air dries, and dry fur gets fluffy.
func blow(at: Vector2, radius: float, power: float) -> void:
	var touched := near(at, radius)
	for i in touched:
		wet[i] = maxf(0.0, wet[i] - power * touched[i])
		_wet_changed = true
		if wet[i] < 0.1:
			tangle[i] = maxf(tangle[i], minf(_fluff(i), tangle[i] + power * touched[i] * 1.5))


## Brush and comb. Returns the leaves and burrs that fall out.
func comb(at: Vector2, radius: float, power: float) -> Array[int]:
	var touched := near(at, radius)
	var fallen: Array[int] = []
	for i in touched:
		tangle[i] = maxf(0.0, tangle[i] - power * touched[i])
		if burrs.has(i) and touched[i] > 0.5:
			burrs.erase(i)
			fallen.append(i)
	return fallen


func fill_wet(value: float, only_down := false) -> void:
	for i in wet.size():
		wet[i] = minf(wet[i], value) if only_down else value
	_wet_changed = true


func fill_fluff() -> void:
	for i in tangle.size():
		tangle[i] = maxf(tangle[i], _fluff(i))


## Uploads the changes. Call at most once per frame.
func update_texture() -> void:
	if _wet_changed:
		_wet_changed = false
		wet_texture.update(_wet_image())


## Not every hair stands up in the same way.
func _fluff(index: int) -> float:
	return 0.75 + 0.25 * float((index * 7919) % 100) / 100.0


func _find_cells() -> void:
	# Four pixels per cell in each direction are enough to see if there is fur.
	var small := GRID * 4
	var head_corner := Vector2i(Gretchen.HEAD_POSITION / Gretchen.DOG_SIZE * Vector2(small))
	var head_small := Vector2i((Gretchen.HEAD_SIZE / Gretchen.DOG_SIZE * Vector2(small)).round())
	var whole := {
		Part.TAIL: Art.pixels(Art.texture("schwanz"), small),
		Part.BODY: Art.pixels(Art.texture("koerper"), small),
	}
	var on_head: Array[Image] = []
	for picture: String in ["kopf", "ohr_links", "ohr_rechts"]:
		on_head.append(Art.pixels(Art.texture(picture), head_small))
	var map: PackedInt32Array = []
	map.resize(small.x * small.y)
	for y in small.y:
		for x in small.x:
			var found := Part.NONE
			for part: Part in whole:
				if (whole[part] as Image).get_pixel(x, y).a > 0.5:
					found = part
			var inside := Vector2i(x, y) - head_corner
			if Rect2i(Vector2i.ZERO, head_small).has_point(inside):
				for picture in on_head:
					if picture.get_pixelv(inside).a > 0.5:
						found = Part.HEAD
			map[y * small.x + x] = found
	var part_of: Dictionary[Vector2i, int] = {}
	for y in GRID.y:
		for x in GRID.x:
			var counts: PackedInt32Array = [0, 0, 0, 0]
			for dy in 4:
				for dx in 4:
					counts[map[(y * 4 + dy) * small.x + x * 4 + dx]] += 1
			if counts[Part.NONE] > 9:
				continue
			var most := Part.BODY
			for part: Part in [Part.TAIL, Part.HEAD]:
				if counts[part] > counts[most]:
					most = part
			part_of[Vector2i(x, y)] = most
	for cell: Vector2i in part_of:
		var at := (Vector2(cell) + Vector2(0.5, 0.5)) * CELL
		if at.y > TUB_EDGE or FACE.has_point(at):
			continue
		cells.append(cell)
		parts.append(part_of[cell])
		var away := Vector2.ZERO
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				if not part_of.has(cell + Vector2i(dx, dy)):
					away += Vector2(dx, dy).normalized()
		directions.append(away.normalized() if away.length() > 0.8 else Vector2.ZERO)


func _make_dirty(random_seed: int) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = random_seed
	var order: Array[int] = []
	for i in cells.size():
		order.append(i)
		tangle[i] = 0.55 + 0.35 * random.randf() if random.randf() < 0.6 else 0.0
	for i in range(order.size() - 1, 0, -1):
		var other := random.randi_range(0, i)
		var kept := order[i]
		order[i] = order[other]
		order[other] = kept
	# Mud mostly comes from below.
	var muddy := 0
	for i in order:
		var at := centre(i)
		if muddy < DIRTY_CELLS and (at.y > 720.0 or random.randf() < 0.22):
			dirt[i] = 1.0
			muddy += 1
	_dirt_at_start = maxf(share(dirt), 0.0001)
	for i in order:
		if burrs.size() == mini(BURRS, order.size()):
			break
		if burrs.all(func(other: int) -> bool: return centre(other).distance_to(centre(i)) > 170.0):
			burrs.append(i)


func _wet_image() -> Image:
	var bytes: PackedByteArray = []
	bytes.resize(GRID.x * GRID.y)
	for i in cells.size():
		bytes[cells[i].y * GRID.x + cells[i].x] = int(wet[i] * 255.0)
	# The face has no cells, so it gets as wet as the rest.
	var usual := int(share(wet) * 255.0)
	for y in GRID.y:
		for x in GRID.x:
			if FACE.has_point((Vector2(x, y) + Vector2(0.5, 0.5)) * CELL):
				bytes[y * GRID.x + x] = usual
	# The cells beside the fur take over the value of a neighbour, otherwise the outline would stay dry.
	var soft := bytes.duplicate()
	for y in GRID.y:
		for x in GRID.x:
			if bytes[y * GRID.x + x] > 0:
				continue
			var most := 0
			for dy in range(maxi(0, y - 1), mini(GRID.y, y + 2)):
				for dx in range(maxi(0, x - 1), mini(GRID.x, x + 2)):
					most = maxi(most, bytes[dy * GRID.x + dx])
			soft[y * GRID.x + x] = most
	return Image.create_from_data(GRID.x, GRID.y, false, Image.FORMAT_R8, soft)
