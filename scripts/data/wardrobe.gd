class_name Wardrobe
extends RefCounted
## Finds everything in data/clothes/ on its own.

const FOLDER := "res://data/clothes/"
const PLACE := &"ort"
const SLOTS: Array[StringName] = [&"kopf", &"brille", &"hals", &"koerper", &"pfoten", PLACE]
const HOME_PLACE := "ort_zimmer"

static var _all: Array[Garment] = []


static func load_all() -> Array[Garment]:
	if _all.is_empty():
		for file in ResourceLoader.list_directory(FOLDER):
			if file.ends_with(".tres"):
				var garment := ResourceLoader.load(FOLDER + file) as Garment
				if garment != null:
					_all.append(garment)
		_all.sort_custom(func(a: Garment, b: Garment) -> bool: return a.order < b.order)
	return _all


static func in_slot(slot: StringName) -> Array[Garment]:
	return load_all().filter(func(garment: Garment) -> bool: return garment.slot == slot)


static func find(id: String) -> Garment:
	for garment in load_all():
		if garment.id == id:
			return garment
	return null


static func is_open(garment: Garment) -> bool:
	return garment.present == 0 or SaveGame.has_opened(garment.id)


## The piece in the next present, or null if everything is unpacked.
static func next_present() -> Garment:
	var next: Garment = null
	for garment in load_all():
		if not is_open(garment) and (next == null or garment.present < next.present):
			next = garment
	return next


## Keeps only what exists, is unpacked and is in the right slot. Old or damaged save files stay harmless.
static func clean_outfit(outfit: Dictionary) -> Dictionary[StringName, String]:
	var clean: Dictionary[StringName, String] = {}
	for slot in SLOTS:
		var id: Variant = outfit.get(String(slot), "")
		var garment := find(id as String) if id is String else null
		if garment != null and garment.slot == slot and is_open(garment):
			clean[slot] = garment.id
	if not clean.has(PLACE):
		clean[PLACE] = HOME_PLACE
	return clean
