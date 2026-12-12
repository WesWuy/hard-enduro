class_name GyroProvider
extends TouchProvider
## M0.1 THROWAWAY. Tilt steering per 03_CONTROLS.md 4.2-4.3; every other channel is touch.
## The orientation remap is data from M0.2 (src/m0/gyro_remap.json). Without a row for this
## platform there is no steering: 03_CONTROLS.md 4.1 forbids guessing the axis.

var lateral_axis := Vector3.ZERO
var gravity_source: Callable = func() -> Vector3: return Input.get_gravity()
var _neutral := 0.0
var _neutral_sum := 0.0
var _neutral_time := 0.0
var _neutral_samples := 0
var _idle := 0.0
var _filtered := 0.0


func load_remap(table: Dictionary, platform: String) -> bool:
	if not table.has(platform):
		return false
	var a: Array = table[platform]["lateral_axis"]
	lateral_axis = Vector3(a[0], a[1], a[2])
	return true


func available() -> bool:
	return lateral_axis != Vector3.ZERO


func reset() -> void:
	super()
	_recenter()
	_filtered = 0.0


func _recenter() -> void:
	_neutral_sum = 0.0
	_neutral_time = 0.0
	_neutral_samples = 0


func steer(delta: float, telemetry: Dictionary) -> float:
	if not available():
		return 0.0
	var ri: Dictionary = tuning.rider_input
	var g: float = ProjectSettings.get_setting("physics/3d/default_gravity")
	var lateral: float = (gravity_source.call() as Vector3).dot(lateral_axis)
	_idle = 0.0 if controls.touching() else _idle + delta
	if _idle >= ri.recenter_auto_idle_s:
		_idle = 0.0
		_recenter()
	if _neutral_time < ri.recenter_sample_duration_s:
		_neutral_time += delta
		_neutral_sum += lateral
		_neutral_samples += 1
		_neutral = _neutral_sum / _neutral_samples
	var span := maxf(g - absf(_neutral), params.input.gyro_min_span)
	var full := deg_to_rad(ri.tilt_full_scale_deg)
	var raw := asin(clampf((lateral - _neutral) / span, -1.0, 1.0)) / full
	var dz := deg_to_rad(ri.gyro_deadzone_deg) / full
	var out := 0.0 if absf(raw) < dz else signf(raw) * (absf(raw) - dz) / (1.0 - dz)
	var k := lerpf(ri.tilt_filter_speed_low, ri.tilt_filter_speed_high,
			clampf(telemetry.get("speed", 0.0) / ri.tilt_filter_speed_threshold_mps, 0.0, 1.0))
	_filtered = lerpf(_filtered, out, 1.0 - exp(-k * delta))
	return clampf(_filtered, -1.0, 1.0) * deg_to_rad(ri.max_lean_angle_deg)
