extends Node
var changing := false

func go_to(scene_path: String, spawn_name: String) -> void:
	if changing:
		return
	changing = true

	var error := get_tree().change_scene_to_file(scene_path)
	print("change result: ", error)
	if error != OK:
		push_error("Couldn't load scene: " + scene_path)
		changing = false
		return

	await get_tree().scene_changed	
	var scene:= get_tree().current_scene
	var player :=get_tree().get_first_node_in_group("player") as Node2D
	var spawn:= scene.get_node_or_null(spawn_name) as Node2D
	print("player=", player, " spawn=", spawn, " scene=", scene.name)
	if player and spawn:
		player.global_position = spawn.global_position
	else:
		push_error("missing player/spawnpoint")
		
	changing = false
