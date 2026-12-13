extends Control
## M0.2 THROWAWAY. Logs the gravity frame once per second while the tester holds known attitudes.

const COLUMNS := "unix_time,elapsed_s,platform,model,attitude,autorotate,grav_x,grav_y,grav_z," \
		+ "acc_x,acc_y,acc_z,screen_orientation,window_w,window_h"

var csv_path := ""
var _cfg: Dictionary
var _file: FileAccess
var _step := 0
var _autorotate := true
var _elapsed := 0.0
var _since_row := 0.0
var _hold := -1.0
var _text: Label
var _rotate_button: Button


func _ready() -> void:
	var params: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://src/m0/m0_params.json"))
	_cfg = params.m02
	_open_csv()
	_build_ui()


func _open_csv() -> void:
	var dir := "res://out/m0" if OS.has_feature("editor") else "user://out/m0"
	DirAccess.make_dir_recursive_absolute(dir)
	if OS.has_feature("editor"):
		# Without this Godot imports the CSV as translation files.
		FileAccess.open(dir + "/.gdignore", FileAccess.WRITE)
	var stamp := Time.get_datetime_string_from_system().replace(":", "-")
	csv_path = "%s/m02_%s_%s.csv" % [dir, OS.get_name(), stamp]
	_file = FileAccess.open(csv_path, FileAccess.WRITE)
	if _file == null:
		push_error("M0.2: cannot write %s: %s" % [csv_path, error_string(FileAccess.get_open_error())])
		return
	_emit(COLUMNS)


func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var column := VBoxContainer.new()
	column.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(column)
	_text = Label.new()
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text.add_theme_font_size_override("font_size", _cfg.font_size)
	column.add_child(_text)
	var row := HBoxContainer.new()
	column.add_child(row)
	_button(row, "MARK", mark)
	_button(row, "BACK", back)
	_rotate_button = _button(row, "", toggle_autorotate)


func _button(row: HBoxContainer, caption: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", _cfg.font_size)
	button.pressed.connect(action)
	row.add_child(button)
	return button


## Starts tagging the current attitude: settle first, then record.
func mark() -> void:
	if _hold < 0.0 and _step < _cfg.attitudes.size():
		_hold = 0.0
		_since_row = 0.0


func back() -> void:
	_hold = -1.0
	_step = maxi(_step - 1, 0)


func toggle_autorotate() -> void:
	_autorotate = not _autorotate


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo() and (event as InputEventKey).keycode == KEY_SPACE:
		mark()


func _process(delta: float) -> void:
	_elapsed += delta
	_since_row += delta
	var recording: bool = _hold >= _cfg.settle_s
	if _since_row >= 1.0:
		_since_row -= 1.0
		sample(str(_step + 1) if recording else "")
	if _hold >= 0.0:
		_hold += delta
		if _hold >= _cfg.settle_s + _cfg.record_s:
			_hold = -1.0
			_step += 1
	_show()


func sample(attitude: String) -> void:
	var gravity := Input.get_gravity()
	var accel := Input.get_accelerometer()
	var window := DisplayServer.window_get_size()
	_emit(",".join(PackedStringArray([
		"%.3f" % Time.get_unix_time_from_system(), "%.2f" % _elapsed, OS.get_name(),
		OS.get_model_name().replace(",", " "), attitude, "on" if _autorotate else "off",
		"%.4f" % gravity.x, "%.4f" % gravity.y, "%.4f" % gravity.z,
		"%.4f" % accel.x, "%.4f" % accel.y, "%.4f" % accel.z,
		str(DisplayServer.screen_get_orientation()), str(window.x), str(window.y)])))


## To the file and to the device log, so a failed file copy does not lose the session.
func _emit(line: String) -> void:
	print("M02,", line)
	if _file != null:
		_file.store_line(line)
		_file.flush()


func _show() -> void:
	_rotate_button.text = "AUTO-ROTATE: " + ("ON" if _autorotate else "OFF")
	var body: String
	if _step >= _cfg.attitudes.size():
		body = "DONE. Set the other auto-rotate state, restart the app and repeat, or copy the CSV."
	else:
		var state := "Hold the device, then tap MARK."
		if _hold >= _cfg.settle_s:
			state = "RECORDING - do not move."
		elif _hold >= 0.0:
			state = "Settling..."
		body = "Attitude %d of %d\n%s\n%s" % [_step + 1, _cfg.attitudes.size(), _cfg.attitudes[_step], state]
	var g := Input.get_gravity()
	_text.text = "%s\n\ngravity  %.2f  %.2f  %.2f\n%s" % [body, g.x, g.y, g.z, csv_path]
