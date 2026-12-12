extends Node3D
## M0.1 THROWAWAY. Flat ground, a 12-inch log and a 22-degree sidehill, built in code.

const Variants := preload("res://src/m0/variants.gd")
const TouchControls := preload("res://src/m0/touch_controls.gd")
const OBSTACLES := ["LOG", "SIDEHILL"]

var tuning: Dictionary
var params: Dictionary
var bike: RigidBody3D
var pipeline: BikePhysicsPipeline
var controls: Control
var variant := "A"
var obstacle := "LOG"
var run_time := 0.0
var running := false
var finished := false
var _camera: Camera3D
var _labels: Dictionary = {}


static func read_json(path: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(path))


static func vec(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])


func _ready() -> void:
	tuning = read_json("res://config/tuning.json")
	params = read_json("res://src/m0/m0_params.json")
	_build_world()
	_build_bike()
	_build_ui()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--variant="):
			variant = arg.get_slice("=", 1).to_upper()
	if not Variants.LIST.has(variant):
		variant = "A"
	if not DisplayServer.is_touchscreen_available():
		Input.emulate_touch_from_mouse = true
	set_variant(variant)


func set_variant(id: String) -> void:
	variant = id
	var opts: Dictionary = Variants.LIST[id]
	controls.captions = {"variant_label": "", "obstacle_label": "", "reset": "RESET",
			"brake_front": "F BRAKE", "brake_rear": "R BRAKE",
			"stick": "BRAKE" if opts.gyro else ("STEER / BRAKE" if opts.merged_brake else "STEER")}
	var zones: Dictionary = params.layout[opts.layout].duplicate()
	for bar in ["variant_label", "obstacle_label", "reset"]:
		zones[bar] = params.layout[bar]
	controls.set_zones(zones)
	# The swap under test: one line. The pipeline does not know which variant it has.
	pipeline.provider = Variants.make(id, controls, tuning, params)
	var note := ""
	if pipeline.provider is GyroProvider:
		var table := read_json("res://src/m0/gyro_remap.json")
		if not pipeline.provider.load_remap(table, OS.get_name()):
			note = "\nNO GYRO: no M0.2 row for " + OS.get_name()
	_labels.variant_label.text = opts.title + note
	respawn()


func respawn() -> void:
	var course: Dictionary = params.course
	var x: float = 0.0 if obstacle == "LOG" else course.sidehill_lane_x_m
	var height: float = tuning.balance_derivation.com_height_above_rear_contact_m + course.spawn_clearance_m
	bike.global_transform = Transform3D(Basis.IDENTITY, Vector3(x, height, 0.0))
	bike.linear_velocity = Vector3.ZERO
	bike.angular_velocity = Vector3.ZERO
	bike.reset_physics_interpolation()
	controls.release_all()
	pipeline.reset_state()
	run_time = 0.0
	running = false
	finished = false
	_labels.obstacle_label.text = obstacle
	_place_camera(1.0)


func _on_tapped(zone: String) -> void:
	match zone:
		"variant_label":
			var next: int = (Variants.ORDER.find(variant) + 1) % Variants.ORDER.size()
			set_variant.call_deferred(Variants.ORDER[next])
		"obstacle_label":
			obstacle = OBSTACLES[(OBSTACLES.find(obstacle) + 1) % OBSTACLES.size()]
			respawn.call_deferred()
		"reset":
			respawn.call_deferred()


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo():
		match (event as InputEventKey).keycode:
			KEY_V: _on_tapped("variant_label")
			KEY_O: _on_tapped("obstacle_label")
			KEY_R: _on_tapped("reset")


func _physics_process(delta: float) -> void:
	if not finished and (running or controls.throttle > 0.0):
		running = true
		run_time += delta
		var course: Dictionary = params.course
		var line: float = course.log_finish_z_m if obstacle == "LOG" else course.sidehill_finish_z_m
		finished = bike.global_position.z < line
	_labels.timer.text = "%.2f%s" % [run_time, "  FINISH" if finished else ""]


func _process(delta: float) -> void:
	_place_camera(1.0 - exp(-tuning.camera.position_stiffness * delta))
	controls.queue_redraw()


func _place_camera(blend: float) -> void:
	var heading := -bike.global_basis.z
	heading.y = 0.0
	heading = heading.normalized() if heading.length() > 0.0 else Vector3.FORWARD
	var at: Vector3 = bike.global_position - heading * tuning.camera.base_follow_distance_m \
			+ Vector3.UP * tuning.camera.base_height_offset_m
	_camera.global_position = _camera.global_position.lerp(at, blend)
	_camera.look_at(bike.global_position + heading)


