extends Node2D
## Lithos: puzzle de gemas que caen. Todo el juego vive en este script.

const COLS := 10
const ROWS := 22
const HID := 2
const VIS := 20
const DAS := 150.0
const ARR := 35.0
const LOCK := 500.0
const MAX_RESETS := 15
const CLEAR_MS := 380.0
const SCENE_SECS := 40.0
const FADE_SECS := 3.5
const SR := 22050
const SAVE_PATH := "user://lithos.cfg"

const SHAPES := {
	"I": [[0, 0, 0, 0], [1, 1, 1, 1], [0, 0, 0, 0], [0, 0, 0, 0]],
	"J": [[1, 0, 0], [1, 1, 1], [0, 0, 0]],
	"L": [[0, 0, 1], [1, 1, 1], [0, 0, 0]],
	"O": [[1, 1], [1, 1]],
	"S": [[0, 1, 1], [1, 1, 0], [0, 0, 0]],
	"T": [[0, 1, 0], [1, 1, 1], [0, 0, 0]],
	"Z": [[1, 1, 0], [0, 1, 1], [0, 0, 0]],
}
const COLORS := {
	"I": Color("1fc8e3"), "O": Color("f3bd2c"), "T": Color("a04ff0"), "S": Color("2fc46a"),
	"Z": Color("ea3651"), "J": Color("3063ea"), "L": Color("f27c22"), "X": Color("566074"),
}
# SRS wall kicks; y positivo = arriba (se invierte al aplicarlo)
const K_JLSTZ := {
	"01": [[0, 0], [-1, 0], [-1, 1], [0, -2], [-1, -2]], "10": [[0, 0], [1, 0], [1, -1], [0, 2], [1, 2]],
	"12": [[0, 0], [1, 0], [1, -1], [0, 2], [1, 2]], "21": [[0, 0], [-1, 0], [-1, 1], [0, -2], [-1, -2]],
	"23": [[0, 0], [1, 0], [1, 1], [0, -2], [1, -2]], "32": [[0, 0], [-1, 0], [-1, -1], [0, 2], [-1, 2]],
	"30": [[0, 0], [-1, 0], [-1, -1], [0, 2], [-1, 2]], "03": [[0, 0], [1, 0], [1, 1], [0, -2], [1, -2]],
}
const K_I := {
	"01": [[0, 0], [-2, 0], [1, 0], [-2, -1], [1, 2]], "10": [[0, 0], [2, 0], [-1, 0], [2, 1], [-1, -2]],
	"12": [[0, 0], [-1, 0], [2, 0], [-1, 2], [2, -1]], "21": [[0, 0], [1, 0], [-2, 0], [1, -2], [-2, 1]],
	"23": [[0, 0], [2, 0], [-1, 0], [2, 1], [-1, -2]], "32": [[0, 0], [-2, 0], [1, 0], [-2, -1], [1, 2]],
	"30": [[0, 0], [1, 0], [-2, 0], [1, -2], [-2, 1]], "03": [[0, 0], [-1, 0], [2, 0], [-1, 2], [2, -1]],
}
const NAMES := {1: "SIMPLE", 2: "DOBLE", 3: "TRIPLE", 4: "¡CUÁDRUPLE!"}
const GLOWS := {1: Color("7fe3ff"), 2: Color("8affc1"), 3: Color("c69bff"), 4: Color("ffd56b")}
const SCENES := ["Nebulosa", "Aurora boreal", "Ocaso en mar abierto", "Abismo marino", "Ciudad bajo la lluvia"]
const HELP := [
	["← →", "Mover"], ["↓", "Caída suave"], ["↑  X", "Girar"], ["Z", "Girar al revés"],
	["Espacio", "Caída rápida"], ["C", "Reservar"], ["P", "Pausa"], ["M", "Sonido"],
	["B", "Cambiar fondo"], ["F11", "Pantalla completa"],
]

class Piece:
	var t: String
	var m: Array
	var r := 0
	var x := 0
	var y := 0

class Part:
	var pos: Vector2
	var vel: Vector2
	var life := 1.0
	var dec := 0.02
	var rad := 2.0
	var col: Color

# --- partida ---
var board: Array = []
var cur: Piece = null
var hold := ""
var can_hold := true
var queue: Array = []
var score := 0
var lines := 0
var level := 1
var combo := -1
var best := 0
var state := "menu"
var drop_acc := 0.0
var lock_t := 0.0
var resets := 0
var lowest := 0
var clearing := false
var clear_rows: Array = []
var clear_t := 0.0
var soft := false
var das_dir := 0
var das_t := 0.0
var arr_t := 0.0
var shake := 0.0
var shake_off := Vector2.ZERO
var over_row := -1
var over_t := 0.0
var parts: Array = []
var muted := false

# --- presentación ---
var cell := 40.0
var mcell := 24.0
var board_pos := Vector2.ZERO
var hold_center := Vector2.ZERO
var next_origin := Vector2.ZERO
var gems := {}
var view: Node2D
var fx: Node2D
var bg_vp: SubViewport
var bg_rect: ColorRect
var bg_tex: TextureRect
var bg_mat: ShaderMaterial
var scene_a := 0
var scene_b := 0
var scene_clock := 0.0
var fading := false
var fade_t := 0.0
var panels := {}
var ui := {}
var font: SystemFont
var ov: Control
var sfx := {}
var players: Array = []
var music: AudioStreamPlayer


