class_name FitText
extends RefCounted
## Makes the letters of a one-line label smaller until a long name like "Grießnockerlsuppe" fits.

const SMALLEST := 28


static func apply(label: Label, font_size: int, max_width: float) -> void:
	var font := label.get_theme_font("font")
	var fitting := font_size
	while fitting > SMALLEST and font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fitting).x > max_width:
		fitting -= 1
	label.add_theme_font_size_override("font_size", fitting)


## The same for a sentence that may use several lines. The letters of the font leave a lot of air between the lines.
static func apply_box(label: Label, font_size: int, box: Vector2) -> void:
	var font := label.get_theme_font("font")
	var fitting := font_size
	while fitting > SMALLEST and lines_height(font, label.text, fitting, box.x) > box.y:
		fitting -= 1
	label.add_theme_font_size_override("font_size", fitting)
	label.add_theme_constant_override("line_spacing", _spacing(fitting))
	label.size = box


static func lines_height(font: Font, text: String, font_size: int, width: float) -> float:
	var line := font.get_height(font_size)
	var lines := roundf(font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, width, font_size).y / line)
	return lines * line + (lines - 1.0) * _spacing(font_size)


static func _spacing(font_size: int) -> int:
	return roundi(font_size * -0.4)
