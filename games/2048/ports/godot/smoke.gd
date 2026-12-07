# Smoke test of the playable scene, not part of the check: godot --headless --path ports/godot --script smoke.gd
# Loads main.tscn, feeds key events and prints the game state. It proves the scene runs and reacts to keys,
# not that it looks right.
extends SceneTree

func key(code: int) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = true
	return e

func filled(g) -> int:
	var n := 0
	for x in 4:
		for y in 4:
			if g.cells[x][y] != 0:
				n += 1
	return n

func _init() -> void:
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	print("start tiles=", filled(g), " score=", g.score, " over=", g.over)
	var moved := 0
	for code in [KEY_LEFT, KEY_UP, KEY_RIGHT, KEY_DOWN, KEY_A, KEY_W, KEY_D, KEY_S]:
		var before: String = JSON.stringify(g.cells)
		main._unhandled_input(key(code))
		if JSON.stringify(g.cells) != before:
			moved += 1
	print("8 keys (arrows and WASD) changed the board ", moved, " times, score=", g.score)
	var n := 0
	var keys := [KEY_LEFT, KEY_UP, KEY_RIGHT, KEY_DOWN]
	while not g.over and n < 100000:
		main._unhandled_input(key(keys[n % 4]))
		n += 1
	print("played out after ", n, " keys: over=", g.over, " score=", g.score, " best=", g.best)
	main._unhandled_input(key(KEY_R))
	print("restart tiles=", filled(g), " score=", g.score, " over=", g.over, " best=", g.best)
	main.queue_redraw()
	await process_frame
	await process_frame
	print("frames drawn ok")
	quit()