func _ready() -> void:
	randomize()
	_self_check()
	_setup_input()
	_load_best()
	font = SystemFont.new()
	font.font_names = PackedStringArray(["Bahnschrift", "Segoe UI", "Arial"])
	font.font_weight = 600
	_build_background()
	_build_env()
	for k in ["well", "hold", "stats", "next", "help"]:
		panels[k] = _glass_panel(0.5 if k == "well" else 0.45)
	view = Node2D.new()
	view.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(view)
	view.draw.connect(_draw_view)
	fx = Node2D.new()
	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	fx.material = add_mat
	add_child(fx)
	fx.draw.connect(_draw_fx)
	for t in COLORS:
		gems[t] = _make_gem(COLORS[t], 96)
	_build_ui()
	_build_overlay()
	_build_audio()
	board = _new_board()
	_demo_stack()
	scene_a = randi() % SCENES.size()
	scene_b = scene_a
	get_viewport().size_changed.connect(_layout)
	_layout()
	_show_scene_name()
	_show_overlay("menu")
	_build_music.call_deferred()


func _self_check() -> void:
	# cuatro giros devuelven la pieza original; tablas de patadas completas
	for t in SHAPES:
		var m: Array = SHAPES[t]
		for i in 4:
			m = _rot(m, 1)
		assert(m == SHAPES[t], "rotación " + t)
	assert(K_I.size() == 8 and K_JLSTZ.size() == 8, "tablas SRS")


# ================= reglas =================

func _new_board() -> Array:
	var b := []
	for r in ROWS:
		b.append(_empty_row())
	return b


func _empty_row() -> Array:
	var row := []
	row.resize(COLS)
	row.fill("")
	return row


func _refill() -> void:
	var b: Array = SHAPES.keys()
	b.shuffle()
	queue.append_array(b)


func _next_type() -> String:
	if queue.size() <= 7:
		_refill()
	return queue.pop_front()


func _spawn(t: String) -> Piece:
	var p := Piece.new()
	p.t = t
	p.m = SHAPES[t].duplicate(true)
	p.x = int((COLS - p.m.size()) / 2.0)
	p.y = HID - 1 if t == "I" else HID
	return p


func _rot(m: Array, d: int) -> Array:
	var n := m.size()
	var out := []
	for y in n:
		var row := []
		for x in n:
			row.append(m[n - 1 - x][y] if d > 0 else m[x][n - 1 - y])
		out.append(row)
	return out


func _fits(m: Array, x: int, y: int) -> bool:
	for r in m.size():
		for c in m.size():
			if m[r][c]:
				var bx := x + c
				var by := y + r
				if bx < 0 or bx >= COLS or by >= ROWS:
					return false
				if by >= 0 and board[by][bx] != "":
					return false
	return true


func _cells(p: Piece, y: int) -> Array:
	var out := []
	for r in p.m.size():
		for c in p.m.size():
			if p.m[r][c]:
				out.append(Vector2i(p.x + c, y + r))
	return out


func _gravity() -> float:
	return pow(0.8 - (level - 1) * 0.007, level - 1) * 1000.0


func _on_moved() -> void:
	if lock_t > 0.0 and resets < MAX_RESETS:
		lock_t = 0.0
		resets += 1


func _move(dx: int) -> bool:
	if cur == null or not _fits(cur.m, cur.x + dx, cur.y):
		return false
	cur.x += dx
	_on_moved()
	return true


func _rotate(d: int) -> void:
	if cur == null or cur.t == "O":
		return
	var nr := (cur.r + d + 4) % 4
	var m2 := _rot(cur.m, d)
	var kicks: Array = (K_I if cur.t == "I" else K_JLSTZ)[str(cur.r) + str(nr)]
	for k in kicks:
		if _fits(m2, cur.x + k[0], cur.y - k[1]):
			cur.m = m2
			cur.r = nr
			cur.x += k[0]
			cur.y -= k[1]
			_on_moved()
			_play("rotate")
			return


func _hard_drop() -> void:
	if cur == null:
		return
	var d := 0
	while _fits(cur.m, cur.x, cur.y + 1):
		cur.y += 1
		d += 1
	score += 2 * d
	shake = 7.0
	_play("hard")
	for c in _cells(cur, cur.y):
		_burst(_cell_center(c.x, c.y) + Vector2(0, cell * 0.5), COLORS[cur.t], 3, 0.7)
	_lock()


func _do_hold() -> void:
	if cur == null or not can_hold:
		return
	var t := cur.t
	cur = _spawn(hold) if hold != "" else _spawn(_next_type())
	hold = t
	can_hold = false
	_play("hold")
	_reset_piece()
	if not _fits(cur.m, cur.x, cur.y):
		_game_over()


func _reset_piece() -> void:
	lock_t = 0.0
	resets = 0
	lowest = cur.y
	drop_acc = 0.0


func _spawn_next() -> void:
	cur = _spawn(_next_type())
	can_hold = true
	_reset_piece()
	if not _fits(cur.m, cur.x, cur.y):
		_game_over()


