class_name BikePhysicsPipeline
extends Node
## M0.1 THROWAWAY. The single _physics_process owner for the bike, shared by all variants.
## Order (05_PHYSICS.md 2.2): inputs, suspension, controller, drivetrain, lateral, apply, publish.
## Not the M1 pipeline: no WheelState class, no slip decay, first gear only.

const FRONT := 0
const REAR := 1
const RPM_PER_RADS := 60.0 / TAU

var body: RigidBody3D
var provider: InputProvider
var tuning: Dictionary
var params: Dictionary
var preset: Dictionary
var telemetry: Dictionary = {}

var _probes: Array[ShapeCast3D] = []
var _compression := [0.0, 0.0]
var _rpm := 0.0
var _clutch_was_in := false
var _pop_left := 0.0
var _lift_left := 0.0
var _dab_left := 0.0
var _dab_was_pressed := false
var _weight := Vector2.ZERO
var _prev_speed := 0.0
var _front_steer := 0.0


## Builds the chassis collider and the two probes on `bike`. Call after it is in the tree.
func setup(bike: RigidBody3D, p_tuning: Dictionary, p_params: Dictionary, preset_name := "assist") -> void:
	body = bike
	tuning = p_tuning
	params = p_params
	preset = tuning.balance_presets[preset_name]
	var chassis: Dictionary = tuning.chassis
	body.mass = chassis.total_mass_kg
	body.inertia = Vector3(chassis.inertia_kgm2[0], chassis.inertia_kgm2[1], chassis.inertia_kgm2[2])
	body.center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	body.center_of_mass = Vector3.ZERO
	body.continuous_cd = true
	body.can_sleep = false
	var box := BoxShape3D.new()
	var size: Array = params.bike.chassis_box_m
	box.size = Vector3(size[0], size[1], size[2])
	var collider := CollisionShape3D.new()
	collider.shape = box
	body.add_child(collider)
	var com_height: float = tuning.balance_derivation.com_height_above_rear_contact_m
	var rear_z: float = tuning.balance_derivation.com_horizontal_offset_from_rear_contact_m
	_add_probe(tuning.suspension.front, params.bike.front_tire_width_m, rear_z - params.bike.wheelbase_m, com_height)
	_add_probe(tuning.suspension.rear, params.bike.rear_tire_width_m, rear_z, com_height)
	reset_state()


## Mount height puts the CoM `com_height` above the ground at static sag.
func _add_probe(susp: Dictionary, width: float, z: float, com_height: float) -> void:
	var shape := CylinderShape3D.new()
	shape.radius = susp.wheel_radius_m
	shape.height = width
	var probe := ShapeCast3D.new()
	probe.shape = shape
	var rest: float = susp.rest_length_m
	probe.position = Vector3(0.0, -com_height + susp.wheel_radius_m + rest * (1.0 - susp.static_sag_fraction), z)
	probe.rotation.z = PI / 2.0                       # cylinder axle across the bike
	probe.target_position = Vector3(-rest, 0.0, 0.0)  # which makes local -X "down"
	probe.collision_mask = 1 | 2
	probe.enabled = false
	body.add_child(probe)
	probe.add_exception(body)
	_probes.append(probe)


func reset_state() -> void:
	# Start at static sag, so the first tick sees no compression rate.
	_compression = [tuning.suspension.front.rest_length_m * tuning.suspension.front.static_sag_fraction,
			tuning.suspension.rear.rest_length_m * tuning.suspension.rear.static_sag_fraction]
	_front_steer = 0.0
	_rpm = tuning.drivetrain.idle_rpm
	_clutch_was_in = false
	_pop_left = 0.0
	_lift_left = 0.0
	_dab_left = 0.0
	_dab_was_pressed = false
	_weight = Vector2.ZERO
	_prev_speed = 0.0
	telemetry = {}
	if provider:
		provider.reset()


func _physics_process(delta: float) -> void:
	if body == null or provider == null:
		return
	var input := provider.sample(delta, telemetry)
	var wheels := [_step_suspension(delta, FRONT), _step_suspension(delta, REAR)]
	var torque := _step_controller(delta, input, wheels)
	_step_drivetrain(delta, input, wheels)
	_step_lateral(input, wheels)
	_apply_forces(wheels, torque)
	_publish(delta, wheels, torque)


