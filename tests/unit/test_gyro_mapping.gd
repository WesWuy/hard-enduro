extends GutTest
## 02_M0_GATE.md M0.2 acceptance: reproduces every row of the frozen orientation table.
## It FAILS until the device session fills gyro_mapping_rows.json and src/m0/gyro_remap.json.
## Do not make it pass with invented readings.

const ROWS := "res://tests/unit/gyro_mapping_rows.json"
const TABLE := "res://src/m0/gyro_remap.json"
## About 6 degrees of protractor error at rest.
const TOLERANCE_MPS2 := 1.0


func _json(path: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string(path))


func test_every_row_of_the_frozen_table() -> void:
	var table: Dictionary = _json(TABLE)
	var rows: Array = _json(ROWS)
	assert_eq(rows.size(), 12, "2 platforms x 6 attitudes")
	for row in rows:
		var label := "%s attitude %d" % [row.platform, row.attitude]
		# v1.3.5 (D-033): the game locks to one landscape, so attitude 6 (the other
		# landscape rotation) is unreachable in play. It stays in the rows file as
		# evidence; it is not asserted.
		if row.attitude == 6:
			continue
		if row.gravity == null or not table.has(row.platform):
			fail_test("TODO %s: no device reading yet. Run M0.2." % label)
			continue
		var g: Array = row.gravity
		var lateral := GyroProvider._remap_device_gravity_to_screen(table, row.platform, Vector3(g[0], g[1], g[2]))
		assert_almost_eq(lateral, row.lateral_mps2, TOLERANCE_MPS2, label)


func test_lookup_uses_the_table_axis_and_nothing_else() -> void:
	var table := {"Test": {"lateral_axis": [0, -1, 0]}}
	var gravity := Vector3(3.0, 4.0, 5.0)
	assert_eq(GyroProvider._remap_device_gravity_to_screen(table, "Test", gravity), -4.0)
	assert_true(is_nan(GyroProvider._remap_device_gravity_to_screen({}, "Test", gravity)), "NO GYRO")