func _lock() -> void:
	var above := true
	for c in _cells(cur, cur.y):
		if c.y >= 0:
			board[c.y][c.x] = cur.t
		if c.y >= HID:
			above = false
	_play("lock")
	cur = null
	if above:
		_game_over()
		return
	var rows := []
	for r in ROWS:
		if not board[r].has(""):
			rows.append(r)
	if rows.is_empty():
		combo = -1
		_spawn_next()
		return
	var n := rows.size()
	combo += 1
	score += [0, 100, 300, 500, 800][n] * level + (50 * combo * level if combo > 0 else 0)
	lines += n
	_play("clear%d" % n)
	_pop(NAMES[n], GLOWS[n], 0.0)
	if combo > 0:
		_pop("COMBO ×%d" % (combo + 1), Color("ff8fd0"), 0.25, cell * 0.9)
	var nl := mini(20, 1 + lines / 10)
	if nl > level:
		level = nl
		get_tree().create_timer(0.25).timeout.connect(_play.bind("level"))
		_pop("NIVEL %d" % level, Color("ffd56b"), 0.5, -cell * 0.9)
	for r in rows:
		for c in COLS:
			_burst(_cell_center(c, r), COLORS[board[r][c]], 5, 1.2)
	if n == 4:
		shake = 14.0
	clearing = true
	clear_rows = rows
	clear_t = 0.0


func _finish_clear() -> void:
	var kept := []
	for r in ROWS:
		if not clear_rows.has(r):
			kept.append(board[r])
	while kept.size() < ROWS:
		kept.push_front(_empty_row())
	board = kept
	clearing = false
	clear_rows = []
	_spawn_next()


func _start() -> void:
	board = _new_board()
	queue = []
	_refill()
	_refill()
	hold = ""
	score = 0
	lines = 0
	level = 1
	combo = -1
	parts.clear()
	clearing = false
	soft = false
	das_dir = 0
	over_row = -1
	state = "playing"
	ov.visible = false
	_spawn_next()


func _game_over() -> void:
	state = "over"
	cur = null
	over_row = ROWS - 1
	over_t = 0.0
	_play("over")
	var record := score > best
	if record:
		best = score
		var cfg := ConfigFile.new()
		cfg.set_value("lithos", "best", best)
		cfg.save(SAVE_PATH)
	get_tree().create_timer(0.9).timeout.connect(_show_overlay.bind("record" if record else "over"))


func _toggle_pause() -> void:
	if state == "playing":
		state = "paused"
		_show_overlay("paused")
	elif state == "paused":
		state = "playing"
		ov.visible = false
	soft = false
	das_dir = 0


func _load_best() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		best = int(cfg.get_value("lithos", "best", 0))


func _demo_stack() -> void:
	# pantalla de inicio: una pila de muestra detrás del menú
	var keys: Array = SHAPES.keys()
	for r in range(ROWS - 7, ROWS):
		var gap := randi() % COLS
		for c in COLS:
			if c != gap and randf() < 0.55 + (r - ROWS + 7) * 0.07:
				board[r][c] = keys[randi() % keys.size()]


# ================= bucle =================

func _process(delta: float) -> void:
	var dt := minf(delta, 0.05) * 1000.0
	if Input.is_action_just_pressed("mute"):
		_toggle_sound()
	if Input.is_action_just_pressed("bg"):
		_next_scene()
	if Input.is_action_just_pressed("fullscreen"):
		var fs := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if fs else DisplayServer.WINDOW_MODE_FULLSCREEN)
	match state:
		"menu", "over":
			if ov.visible and (Input.is_action_just_pressed("start") or Input.is_action_just_pressed("hard")):
				_start()
		"paused":
			if Input.is_action_just_pressed("pause") or Input.is_action_just_pressed("start"):
				_toggle_pause()
		"playing":
			if Input.is_action_just_pressed("pause"):
				_toggle_pause()
			else:
				_play_input()
	_update(dt)
	_update_parts(dt)
	_update_background(delta)
	if shake > 0.3:
		shake_off = Vector2(randf_range(-0.5, 0.5) * shake, shake * 0.35 + randf_range(-0.25, 0.25) * shake)
		shake *= 0.85
	else:
		shake = 0.0
		shake_off = Vector2.ZERO
	view.queue_redraw()
	fx.queue_redraw()
	_update_hud()


func _play_input() -> void:
	if Input.is_action_just_pressed("left"):
		_press(-1)
	if Input.is_action_just_pressed("right"):
		_press(1)
	if das_dir == -1 and not Input.is_action_pressed("left"):
		_release(-1)
	if das_dir == 1 and not Input.is_action_pressed("right"):
		_release(1)
	soft = Input.is_action_pressed("soft")
	if Input.is_action_just_pressed("rot_cw"):
		_rotate(1)
	if Input.is_action_just_pressed("rot_ccw"):
		_rotate(-1)
	if Input.is_action_just_pressed("hold"):
		_do_hold()
	if Input.is_action_just_pressed("hard"):
		_hard_drop()


func _press(d: int) -> void:
	das_dir = d
	das_t = 0.0
	arr_t = 0.0
	if _move(d):
		_play("move")


