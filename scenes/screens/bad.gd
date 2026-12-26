extends Screen
## The bath. All tools lie on the shelf and can be used in any order, nothing can go wrong. What would help Gretchen
## next is worked out from the state of her fur, so the game never gets stuck: that tool is yellow and gets a sentence.

enum Step { LEAVES, WET, SOAP, RINSE, TOWEL, DRY, COMB, TRIM, TREAT, DONE }

const TOOLS: PackedStringArray = ["buerste", "brause", "shampoo", "handtuch", "foehn", "kamm", "schere", "leckerli"]
const STEP_TOOLS: PackedStringArray = ["buerste", "brause", "shampoo", "brause", "handtuch", "foehn", "kamm", "schere", "leckerli"]
const STEP_TEXTS: PackedStringArray = ["bad_blaetter", "bad_nass", "bad_shampoo", "bad_abbrausen", "bad_handtuch", "bad_foehn",
	"bad_kamm", "bad_schere", "bad_leckerli", "bad_fertig"]
## In real life a grown-up helps with these.
const ADULT_STEPS: Array[Step] = [Step.DRY, Step.TRIM]
## The part of a picture (320x400) that touches the fur, and where it is seen from the finger.
const TIPS: Dictionary[String, Vector2] = {
	"buerste": Vector2(160, 120), "brause": Vector2(150, 110), "shampoo": Vector2(60, 100), "handtuch": Vector2(160, 200),
	"foehn": Vector2(30, 120), "kamm": Vector2(160, 70), "schere": Vector2(160, 60), "leckerli": Vector2(160, 200),
}
const TIP_OFFSETS: Dictionary[String, Vector2] = {"brause": Vector2(60, -110), "foehn": Vector2(120, -10), "shampoo": Vector2(20, -40)}
const TOOL_SIZE := Vector2(272, 340)

const DOG_AT := Vector2(384, 88)
const DOG_SCALE := 0.8
const SHELF_TOP := 958.0
const CELL_SIZE := Vector2(214, 226)
const REACH := 140.0
const HINT_DELAY := 5.0
const DONE_AT := 0.82
const MOST_DROPS := 46

var step := Step.LEAVES
var tool := ""
var dog: Gretchen
var fur: Fur
var view: FurView

var _cells: Dictionary[String, Panel] = {}
var _held: TextureRect
var _finger := -1
var _finger_at := Vector2.ZERO
var _moved := 0.0
var _last_sound_at := 0.0
var _is_soaped := false
var _is_fed := false
## Between two steps, while the stars fly.
var _is_pausing := false
var _progress := 0.0
var _idle := 0.0
var _since_drop := 0.0
var _chew := 0.0
var _drops := 0
var _pulse: Tween
var _hand: HintHand
var _dots: StepDots
var _badge: BigButton
var _next: BigButton
var _shelf_normal: StyleBox
var _shelf_yellow: StyleBox


func _open() -> void:
	background.texture = Art.texture("ort_bad")
	banner.offset_top = 24
	banner.offset_bottom = 220
	banner_text.size.y = 124
	_dots = StepDots.new()
	banner.add_child(_dots)
	dog = add_dog(DOG_AT, DOG_SCALE)
	fur = Fur.new(randi())
	view = FurView.new(dog, fur)
	add_picture("wanne", Rect2(290, 806, 1340, 353)).stretch_mode = TextureRect.STRETCH_SCALE
	_add_shelf()
	_badge = (load("res://scenes/ui/adult_badge.tscn") as PackedScene).instantiate() as BigButton
	_badge.position = Vector2(1650, 250)
	stage.add_child(_badge)
	_badge.pressed.connect(Voice.say_phrase.bind("mit_erwachsenen"))
	_next = add_button("symbol_weiter", Rect2(1620, 560, 240, 240), _leave)
	_next.hide()
	_held = TextureRect.new()
	_held.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_held.size = TOOL_SIZE
	_held.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_held.z_index = 10
	_held.hide()
	stage.add_child(_held)
	_hand = HintHand.new()
	stage.add_child(_hand)
	_start_step(_wanted_step())