func _step_suspension(delta: float, index: int) -> Dictionary:
	var susp: Dictionary = tuning.suspension.front if index == FRONT else tuning.suspension.rear
	var probe := _probes[index]
	probe.force_shapecast_update()
	var w := {"grounded": probe.is_colliding(), "point": Vector3.ZERO, "normal": Vector3.UP,
			"load": 0.0, "surface": "PACKED_DIRT", "long": 0.0, "lat": 0.0, "force": Vector3.ZERO}
	var rest: float = susp.rest_length_m
	var compression := 0.0
	if w.grounded:
		compression = clampf(rest * (1.0 - probe.get_closest_collision_safe_fraction()), 0.0, rest)
		w.point = probe.get_collision_point(0)
		w.normal = probe.get_collision_normal(0).normalized()
		var collider: Object = probe.get_collider(0)
		if collider and collider.has_meta("surface_type"):
			w.surface = collider.get_meta("surface_type")
		var rate: float = (compression - _compression[index]) / delta
		var damping: float = susp.damper_compression_ns_per_m if rate >= 0.0 else susp.damper_rebound_ns_per_m
		var spring: float = susp.preload_force_n + susp.spring_stiffness_n_per_m * compression \
				+ maxf(0.0, compression - susp.bump_stop_threshold * rest) * susp.bump_stop_stiffness_n_per_m
		w.load = clampf(spring + damping * rate, 0.0, susp.max_suspension_force_n)
		var strut: Vector3 = body.global_basis.y
		w.force = w.normal.lerp(strut, params.pipeline.strut_blend).normalized() * w.load
	_compression[index] = compression
	return w


## 05_PHYSICS.md 4.1 and 4.2: roll is measured against the rear contact normal.
func current_roll(ref_up: Vector3) -> float:
	var basis := body.global_basis
	var forward := -basis.z
	var projected := ref_up - forward * ref_up.dot(forward)
	if projected.length_squared() < params.pipeline.degenerate_roll_length_sq:
		return -basis.get_euler(EULER_ORDER_YXZ).z
	return projected.normalized().signed_angle_to(basis.y, forward)


## Balance PD plus gravity feed-forward, yaw coupling, pitch couple, then arbitration.
func _step_controller(delta: float, input: InputProvider.BikeInput, wheels: Array) -> Dictionary:
	var basis := body.global_basis
	var forward := -basis.z
	var ref_up: Vector3 = wheels[REAR].normal if wheels[REAR].grounded else Vector3.UP
	var roll := current_roll(ref_up)
	var grounded: bool = wheels[FRONT].grounded or wheels[REAR].grounded

	var demand_roll: float = preset.lean_sensitivity * (input.target_roll - roll) \
			- preset.stabilization_damping * body.angular_velocity.dot(forward)
	if grounded:
		# Cancel gravity's moment about the contact line, so the setpoint is tracked.
		var patch := Vector3.ZERO
		var count := 0
		for w in wheels:
			if w.grounded:
				patch += w.point
				count += 1
		var lever: Vector3 = body.global_position - patch / count
		demand_roll -= lever.cross(body.get_gravity() * body.mass).dot(forward)

	if input.dab_pressed and not _dab_was_pressed \
			and body.linear_velocity.length() <= tuning.rider_input.dab_max_speed_mps:
		_dab_left = params.pipeline.dab_duration_s
	_dab_was_pressed = input.dab_pressed
	if _dab_left > 0.0:
		_dab_left -= delta
		demand_roll -= signf(roll) * tuning.rider_input.dab_upright_torque
	demand_roll = clampf(demand_roll, -preset.max_roll_torque, preset.max_roll_torque)

	var demand_yaw := 0.0
	_front_steer = 0.0
	if grounded:
		var st: Dictionary = tuning.steering
		var bounds: Array = params.pipeline.steer_speed_scale
		var speed_scale := clampf(body.linear_velocity.dot(forward) / st.min_steer_speed_mps, bounds[0], bounds[1])
		var target_rate: float = -(input.target_roll * sin(deg_to_rad(st.steering_rake_deg))) * speed_scale
		var rate := body.angular_velocity.dot(ref_up)
		# Point the front tyre along the commanded turn; without this the tyres cancel the yaw torque.
		var ground_speed := maxf(body.linear_velocity.dot(forward), st.min_steer_speed_mps)
		var max_steer := deg_to_rad(params.pipeline.max_front_steer_deg)
		_front_steer = clampf(atan(params.bike.wheelbase_m * target_rate / ground_speed), -max_steer, max_steer)
		demand_yaw = (target_rate - rate) * st.yaw_turn_gain - rate * st.yaw_angular_damping
		demand_yaw = clampf(demand_yaw, -tuning.torque_budget.yaw_clamp_nm, tuning.torque_budget.yaw_clamp_nm)

	var previous := _weight
	_weight = _weight.lerp(input.weight_input, 1.0 - exp(-tuning.rider_input.weight_shift_lerp_speed * delta))
	var limit: float = params.pipeline.weight_pump_clamp_nm
	var demand_pitch := clampf((_weight.y - previous.y) / delta * -tuning.rider_input.weight_pitch_impulse_gain,
			-limit, limit)
	if _lift_left > 0.0:
		_lift_left -= delta
		demand_pitch += tuning.drivetrain.clutch_pop_pitch_couple_nm
	else:
		demand_pitch -= tuning.rider_input.pitch_damping * body.angular_velocity.dot(basis.x)
	# Wheelie limiter: past the lift angle of 05_PHYSICS.md 7.2 the couple is replaced by a catch.
	var pitch := asin(clampf(forward.dot(ref_up), -1.0, 1.0))
	var pitch_rate := body.angular_velocity.dot(basis.x)
	var limit_angle := deg_to_rad(params.pipeline.wheelie_limit_deg)
	if pitch + pitch_rate * params.pipeline.wheelie_lookahead_s > limit_angle:
		demand_pitch = -(pitch - limit_angle) * params.pipeline.wheelie_kp_nm_per_rad \
				- pitch_rate * params.pipeline.wheelie_kd_nm_s
	demand_pitch = clampf(demand_pitch, -tuning.torque_budget.pitch_clamp_nm, tuning.torque_budget.pitch_clamp_nm)

	var out := arbitrate(demand_roll, demand_pitch, demand_yaw, preset.max_roll_torque,
			tuning.torque_budget.pitch_clamp_nm, tuning.torque_budget.yaw_clamp_nm)
	out.ref_up = ref_up
	out.angle = roll
	return out