func _release(d: int) -> void:
	var other := "right" if d < 0 else "left"
	if Input.is_action_pressed(other):
		das_dir = -d
		das_t = 0.0
		arr_t = 0.0
	else:
		das_dir = 0


func _update(dt: float) -> void:
	if state == "over" and over_row >= HID:
		over_t += dt
		while over_t > 28.0 and over_row >= HID:
			over_t -= 28.0
			for c in COLS:
				if board[over_row][c] != "":
					board[over_row][c] = "X"
			over_row -= 1
	if state != "playing":
		return
	if clearing:
		clear_t += dt
		if clear_t >= CLEAR_MS:
			_finish_clear()
		return
	if cur == null:
		return
	if das_dir != 0:
		das_t += dt
		if das_t >= DAS:
			arr_t += dt
			while arr_t >= ARR:
				arr_t -= ARR
				if not _move(das_dir):
					arr_t = 0.0
					break
	var g := minf(_gravity(), 33.0) if soft else _gravity()
	drop_acc += dt
	while drop_acc >= g:
		drop_acc -= g
		if _fits(cur.m, cur.x, cur.y + 1):
			cur.y += 1
			if soft:
				score += 1
			if cur.y > lowest:
				lowest = cur.y
				resets = 0
				lock_t = 0.0
		else:
			drop_acc = 0.0
			break
	if not _fits(cur.m, cur.x, cur.y + 1):
		lock_t += dt
		if lock_t >= LOCK:
			_lock()
	else:
		lock_t = 0.0


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and state == "playing":
		_toggle_pause()


# ================= dibujo =================

func _cell_center(c: int, r: int) -> Vector2:
	return board_pos + Vector2((c + 0.5) * cell, (r - HID + 0.5) * cell)


func _draw_view() -> void:
	var o := board_pos + shake_off
	var s := cell
	var w := COLS * s
	var h := VIS * s
	view.draw_rect(Rect2(o, Vector2(w, h)), Color(0.03, 0.045, 0.09, 0.35))
	for c in range(1, COLS):
		view.draw_line(o + Vector2(c * s, 0), o + Vector2(c * s, h), Color(1, 1, 1, 0.045), 1.0)
	for r in range(1, VIS):
		view.draw_line(o + Vector2(0, r * s), o + Vector2(w, r * s), Color(1, 1, 1, 0.045), 1.0)

	# sombra proyectada de las gemas asentadas
	for r in range(HID, ROWS):
		for c in COLS:
			if board[r][c] != "":
				view.draw_rect(Rect2(o + Vector2(c * s + s * 0.08, (r - HID) * s + s * 0.12), Vector2(s, s)), Color(0, 0, 0, 0.28))
	for r in range(HID, ROWS):
		var clr := clearing and clear_rows.has(r)
		var k := clear_t / CLEAR_MS if clr else 0.0
		var y := (r - HID) * s
		for c in COLS:
			var t: String = board[r][c]
			if t == "":
				continue
			if clr:
				var sc := 1.0 - k
				view.draw_texture_rect(gems[t], Rect2(o + Vector2(c * s + s * k / 2.0, y + s * k / 2.0), Vector2(s * sc, s * sc)), false, Color(1.6, 1.6, 1.6, 1.0 - k * 0.5))
			else:
				view.draw_texture_rect(gems[t], Rect2(o + Vector2(c * s, y), Vector2(s, s)), false)
		if clr:
			view.draw_rect(Rect2(o + Vector2(0, y + s * k * 0.4), Vector2(w, s * (1.0 - k * 0.8))), Color(3, 3, 3, 0.9 * (1.0 - k)))

	if cur != null and state != "over":
		var col: Color = COLORS[cur.t]
		var gy := cur.y
		while _fits(cur.m, cur.x, gy + 1):
			gy += 1
		for c in _cells(cur, gy):
			if c.y < HID:
				continue
			var rr := Rect2(o + Vector2(c.x * s, (c.y - HID) * s), Vector2(s, s))
			view.draw_rect(rr.grow(-1), Color(col, 0.12))
			view.draw_rect(rr.grow(-2), Color(col, 0.75), false, 1.5)
		var a := 1.0
		if lock_t > 0.0:
			a = 1.0 - 0.3 * (0.5 + 0.5 * sin(lock_t / 40.0)) * (lock_t / LOCK)
		for c in _cells(cur, cur.y):
			if c.y >= HID:
				view.draw_texture_rect(gems[cur.t], Rect2(o + Vector2(c.x * s, (c.y - HID) * s), Vector2(s, s)), false, Color(1.3, 1.3, 1.3, a))

	if hold != "":
		_draw_mini(hold, hold_center, mcell, 1.0 if can_hold else 0.35)
	if state != "menu":
		for i in mini(5, queue.size()):
			_draw_mini(queue[i], next_origin + Vector2(0, (i + 0.5) * mcell * 3.0), mcell * (1.0 if i == 0 else 0.85), 1.0 if i == 0 else 0.8)


