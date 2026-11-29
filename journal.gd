extends Control

const STRING_SAG := 56.0
const STRING_COLOR := Color(0.78, 0.1, 0.1)
const PIN_COLOR := Color(0.95, 0.8, 0.45)
const ENTRY_SCENE := preload("res://conclusion_entry.tscn")

const DEDUCTIONS := [
	{
		"id": "intentional_death",
		"a": "gun",
		"b": "mirror",
		"requires": "",
		"title": "An Intentional Death?",
		"text": "The evidence suggests the death may have been intentional. But why? Why did he do this? And his sister didnt mention anything about a gunshot...this raises more questions than anseers",
	},
	{
		"id": "book_origins",
		"a": "book",
		"b": "mirror",
		"requires": "intentional_death",
		"title": "The Book's Origins",
		"text": "The death may be connected to that strange note on his journal, i must investigate the journal more...hmmm according to Ferris's journal Logs it seems they were investigating a mystical notebook that is friend got. coudl that had driven him?.",
	},
]

@onready var annotation: Control = $Annotation
@onready var strings: Control = $Strings
@onready var empty_label: Label = $ConclusionsPanel/Vbox/EmptyLabel
@onready var entries: VBoxContainer = $ConclusionsPanel/Vbox/Scroll/Entries

var cards := {}
var links := {}
var selected: ClueCard = null
var busy := false


func _ready() -> void:
	$Background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strings.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$CluesContainer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	annotation.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$Annotation/MarginContainer.mouse_filter = Control.MOUSE_FILTER_IGNORE

	for card in $CluesContainer.get_children():
		cards[card.clue_id] = card
		card.pressed.connect(_on_card_pressed.bind(card))
	strings.draw.connect(_draw_strings)
	hide()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("journal"):
		return
	if visible:
		_close()
	elif not GameState.is_busy():
		_open()
	get_viewport().set_input_as_handled()


func _open() -> void:
	for id in cards:
		cards[id].visible = GameState.has_clue(id)
	GameState.journal_open = true
	show()
	strings.queue_redraw()


func _close() -> void:
	_deselect()
	GameState.journal_open = false
	hide()


func _on_card_pressed(card: ClueCard) -> void:
	if busy:
		card.button_pressed = false
		return
	if not card.button_pressed:
		selected = null
		return
	if selected == null:
		selected = card
		return
	var first := selected
	_deselect()
	card.button_pressed = false
	_try_connect(first, card)


func _try_connect(first: ClueCard, second: ClueCard) -> void:
	for d in DEDUCTIONS:
		if not _is_pair(first.clue_id, second.clue_id, d.a, d.b):
			continue
		if links.has(d.id):
			return
		if d.requires != "" and not links.has(d.requires):
			_shake(first)
			_shake(second)
			return
		_connect(first, second, d)
		return
	_shake(first)
	_shake(second)


func _connect(first: ClueCard, second: ClueCard, d: Dictionary) -> void:
	busy = true
	var link := {"a": first, "b": second, "progress": 0.0}
	links[d.id] = link
	var tween := create_tween()
	tween.tween_method(
		func(value: float) -> void:
			link.progress = value
			strings.queue_redraw(),
		0.0, 1.0, 0.6
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_callback(
		func() -> void:
			busy = false
			_add_conclusion(d)
	)


func _add_conclusion(d: Dictionary) -> void:
	empty_label.hide()
	var entry := ENTRY_SCENE.instantiate()
	entries.add_child(entry)
	entry.setup(d.title, d.text)
	entry.modulate.a = 0.0
	create_tween().tween_property(entry, "modulate:a", 1.0, 0.6)


func _draw_strings() -> void:
	for id in links:
		var link: Dictionary = links[id]
		var a: Control = link.a
		var b: Control = link.b
		if not a.visible or not b.visible:
			continue
		var from := _center(a)
		var to := _center(b)
		var control := (from + to) / 2.0 + Vector2(0.0, STRING_SAG)
		var reach: float = link.progress
		var points := PackedVector2Array()
		const STEPS := 32
		for i in STEPS + 1:
			var t := reach * i / STEPS
			points.append(from.lerp(control, t).lerp(control.lerp(to, t), t))
		strings.draw_polyline(points, STRING_COLOR, 4.0, true)
		strings.draw_circle(from, 7.0, PIN_COLOR)
		if reach >= 1.0:
			strings.draw_circle(to, 7.0, PIN_COLOR)


func _center(card: Control) -> Vector2:
	var world := card.get_global_transform() * card.pivot_offset
	return strings.get_global_transform().affine_inverse() * world


func _shake(card: Control) -> void:
	var base := card.rotation_degrees
	var tween := create_tween()
	for offset in [6.0, -6.0, 4.0, -4.0, 0.0]:
		tween.tween_property(card, "rotation_degrees", base + offset, 0.05)


func _deselect() -> void:
	if selected != null:
		selected.button_pressed = false
	selected = null


func _is_pair(a: String, b: String, x: String, y: String) -> bool:
	return (a == x and b == y) or (a == y and b == x)
