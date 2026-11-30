extends SceneTree
## Comprueba la regla de las tres esquinas. Uso: godot --headless --path . --script res://tools/test_tspin.gd

func _init() -> void:
	var g = load("res://main.gd").new()
	var R: int = g.ROWS
	var fails := 0
	# T apuntando hacia abajo (r = 2) metida en un hueco en el fondo
	var cases := [
		[[[3, R - 3], [3, R - 1], [5, R - 1]], true, 0, 2],  # 3 esquinas, las dos de delante: T-spin
		[[[3, R - 3], [5, R - 3], [3, R - 1]], true, 0, 1],  # 3 esquinas, solo una delante: mini
		[[[3, R - 3], [5, R - 3], [3, R - 1]], true, 4, 2],  # mini que entró con la última patada: completo
		[[[3, R - 3], [3, R - 1], [5, R - 1]], false, 0, 0], # sin giro final: nada
		[[[3, R - 1], [5, R - 1]], true, 0, 0],              # solo 2 esquinas: nada
	]
	for c in cases:
		g.board = g._new_board()
		for cell in c[0]:
			g.board[cell[1]][cell[0]] = "Z"
		var p = g._spawn("T")
		p.m = g._rot(g._rot(p.m, 1), 1)
		p.r = 2
		p.x = 3
		p.y = R - 3
		g.cur = p
		g.last_rot = c[1]
		g.last_kick = c[2]
		var got: int = g._tspin_kind()
		if got != c[3]:
			fails += 1
			print("FALLO: esperado %d, obtenido %d en %s" % [c[3], got, str(c)])
	g.free()
	print("T-spin: %d casos, %d fallos" % [cases.size(), fails])
	quit(1 if fails else 0)