func _draw_mini(t: String, center: Vector2, sz: float, alpha: float) -> void:
	var m: Array = SHAPES[t]
	var x0 := 9
	var x1 := -1
	var y0 := 9
	var y1 := -1
	for y in m.size():
		for x in m.size():
			if m[y][x]:
				x0 = mini(x0, x)
				x1 = maxi(x1, x)
				y0 = mini(y0, y)
				y1 = maxi(y1, y)
	var origin := center - Vector2((x1 - x0 + 1) * sz, (y1 - y0 + 1) * sz) / 2.0
	for y in m.size():
		for x in m.size():
			if m[y][x]:
				view.draw_texture_rect(gems[t], Rect2(origin + Vector2((x - x0) * sz, (y - y0) * sz), Vector2(sz, sz)), false, Color(1, 1, 1, alpha))


func _draw_fx() -> void:
	for p in parts:
		var c: Color = p.col
		fx.draw_circle(p.pos, p.rad, Color(c.r * 2.0, c.g * 2.0, c.b * 2.0, maxf(0.0, p.life)))


func _burst(at: Vector2, col: Color, n: int, sp: float) -> void:
	var k := cell / 30.0
	for i in n:
		var p := Part.new()
		var ang := randf() * TAU
		var v := (0.6 + randf() * 2.6) * sp * k
		p.pos = at
		p.vel = Vector2(cos(ang) * v, sin(ang) * v - 1.6 * sp * k)
		p.dec = 0.014 + randf() * 0.02
		p.rad = (1.0 + randf() * 2.4) * k
		p.col = col
		parts.append(p)


func _update_parts(dt: float) -> void:
	var k := dt / 16.67
	for i in range(parts.size() - 1, -1, -1):
		var p: Part = parts[i]
		p.pos += p.vel * k
		p.vel.y += 0.12 * k * cell / 30.0
		p.vel.x *= 0.99
		p.life -= p.dec * k
		if p.life <= 0.0:
			parts.remove_at(i)


func _make_gem(c: Color, s: int) -> ImageTexture:
	var img := Image.create(s, s, false, Image.FORMAT_RGBA8)
	var b := 0.13
	var rad := 0.14
	for y in s:
		for x in s:
			var u := (x + 0.5) / s
			var v := (y + 0.5) / s
			var qx := absf(u - 0.5) - (0.5 - rad)
			var qy := absf(v - 0.5) - (0.5 - rad)
			var sd := Vector2(maxf(qx, 0.0), maxf(qy, 0.0)).length() + minf(maxf(qx, qy), 0.0) - rad
			var alpha := clampf(-sd * s + 0.5, 0.0, 1.0)
			if alpha <= 0.0:
				continue
			var col: Color
			if u > b and u < 1.0 - b and v > b and v < 1.0 - b:
				# cara: degradado radial con faceta y brillo
				var d := Vector2(u - 0.36, v - 0.32).length() / 0.62
				if d < 0.45:
					col = c.lightened(0.45).lerp(c, d / 0.45)
				else:
					col = c.lerp(c.darkened(0.32), clampf((d - 0.45) / 0.55, 0.0, 1.0))
				if u > 0.5 and v > 0.5 and u + v > 1.5:
					col = col.darkened(0.12)
				var lim := 0.42 - 0.08 * u
				if v < lim:
					col = col.lerp(Color.WHITE, 0.55 * (1.0 - (v - b) / (lim - b)))
				if minf(minf(u - b, 1.0 - b - u), minf(v - b, 1.0 - b - v)) < 0.018:
					col = col.lightened(0.2)
			else:
				# biseles: el lado más cercano decide la luz
				var m := minf(minf(u, 1.0 - u), minf(v, 1.0 - v))
				if m == v:
					col = c.lightened(0.55)
				elif m == u:
					col = c.lightened(0.22)
				elif m == 1.0 - u:
					col = c.darkened(0.35)
				else:
					col = c.darkened(0.6)
			var spd := Vector2(u - 0.27, v - 0.23).length()
			if spd < 0.17:
				col = col.lerp(Color.WHITE, 0.95 * pow(1.0 - spd / 0.17, 2.0))
			if sd > -0.03:
				col = col.darkened(0.45)
			col.a = alpha
			img.set_pixel(x, y, col)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


# ================= escena =================

func _build_background() -> void:
	var layer := CanvasLayer.new()
	layer.layer = -10
	add_child(layer)
	bg_vp = SubViewport.new()
	bg_vp.disable_3d = true
	bg_vp.use_hdr_2d = true
	bg_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(bg_vp)
	bg_rect = ColorRect.new()
	bg_mat = ShaderMaterial.new()
	bg_mat.shader = preload("res://background.gdshader")
	bg_rect.material = bg_mat
	bg_vp.add_child(bg_rect)
	bg_tex = TextureRect.new()
	bg_tex.texture = bg_vp.get_texture()
	bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_tex.stretch_mode = TextureRect.STRETCH_SCALE
	bg_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(bg_tex)


func _build_env() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_CANVAS
	env.glow_enabled = true
	env.glow_intensity = 0.9
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = 1.0
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)


func _glass_panel(a: float) -> ColorRect:
	var r := ColorRect.new()
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://glass.gdshader")
	mat.set_shader_parameter("tint", Color(0.04, 0.06, 0.11, a))
	r.material = mat
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(r)
	return r


func _place(r: ColorRect, rect: Rect2) -> void:
	r.position = rect.position
	r.size = rect.size
	(r.material as ShaderMaterial).set_shader_parameter("size", rect.size)


