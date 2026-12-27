extends Node
## Checks the building blocks and plays the whole game with simulated fingers.
## godot --headless --fixed-fps 60 res://tests/run_tests.tscn -- --part=units     (units, bath, order, clothes, album or layout)
## With pictures: godot --fixed-fps 60 res://tests/run_tests.tscn -- --shots=/some/folder

const GAME := preload("res://scenes/main.tscn")
const MIN_TOUCH := 160.0
const STAGE := Rect2(0, 0, 1920, 1200)
const PARTS: PackedStringArray = ["units", "bath", "order", "clothes", "album", "layout"]

var _failures := 0
var _checks := 0
var _shots := ""
var _save_path := ""
var _game: Control


func _ready() -> void:
	var part := ""
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--shots="):
			_shots = argument.trim_prefix("--shots=")
		elif argument.begins_with("--part="):
			part = argument.trim_prefix("--part=")
	RenderingServer.render_loop_enabled = _shots.is_empty()
	_save_path = "user://test_%d.json" % OS.get_process_id()
	SaveGame.path = _save_path
	for name_of_part in PARTS:
		if part in ["", name_of_part]:
			_fresh_start()
			await call("_test_" + name_of_part)
			if _game != null:
				_game.queue_free()
				_game = null
				await _frames(2)
	_fresh_start()
	print("%s: %d checks, %d failed" % [part if not part.is_empty() else "all", _checks, _failures])
	# The audio thread needs a moment to let go of the sounds.
	Voice.stop()
	Sfx.silence()
	for i in 3:
		OS.delay_msec(60)
		await get_tree().process_frame
	get_tree().quit(1 if _failures > 0 else 0)


