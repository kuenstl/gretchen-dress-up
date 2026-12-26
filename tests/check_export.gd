extends SceneTree
## Looks into the exported game, because the export can lose data that is fine in the project.
## Started by run_all.sh with the exported pack.

func _initialize() -> void:
	var problems := 0
	var count := 0
	for file in ResourceLoader.list_directory("res://data/clothes/"):
		var garment := load("res://data/clothes/" + file)
		count += 1
		if garment == null or str(garment.get("title")).is_empty() or str(garment.get("slot")).is_empty():
			problems += 1
			printerr("FAILED: data got lost: ", file)
		elif not ResourceLoader.exists("res://art/%s.png" % garment.get("id")):
			problems += 1
			printerr("FAILED: picture is missing in the export: ", garment.get("id"))
	if count < 40:
		problems += 1
		printerr("FAILED: only %d clothes in the export" % count)
	print("export: %d clothes, %d problems" % [count, problems])
	quit(1 if problems > 0 else 0)