## 05_PHYSICS.md 5.2: roll first, pitch and yaw share what is left.
static func arbitrate(roll: float, pitch: float, yaw: float,
		roll_clamp: float, pitch_clamp: float, yaw_clamp: float) -> Dictionary:
	var others := absf(pitch) / pitch_clamp + absf(yaw) / yaw_clamp
	var share := 1.0
	if others > 0.0 and absf(roll) / roll_clamp + others > 1.0:
		share = maxf(0.0, 1.0 - absf(roll) / roll_clamp) / others
	return {"roll": roll, "pitch": pitch * share, "yaw": yaw * share}


func _contact_axes(normal: Vector3) -> Array:
	var forward := -body.global_basis.z
	forward = (forward - normal * forward.dot(normal)).normalized()
	return [forward, forward.cross(normal)]


## Contact axes of one wheel; the front one is turned by the steering angle.
func _wheel_axes(index: int, normal: Vector3) -> Array:
	var axes := _contact_axes(normal)
	if index == FRONT and _front_steer != 0.0:
		return [axes[0].rotated(normal, _front_steer), axes[1].rotated(normal, _front_steer)]
	return axes


func _point_velocity(point: Vector3) -> Vector3:
	return body.linear_velocity + body.angular_velocity.cross(point - body.global_position)


func _budget(w: Dictionary) -> float:
	var surface: Dictionary = tuning.surfaces[w.surface]
	return w.load * maxf(surface.mu_longitudinal, surface.mu_lateral)


