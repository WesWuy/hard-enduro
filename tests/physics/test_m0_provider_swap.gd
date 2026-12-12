extends GutTest
## M0.1 spike proof, not an AT-* gate: a control variant is only an InputProvider.

const Gym := preload("res://src/m0/m0_gym.tscn")
const Variants := preload("res://src/m0/variants.gd")
const TICKS := 150
const LEAN := 0.5
const THROTTLE := 0.5


class FixedProvider:
	extends InputProvider
	var roll := 0.0
	var throttle := 0.0

	func sample(_delta: float, _telemetry: Dictionary) -> BikeInput:
		var out := BikeInput.new()
		out.target_roll = roll
		out.raw_throttle = throttle
		return out


## Wraps a provider and notes where the bike is on an exact tick, independent of frame timing.
class Recorder:
	extends InputProvider
	var inner: InputProvider
	var bike: RigidBody3D
	var ticks := 0
	var at := Vector3.INF

	func sample(delta: float, telemetry: Dictionary) -> BikeInput:
		ticks += 1
		if ticks == TICKS:
			at = bike.global_position
		return inner.sample(delta, telemetry)


## Rides a fresh gym with the given provider factory and returns where it got to.
func _ride(make_provider: Callable) -> Vector3:
	var gym: Node3D = Gym.instantiate()
	add_child(gym)
	gym.respawn()  # releases the controls, so the factory sets them afterwards
	var recorder := Recorder.new()
	recorder.bike = gym.bike
	recorder.inner = make_provider.call(gym)
	gym.pipeline.provider = recorder
	await wait_physics_frames(TICKS + 5)
	gym.free()
	return recorder.at


func test_two_providers_with_identical_inputs_give_identical_physics() -> void:
	var tuning: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://config/tuning.json"))
	var through_touch := await _ride(func(gym: Node3D) -> InputProvider:
		gym.controls.stick = Vector2(LEAN, 0.0)
		gym.controls.throttle = THROTTLE
		return Variants.make("B", gym.controls, gym.tuning, gym.params))
	var fixed := await _ride(func(gym: Node3D) -> InputProvider:
		var reference := Variants.make("B", gym.controls, gym.tuning, gym.params)
		gym.controls.stick = Vector2(LEAN, 0.0)
		var provider := FixedProvider.new()
		provider.roll = reference.steer(0.0, {})
		provider.throttle = THROTTLE
		gym.controls.stick = Vector2.ZERO
		return provider)
	assert_lt(through_touch.z, -0.5, "the bike actually rode")
	assert_almost_eq(through_touch.distance_to(fixed), 0.0,
			tuning.quality_gates.golden_replay_position_tolerance_m)


func test_every_variant_swaps_in_without_touching_the_pipeline() -> void:
	var gym: Node3D = Gym.instantiate()
	add_child_autofree(gym)
	var pipeline: BikePhysicsPipeline = gym.pipeline
	for id in Variants.ORDER:
		gym.set_variant(id)
		await wait_physics_frames(5)
		assert_same(gym.pipeline, pipeline, id)
		assert_eq(pipeline.provider is GyroProvider, Variants.LIST[id].gyro, id)
		assert_has(pipeline.telemetry, "roll", id)


func test_gyro_steers_only_with_a_measured_remap() -> void:
	var gym: Node3D = Gym.instantiate()
	add_child_autofree(gym)
	var gyro: GyroProvider = Variants.make("D1", gym.controls, gym.tuning, gym.params)
	var down := [Vector3(0.0, -9.8, 0.0)]
	gyro.gravity_source = func() -> Vector3: return down[0]
	assert_eq(gyro.steer(0.1, {}), 0.0, "no table, no steering")
	assert_true(gyro.load_remap({"Test": {"lateral_axis": [1, 0, 0]}}, "Test"))
	gyro.reset()
	for i in 10:
		gyro.steer(0.1, {})
	var full: float = deg_to_rad(gym.tuning.rider_input.tilt_full_scale_deg)
	down[0] = Vector3(sin(full), -cos(full), 0.0) * 9.8
	var out := 0.0
	for i in 60:
		out = gyro.steer(0.1, {})
	assert_almost_eq(rad_to_deg(out), gym.tuning.rider_input.max_lean_angle_deg, 0.1)


func test_touch_zones_write_analog_properties() -> void:
	var gym: Node3D = Gym.instantiate()
	add_child_autofree(gym)
	gym.set_variant("C")
	var controls: Control = gym.controls
	var press := InputEventScreenTouch.new()
	press.index = 3
	press.pressed = true
	press.position = controls.rect_of("throttle").get_center()
	controls._input(press)
	assert_almost_eq(controls.throttle, 0.5, 0.01)
	press.pressed = false
	controls._input(press)
	assert_eq(controls.throttle, 0.0)


func test_arbitration_keeps_roll() -> void:
	var out := BikePhysicsPipeline.arbitrate(1050.0, 2200.0, 300.0, 1400.0, 2200.0, 300.0)
	assert_eq(out.roll, 1050.0)
	assert_almost_eq(out.pitch / 2200.0 + out.yaw / 300.0, 0.25, 0.001)


## Regression: a body has no gravity reading until its first physics step.
func test_first_tick_before_the_physics_step_stays_finite() -> void:
	var gym: Node3D = Gym.instantiate()
	add_child_autofree(gym)
	gym.set_variant("D2")
	gym.pipeline._physics_process(1.0 / Engine.physics_ticks_per_second)
	assert_true(is_finite(gym.pipeline.telemetry.long_accel_g))
