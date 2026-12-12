extends Control
## M0.1 THROWAWAY. Multi-touch zones. Analog values are properties; nothing goes through Input actions.

signal tapped(zone: String)

var stick := Vector2.ZERO    # x right, y down (pull back = brake)
var throttle := 0.0
var brake_front := 0.0
var brake_rear := 0.0
var weight := Vector2.ZERO   # x right, y forward
var clutch_held := false
var dab_held := false
var pop_tapped := false

var zones: Dictionary = {}    # name -> normalised [x0, y0, x1, y1]
var captions: Dictionary = {}
var look: Dictionary = {}     # m0_params.json "visual"
var _owners: Dictionary = {}  # finger index -> zone name


func set_zones(new_zones: Dictionary) -> void:
	release_all()
	zones = new_zones
	queue_redraw()


func release_all() -> void:
	for zone in _owners.values():
		_release(zone)
	_owners.clear()
	pop_tapped = false


func touching() -> bool:
	return not _owners.is_empty()


func rect_of(zone: String) -> Rect2:
	var r: Array = zones[zone]
	var area := get_viewport_rect().size
	return Rect2(Vector2(r[0], r[1]) * area, Vector2(r[2] - r[0], r[-1] - r[1]) * area)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_press(event.index, event.position)
		elif _owners.has(event.index):
			_release(_owners[event.index])
			_owners.erase(event.index)
	elif event is InputEventScreenDrag and _owners.has(event.index):
		_move(_owners[event.index], event.position)


func _press(index: int, at: Vector2) -> void:
	for zone in zones:
		if not _owners.values().has(zone) and rect_of(zone).has_point(at):
			_owners[index] = zone
			match zone:
				"pop": pop_tapped = true
				"clutch": clutch_held = true
				"dab": dab_held = true
				_: _move(zone, at)
			tapped.emit(zone)
			return


func _move(zone: String, at: Vector2) -> void:
	var rect := rect_of(zone)
	var offset := ((at - rect.get_center()) / (rect.size / 2.0)).clamp(-Vector2.ONE, Vector2.ONE)
	var rise := clampf((rect.end.y - at.y) / rect.size.y, 0.0, 1.0)
	match zone:
		"stick": stick = offset
		"weight": weight = Vector2(offset.x, -offset.y)
		"throttle": throttle = rise
		"brake_front": brake_front = rise
		"brake_rear": brake_rear = rise


func _release(zone: String) -> void:
	match zone:
		"stick": stick = Vector2.ZERO
		"weight": weight = Vector2.ZERO
		"throttle": throttle = 0.0
		"brake_front": brake_front = 0.0
		"brake_rear": brake_rear = 0.0
		"clutch": clutch_held = false
		"dab": dab_held = false


func _draw() -> void:
	var font := get_theme_default_font()
	var fill := Color(Color.WHITE, look.fill_alpha)
	var line := Color(Color.WHITE, look.line_alpha)
	var levels := {"throttle": throttle, "brake_front": brake_front, "brake_rear": brake_rear}
	for zone in zones:
		var rect := rect_of(zone)
		draw_rect(rect, fill)
		draw_rect(rect, line, false, 2.0)
		draw_string(font, rect.position + Vector2(look.caption_at[0], look.caption_at[1]), captions.get(zone, zone.to_upper()),
				HORIZONTAL_ALIGNMENT_LEFT, -1, look.caption_size)
		if levels.has(zone):
			var h: float = rect.size.y * levels[zone]
			draw_rect(Rect2(rect.position.x, rect.end.y - h, rect.size.x, h), fill)
		if zone == "stick":
			draw_circle(rect.get_center() + stick * rect.size / 2.0, look.knob_radius, line)
		elif zone == "weight":
			draw_circle(rect.get_center() + Vector2(weight.x, -weight.y) * rect.size / 2.0, look.knob_radius, line)
