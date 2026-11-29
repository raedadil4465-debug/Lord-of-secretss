extends Control

@onready var message: Label = $ConclusionLabel
@onready var cards:= {
	"gun": $CluesContainer/Clue_Gun,
	"blood": $CluesContainer/Clue_Blood,
	"diary": $CluesContainer/Clue_Diary
}

var selected:= ""
var wound_solved :=false
var truth_solved :=false


func _on_card_pressed(id:String) -> void:
	if selected == "0":
		selected
	
	
	
func _ready() -> void:
	for id in cards:
		cards[id].pressed.connect(_on_card_pressed.bind(id))
	hide()
	
