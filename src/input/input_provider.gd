class_name InputProvider
extends RefCounted
## M0.1 THROWAWAY. The only thing a control variant may change.
## The pipeline calls sample() once per tick and never reads a device itself.


class BikeInput:
	extends RefCounted
	var target_roll := 0.0            # rad, positive = lean right
	var raw_throttle := 0.0           # [0,1]
	var brake_input := Vector2.ZERO   # x = front, y = rear, each [0,1]
	var weight_input := Vector2.ZERO  # x = right, y = forward, each [-1,1]
	var clutch_pop_pressed := false   # true while the clutch is in; the release is the pop
	var dab_pressed := false


## telemetry is the pipeline's publish output from the previous tick (empty on the first).
func sample(_delta: float, _telemetry: Dictionary) -> BikeInput:
	return BikeInput.new()


func reset() -> void:
	pass
