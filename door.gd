extends Area2D
@export var prompt_node: Label

@export_file("*tscn") var target_Scene: String
@export var target_spawn: String
var player_nearby:=false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and player_nearby and Dialogic.VAR.melissa_done:
		print("E: nearby=", player_nearby, " busy=", GameState.is_busy(), " changing=", SceneManager.changing, " target='", target_Scene, "'")
		get_viewport().set_input_as_handled()
		SceneManager.go_to(target_Scene, target_spawn)
		
func _on_body_entered(body: Node2D) -> void:
	print("entered: ", body.name)
	if body.is_in_group("player") and Dialogic.VAR.melissa_done:
		player_nearby = true
		prompt_node.visible = true
func _on_body_exited(body:Node2D) -> void:
	if body.is_in_group("player") and Dialogic.VAR.melissa_done:
		player_nearby = false
		prompt_node.visible = false