func _label(text: String, size: int, color := Color(0.93, 0.95, 1.0), parent: Node = self) -> Label:
	var l := Label.new()
	l.text = text
	var ls := LabelSettings.new()
	ls.font = font
	ls.font_size = size
	ls.font_color = color
	l.label_settings = ls
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _build_ui() -> void:
	var mute_col := Color(0.6, 0.66, 0.78)
	ui["brand"] = _label("LITHOS", 30, Color(1.05, 1.2, 1.5))
	ui["brand"].label_settings.font_size = 30
	ui["lbl_hold"] = _label("RESERVA", 13, mute_col)
	ui["lbl_next"] = _label("SIGUIENTES", 13, mute_col)
	ui["lbl_help"] = _label("CONTROLES", 13, mute_col)
	ui["stat_k"] = []
	ui["stat_v"] = []
	for i in 4:
		ui["stat_k"].append(_label(["PUNTOS", "NIVEL", "LÍNEAS", "RÉCORD"][i], 13, mute_col))
		ui["stat_v"].append(_label("0", 34 if i == 0 else 26))
	ui["help_k"] = []
	ui["help_v"] = []
	for row in HELP:
		ui["help_k"].append(_label(row[0], 15, Color.WHITE))
		ui["help_v"].append(_label(row[1], 15, Color(0.8, 0.84, 0.92)))
	ui["scene"] = _label("", 13, Color(0.85, 0.9, 1.0))
	for k in ["lbl_hold", "lbl_next", "lbl_help"]:
		ui[k].label_settings.font_size = 13


func _build_overlay() -> void:
	ov = Control.new()
	ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov)
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.02, 0.04, 0.68)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ov.add_child(dim)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	ov.add_child(box)
	ui["ov_eyebrow"] = _label("", 14, Color("7fe3ff"), box)
	ui["ov_title"] = _label("", 64, Color(1.15, 1.3, 1.6), box)
	ui["ov_text"] = _label("", 18, Color(0.8, 0.84, 0.92), box)
	ui["ov_score"] = _label("", 44, Color.WHITE, box)
	var btn := Button.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("5fd4f5")
	sb.set_corner_radius_all(10)
	var sbh: StyleBoxFlat = sb.duplicate()
	sbh.bg_color = Color("9eeaff")
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sbh)
	btn.add_theme_stylebox_override("pressed", sb)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_font_override("font", font)
	btn.add_theme_font_size_override("font_size", 20)
	for k in ["font_color", "font_hover_color", "font_pressed_color"]:
		btn.add_theme_color_override(k, Color("04121a"))
	btn.custom_minimum_size = Vector2(210, 54)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(func(): _toggle_pause() if state == "paused" else _start())
	box.add_child(btn)
	ui["ov_btn"] = btn
	ui["ov_hint"] = _label("", 14, Color(0.6, 0.66, 0.76), box)
	for k in ["ov_eyebrow", "ov_title", "ov_text", "ov_score", "ov_hint"]:
		ui[k].horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui["ov_text"].autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func _show_overlay(mode: String) -> void:
	var t: Array = {
		"menu": ["PUZZLE DE GEMAS", "LITHOS", "Encaja las gemas que caen, completa líneas y aguanta la velocidad.", "JUGAR", "o pulsa Intro"],
		"paused": ["EN PAUSA", "PAUSA", "Respira. El pozo te espera.", "CONTINUAR", "o pulsa P"],
		"over": ["FIN DE LA PARTIDA", "GAME OVER", "Líneas: %d  ·  Nivel %d" % [lines, level], "REINTENTAR", "o pulsa Intro"],
		"record": ["¡NUEVO RÉCORD!", "RÉCORD", "Líneas: %d  ·  Nivel %d" % [lines, level], "OTRA VEZ", "o pulsa Intro"],
	}[mode]
	ui["ov_eyebrow"].text = t[0]
	ui["ov_title"].text = t[1]
	ui["ov_text"].text = t[2]
	ui["ov_btn"].text = t[3]
	ui["ov_hint"].text = t[4]
	ui["ov_score"].visible = mode == "over" or mode == "record"
	ui["ov_score"].text = _fmt(score)
	ov.visible = true


func _pop(text: String, glow: Color, delay: float, dy := 0.0) -> void:
	var l := _label(text, int(cell * (1.1 if text.length() <= 9 else 0.85)), Color(glow.r * 1.6 + 0.3, glow.g * 1.6 + 0.3, glow.b * 1.6 + 0.3))
	l.label_settings.outline_size = 10
	l.label_settings.outline_color = Color(0, 0, 0, 0.45)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.size = Vector2(COLS * cell, cell * 1.6)
	l.position = board_pos + Vector2(0, VIS * cell * 0.36 + dy)
	l.pivot_offset = l.size / 2.0
	l.modulate.a = 0.0
	l.scale = Vector2(0.7, 0.7)
	var tw := create_tween()
	tw.tween_interval(delay)
	tw.tween_property(l, "modulate:a", 1.0, 0.15)
	tw.parallel().tween_property(l, "scale", Vector2.ONE * 1.08, 0.15)
	tw.tween_property(l, "scale", Vector2.ONE, 0.12)
	tw.tween_property(l, "position:y", l.position.y - cell * 1.5, 0.8).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.5).set_delay(0.3)
	tw.tween_callback(l.queue_free)