func _add_shelf() -> void:
	_shelf_normal = get_theme_stylebox("normal", "CardButton")
	_shelf_yellow = get_theme_stylebox("normal", "Button")
	var board := ColorRect.new()
	board.color = Color("a4683a")
	board.position = Vector2(-2000, SHELF_TOP - 8)
	board.size = Vector2(5920, 1200)
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(board)
	var edge := ColorRect.new()
	edge.color = Color("4b2a1e")
	edge.position = board.position
	edge.size = Vector2(5920, 9)
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(edge)
	for i in TOOLS.size():
		var cell := Panel.new()
		cell.position = Vector2(60 + i * 228, SHELF_TOP + 9)
		cell.size = CELL_SIZE
		cell.pivot_offset = CELL_SIZE / 2.0
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stage.add_child(cell)
		add_picture(TOOLS[i], Rect2(18, 16, CELL_SIZE.x - 36, CELL_SIZE.y - 46), cell)
		_cells[TOOLS[i]] = cell


func _process(delta: float) -> void:
	if dog == null:
		return
	_chew -= delta
	_since_drop += delta
	var is_blowing := false
	if _finger >= 0 and not tool.is_empty() and _finger_at.y < SHELF_TOP:
		is_blowing = _use_tool(delta)
	var near_head := 1.0 - clampf(_to_dog(_finger_at).distance_to(Vector2(1060, 440)) / 900.0, 0.0, 0.8)
	dog.wind = move_toward(dog.wind, near_head if is_blowing else 0.0, delta * 5.0)
	view.update(delta)
	fur.update_texture()
	if _is_pausing or step == Step.DONE:
		return
	var now := step_progress()
	if now > _progress + 0.004:
		_progress = now
		_dots.set_value(clampf(now / DONE_AT, 0.0, 1.0))
		_idle = 0.0
		_hand.stop()
	if now >= DONE_AT:
		_finish_step()
		return
	_idle += delta
	if _idle > HINT_DELAY and not _hand.visible and _finger < 0:
		_hand.play(hint_points())


# --- What helps next ---

## Follows only from the state of the fur, so every order of tools leads to the end.
func _wanted_step() -> Step:
	if not fur.burrs.is_empty():
		return Step.LEAVES
	if fur.is_dirty():
		if _is_soaped:
			return Step.RINSE
		return Step.WET if fur.share(fur.wet) < DONE_AT else Step.SOAP
	if fur.share(fur.foam) > 0.05:
		return Step.RINSE
	if fur.share(fur.wet) > 0.45:
		return Step.TOWEL
	if fur.share(fur.wet) > 0.03:
		return Step.DRY
	if fur.share(fur.tangle) > 0.06:
		return Step.COMB
	if not view.fringes.is_empty():
		return Step.TRIM
	return Step.DONE if _is_fed else Step.TREAT


## 0 to 1. From DONE_AT on the game does the rest by itself.
func step_progress() -> float:
	match step:
		Step.LEAVES:
			return 1.0 - float(fur.burrs.size()) / Fur.BURRS
		Step.WET:
			return fur.share(fur.wet)
		Step.SOAP:
			return fur.share(fur.foam)
		Step.RINSE:
			return 1.0 - fur.share(fur.foam)
		Step.TOWEL:
			return (1.0 - fur.share(fur.wet)) / (1.0 - Fur.WET_AFTER_TOWEL)
		Step.DRY:
			return 1.0 - fur.share(fur.wet) / Fur.WET_AFTER_TOWEL
		Step.COMB:
			return 1.0 - fur.share(fur.tangle)
		Step.TRIM:
			return 1.0 - float(view.fringes.size()) / FurView.FRINGES.size()
		Step.TREAT:
			return 1.0 if _is_fed else 0.0
	return 0.0


