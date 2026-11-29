extends Control

enum Tool {LINE}

@export var stroke_width: float= 5.0

var drawing:bool
var current_tool: Tool
var current_element: Array
var data: Dictionary = {'lines': []}

func _ready() -> void:
	pick_tool('LINE')
	
func pick_tool(tool_code:String):
	current_tool = Tool.get(tool_code)
	
func _input(event: InputEvent) -> void:
	var p = get_global_mouse_position()
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		drawing = event.is_pressed()
		if drawing:
			match current_tool:
				Tool.LINE:
					current_element = [p,p]
					data.lines.append(current_element)
	elif event is InputEventMouseMotion:
		if drawing:
			match current_tool:
				Tool.LINE:
					if current_element.is_empty(): return
					current_element[1] = p
					queue_redraw()
func _draw() -> void:
	for line in data.lines:
		draw_line(line[0],line[1], Color.RED, stroke_width)