func _step_drivetrain(delta: float, input: InputProvider.BikeInput, wheels: Array) -> void:
	var dt: Dictionary = tuning.drivetrain
	var rear: Dictionary = wheels[REAR]
	var radius: float = tuning.suspension.rear.wheel_radius_m
	var shaped := pow(clampf(input.raw_throttle, 0.0, 1.0), dt.throttle_curve_exponent)
	var reduction: float = dt.primary_reduction * dt.gear_ratios_300cc[0] * dt.final_drive_ratio
	var free_rpm := lerpf(dt.idle_rpm, dt.max_engine_rpm, shaped)
	var follow := 1.0 - exp(-params.pipeline.rev_response_gain / dt.flywheel_inertia_kgm2 * delta)
	var clutch_in := input.clutch_pop_pressed

	if _clutch_was_in and not clutch_in and _rpm >= dt.clutch_pop_min_rpm:
		_pop_left = dt.clutch_pop_duration_s
		_lift_left = dt.pop_lift_duration_s
	_clutch_was_in = clutch_in

	_rpm = lerpf(_rpm, free_rpm, follow)
	if not clutch_in and rear.grounded:
		var ahead: Vector3 = _contact_axes(rear.normal)[0]
		_rpm = maxf(_rpm, body.linear_velocity.dot(ahead) / radius * reduction * RPM_PER_RADS)
	_rpm = clampf(_rpm, dt.idle_rpm, dt.max_engine_rpm)

	var drive := 0.0
	if not clutch_in and _rpm < dt.max_engine_rpm:
		drive = dt.crank_torque_nm * _curve(_rpm) * reduction * dt.drivetrain_efficiency * shaped / radius
	if _pop_left > 0.0:
		_pop_left -= delta
		drive += dt.clutch_pop_impulse_torque_nm / radius

	for index in wheels.size():
		var w: Dictionary = wheels[index]
		if not w.grounded:
			continue
		var forward: Vector3 = _contact_axes(w.normal)[0]
		var speed := _point_velocity(w.point).dot(forward)
		var brake: float
		if index == FRONT:
			brake = input.brake_input.x * dt.front_brake_max_torque_nm / tuning.suspension.front.wheel_radius_m
		else:
			brake = input.brake_input.y * dt.rear_brake_max_torque_nm / radius
		# Brakes and rolling resistance only ever oppose motion.
		var resist: float = brake + tuning.surfaces[w.surface].rolling_resistance_n / wheels.size()
		var request := -clampf(speed * params.pipeline.brake_hold_gain_ns_per_m, -resist, resist)
		if index == REAR:
			request += drive
		var budget := _budget(w)
		w.long = clampf(request, -budget, budget)


func _curve(rpm: float) -> float:
	var points: Array = params.pipeline.torque_curve
	for i in range(1, points.size()):
		if rpm <= points[i][0]:
			return lerpf(points[i - 1][1], points[i][1], inverse_lerp(points[i - 1][0], points[i][0], rpm))
	return points[-1][1]


## Lateral force capped by what longitudinal left of the one budget (05_PHYSICS.md 11.2).
func _step_lateral(input: InputProvider.BikeInput, wheels: Array) -> void:
	for index in wheels.size():
		var w: Dictionary = wheels[index]
		if not w.grounded:
			continue
		var axes := _wheel_axes(index, w.normal)
		var velocity := _point_velocity(w.point)
		var slip := atan2(velocity.dot(axes[1]),
				maxf(absf(velocity.dot(axes[0])), params.pipeline.slip_speed_floor_mps))
		var budget := _budget(w)
		var cap := sqrt(maxf(budget * budget - w.long * w.long, 0.0))
		if index == REAR and input.brake_input.y >= tuning.drivetrain.rear_brake_lock_threshold:
			cap = minf(cap, w.load * tuning.surfaces[w.surface].mu_lateral * tuning.steering.pivot_slide_mu_mult)
		w.lat = clampf(-slip * tuning.steering.lateral_tire_stiffness, -cap, cap)


func _apply_forces(wheels: Array, torque: Dictionary) -> void:
	for index in wheels.size():
		var w: Dictionary = wheels[index]
		if not w.grounded:
			continue
		var axes := _wheel_axes(index, w.normal)
		body.apply_force(w.force + axes[0] * w.long + axes[1] * w.lat, w.point - body.global_position)
	var basis := body.global_basis
	body.apply_torque(-basis.z * torque.roll + basis.x * torque.pitch + torque.ref_up * torque.yaw)
	# Rider weight shift as a pure couple: the rider is already inside total_mass_kg.
	var offset := basis * Vector3(_weight.x * params.bike.weight_range_lateral_m, 0.0,
			-_weight.y * params.bike.weight_range_fore_aft_m)
	var weight: Vector3 = body.get_gravity() * tuning.rider_input.rider_mass_kg
	body.apply_force(weight, offset)
	body.apply_central_force(-weight)


func _publish(delta: float, wheels: Array, torque: Dictionary) -> void:
	var speed := body.linear_velocity.dot(-body.global_basis.z)
	telemetry = {
		"speed": speed, "roll": torque.angle, "engine_rpm": _rpm,
		# Not body.get_gravity(): that reads zero until the first physics step, and 0/0 is NaN.
		"long_accel_g": (speed - _prev_speed) / delta / ProjectSettings.get_setting("physics/3d/default_gravity"),
		"front_grounded": wheels[FRONT].grounded, "rear_grounded": wheels[REAR].grounded,
		"front_load": wheels[FRONT].load, "rear_load": wheels[REAR].load,
		"popping": _lift_left > 0.0,
	}
	_prev_speed = speed
