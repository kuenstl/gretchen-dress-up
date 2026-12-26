class_name Garment
extends Resource
## Something Gretchen can wear, or a place she can go to. The picture has the same name as the id.
## Body, neck and paws are drawn on the whole dog (like "koerper"), hats and glasses on her head (like "kopf").

@export var id := ""
@export var title := ""
## kopf, brille, hals, koerper, pfoten or ort
@export var slot: StringName = &""
## Place in the wardrobe.
@export var order := 0
## 0 is there from the start. Otherwise the number of the present it comes in.
@export var present := 0