func _build_world() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-tuning.art.sun_elevation_deg, params.visual.sun_yaw_deg, 0)
	add_child(sun)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color.LIGHT_STEEL_BLUE
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color.DIM_GRAY
	add_child(env)
	_camera = Camera3D.new()
	_camera.fov = tuning.camera.fov_base_deg
	add_child(_camera)

	var look: Dictionary = params.visual
	var ground := BoxMesh.new()
	ground.size = vec(look.ground_size_m)
	var ground_shape := BoxShape3D.new()
	ground_shape.size = ground.size
	_static_body("Ground", ground, ground_shape, vec(look.ground_at_m), 1, Color.SADDLE_BROWN)
	# Metre marks, so speed and distance read on screen.
	var stripe := BoxMesh.new()
	stripe.size = vec(look.stripe_size_m)
	for i in range(look.stripe_z_range[0], look.stripe_z_range[1]):
		var mark := MeshInstance3D.new()
		mark.mesh = stripe
		mark.position = Vector3(look.stripe_x_m, 0, -i)
		add_child(mark)

	var course: Dictionary = params.course
	var log_mesh := CylinderMesh.new()
	log_mesh.top_radius = course.log_diameter_m / 2.0
	log_mesh.bottom_radius = log_mesh.top_radius
	log_mesh.height = course.lane_width_m
	var log_shape := CylinderShape3D.new()
	log_shape.radius = log_mesh.top_radius
	log_shape.height = log_mesh.height
	var trunk := _static_body("Log", log_mesh, log_shape,
			Vector3(0, log_mesh.top_radius, course.log_z_m), 2, Color.SIENNA)
	trunk.rotation.z = PI / 2.0
	_build_sidehill(course)


## A ribbon whose cross-slope twists from flat to the sidehill angle and back.
## The left edge stays on the ground, so the fall line is to the rider's left.
func _build_sidehill(course: Dictionary) -> void:
	var z: Array = course.sidehill_z_m
	var steps: int = params.visual.ribbon_steps
	var lift: float = params.visual.ribbon_lift_m
	var rows := []
	for i in steps + 1:
		var f := float(i) / steps
		rows.append([lerpf(z[0], z[1], f), f])
	for i in steps + 1:
		var f := float(i) / steps
		rows.append([lerpf(z[2], z[3], f), 1.0 - f])
	var left: float = course.sidehill_lane_x_m - course.lane_width_m / 2.0
	var right: float = left + course.lane_width_m
	var faces := PackedVector3Array()
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in rows.size() - 1:
		var quad := []
		for row in [rows[i], rows[i + 1]]:
			var rise: float = course.lane_width_m * tan(deg_to_rad(course.sidehill_angle_deg) * row[1])
			quad.append_array([Vector3(left, lift, row[0]), Vector3(right, lift + rise, row[0])])
		for corner in [0, 2, 1, 1, 2, 3]:
			faces.append(quad[corner])
			tool.add_vertex(quad[corner])
	tool.generate_normals()
	var material := StandardMaterial3D.new()
	material.albedo_color = Color.DARK_OLIVE_GREEN
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	tool.set_material(material)
	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(faces)
	shape.backface_collision = true
	_static_body("Sidehill", tool.commit(), shape, Vector3.ZERO, 2, material.albedo_color)


func _static_body(label: String, mesh: Mesh, shape: Shape3D, at: Vector3, layer: int, color: Color) -> StaticBody3D:
	var node := StaticBody3D.new()
	node.name = label
	node.position = at
	node.collision_layer = layer
	node.set_meta("surface_type", "PACKED_DIRT")
	var collider := CollisionShape3D.new()
	collider.shape = shape
	node.add_child(collider)
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	if mesh is PrimitiveMesh:
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		visual.material_override = material
	node.add_child(visual)
	add_child(node)
	return node


func _build_bike() -> void:
	bike = RigidBody3D.new()
	bike.name = "BikeRoot"
	add_child(bike)
	pipeline = BikePhysicsPipeline.new()
	add_child(pipeline)
	pipeline.setup(bike, tuning, params)
	var frame := BoxMesh.new()
	var size: Array = params.bike.chassis_box_m
	frame.size = Vector3(size[0], size[1], size[2])
	var visual := MeshInstance3D.new()
	visual.mesh = frame
	bike.add_child(visual)
	var rider := MeshInstance3D.new()
	rider.mesh = CapsuleMesh.new()
	rider.scale = vec(params.visual.rider_scale)
	rider.position = vec(params.visual.rider_at_m)
	bike.add_child(rider)
	# Placeholder tyres drawn where each probe sits at static sag.
	for probe in bike.find_children("*", "ShapeCast3D", false, false):
		var disc := probe.shape as CylinderShape3D
		var wheel := CylinderMesh.new()
		wheel.top_radius = disc.radius
		wheel.bottom_radius = disc.radius
		wheel.height = disc.height
		var tyre := MeshInstance3D.new()
		tyre.mesh = wheel
		tyre.rotation.z = PI / 2.0
		var hub_height: float = disc.radius - tuning.balance_derivation.com_height_above_rear_contact_m
		tyre.position = Vector3(0, hub_height, probe.position.z)
		bike.add_child(tyre)


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	controls = TouchControls.new()
	controls.set_anchors_preset(Control.PRESET_FULL_RECT)
	controls.mouse_filter = Control.MOUSE_FILTER_IGNORE
	controls.look = params.visual
	controls.tapped.connect(_on_tapped)
	layer.add_child(controls)
	var area := get_viewport().get_visible_rect().size
	for key in ["variant_label", "obstacle_label", "timer"]:
		var label := Label.new()
		var r: Array = params.layout[key]
		label.position = Vector2(r[0], r[1]) * area + Vector2(params.visual.label_pad[0], params.visual.label_pad[1])
		label.add_theme_font_size_override("font_size", params.visual.label_size)
		layer.add_child(label)
		_labels[key] = label
