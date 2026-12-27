extends Node
## Remembers opened presents, the current outfit and the photos in user://. A missing or damaged file means a fresh start.

const VERSION := 1
## The oldest photo makes room for a new one.
const MOST_PHOTOS := 120

var path := "user://gretchen.json"
## What she wears now. The keys are the slots of the wardrobe.
var outfit: Dictionary = {}
## Every photo is an outfit. The newest comes first.
var photos: Array[Dictionary] = []
## The present from the last bath. It is already saved, she only has to unpack it.
var waiting_present := ""
## The wardrobe opens at this piece, because she has just unpacked it.
var newest := ""

var _opened: Array[String] = []


func _ready() -> void:
	load_progress()


func has_opened(id: String) -> bool:
	return _opened.has(id)


func open_present(id: String) -> void:
	if not has_opened(id):
		_opened.append(id)
		_save()


func set_outfit(new_outfit: Dictionary) -> void:
	outfit = new_outfit.duplicate()
	_save()


func add_photo(photo: Dictionary) -> void:
	photos.push_front(photo.duplicate())
	if photos.size() > MOST_PHOTOS:
		photos.resize(MOST_PHOTOS)
	_save()


func remove_photo(index: int) -> void:
	if index >= 0 and index < photos.size():
		photos.remove_at(index)
		_save()


func load_progress() -> void:
	_opened.clear()
	photos.clear()
	outfit = {}
	if not FileAccess.file_exists(path):
		return
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary:
		push_warning("Spielstand nicht lesbar, es geht von vorne los.")
		return
	var saved := json.data as Dictionary
	var opened: Variant = saved.get("opened", [])
	if opened is Array:
		for entry: Variant in opened:
			if entry is String and not _opened.has(entry):
				_opened.append(entry)
	var pictures: Variant = saved.get("photos", [])
	if pictures is Array:
		for entry: Variant in pictures:
			if entry is Dictionary and photos.size() < MOST_PHOTOS:
				photos.append(entry)
	var worn: Variant = saved.get("outfit", {})
	if worn is Dictionary:
		outfit = worn


func _save() -> void:
	# Write to a second file first, so that a crash never damages the old progress.
	var temporary := path + ".neu"
	var text := JSON.stringify({"version": VERSION, "opened": _opened, "outfit": outfit, "photos": photos}, "\t")
	_write(temporary, text)
	# On a full tablet the file stays empty or ends too early. Then the old progress has to stay.
	if FileAccess.get_file_as_string(temporary) != text or DirAccess.rename_absolute(temporary, path) != OK:
		push_warning("Spielstand konnte nicht gespeichert werden.")
		DirAccess.remove_absolute(temporary)


## The tests replace this to play a full tablet.
func _write(file_path: String, text: String) -> void:
	var file := FileAccess.open(file_path, FileAccess.WRITE)
	if file != null:
		file.store_string(text)
		file.close()
