extends Node
var journal_open := false
var melissa_started := false
func _ready() -> void:
	Dialogic.timeline_ended.connect(_on_timeline_ended)


func _on_timeline_ended() -> void:
	if Dialogic.VAR.melissa_done:
		var alissa = get_tree().get_first_node_in_group("alissa")
		if alissa:
			alissa.visible = false
		return
	if melissa_started:
		return
	if Dialogic.VAR.clue_book and Dialogic.VAR.clue_mirror:
		melissa_started = true
		print("Starting Melissa 1!")
		Dialogic.start("Melissa_1")
		var alissa = get_tree().get_first_node_in_group("alissa")
		if alissa:
			alissa.visible=true
			
func has_clue(id: String) -> bool:
	return Dialogic.VAR.get_variable("clue_" + id) == true

func is_busy() -> bool:
	return Dialogic.current_timeline != null