func _fmt(n: int) -> String:
	var s := str(n)
	var out := ""
	while s.length() > 3:
		out = "." + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return s + out


func _update_hud() -> void:
	var vals := [_fmt(score), str(level), str(lines), _fmt(maxi(best, score))]
	for i in 4:
		if ui["stat_v"][i].text != vals[i]:
			ui["stat_v"][i].text = vals[i]


func _layout() -> void:
	var vs := get_viewport_rect().size
	cell = floorf(minf((vs.y - 90.0) / VIS, 46.0))
	mcell = roundf(cell * 0.6)
	var w := COLS * cell
	var h := VIS * cell
	board_pos = Vector2(roundf((vs.x - w) / 2.0), roundf((vs.y - h) / 2.0))
	var side := 270.0
	var gap := 36.0
	var lx := board_pos.x - gap - side
	var rx := board_pos.x + w + gap
	var top := board_pos.y
	_place(panels["well"], Rect2(board_pos - Vector2(8, 8), Vector2(w + 16, h + 16)))

	var hold_h := 112.0 + mcell * 3.0
	_place(panels["hold"], Rect2(lx, top, side, hold_h))
	ui["brand"].position = Vector2(lx + 20, top + 12)
	ui["lbl_hold"].position = Vector2(lx + 20, top + 62)
	hold_center = Vector2(lx + side / 2.0, top + 90 + mcell * 1.5)
	var sy := top + hold_h + 16
	_place(panels["stats"], Rect2(lx, sy, side, 4 * 66 + 24))
	for i in 4:
		ui["stat_k"][i].position = Vector2(lx + 20, sy + 16 + i * 66)
		ui["stat_v"][i].position = Vector2(lx + 20, sy + 32 + i * 66)

	var next_h := 56.0 + mcell * 15.0
	_place(panels["next"], Rect2(rx, top, side, next_h))
	ui["lbl_next"].position = Vector2(rx + 20, top + 16)
	next_origin = Vector2(rx + side / 2.0, top + 44)
	var hy := top + next_h + 16
	_place(panels["help"], Rect2(rx, hy, side, 52 + HELP.size() * 26))
	ui["lbl_help"].position = Vector2(rx + 20, hy + 16)
	for i in HELP.size():
		ui["help_k"][i].position = Vector2(rx + 20, hy + 44 + i * 26)
		ui["help_v"][i].position = Vector2(rx + 110, hy + 44 + i * 26)

	ov.position = board_pos
	ov.size = Vector2(w, h)
	ui["scene"].position = Vector2(24, vs.y - 40)
	bg_tex.position = Vector2.ZERO
	bg_tex.size = vs
	bg_vp.size = Vector2i(maxi(1, int(vs.x * 0.5)), maxi(1, int(vs.y * 0.5)))
	bg_rect.size = Vector2(bg_vp.size)
	bg_mat.set_shader_parameter("aspect", vs.x / vs.y)
	bg_mat.set_shader_parameter("res", Vector2(bg_vp.size))


func _next_scene() -> void:
	if fading:
		return
	scene_b = (scene_a + 1) % SCENES.size()
	fading = true
	fade_t = 0.0
	_show_scene_name()


func _show_scene_name() -> void:
	var l: Label = ui["scene"]
	l.text = "ESCENARIO  ·  " + SCENES[scene_b].to_upper()
	l.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(5.0)
	tw.tween_property(l, "modulate:a", 0.35, 1.0)


func _update_background(delta: float) -> void:
	scene_clock += delta
	if not fading and scene_clock > SCENE_SECS:
		_next_scene()
	var m := 0.0
	if fading:
		fade_t += delta / FADE_SECS
		m = smoothstep(0.0, 1.0, minf(fade_t, 1.0))
		if fade_t >= 1.0:
			scene_a = scene_b
			fading = false
			m = 0.0
			scene_clock = 0.0
	bg_mat.set_shader_parameter("scene_a", float(scene_a))
	bg_mat.set_shader_parameter("scene_b", float(scene_b))
	bg_mat.set_shader_parameter("mix_t", m)


# ================= entrada =================

func _setup_input() -> void:
	var keys := {
		"left": [KEY_LEFT, KEY_A], "right": [KEY_RIGHT, KEY_D], "soft": [KEY_DOWN, KEY_S],
		"rot_cw": [KEY_UP, KEY_X, KEY_W], "rot_ccw": [KEY_Z, KEY_CTRL], "hard": [KEY_SPACE],
		"hold": [KEY_C, KEY_SHIFT], "pause": [KEY_P, KEY_ESCAPE], "start": [KEY_ENTER, KEY_KP_ENTER],
		"mute": [KEY_M], "bg": [KEY_B], "fullscreen": [KEY_F11],
	}
	var pads := {
		"left": [JOY_BUTTON_DPAD_LEFT], "right": [JOY_BUTTON_DPAD_RIGHT], "soft": [JOY_BUTTON_DPAD_DOWN],
		"hard": [JOY_BUTTON_DPAD_UP], "rot_cw": [JOY_BUTTON_A], "rot_ccw": [JOY_BUTTON_B],
		"hold": [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER], "pause": [JOY_BUTTON_START], "start": [JOY_BUTTON_START],
	}
	for a in keys:
		if not InputMap.has_action(a):
			InputMap.add_action(a)
		for k in keys[a]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			InputMap.action_add_event(a, e)
		for b in pads.get(a, []):
			var j := InputEventJoypadButton.new()
			j.button_index = b
			InputMap.action_add_event(a, j)


