class_name TouchProvider
extends InputProvider
## M0.1 THROWAWAY. Turns TouchControls state into BikeInput. `opts` selects the assists.

var controls: Object
var opts: Dictionary
var tuning: Dictionary
var params: Dictionary
var _spool_left := 0.0


func _init(p_controls: Object, p_opts: Dictionary, p_tuning: Dictionary, p_params: Dictionary) -> void:
	controls = p_controls
	opts = p_opts
	tuning = p_tuning
	params = p_params


func reset() -> void:
	_spool_left = 0.0


func steer(_delta: float, _telemetry: Dictionary) -> float:
	var x: float = controls.stick.x
	var dead: float = tuning.rider_input.touch_assist_deadzone
	if absf(x) < dead:
		return 0.0
	return signf(x) * (absf(x) - dead) / (1.0 - dead) * deg_to_rad(tuning.rider_input.max_lean_angle_deg)


func sample(delta: float, telemetry: Dictionary) -> BikeInput:
	var out := BikeInput.new()
	out.target_roll = steer(delta, telemetry)
	out.raw_throttle = controls.throttle
	if opts.merged_brake:
		var pull: float = clampf(controls.stick.y, 0.0, 1.0)
		var bias: float = tuning.drivetrain.front_brake_bias
		out.brake_input = Vector2(bias, 1.0 - bias) * pull / maxf(bias, 1.0 - bias)
	else:
		out.brake_input = Vector2(controls.brake_front, controls.brake_rear)
	out.weight_input = _auto_weight(out, telemetry) if opts.auto_weight else controls.weight
	out.dab_pressed = controls.dab_held or (opts.auto_dab and _auto_dab(out, telemetry))
	if opts.pop_button:
		_apply_pop(out, delta, telemetry)
	else:
		out.clutch_pop_pressed = controls.clutch_held
	return out


func _auto_weight(input: BikeInput, telemetry: Dictionary) -> Vector2:
	var lean: float = input.target_roll / deg_to_rad(tuning.rider_input.max_lean_angle_deg)
	var fore: float = telemetry.get("long_accel_g", 0.0)
	return Vector2(clampf(lean, -1.0, 1.0), clampf(fore, -1.0, 1.0))


func _auto_dab(input: BikeInput, telemetry: Dictionary) -> bool:
	if telemetry.is_empty() or telemetry.speed > tuning.rider_input.dab_max_speed_mps:
		return false
	return absf(input.target_roll - telemetry.roll) > deg_to_rad(params.input.auto_dab_roll_error_deg)


## One tap: hold the clutch, rev into the pop window, let go.
func _apply_pop(out: BikeInput, delta: float, telemetry: Dictionary) -> void:
	if controls.pop_tapped:
		controls.pop_tapped = false
		_spool_left = params.input.pop_spool_timeout_s
	if _spool_left <= 0.0:
		return
	_spool_left -= delta
	if telemetry.get("engine_rpm", 0.0) >= tuning.drivetrain.clutch_pop_min_rpm:
		_spool_left = 0.0
		return
	out.clutch_pop_pressed = true
	out.raw_throttle = 1.0
