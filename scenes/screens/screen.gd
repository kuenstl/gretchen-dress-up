class_name Screen
extends Control
## Base of all screens: background, stage (1920x1200, always in the middle), house button, speaker and a banner.
## Screens only ask for another screen, main.gd switches.

signal navigate(screen: StringName)

const STAGE_SIZE := Vector2(1920, 1200)

var _spoken := ""
var _spoken_file := ""

@onready var stage: Control = %Stage
@onready var background: TextureRect = %Background
@onready var banner: Panel = %Banner
@onready var banner_text: Label = %BannerText


func _ready() -> void:
	%Home.pressed.connect(go.bind(&"zimmer"))
	%Speaker.pressed.connect(read_again)
	_open()


## Subclasses build their screen here.
func _open() -> void:
	pass


func go(screen: StringName) -> void:
	navigate.emit(screen)


## Shows a sentence and reads it aloud.
func tell(key: String) -> void:
	tell_text(Phrases.text(key), key)


func tell_text(text: String, file_name: String) -> void:
	banner_text.text = text
	FitText.apply_box(banner_text, 60, Vector2(banner.size.x - 60.0, 150))
	_spoken = text
	_spoken_file = file_name
	read_again()


func read_again() -> void:
	Voice.say(_spoken, _spoken_file)


func add_picture(picture: String, area: Rect2, parent: Control = stage) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = Art.texture(picture)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.position = area.position
	rect.size = area.size
	parent.add_child(rect)
	return rect


func add_button(picture: String, area: Rect2, pressed: Callable) -> BigButton:
	var button := BigButton.new()
	button.picture = picture
	button.position = area.position
	button.size = area.size
	button.pressed.connect(pressed)
	stage.add_child(button)
	return button


func add_dog(at: Vector2, factor: float) -> Gretchen:
	var dog := Gretchen.new()
	dog.position = at
	dog.scale = Vector2(factor, factor)
	stage.add_child(dog)
	return dog


## A heart flies up from her fur.
func fly_heart(at: Vector2) -> void:
	var heart := add_picture("herz", Rect2(at - Vector2(45, 45), Vector2(90, 90)))
	heart.pivot_offset = heart.size / 2.0
	heart.scale = Vector2(0.3, 0.3)
	heart.z_index = 15
	var tween := heart.create_tween().set_parallel()
	tween.tween_property(heart, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(heart, "position", heart.position + Vector2(randf_range(-70, 70), -230), 1.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(heart, "modulate:a", 0.0, 0.35).set_delay(0.75)
	tween.chain().tween_callback(heart.queue_free)