func _start_step(new_step: Step) -> void:
	step = new_step
	_progress = step_progress()
	_idle = 0.0
	_dots.show_step(Step.DONE, step)
	_dots.position = Vector2((banner.size.x - _dots.custom_minimum_size.x) / 2.0, 138)
	_dots.size = _dots.custom_minimum_size
	_badge.visible = ADULT_STEPS.has(step)
	_say(STEP_TEXTS[step])
	_mark_cells()
	if step == Step.DONE:
		_celebrate()


## The dots need the lower half of the banner, so the sentence stays on one line.
func _say(key: String) -> void:
	tell(key)
	FitText.apply(banner_text, 60, banner_text.size.x - 20.0)
	banner_text.size.y = 124


func _finish_step() -> void:
	_is_pausing = true
	_hand.stop()
	_dots.set_value(1.0)
	Sfx.play("fertig")
	Sparkles.burst(stage, dog.position + Vector2(760, 640) * DOG_SCALE)
	dog.be_happy(0.8)
	var pause := 1.1
	match step:
		Step.LEAVES:
			for i: int in fur.burrs.duplicate():
				_drop_burr(i)
			fur.tangle.fill(0.0)
		Step.WET:
			fur.fill_wet(1.0)
		Step.SOAP:
			_is_soaped = true
			for i in fur.foam.size():
				fur.foam[i] = maxf(fur.foam[i], 0.85)
		Step.RINSE:
			fur.foam.fill(0.0)
			fur.dirt.fill(0.0)
			fur.fill_wet(1.0)
			pause = 2.6
			_shake()
		Step.TOWEL:
			fur.fill_wet(Fur.WET_AFTER_TOWEL, true)
		Step.DRY:
			fur.fill_wet(0.0)
			fur.fill_fluff()
		Step.COMB:
			fur.tangle.fill(0.0)
	var tween := create_tween()
	tween.tween_interval(pause)
	tween.tween_callback(func() -> void:
		_is_pausing = false
		_start_step(_wanted_step()))


func _shake() -> void:
	var tween := create_tween()
	tween.tween_interval(0.7)
	tween.tween_callback(func() -> void:
		_say("bad_beuteln")
		dog.shake_off(1.3)
		for i in 26:
			var from := dog.position + fur.centre(randi() % fur.cells.size()) * DOG_SCALE
			_fly("tropfen", from, from + Vector2(randf_range(-420, 420), randf_range(-320, 160)), 46.0, randf_range(0.5, 1.0)))


func _celebrate() -> void:
	dog.bark()
	Sparkles.burst(stage, dog.position + Vector2(760, 640) * DOG_SCALE, 18, 480.0)
	# Given first: the present is hers even if she leaves early.
	SaveGame.waiting_present = ""
	var present := Wardrobe.next_present()
	if present != null:
		SaveGame.open_present(present.id)
		SaveGame.waiting_present = present.id
	_next.show()
	_next.pulse()


func _leave() -> void:
	go(&"kasten" if SaveGame.waiting_present.is_empty() else &"packerl")


## The hand takes the right tool to the dog, or shows where there is still something to do.
func hint_points() -> PackedVector2Array:
	var goal := dog.position + _hint_goal() * DOG_SCALE
	if step == Step.TRIM or step == Step.TREAT or tool != STEP_TOOLS[step]:
		return [_cells[STEP_TOOLS[step]].position + CELL_SIZE / 2.0, goal]
	return [goal, goal + Vector2(130, 24), goal + Vector2(-110, 10), goal + Vector2(100, -20)]


func _hint_goal() -> Vector2:
	var list := fur.wet
	var wants_more := false
	match step:
		Step.LEAVES:
			return fur.centre(fur.burrs[0]) if not fur.burrs.is_empty() else Vector2(600, 720)
		Step.TREAT:
			return Gretchen.MOUTH
		Step.TRIM:
			for i in view.fringes:
				return FurView.FRINGE_CENTRES[i]
		Step.WET:
			wants_more = true
		Step.SOAP:
			list = fur.foam
			wants_more = true
		Step.RINSE:
			list = fur.foam
		Step.COMB:
			list = fur.tangle
	var best := 0
	for i in list.size():
		if (wants_more and list[i] < list[best]) or (not wants_more and list[i] > list[best]):
			best = i
	return fur.centre(best)


