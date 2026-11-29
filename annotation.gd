extends Control

enum Tool {LINE, CIRCLE, PENCIL, ERASER}

@export var stroke_width: float= 5.0

var drawing:bool
var current_tool: Tool
var current_element: Array
var data: Dictionary = {'lines': [], 'circles':[], 'pencils': []}

func _ready() -> void:
	pick_tool('LINE')
	
func pick_tool(tool_code: String) -> void:
	current_tool = Tool.get(tool_code, Tool.LINE)

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventMouseButton and event.pressed:
		if get_viewport().gui_get_hovered_control() is BaseButton:
			return
	var p = get_local_mouse_position()
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		drawing = event.is_pressed()
		if drawing:
			match current_tool:
				Tool.LINE:
					current_element = [p,p]
					data.lines.append(current_element)
				Tool.CIRCLE:
					current_element = [p, 0.0]
					data.circles.append(current_element)
				Tool.PENCIL:
					current_element = [p]
					data.pencils.append(current_element)
					queue_redraw()
				Tool.ERASER: erase(p)
	elif event is InputEventMouseMotion:
		if drawing:
			match current_tool:
				Tool.LINE:
					if current_element.is_empty(): return
					current_element[1] = p
					queue_redraw()
				Tool.CIRCLE:
					if current_element.is_empty(): return
					current_element[1] = (p-current_element[0]).length()
					queue_redraw()
				Tool.PENCIL:
					if current_element.is_empty(): return
					if current_element[-1] == p: return
					current_element.append(p)
					queue_redraw()
				Tool.ERASER: erase(p)

func _draw() -> void:
	for line in data.lines:
		draw_line(line[0],line[1], Color.RED, stroke_width)
	for circle in data.circles:
		draw_arc(circle[0], circle[1], 0.0, TAU, 64, Color.RED, stroke_width)
	for stroke in data.pencils:
		if stroke.size() == 1:
			draw_circle(stroke[0], stroke_width / 2.0, Color.RED)
		elif stroke.size() > 1:
			draw_polyline(PackedVector2Array(stroke), Color.RED, stroke_width)

func point_distance_to_segment(p: Vector2, a: Vector2, b: Vector2):
	var ab = b - a; var bp = p - b; var ap = p - a
	
	var dot_ab_bp = ab.x * bp.x + ab.y * bp.y
	var dot_ab_ap = ab.x * ap.x + ab.y * ap.y
	if dot_ab_bp > 0:
		var x = p.y - b.y; var y = p.x - b.x
		return sqrt(x * x + y * y)
	if dot_ab_ap < 0:
		var x = p.y - a.y; var y = p.x - a.x
		return sqrt(x * x + y * y)
	
	var mod = sqrt(ab.x * ab.x + ab.y * ab.y)
	if mod == 0.0:
		return ap.length()
	return absf(ab.x * ap.y - ab.y * ap.x) / mod

func stroke_hit(stroke: Array, mouse_pos: Vector2, size: float) -> bool:
	if stroke.size() == 1:
		return mouse_pos.distance_to(stroke[0]) <= size
	for i in range(stroke.size() - 1):
		if point_distance_to_segment(mouse_pos, stroke[i], stroke[i + 1]) <= size:
			return true
	return false

func erase(mouse_pos: Vector2):
	var eraser_size = 5
	data.lines = data.lines.filter(func (line):
		return point_distance_to_segment(mouse_pos, line[0], line[1]) > eraser_size)
	data.circles = data.circles.filter(func (circle):
		var d = mouse_pos.distance_to(circle[0])
		return absf(d - circle[1]) > eraser_size)
	data.pencils = data.pencils.filter(func (stroke):
		return not stroke_hit(stroke, mouse_pos, eraser_size))
	queue_redraw()