func _check(condition: bool, what: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		printerr("FAILED: " + what)


func _fresh_start() -> void:
	for ending: String in ["", ".neu"]:
		if FileAccess.file_exists(_save_path + ending):
			DirAccess.remove_absolute(_save_path + ending)
	SaveGame.load_progress()
	SaveGame.waiting_present = ""


# --- Building blocks ---

func _test_units() -> void:
	_test_save()
	_test_wardrobe()
	_test_voice()
	_test_fur()
	_test_texts()


## Only a part of the file fits on it.
class FullTablet extends "res://scripts/autoload/save_game.gd":
	func _write(file_path: String, text: String) -> void:
		super(file_path, text.left(20))


func _test_save() -> void:
	for broken: String in ["", "{kaputt", "[1, 2]", "{\"opened\": 5, \"photos\": 7, \"outfit\": []}",
			"{\"opened\": [1, null, \"a\", \"a\"], \"photos\": [1, {\"kopf\": 3}], \"outfit\": {\"kopf\": [], \"ort\": \"haube\", \"hals\": \"gibt_es_nicht\"}}"]:
		var file := FileAccess.open(_save_path, FileAccess.WRITE)
		file.store_string(broken)
		file.close()
		SaveGame.load_progress()
		_check(not SaveGame.has_opened("krone"), "damaged save file: " + broken)
		_check(Wardrobe.clean_outfit(SaveGame.outfit) == {Wardrobe.PLACE: Wardrobe.HOME_PLACE}, "damaged outfit is empty: " + broken)
		for photo in SaveGame.photos:
			Photo.new(photo, 400.0).free()
	_check(SaveGame.has_opened("a") and SaveGame.photos.size() == 1, "good entries survive")
	_fresh_start()
	SaveGame.open_present("krone")
	SaveGame.set_outfit({&"kopf": "krone", &"ort": "ort_see"})
	SaveGame.add_photo({&"kopf": "haube"})
	SaveGame.add_photo({&"kopf": "krone"})
	SaveGame.load_progress()
	_check(SaveGame.has_opened("krone"), "present is still there after loading")
	_check(Wardrobe.clean_outfit(SaveGame.outfit).get(&"kopf") == "krone", "outfit is still there after loading")
	_check(SaveGame.photos.size() == 2 and SaveGame.photos[0].get("kopf") == "krone", "the newest photo comes first")
	SaveGame.remove_photo(5)
	SaveGame.remove_photo(-1)
	_check(SaveGame.photos.size() == 2, "a photo that does not exist cannot be removed")
	SaveGame.remove_photo(0)
	SaveGame.load_progress()
	_check(SaveGame.photos.size() == 1 and SaveGame.photos[0].get("kopf") == "haube", "only the chosen photo is gone, also after loading")
	var full := FullTablet.new()
	full.path = _save_path
	full.load_progress()
	full.open_present("umhang")
	full.free()
	SaveGame.load_progress()
	_check(SaveGame.has_opened("krone"), "a full tablet does not damage the old progress")
	_check(not FileAccess.file_exists(_save_path + ".neu"), "no half file stays behind")
	for i in SaveGame.MOST_PHOTOS + 5:
		SaveGame.photos.push_front({})
	SaveGame.add_photo({&"kopf": "haube"})
	_check(SaveGame.photos.size() == SaveGame.MOST_PHOTOS, "the album does not grow for ever")
	_fresh_start()


func _test_wardrobe() -> void:
	var all := Wardrobe.load_all()
	_check(all.size() >= 40, "all clothes are found")
	var ids: Array[String] = []
	var presents: Array[int] = []
	for garment in all:
		_check(not ids.has(garment.id), "id is unique: " + garment.id)
		ids.append(garment.id)
		_check(Wardrobe.SLOTS.has(garment.slot), "slot exists: " + garment.id)
		_check(not garment.title.is_empty(), "has a name: " + garment.id)
		_check(ResourceLoader.exists("res://art/%s.png" % garment.id), "has a picture: " + garment.id)
		if garment.present > 0:
			presents.append(garment.present)
	presents.sort()
	_check(presents == Array(range(1, presents.size() + 1), TYPE_INT, "", null), "presents are numbered without gaps")
	for slot in Wardrobe.SLOTS:
		_check(Wardrobe.in_slot(slot).filter(Wardrobe.is_open).size() >= 3, "something to choose from the start: " + slot)
	for i in presents.size():
		var next := Wardrobe.next_present()
		_check(next != null and next.present == i + 1, "present %d comes in order" % (i + 1))
		_check(not Wardrobe.clean_outfit({String(next.slot): next.id}).values().has(next.id), "wrapped clothes cannot be worn")
		SaveGame.open_present(next.id)
	_check(Wardrobe.next_present() == null, "at the end everything is unpacked")
	_fresh_start()


func _test_voice() -> void:
	var german: Dictionary = {"id": "de-x-local", "language": "de_DE"}
	var online: Dictionary = {"id": "de-at-x-network", "language": "de_AT"}
	var austrian: Dictionary = {"id": "at", "language": "de_AT"}
	_check(Voice.pick_german_voice([{"id": "en", "language": "en_US"}]) == "", "English does not read German")
	_check(Voice.pick_german_voice([online, german]) == "de-x-local", "online voices are skipped")
	_check(Voice.pick_german_voice([german, austrian]) == "at", "Austrian voice first")
	Voice.say("Test", "gibt_es_nicht")
	_check(Voice.last_source != Voice.Source.FILE, "missing voice file does not crash")
	Voice.stop()


func _test_fur() -> void:
	for i in 20:
		var fur := Fur.new(i)
		_check(fur.cells.size() > 120, "enough fur: %d cells" % fur.cells.size())
		_check(fur.burrs.size() == Fur.BURRS, "leaves hang in the fur")
		_check(fur.is_dirty(), "she comes home dirty")
		fur.shower(Vector2(700, 700), 3000.0, 5.0)
		_check(fur.is_dirty(), "water alone does not clean")
		fur.soap(Vector2(700, 700), 3000.0, 5.0)
		_check(fur.share(fur.foam) > 0.95, "shampoo foams on wet fur")
		fur.shower(Vector2(700, 700), 3000.0, 5.0)
		_check(not fur.is_dirty() and fur.share(fur.foam) == 0.0, "foam and water take the mud away")
		fur.rub(Vector2(700, 700), 3000.0, 5.0)
		_check(is_equal_approx(fur.share(fur.wet), Fur.WET_AFTER_TOWEL), "a towel does not dry completely")
		fur.tangle.fill(0.0)
		fur.blow(Vector2(700, 700), 3000.0, 5.0)
		_check(fur.share(fur.wet) == 0.0 and fur.share(fur.tangle) > 0.7, "warm air makes the fur fluffy")
		_check(fur.comb(Vector2(700, 700), 3000.0, 5.0).size() > 0 and fur.share(fur.tangle) == 0.0, "the comb makes it smooth")
	var dry := Fur.new(1)
	dry.soap(Vector2(700, 700), 3000.0, 5.0)
	_check(dry.share(dry.foam) < 0.4, "shampoo hardly foams on dry fur")


## The table in README.md is what the voices are made from.
func _test_texts() -> void:
	var readme := FileAccess.get_file_as_string("res://README.md")
	for key: String in Phrases.TEXTS:
		_check(readme.contains("| `%s` | %s |" % [key, Phrases.TEXTS[key]]), "sentence is in README.md: " + key)
	for garment in Wardrobe.load_all():
		_check(readme.contains("| `%s` | %s |" % [garment.id, garment.title]), "name is in README.md: " + garment.id)


# --- Playing ---

func _test_bath() -> void:
	await _start_game()
	await _shot("zimmer")
	await _drag([Vector2(500, 800), Vector2(900, 820), Vector2(500, 830), Vector2(900, 800)])
	await _shot("zimmer_streicheln")
	await _tap(Vector2(1676, 398))
	_check(_name() == &"bad", "the first door leads to the bath")
	var bath := _screen() as Preload.Bath
	_check(bath.step == Preload.Bath.Step.LEAVES, "leaves come first")
	await _seconds(6.0)
	_check(_hand(bath).visible, "the hand helps when nothing happens")
	await _shot("bad_0_hilfe")
	var seen: Array[int] = []
	while bath.step != Preload.Bath.Step.DONE and seen.size() < 12:
		var step := bath.step
		seen.append(step)
		await _do_step(bath, true)
		_check(bath.step != step, "step is done: %s" % Preload.Bath.Step.find_key(step))
	var all_steps: Array[int] = [0, 1, 2, 3, 4, 5, 6, 7, 8]
	_check(seen == all_steps, "every step once and in order: %s" % [seen])
	await _seconds(0.5)
	await _shot("bad_fertig")
	_check(SaveGame.has_opened("krone"), "the present is saved at once")
	await _tap(Vector2(1740, 680))
	_check(_name() == &"packerl", "then comes the present")
	await _shot("packerl_zu")
	await _tap(Vector2(1380, 850))
	await _seconds(1.0)
	await _shot("packerl_offen")
	await _seconds(2.5)
	await _tap(Vector2(1778, 1018))
	_check(_name() == &"kasten", "then she can dress her")
	await _tap(_at_garment("krone"), 0.6)
	_check((_screen() as Preload.Closet).outfit.get(&"kopf") == "krone", "the new piece can be worn")


## Any order of tools, and long wild rubbing, still leads to the end.
func _test_order() -> void:
	for round_ in 6:
		seed(round_ + 100)
		await _start_game()
		_game.call("show_screen", &"bad")
		await _seconds(0.6)
		var bath := _screen() as Preload.Bath
		for i in 14:
			var tool := Preload.Bath.TOOLS[randi() % Preload.Bath.TOOLS.size()]
			await _drag([_at_tool(tool)])
			var path: PackedVector2Array = []
			for k in 9:
				path.append(Vector2(randf_range(420, 1530), randf_range(240, 850)))
			await _drag(path)
			await _seconds(0.3)
		for i in 26:
			if bath.step == Preload.Bath.Step.DONE:
				break
			await _do_step(bath, false)
		_check(bath.step == Preload.Bath.Step.DONE, "round %d ends, last step %s" % [round_, Preload.Bath.Step.find_key(bath.step)])
		_check(not bath.fur.is_dirty() and bath.fur.share(bath.fur.wet) < 0.05 and bath.view.fringes.is_empty(), "she is clean and dry in round %d" % round_)
		_game.queue_free()
		_game = null
		await _frames(2)


func _test_clothes() -> void:
	await _start_game()
	_game.call("show_screen", &"kasten")
	await _seconds(0.6)
	var closet := _screen() as Preload.Closet
	await _shot("kasten_leer")
	for i in Wardrobe.SLOTS.size():
		var slot := Wardrobe.SLOTS[i]
		await _tap(Vector2(1814, 106 + i * 197), 0.2)
		_check(closet.slot == slot, "tab opens: " + slot)
		var tried := 0
		for garment in Wardrobe.in_slot(slot):
			while _at_garment(garment.id) == Vector2.ZERO:
				await _tap(Vector2(1605, 1060), 0.15)
				tried += 1
				if tried > 6:
					break
			await _tap(_at_garment(garment.id), 0.15)
			var is_worn: bool = closet.outfit.get(slot, "") == garment.id
			_check(is_worn == Wardrobe.is_open(garment), "only unpacked clothes can be worn: " + garment.id)
			if is_worn and slot != Wardrobe.PLACE:
				_check(closet.dog.worn(slot) == garment.id, "Gretchen wears it: " + garment.id)
		await _shot("kasten_" + slot)
	await _tap(Vector2(109, 501), 0.2)
	_check(closet.outfit.size() == 1, "everything can be taken off at once")
	await _tap(Vector2(1814, 106), 0.2)
	await _drag([_at_garment("haube"), Vector2(900, 700), Vector2(950, 500)])
	_check(closet.outfit.get(&"kopf") == "haube", "clothes can be pulled onto her")
	await _tap(_at_garment("haube"), 0.2)
	_check(not closet.outfit.has(&"kopf"), "a second tap takes a piece off")
	await _drag([_at_garment("haube"), _at_garment("haube") + Vector2(150, 10), _at_garment("haube") + Vector2(300, 10)])
	_check(closet.outfit.is_empty() or not closet.outfit.has(&"kopf"), "letting go on the shelf changes nothing")


func _test_album() -> void:
	await _start_game()
	await _tap(Vector2(1676, 1022))
	_check(_name() == &"album", "the third door leads to the album")
	await _shot("album_leer")
	for garment in Wardrobe.load_all():
		SaveGame.open_present(garment.id)
	_game.call("show_screen", &"kasten")
	await _seconds(0.6)
	var closet := _screen() as Preload.Closet
	var looks: Array[PackedStringArray] = [
		["haube", "schal", "pullover", "socken", "ort_schnee"], ["strohhut", "sonnenbrille", "perlenkette", "ort_see"],
		["blumenkranz", "dirndl", "halsband", "ort_wiese"], ["steirerhut", "lederhose", "halstuch", "haferlschuhe", "ort_prater"],
		["zipfelhaube", "janker", "kuhglocke", "ort_markt"], ["krone", "herzbrille", "prinzessinnenkleid", "patschen", "ort_zimmer"],
		["bienenkostuem", "sternbrille", "ort_wiese"], ["regenmantel", "gummistiefel", "ort_see"]]
	for look in looks:
		closet.undress()
		for id in look:
			closet.put_on(Wardrobe.find(id))
		await _seconds(0.4)
		await _shot("look_" + look[0])
		await _tap(Vector2(1598, 134), 0.9)
		if look == looks[0]:
			await _shot("foto")
		await _seconds(2.2)
	_check(SaveGame.photos.size() == looks.size(), "every photo is in the album")
	await _tap(Vector2(109, 691))
	_check(_name() == &"album", "the album opens from the wardrobe")
	await _shot("album")
	await _tap(Vector2(1811, 695), 0.3)
	await _shot("album_seite_2")
	await _tap(Vector2(218 + 742, 460))
	_check(_name() == &"kasten", "a photo leads to the wardrobe")
	_check((_screen() as Preload.Closet).outfit.get(&"koerper", "") == "pullover", "she wears the clothes of the photo")
	await _throw_photos_away()


func _throw_photos_away() -> void:
	const BIN := Vector2(1811, 1075)
	const KEEP := Vector2(720, 1040)
	const THROW := Vector2(1200, 1040)
	var many := SaveGame.photos.size()
	await _tap(Vector2(109, 691))
	await _tap(BIN, 0.3)
	await _shot("album_kuebel")
	# Quickly twice on the photo that lies where the answer appears.
	await _tap(THROW, 0.05)
	await _tap(THROW, 1.0)
	_check(_name() == &"album" and SaveGame.photos.size() == many, "a double tap does not throw a photo away")
	await _shot("album_frage")
	await _tap(KEEP)
	_check(SaveGame.photos.size() == many, "she can keep the photo")
	var second := SaveGame.photos[1]
	var third := SaveGame.photos[2]
	await _tap(Vector2(218 + 742, 460), 1.0)
	await _tap(THROW, 0.25)
	await _shot("album_wegwerfen")
	await _seconds(0.8)
	_check(SaveGame.photos.size() == many - 1 and not SaveGame.photos.has(second) and SaveGame.photos[1] == third, "exactly the chosen photo is gone")
	await _tap(BIN, 0.3)
	await _tap(Vector2(460, 460))
	_check(_name() == &"kasten" and SaveGame.photos.size() == many - 1, "without the bin a photo leads to the wardrobe again")
	# Empty the album from the last page on.
	await _tap(Vector2(109, 691))
	await _tap(BIN, 0.3)
	await _tap(Vector2(1811, 695), 0.3)
	for i in many - 1:
		await _tap(Vector2(460, 460), 1.0)
		await _tap(THROW, 1.0)
		_check(SaveGame.photos.size() == many - 2 - i, "photo %d is gone" % i)
	await _shot("album_wieder_leer")
	_check(_name() == &"album" and _screen().banner_text.text == Phrases.text("album_leer"), "the empty album is friendly")
	await _tap(Vector2(109, 311))
	_check(_name() == &"kasten", "the empty album leads to the wardrobe")


## Nothing too small, nothing over the edge, no text that does not fit.
func _test_layout() -> void:
	for state in 2:
		if state == 1:
			for garment in Wardrobe.load_all():
				SaveGame.open_present(garment.id)
			for i in 15:
				SaveGame.add_photo({&"kopf": "haube"})
		for screen: StringName in [&"zimmer", &"bad", &"packerl", &"kasten", &"album"]:
			await _start_game()
			_game.call("show_screen", screen)
			await _seconds(0.7)
			_look_at_layout(screen)
			if screen == &"kasten":
				for slot in Wardrobe.SLOTS:
					_screen().call("_choose_slot", slot)
					await _frames(2)
					_look_at_layout("kasten " + slot)
			if screen == &"album" and state == 1:
				_screen().call("_switch_bin")
				await _frames(2)
				_look_at_layout("album with bin")
				_screen().call("_tap_photo", 0)
				await _frames(2)
				_look_at_layout("album question")
			_game.queue_free()
			_game = null
			await _frames(2)
	# The longest sentence has to fit into the smallest banner.
	await _start_game()
	_game.call("show_screen", &"kasten")
	await _seconds(0.7)
	for screen: StringName in [&"kasten", &"bad"]:
		_game.call("show_screen", screen)
		await _seconds(0.7)
		var label := _screen().banner_text
		for key: String in Phrases.TEXTS:
			if screen == &"bad":
				if not key.begins_with("bad_"):
					continue
				_screen().call("_say", key)
				await _frames(2)
				_check(label.get_line_count() == 1 and label.size.y <= 125.0, "one line above the dots: " + key)
			else:
				_screen().tell(key)
				await _frames(2)
				_check(label.size.y <= 151.0 and label.get_line_count() <= 2, "sentence fits: " + key)
				_check(label.get_theme_font_size("font_size") >= 44, "sentence is large enough: " + key)


func _look_at_layout(where: String) -> void:
	var stage := _screen().stage
	var boxes: Array[Rect2] = []
	for button: BigButton in _all_buttons(stage):
		if not button.is_visible_in_tree() or button.is_queued_for_deletion():
			continue
		var area := Rect2(button.global_position - stage.global_position, button.size)
		_check(minf(area.size.x, area.size.y) >= MIN_TOUCH, "%s: big enough to touch: %s" % [where, area])
		_check(STAGE.encloses(area), "%s: inside the screen: %s" % [where, area])
		for other in boxes:
			_check(not other.grow(-4).intersects(area), "%s: buttons do not overlap: %s and %s" % [where, area, other])
		boxes.append(area)


func _all_buttons(from: Node) -> Array[BigButton]:
	var found: Array[BigButton] = []
	for child in from.get_children():
		if child is BigButton:
			found.append(child)
		found.append_array(_all_buttons(child))
	return found


# --- Fingers ---

## Does what the current step asks for, with the finger where the hand would point.
func _do_step(bath: Preload.Bath, with_shots: bool) -> void:
	var step := bath.step
	var tool := Preload.Bath.STEP_TOOLS[step]
	if step == Preload.Bath.Step.TREAT:
		await _drag([_at_tool(tool), Vector2(900, 700), _on_stage(bath, Gretchen.MOUTH)])
	elif step == Preload.Bath.Step.TRIM:
		await _tap(_at_tool(tool), 0.2)
		if with_shots:
			await _shot("bad_%d_vorher" % step)
		var path: PackedVector2Array = []
		for at in FurView.FRINGE_CENTRES:
			path.append(_on_stage(bath, at))
		await _drag(path)
	else:
		await _tap(_at_tool(tool), 0.2)
		for turn in 12:
			if bath.step != step or bath.get("_is_pausing"):
				break
			var path: PackedVector2Array = []
			if step == Preload.Bath.Step.LEAVES:
				for i in bath.fur.burrs:
					path.append(_on_stage(bath, bath.fur.centre(i)))
			else:
				# Up and down along the dog, never very exactly.
				for k in 13:
					path.append(Vector2(390 + k * 90 + turn * 17 % 40, 330 + turn * 23 % 60 if k % 2 == 0 else 800 - turn * 31 % 70))
			await _drag(path, with_shots and turn == 0, "bad_%d" % step)
	await _seconds(4.2 if step == Preload.Bath.Step.RINSE else 1.5)
	if with_shots and step in [Preload.Bath.Step.DRY, Preload.Bath.Step.RINSE]:
		await _shot("bad_%d_danach" % step)


func _start_game() -> void:
	_game = GAME.instantiate() as Control
	add_child(_game)
	await _seconds(0.5)


func _screen() -> Screen:
	return _game.get("current") as Screen


func _name() -> StringName:
	return _game.get("current_name") as StringName


func _hand(screen: Screen) -> HintHand:
	return screen.get("_hand") as HintHand


func _on_stage(bath: Preload.Bath, on_dog: Vector2) -> Vector2:
	return bath.dog.position + on_dog * bath.dog.scale


func _at_tool(tool: String) -> Vector2:
	return Vector2(60 + Preload.Bath.TOOLS.find(tool) * 228 + 107, 1080)


## Where a piece lies on the shelf, or zero if it is not on this page.
func _at_garment(id: String) -> Vector2:
	for place: BigButton in _screen().get("_places"):
		if (place.get_meta(&"garment") as Garment).id == id:
			return place.position + place.size / 2.0
	return Vector2.ZERO


func _tap(at: Vector2, wait := 0.8) -> void:
	_touch(at, true)
	await _frames(3)
	_touch(at, false)
	await _seconds(wait)


func _drag(path: PackedVector2Array, with_shot := false, shot_name := "") -> void:
	if path.is_empty():
		return
	_touch(path[0], true)
	await _frames(2)
	var last := path[0]
	for i in range(1, path.size()):
		var steps := maxi(1, ceili(last.distance_to(path[i]) / 45.0))
		var from := last
		for k in steps:
			var at := from.lerp(path[i], float(k + 1) / steps)
			var drag := InputEventScreenDrag.new()
			drag.index = 0
			drag.position = _to_window(at)
			drag.relative = _to_window(at) - _to_window(last)
			Input.parse_input_event(drag)
			last = at
			await _frames(1)
		if with_shot and i == floori(path.size() / 2.0):
			await _shot(shot_name)
	_touch(last, false)
	await _frames(3)


func _touch(at: Vector2, is_down: bool) -> void:
	var touch := InputEventScreenTouch.new()
	touch.index = 0
	touch.position = _to_window(at)
	touch.pressed = is_down
	Input.parse_input_event(touch)


func _to_window(at: Vector2) -> Vector2:
	return get_tree().root.get_final_transform() * (at + _screen().stage.global_position)


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


func _seconds(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _shot(file: String) -> void:
	if _shots.is_empty() or DisplayServer.get_name() == "headless":
		return
	# Without a graphics card, drawing is slow. So only the frames before a picture are drawn. This needs --fixed-fps,
	# and has to go if the game ever gets GPU particles.
	RenderingServer.render_loop_enabled = true
	for i in 5:
		await RenderingServer.frame_post_draw
	get_tree().root.get_texture().get_image().save_png("%s/%s.png" % [_shots, file])
	RenderingServer.render_loop_enabled = false


class Preload:
	const Bath := preload("res://scenes/screens/bad.gd")
	const Closet := preload("res://scenes/screens/kasten.gd")