# ================= sonido (sintetizado al arrancar) =================

func _tone(buf: PackedFloat32Array, sr: int, f: float, d: float, wave: int, v: float, when: float, slide: float, decay := 2.0) -> void:
	var start := int(when * sr)
	var n := int(d * sr)
	var phase := 0.0
	for i in n:
		var idx := (start + i) % buf.size()
		var t := float(i) / n
		var freq := f if slide == 0.0 else f * pow(slide / f, t)
		phase += freq / sr
		var ph := fposmod(phase, 1.0)
		var s: float
		match wave:
			0: s = sin(ph * TAU)
			1: s = 4.0 * absf(ph - 0.5) - 1.0
			2: s = 1.0 if ph < 0.5 else -1.0
			_: s = 2.0 * ph - 1.0
		buf[idx] += s * v * minf(1.0, i / (0.008 * sr)) * pow(1.0 - t, decay)


func _wav(buf: PackedFloat32Array, sr: int) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(buf.size() * 2)
	for i in buf.size():
		bytes.encode_s16(i * 2, int(clampf(buf[i], -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = sr
	w.stereo = false
	w.data = bytes
	return w


func _synth(notes: Array) -> AudioStreamWAV:
	var total := 0.0
	for nt in notes:
		total = maxf(total, nt[1] + nt[4])
	var buf := PackedFloat32Array()
	buf.resize(int((total + 0.05) * SR))
	for nt in notes:
		_tone(buf, SR, nt[0], nt[1], nt[2], nt[3], nt[4], nt[5])
	return _wav(buf, SR)


func _build_audio() -> void:
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
	# [frecuencia, duración, onda(0 seno,1 triángulo,2 cuadrada,3 sierra), volumen, retardo, deslizamiento]
	sfx["move"] = _synth([[540, 0.035, 1, 0.12, 0, 0]])
	sfx["rotate"] = _synth([[760, 0.06, 1, 0.16, 0, 1000]])
	sfx["lock"] = _synth([[150, 0.1, 0, 0.35, 0, 80]])
	sfx["hard"] = _synth([[95, 0.2, 0, 0.6, 0, 42], [2400, 0.04, 2, 0.04, 0, 0]])
	sfx["hold"] = _synth([[440, 0.09, 0, 0.2, 0, 660]])
	var chord := [523, 659, 784, 1047]
	for n in range(1, 5):
		var notes := []
		for i in n:
			notes.append([chord[i], 0.38, 1, 0.18, i * 0.06, 0])
		if n == 4:
			notes.append([1568, 0.7, 0, 0.14, 0.25, 0])
		sfx["clear%d" % n] = _synth(notes)
	var lv := []
	for i in 5:
		lv.append([[523, 659, 784, 1047, 1319][i], 0.22, 1, 0.16, i * 0.07, 0])
	sfx["level"] = _synth(lv)
	var go := []
	for i in 4:
		go.append([[392, 330, 262, 196][i], 0.45, 3, 0.1, i * 0.18, 0])
	sfx["over"] = _synth(go)


func _build_music() -> void:
	# bucle ambiental: La m · Fa · Do · Sol con arpegio suave; las colas se solapan para que cierre sin corte
	var sr := 16000
	var chords := [[220.0, 261.63, 329.63], [174.61, 220.0, 261.63], [130.81, 196.0, 261.63], [196.0, 246.94, 293.66]]
	var seg := 2.4
	var buf := PackedFloat32Array()
	buf.resize(int(seg * 4 * sr))
	var arp := [0, 1, 2, 1, 2, 1, 0, 1]
	for ci in 4:
		var start := int(ci * seg * sr)
		var n := int((seg + 0.8) * sr)
		for f in chords[ci]:
			for i in n:
				var t := float(i) / sr
				var env := minf(1.0, t / 0.7) * clampf((seg + 0.8 - t) / 1.0, 0.0, 1.0)
				var ph: float = TAU * f * t
				buf[(start + i) % buf.size()] += (sin(ph) + 0.3 * sin(ph * 2.003)) * 0.045 * env
		for k in 8:
			_tone(buf, sr, chords[ci][arp[k]] * 2.0, 0.5, 1, 0.05, ci * seg + k * seg / 8.0, 0, 3.0)
	var w := _wav(buf, sr)
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_begin = 0
	w.loop_end = buf.size()
	music = AudioStreamPlayer.new()
	music.stream = w
	music.volume_db = -8.0
	add_child(music)
	music.play()
	music.stream_paused = muted


func _play(name: String) -> void:
	if muted:
		return
	for p in players:
		if not p.playing:
			p.stream = sfx[name]
			p.play()
			return
	players[0].stream = sfx[name]
	players[0].play()


func _toggle_sound() -> void:
	muted = not muted
	if music:
		music.stream_paused = muted
