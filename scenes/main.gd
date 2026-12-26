extends Control
## Shows one screen at a time and fades between them.

const SCREENS: Dictionary[StringName, PackedScene] = {
	&"zimmer": preload("res://scenes/screens/zimmer.tscn"),
	&"bad": preload("res://scenes/screens/bad.tscn"),
	&"packerl": preload("res://scenes/screens/packerl.tscn"),
	&"kasten": preload("res://scenes/screens/kasten.tscn"),
	&"album": preload("res://scenes/screens/album.tscn"),
}

var current_name: StringName = &""
var current: Screen

var _switching := false

@onready var _holder: Control = %Holder
@onready var _curtain: ColorRect = %Curtain


func _ready() -> void:
	show_screen(&"zimmer")


func show_screen(screen: StringName) -> void:
	if _switching or not SCREENS.has(screen):
		return
	_switching = true
	Voice.stop()
	Sfx.run("")
	_curtain.mouse_filter = Control.MOUSE_FILTER_STOP
	if current != null:
		var close := create_tween()
		close.tween_property(_curtain, "modulate:a", 1.0, 0.18)
		await close.finished
		current.queue_free()
	current = SCREENS[screen].instantiate() as Screen
	current.navigate.connect(show_screen)
	current_name = screen
	_holder.add_child(current)
	_switching = false
	_curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	create_tween().tween_property(_curtain, "modulate:a", 0.0, 0.22)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_go_back()


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_go_back()


## The back button of the tablet never closes the game by accident.
func _go_back() -> void:
	if current_name != &"zimmer":
		show_screen(&"zimmer")
