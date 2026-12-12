extends RefCounted
## M0.1 THROWAWAY. The five variants of 02_M0_GATE.md. D1 = gyro, D2 = stick (03_CONTROLS.md 3).

const ORDER := ["A", "B", "C", "D1", "D2"]
const LIST := {
	"A": {"title": "A  gyro, 6 ch", "layout": "A", "gyro": true, "merged_brake": false, "auto_weight": false, "auto_dab": false, "pop_button": false},
	"B": {"title": "B  stick, 6 ch", "layout": "B", "gyro": false, "merged_brake": false, "auto_weight": false, "auto_dab": false, "pop_button": false},
	"C": {"title": "C  stick assist, 4 ch", "layout": "C", "gyro": false, "merged_brake": true, "auto_weight": true, "auto_dab": true, "pop_button": false},
	"D1": {"title": "D1  gyro POP, 3 ch", "layout": "D", "gyro": true, "merged_brake": true, "auto_weight": true, "auto_dab": true, "pop_button": true},
	"D2": {"title": "D2  stick POP, 3 ch", "layout": "D", "gyro": false, "merged_brake": true, "auto_weight": true, "auto_dab": true, "pop_button": true},
}


static func make(id: String, controls: Object, tuning: Dictionary, params: Dictionary) -> TouchProvider:
	var opts: Dictionary = LIST[id]
	if opts.gyro:
		return GyroProvider.new(controls, opts, tuning, params)
	return TouchProvider.new(controls, opts, tuning, params)