# --- Tools ---

func choose_tool(new_tool: String) -> void:
	tool = new_tool
	_held.texture = Art.texture(tool)
	_mark_cells()


## The useful tool is yellow, the chosen one is pressed down.
func _mark_cells() -> void:
	if _pulse != null:
		_pulse.kill()
	var useful := STEP_TOOLS[step] if step != Step.DONE else ""
	for key in _cells:
		var cell := _cells[key]
		cell.scale = Vector2.ONE
		cell.add_theme_stylebox_override("panel", get_theme_stylebox("pressed", "Button") if key == tool else (_shelf_yellow if key == useful else _shelf_normal))
		cell.modulate.a = 1.0
	if not useful.is_empty() and useful != tool:
		_pulse = create_tween().set_loops()
		_pulse.tween_property(_cells[useful], "scale", Vector2(1.07, 1.07), 0.45).set_trans(Tween.TRANS_SINE)
		_pulse.tween_property(_cells[useful], "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_SINE)


## Called every frame while the finger is down. Returns true if warm air blows.
func _use_tool(delta: float) -> bool:
	var at := _to_dog(_finger_at)
	var is_close := dog.is_on_dog(at)
	# Tools that rub only work while the finger moves.
	var rubbed := minf(_moved, 260.0) / 130.0
	_moved = 0.0
	match tool:
		"buerste", "kamm":
			if is_close and rubbed > 0.02:
				for i in fur.comb(at, REACH, rubbed):
					_drop_burr(i)
				_sound("buerste", 0.24)
		"brause":
			if _since_drop > 0.02:
				_since_drop = 0.0
				var head := _finger_at + TIP_OFFSETS["brause"] + Vector2(randf_range(-80, 60), 20)
				_fly("tropfen", head, _finger_at + Vector2(randf_range(-90, 70), randf_range(70, 200)), 42.0, 0.34)
			if is_close:
				fur.shower(at, REACH, delta * 4.5)
		"shampoo":
			if is_close and rubbed > 0.02:
				fur.soap(at, REACH, rubbed)
				_sound("schaum", 0.3)
				if randf() < 0.12:
					_fly("seifenblase", _finger_at, _finger_at + Vector2(randf_range(-160, 160), randf_range(-420, -240)), randf_range(40, 80), 1.7)
		"handtuch":
			if is_close and rubbed > 0.02:
				fur.rub(at, REACH + 20.0, rubbed)
				_sound("rubbeln", 0.26)
		"foehn":
			if _since_drop > 0.07:
				_since_drop = 0.0
				var from := _finger_at + Vector2(90, randf_range(-60, 40))
				_fly("luft", from, from + Vector2(-330, randf_range(-20, 20)), 130.0, 0.35)
			if is_close:
				fur.blow(at, REACH + 20.0, delta * 3.2)
				dog.shut_eyes(0.3)
			return true
		"schere":
			for i: int in view.fringes.keys():
				if at.distance_to(FurView.FRINGE_CENTRES[i]) < 125.0:
					view.cut_fringe(i)
					Sfx.play("schnitt", 0.08)
					dog.be_happy(0.6)
					for k in 5:
						_fly("haarschnipsel", _finger_at, _finger_at + Vector2(randf_range(-150, 150), randf_range(120, 330)), 50.0, 0.8)
			if rubbed > 0.02 and is_close:
				_sound("schnitt", 0.5)
		"leckerli":
			if _chew <= 0.0 and at.distance_to(Gretchen.MOUTH) < 190.0:
				_chew = 1.6
				dog.eat()
				fly_heart(dog.position + Vector2(1060, 300) * DOG_SCALE)
				_held.hide()
				_finger = -1
				if step == Step.TREAT and not _is_pausing:
					_is_fed = true
	return false


func _drop_burr(index: int) -> void:
	fur.burrs.erase(index)
	view.drop_burr(index)
	Sfx.play("plumps", 0.15)


## Short sounds again and again while she rubs.
func _sound(sound: String, pause: float) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now - _last_sound_at > pause:
		_last_sound_at = now
		Sfx.play(sound, 0.1)


## A drop, a bubble or a hair flies by.
func _fly(picture: String, from: Vector2, to: Vector2, width: float, seconds: float) -> void:
	if _drops >= MOST_DROPS:
		return
	_drops += 1
	var rect := add_picture(picture, Rect2(from - Vector2(width, width) / 2.0, Vector2(width, width)))
	rect.z_index = 9
	var tween := rect.create_tween().set_parallel()
	tween.tween_property(rect, "position", to - rect.size / 2.0, seconds)
	tween.tween_property(rect, "modulate:a", 0.0, seconds * 0.35).set_delay(seconds * 0.65)
	tween.chain().tween_callback(func() -> void:
		_drops -= 1
		rect.queue_free())


# --- Fingers ---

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
			_lift()
	elif event is InputEventScreenDrag:
		var drag := make_input_local(event) as InputEventScreenDrag
		if drag.index == _finger:
			_moved += drag.relative.length()
			_finger_at = drag.position - stage.position
			_place_held()
			if tool.is_empty() and dog.is_on_dog(_to_dog(_finger_at)):
				_stroke(drag.relative.length())


func _touch_down(finger: int, at: Vector2) -> void:
	_hand.stop()
	# Wrong attempts are no progress, so the hand comes back soon.
	_idle = minf(_idle, HINT_DELAY - 2.5)
	for key in _cells:
		if Rect2(_cells[key].position, CELL_SIZE).grow(7).has_point(at):
			Sfx.play("knopf")
			choose_tool(key)
			_grab(finger, at)
			return
	# The buttons at the top and the badge have their own touches.
	if at.y < 222.0 or (_badge.visible and _badge.get_rect().has_point(at)) or (_next.visible and _next.get_rect().has_point(at)):
		return
	_grab(finger, at)


func _grab(finger: int, at: Vector2) -> void:
	_finger = finger
	_finger_at = at
	_moved = 0.0
	if tool.is_empty():
		return
	_cells[tool].get_child(0).set("modulate", Color(1, 1, 1, 0.3))
	_held.show()
	_place_held()


func _lift() -> void:
	_finger = -1
	_held.hide()
	Sfx.run("")
	for key in _cells:
		_cells[key].get_child(0).set("modulate", Color.WHITE)
	# She may have done something else than suggested.
	if not _is_pausing and step != Step.DONE and step_progress() < DONE_AT:
		var wanted := _wanted_step()
		if wanted != step:
			_start_step(wanted)


func _place_held() -> void:
	if tool.is_empty():
		return
	_held.position = _finger_at + (TIP_OFFSETS.get(tool, Vector2(0, -30)) as Vector2) - TIPS[tool] * TOOL_SIZE.x / 320.0
	# The sentence at the top stays readable.
	_held.position.y = maxf(_held.position.y, 214.0)
	var is_in_use := _finger >= 0 and _finger_at.y < SHELF_TOP
	Sfx.run(tool if is_in_use and tool in ["brause", "foehn"] else "")


## Without a tool her hand strokes the dog, and can also pick out the leaves.
func _stroke(distance: float) -> void:
	for i in fur.near(_to_dog(_finger_at), 70.0):
		if fur.burrs.has(i):
			_drop_burr(i)
	if dog.stroke(distance):
		fly_heart(_finger_at)


func _to_dog(at: Vector2) -> Vector2:
	return (at - dog.position) / dog.scale


func _notification(what: int) -> void:
	# Fingers that were down when the app lost focus never report "up".
	if (what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED) and _finger >= 0:
		_lift()
