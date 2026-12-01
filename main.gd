extends Node2D
## JoanBlocks: puzzle de gemas que caen. Todo el juego vive en este script.

const COLS := 10
const ROWS := 22
const HID := 2
const VIS := 20
const LOCK := 500.0
const MAX_RESETS := 15
const CLEAR_MS := 380.0
const SCENE_SECS := 40.0
const FADE_SECS := 3.5
const SR := 22050
const ASR := 16000
const SAVE_PATH := "user://joanblocks.cfg"
const MOTES := 70

const SHAPES := {
	"I": [[0, 0, 0, 0], [1, 1, 1, 1], [0, 0, 0, 0], [0, 0, 0, 0]],
	"J": [[1, 0, 0], [1, 1, 1], [0, 0, 0]],
	"L": [[0, 0, 1], [1, 1, 1], [0, 0, 0]],
	"O": [[1, 1], [1, 1]],
	"S": [[0, 1, 1], [1, 1, 0], [0, 0, 0]],
	"T": [[0, 1, 0], [1, 1, 1], [0, 0, 0]],
	"Z": [[1, 1, 0], [0, 1, 1], [0, 0, 0]],
}
const TYPES := ["I", "O", "T", "S", "Z", "J", "L"]
const GRAY := Color("566074")
# Cada estilo: nombre, gemas (orden I O T S Z J L), acento, brillo, chispas, motas, opacidad del cristal y canción.
# El índice coincide con la escena del shader del fondo.
const THEMES := [
	{"name": "Lo-fi nocturno", "gems": ["9ad7e8", "f6d68e", "c3a6e8", "a8dcb0", "f2a1a8", "8fa8e0", "f5b98a"],
		"block": "matte", "trail": "smoke", "post": [Color(1.05, 0.98, 0.9), Color(0.06, 0.03, 0.08), 0.9, 1.02, 0.0008, 0.0, 0.05], "clear": "fade", "accent": Color("ffb88a"), "lit": 0.95, "spark": "snow", "glass": 0.45, "music": "res://music/lofi.mp3", "gain": 10.0,
		"mote": {"col": Color("ffd9a0"), "vel": Vector2(3, -5), "size": Vector2(1.0, 2.0), "shape": "dot", "sway": 6.0}},
	{"name": "Dark fantasy", "gems": ["6fd0ff", "d9a441", "9b3df0", "3fa86b", "d1243c", "3a4fd8", "d8692b"],
		"block": "obsidian", "trail": "fire", "post": [Color(1.06, 0.92, 0.9), Color(0.05, 0.0, 0.02), 0.85, 1.12, 0.001, 0.0, 0.04], "clear": "burn", "accent": Color("ff4b5c"), "lit": 1.05, "spark": "ember", "glass": 0.45, "music": "res://music/dark.ogg", "gain": 8.5,
		"mote": {"col": Color("1a0508"), "vel": Vector2(45, -4), "size": Vector2(4.0, 7.0), "shape": "bat", "sway": 25.0}},
	{"name": "Synthwave", "gems": ["00f0ff", "fff200", "bf40ff", "39ff14", "ff2079", "2e6bff", "ff8c00"],
		"block": "neon", "trail": "wire", "post": [Color(1.0, 0.95, 1.08), Color(0.04, 0.0, 0.08), 1.2, 1.08, 0.0016, 0.1, 0.03], "clear": "glitch", "accent": Color("ff4fd8"), "lit": 1.2, "spark": "star", "glass": 0.45, "music": "res://music/synthwave.ogg", "gain": -5.5,
		"mote": {"col": Color("ff9be8"), "vel": Vector2(0, -14), "size": Vector2(1.0, 2.0), "shape": "dot", "sway": 0.0}},
	{"name": "Japón samurái", "gems": ["7fd3c8", "e8c46a", "9c6bd1", "7fbf5a", "d8433c", "3f6fb5", "e88b4a"],
		"block": "lacquer", "trail": "petals", "post": [Color(1.04, 0.98, 0.95), Color(0.03, 0.01, 0.05), 1.0, 1.04, 0.0006, 0.0, 0.03], "clear": "slash", "accent": Color("ff7a6b"), "lit": 1.0, "spark": "petal", "glass": 0.5, "music": "res://music/samurai.ogg", "gain": 10.0,
		"mote": {"col": Color("ffc0d3"), "vel": Vector2(-28, 30), "size": Vector2(3.0, 5.0), "shape": "petal", "sway": 22.0}},
	{"name": "Manga", "gems": ["32c5ff", "ffd23f", "b65cff", "4cd964", "ff3b3b", "3a6bff", "ff8a2a"],
		"block": "cel", "trail": "speed", "post": [Color(1.0, 1.0, 1.0), Color(0.0, 0.0, 0.0), 1.0, 1.15, 0.0, 0.0, 0.03], "clear": "ink", "accent": Color("ff3b3b"), "lit": 1.05, "spark": "star", "glass": 0.72, "music": "res://music/manga.ogg", "gain": -3.5,
		"mote": {"col": Color("ff3b3b"), "vel": Vector2(0, -8), "size": Vector2(3.0, 6.0), "shape": "star4", "sway": 0.0}},
	{"name": "Cielo de ballenas", "gems": ["7fdcff", "ffe08a", "b9a6ff", "8fe3b0", "ff9eb5", "7fa6ff", "ffc28a"],
		"block": "cloud", "trail": "cloud", "post": [Color(1.02, 1.0, 1.03), Color(0.02, 0.03, 0.06), 1.05, 0.98, 0.0006, 0.0, 0.02], "clear": "puff", "accent": Color("6fb8ff"), "lit": 1.0, "spark": "snow", "glass": 0.62, "music": "res://music/whales.ogg", "gain": 0.0,
		"mote": {"col": Color("3c465c"), "vel": Vector2(38, -3), "size": Vector2(3.0, 6.0), "shape": "bird", "sway": 8.0}},
	{"name": "Espacio profundo", "gems": ["38d6ff", "ffd166", "c77dff", "5cf2a5", "ff4f8b", "4d6bff", "ff9f43"],
		"block": "crystal", "trail": "comet", "post": [Color(1.0, 1.0, 1.05), Color(0.02, 0.0, 0.05), 1.15, 1.1, 0.001, 0.0, 0.02], "clear": "warp", "accent": Color("c9a2ff"), "lit": 1.0, "spark": "star", "glass": 0.45, "music": "res://music/space.ogg", "gain": -5.0,
		"mote": {"col": Color("c8d4ff"), "vel": Vector2(6, -3), "size": Vector2(1.0, 2.2), "shape": "dot", "sway": 0.0}},
	{"name": "Abismo marino", "gems": ["3ef0e0", "f5e6c8", "8a7dff", "45e08a", "ff6f91", "2f7bff", "ffb067"],
		"block": "jelly", "trail": "bubbles", "post": [Color(0.95, 1.02, 1.08), Color(0.0, 0.03, 0.06), 1.1, 1.05, 0.0008, 0.0, 0.02], "clear": "pop", "accent": Color("6ff3ff"), "lit": 1.08, "spark": "bubble", "glass": 0.45, "music": "res://music/abyss.ogg", "gain": 0.0,
		"mote": {"col": Color("a8f0ff"), "vel": Vector2(0, -38), "size": Vector2(2.0, 5.5), "shape": "ring", "sway": 12.0}},
]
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
# acciones que se pueden reasignar, con su nombre en pantalla
const REMAP := [
	["left", "Mover a la izquierda"], ["right", "Mover a la derecha"], ["soft", "Caída suave"],
	["rot_cw", "Girar"], ["rot_ccw", "Girar al revés"], ["hard", "Caída rápida"],
	["hold", "Reservar"], ["pause", "Pausa"],
]
const DEFAULT_KEYS := {
	"left": [KEY_LEFT, KEY_A], "right": [KEY_RIGHT, KEY_D], "soft": [KEY_DOWN, KEY_S],
	"rot_cw": [KEY_UP, KEY_X, KEY_W], "rot_ccw": [KEY_Z, KEY_CTRL], "hard": [KEY_SPACE],
	"hold": [KEY_C, KEY_SHIFT], "pause": [KEY_P, KEY_ESCAPE], "start": [KEY_ENTER, KEY_KP_ENTER],
	"mute": [KEY_M], "bg": [KEY_B], "fullscreen": [KEY_F11],
}
const PAD_KEYS := {
	"left": [JOY_BUTTON_DPAD_LEFT], "right": [JOY_BUTTON_DPAD_RIGHT], "soft": [JOY_BUTTON_DPAD_DOWN],
	"hard": [JOY_BUTTON_DPAD_UP], "rot_cw": [JOY_BUTTON_A], "rot_ccw": [JOY_BUTTON_B],
	"hold": [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER], "pause": [JOY_BUTTON_START], "start": [JOY_BUTTON_START],
}
const KEY_GLYPHS := {"Left": "←", "Right": "→", "Up": "↑", "Down": "↓", "Space": "Espacio", "Escape": "Esc", "Ctrl": "Ctrl", "Shift": "Shift", "Enter": "Intro"}
const HELP := [
	["left right", "Mover"], ["soft", "Caída suave"], ["rot_cw", "Girar"], ["rot_ccw", "Girar al revés"],
	["hard", "Caída rápida"], ["hold", "Reservar"], ["pause", "Pausa"], ["mute", "Sonido"],
	["bg", "Cambiar estilo"], ["fullscreen", "Pantalla completa"],
]
# [id, nombre, descripción, oculto]
const ACH := [
	["first_line", "Primera línea", "Completa tu primera línea.", false],
	["quad", "Cuádruple", "Limpia cuatro líneas de golpe.", false],
	["b2b", "Doble impacto", "Encadena dos jugadas difíciles seguidas.", false],
	["tspin", "Giro maestro", "Haz un T-spin que limpie líneas.", false],
	["tspin3", "Triple giro", "Haz un T-spin triple.", false],
	["combo5", "Cadena", "Llega a un combo ×5.", false],
	["perfect", "Tabla rasa", "Deja el tablero completamente vacío.", false],
	["close", "Por los pelos", "Completa una línea con la pila a tres filas del techo.", false],
	["level10", "Velocista", "Alcanza el nivel 10.", false],
	["level15", "Supersónico", "Alcanza el nivel 15.", false],
	["level20", "Cumbre", "Alcanza el nivel 20.", false],
	["lines100", "Centenario", "Haz 100 líneas en una partida.", false],
	["score50k", "Cincuenta mil", "Consigue 50.000 puntos en una partida.", false],
	["score200k", "Leyenda", "Consigue 200.000 puntos en una partida.", false],
	["nohold", "Sin red", "Haz 40 líneas sin usar la reserva.", false],
	["tour", "Viajero", "Recorre todos los estilos en una misma partida.", false],
	["drops", "Martillo", "Haz 500 caídas rápidas en total.", false],
	["games", "Constante", "Juega 10 partidas.", false],
	["marathon", "Maratón", "Juega 10 minutos seguidos sin pausar.", true],
	["night", "Noctámbulo", "Empieza una partida entre la 1 y las 5 de la madrugada.", true],
	["phoenix", "Fénix", "Sal del peligro rojo y baja la pila hasta la mitad.", true],
	["patient", "Paciencia", "Haz 40 líneas sin usar la caída rápida.", true],
]
const DEFAULT_SETTINGS := {
	"das": 150.0, "arr": 35.0, "music": 0.8, "sfx": 0.9, "ambient": 0.7,
	"theme": -1, "shake": true, "fullscreen": false, "vibration": true,
	"ghost": true, "next": 5.0, "reduce": false, "colorblind": false, "lang": "es",
}
const TSPIN_PTS := [400, 800, 1200, 1600]       # sin líneas, simple, doble, triple
const TSPIN_MINI_PTS := [100, 200, 400, 400]
const TSPIN_NAMES := ["T-SPIN", "T-SPIN SIMPLE", "T-SPIN DOBLE", "T-SPIN TRIPLE"]
# Textos en inglés; la clave es el texto en español.
const EN := {
	"RESERVA": "HOLD", "SIGUIENTES": "NEXT", "CONTROLES": "CONTROLS", "PUNTOS": "SCORE",
	"NIVEL": "LEVEL", "LÍNEAS": "LINES", "RÉCORD": "BEST", "ESTILO": "STYLE",
	"Mover": "Move", "Caída suave": "Soft drop", "Girar": "Rotate", "Girar al revés": "Rotate back",
	"Caída rápida": "Hard drop", "Reservar": "Hold", "Pausa": "Pause", "Sonido": "Sound",
	"Cambiar estilo": "Change style", "Pantalla completa": "Fullscreen",
	"Mover a la izquierda": "Move left", "Mover a la derecha": "Move right",
	"Nebulosa": "Nebula", "Aurora boreal": "Northern lights", "Ocaso en mar abierto": "Sunset at sea",
	"Abismo marino": "Deep sea", "Ciudad bajo la lluvia": "City in the rain",
	"SIMPLE": "SINGLE", "DOBLE": "DOUBLE", "TRIPLE": "TRIPLE", "¡CUÁDRUPLE!": "QUAD!",
	"T-SPIN SIMPLE": "T-SPIN SINGLE", "T-SPIN DOBLE": "T-SPIN DOUBLE", "T-SPIN TRIPLE": "T-SPIN TRIPLE",
	"NIVEL %d": "LEVEL %d", "¡TABLERO LIMPIO!": "ALL CLEAR!",
	"PUZZLE DE GEMAS": "GEM PUZZLE", "Encaja las gemas que caen, completa líneas y aguanta la velocidad.": "Fit the falling gems, clear lines and keep up with the speed.",
	"JUGAR": "PLAY", "o pulsa Intro": "or press Enter", "EN PAUSA": "PAUSED", "PAUSA": "PAUSE",
	"Respira. El pozo te espera.": "Breathe. The well will wait.", "CONTINUAR": "RESUME", "o pulsa %s": "or press %s",
	"FIN DE LA PARTIDA": "GAME OVER", "REINTENTAR": "RETRY", "¡NUEVO RÉCORD!": "NEW RECORD!", "¡RÉCORD!": "RECORD!",
	"OTRA VEZ": "AGAIN", "AJUSTES": "SETTINGS", "LOGROS": "ACHIEVEMENTS", "PARTIDAS": "GAMES",
	"Tiempo": "Time", "piezas/s": "pieces/s", "Combo máx.": "Max combo", "Cuádruples": "Quads",
	"Líneas": "Lines", "Nivel": "Level", "Tu récord": "Your best", "a %s de tu récord": "%s short of your best",
	"CERRAR  (Esc)": "CLOSE  (Esc)", "SONIDO": "SOUND", "Música": "Music", "Efectos": "Effects",
	"Sonido de ambiente": "Ambient sound", "CONTROL": "CONTROL", "Retardo al mantener (DAS)": "Hold delay (DAS)",
	"Velocidad de repetición (ARR)": "Repeat rate (ARR)", "Vibración del mando": "Controller vibration",
	"PANTALLA": "DISPLAY", "JUEGO": "GAME", "Estilo": "Style", "Automático (cambia cada 40 s)": "Automatic (every 40 s)",
	"Vibración de pantalla": "Screen shake", "Pieza fantasma": "Ghost piece", "Piezas siguientes": "Next pieces",
	"Reducir efectos": "Reduce effects", "Modo daltónico (símbolos)": "Colour-blind mode (symbols)", "Idioma": "Language",
	"TECLAS  ·  pulsa una para cambiarla": "KEYS  ·  click one to change it", "Pulsa una tecla…": "Press a key…",
	"Restablecer teclas": "Reset keys", "Espacio": "Space", "Intro": "Enter", "LOGRO DESBLOQUEADO": "ACHIEVEMENT UNLOCKED", "Logro oculto": "Hidden achievement",
	"Sigue jugando para descubrirlo.": "Keep playing to discover it.", "MEJORES PARTIDAS": "TOP GAMES",
	"Puntos": "Score", "Fecha": "Date", "Aún no hay partidas.": "No games yet.",
	"Primera línea": "First line", "Completa tu primera línea.": "Clear your first line.",
	"Cuádruple": "Quad", "Limpia cuatro líneas de golpe.": "Clear four lines at once.",
	"Doble impacto": "Double impact", "Encadena dos jugadas difíciles seguidas.": "Chain two difficult clears in a row.",
	"Giro maestro": "Master spin", "Haz un T-spin que limpie líneas.": "Clear lines with a T-spin.",
	"Triple giro": "Triple spin", "Haz un T-spin triple.": "Land a T-spin triple.",
	"Cadena": "Chain", "Llega a un combo ×5.": "Reach a ×5 combo.",
	"Tabla rasa": "Clean slate", "Deja el tablero completamente vacío.": "Leave the board completely empty.",
	"Por los pelos": "By a hair", "Completa una línea con la pila a tres filas del techo.": "Clear a line with the stack three rows from the top.",
	"Velocista": "Sprinter", "Alcanza el nivel 10.": "Reach level 10.", "Supersónico": "Supersonic", "Alcanza el nivel 15.": "Reach level 15.",
	"Cumbre": "Summit", "Alcanza el nivel 20.": "Reach level 20.", "Centenario": "Centurion", "Haz 100 líneas en una partida.": "Clear 100 lines in one game.",
	"Cincuenta mil": "Fifty grand", "Consigue 50.000 puntos en una partida.": "Score 50,000 points in one game.",
	"Leyenda": "Legend", "Consigue 200.000 puntos en una partida.": "Score 200,000 points in one game.",
	"Sin red": "No safety net", "Haz 40 líneas sin usar la reserva.": "Clear 40 lines without using hold.",
	"Viajero": "Traveller", "Recorre todos los estilos en una misma partida.": "See every style in one game.",
	"Martillo": "Hammer", "Haz 500 caídas rápidas en total.": "Make 500 hard drops in total.",
	"Constante": "Dedicated", "Juega 10 partidas.": "Play 10 games.",
	"Maratón": "Marathon", "Juega 10 minutos seguidos sin pausar.": "Play 10 minutes straight without pausing.",
	"Noctámbulo": "Night owl", "Empieza una partida entre la 1 y las 5 de la madrugada.": "Start a game between 1 and 5 a.m.",
	"Fénix": "Phoenix", "Sal del peligro rojo y baja la pila hasta la mitad.": "Escape the red danger and bring the stack down to half.",
	"Paciencia": "Patience", "Haz 40 líneas sin usar la caída rápida.": "Clear 40 lines without hard drops.",
}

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
	var grav := 0.12
	var shape := "dot"
	var col: Color

class Mote:
	var pos: Vector2
	var vel: Vector2
	var prog := 0.0
	var dur := 4.0
	var size := 2.0
	var phase := 0.0
	var theme := 0

# --- partida ---
var board: Array = []
var cur: Piece = null
var hold := ""
var can_hold := true
var queue: Array = []
var score := 0
var shown_score := 0.0
var bumped_at := 0
var lines := 0
var level := 1
var combo := -1
var b2b := false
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
var hitstop := 0.0
var flash := 0.0
var over_row := -1
var over_t := 0.0
var parts: Array = []
var motes: Array = []
var trails: Array = []       # [Rect2, edad 0..1, Color]
var lock_cells: Array = []   # celdas de la última pieza asentada
var lock_glow := 0.0
var sparkles: Array = []     # [Vector2, edad 0..1, tamaño]
var sparkle_t := 0.0
var sweep_t := 0.0
var danger := 0.0
var heart_t := 0.0
var muted := false
var run_held := false
var run_themes := {}
var run_dropped := false     # usó la caída rápida
var run_pieces := 0
var run_time := 0.0          # segundos jugados (sin pausas)
var run_streak := 0.0        # segundos seguidos sin pausar
var run_max_combo := 0
var run_quads := 0
var run_tspins := 0
var run_in_danger := false
var last_rot := false        # la última acción fue un giro (requisito del T-spin)
var last_kick := 0
var last_entry := -1         # posición de la última partida en el historial

# --- guardado ---
var settings := {}
var keys := {}
var unlocked := {}
var stats := {"drops": 0, "games": 0}
var history: Array = []      # las 10 mejores: {score, lines, level, theme, date}

# --- presentación ---
var cell := 40.0
var mcell := 24.0
var board_pos := Vector2.ZERO
var hold_center := Vector2.ZERO
var next_origin := Vector2.ZERO
var gem_tex: Array = []
var gray_tex: ImageTexture
var view: Node2D
var fx: Node2D
var amb: Node2D
var bg_vp: SubViewport
var bg_rect: ColorRect
var bg_tex: TextureRect
var bg_mat: ShaderMaterial
var bg_time := 0.0
var bg_pulse := 0.0
var scene_a := 0
var scene_b := 0
var scene_clock := 0.0
var fading := false
var fade_t := 0.0
var bg_mix := 0.0
var panels := {}
var ui := {}
var font: SystemFont
var ov: Control
var ui_root: Control
var ui_theme: Theme
var modal: Control = null
var modal_closed_at := -1
var rebinding := ""
var rebind_btn: Button = null
var toasts: Array = []
var toast_busy := false
var sfx := {}
var players: Array = []
var music_p: Array = []
var amb_p: Array = []
var asset_task := -1
var post_mat: ShaderMaterial
var shock_t := 2.0
var shock_at := Vector2.ZERO
var shock_power := 0.0
var music_lp: AudioEffectLowPassFilter
var intro_on := false


func _ready() -> void:
	randomize()
	_self_check()
	_load_save()
	_setup_buses()
	_setup_input()
	font = SystemFont.new()
	font.font_names = PackedStringArray(["Bahnschrift", "Segoe UI", "Arial"])
	font.font_weight = 600
	scene_a = settings["theme"] if settings["theme"] >= 0 else randi() % THEMES.size()
	scene_b = scene_a
	_build_background()
	_build_env()
	amb = Node2D.new()  # mezcla normal: hay motas oscuras (murciélagos, pájaros)
	add_child(amb)
	amb.draw.connect(_draw_amb)
	for i in THEMES.size():
		gem_tex.append({})
		music_p.append(null)
		amb_p.append(null)
	for k in ["well", "hold", "stats", "next", "help"]:
		panels[k] = _glass_panel(0.5 if k == "well" else 0.45)
	view = Node2D.new()
	view.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(view)
	view.draw.connect(_draw_view)
	fx = _additive_layer(_draw_fx)
	gray_tex = ImageTexture.create_from_image(_gem_image(GRAY, 96))
	_gems_ready(scene_a, _theme_images(scene_a))
	_build_ui()
	_build_overlay()
	_build_ui_layer()
	_build_post()
	_build_audio()
	board = _new_board()
	_demo_stack()
	get_viewport().size_changed.connect(_layout)
	_layout()
	for i in MOTES:
		var mo := Mote.new()
		_respawn_mote(mo)
		mo.prog = randf()
		motes.append(mo)
	_show_scene_name()
	_apply_accent(THEMES[scene_a]["accent"])
	_apply_settings()
	_show_overlay("menu")
	_intro()
	# el resto de ambientes (gemas, música y sonido de fondo) se genera en segundo plano
	asset_task = WorkerThreadPool.add_task(_gen_assets)


func _intro() -> void:
	# pantalla de marca al arrancar: la gema y el nombre aparecen y se funden con el menú
	intro_on = true
	var layer := CanvasLayer.new()
	layer.layer = 20
	add_child(layer)
	var bg := ColorRect.new()
	bg.color = Color(0.02, 0.03, 0.05, 1)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(center)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 14)
	center.add_child(v)
	var icon := TextureRect.new()
	icon.texture = load("res://icon.png")
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(120, 120)
	v.add_child(icon)
	var title := _label("JOANBLOCKS", 76, Color(0.92, 0.96, 1.0), v)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var sub := _label(_t("PUZZLE DE GEMAS"), 15, THEMES[scene_a]["accent"], v)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(center, "modulate:a", 1.0, 0.6)
	tw.tween_interval(0.9)
	tw.tween_property(center, "modulate:a", 0.0, 0.4)
	tw.parallel().tween_property(bg, "modulate:a", 0.0, 0.7)
	tw.tween_callback(func():
		layer.queue_free()
		intro_on = false)


func _exit_tree() -> void:
	if asset_task >= 0:
		WorkerThreadPool.wait_for_task_completion(asset_task)


func _self_check() -> void:
	# cuatro giros devuelven la pieza original; tablas de patadas completas
	for t in SHAPES:
		var m: Array = SHAPES[t]
		for i in 4:
			m = _rot(m, 1)
		assert(m == SHAPES[t], "rotación " + t)
	assert(K_I.size() == 8 and K_JLSTZ.size() == 8, "tablas SRS")
	for th in THEMES:
		assert(th["gems"].size() == TYPES.size(), "paleta " + th["name"])


# ================= guardado =================

func _load_save() -> void:
	var cfg := ConfigFile.new()
	var ok := cfg.load(SAVE_PATH) == OK
	best = int(cfg.get_value("lithos", "best", 0)) if ok else 0
	settings = DEFAULT_SETTINGS.duplicate()
	keys = DEFAULT_KEYS.duplicate(true)
	if not ok:
		return
	for k in DEFAULT_SETTINGS:
		settings[k] = cfg.get_value("settings", k, DEFAULT_SETTINGS[k])
	for a in REMAP:
		var saved = cfg.get_value("keys", a[0], [])
		if saved is Array and not saved.is_empty():
			keys[a[0]] = saved
	for a in ACH:
		if cfg.get_value("ach", a[0], false):
			unlocked[a[0]] = true
	for k in stats:
		stats[k] = int(cfg.get_value("stats", k, 0))
	var h = cfg.get_value("history", "games", [])
	if h is Array:
		history = h


func _save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("lithos", "best", best)
	cfg.set_value("history", "games", history)
	for k in settings:
		cfg.set_value("settings", k, settings[k])
	for a in REMAP:
		cfg.set_value("keys", a[0], keys[a[0]])
	for id in unlocked:
		cfg.set_value("ach", id, true)
	for k in stats:
		cfg.set_value("stats", k, stats[k])
	cfg.save(SAVE_PATH)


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


func _top_row() -> int:
	for r in range(HID, ROWS):
		if board[r].count("") != COLS:
			return r
	return ROWS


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
	last_rot = false
	_on_moved()
	return true


func _rotate(d: int) -> void:
	if cur == null or cur.t == "O":
		return
	var nr := (cur.r + d + 4) % 4
	var m2 := _rot(cur.m, d)
	var kicks: Array = (K_I if cur.t == "I" else K_JLSTZ)[str(cur.r) + str(nr)]
	for ki in kicks.size():
		var k: Array = kicks[ki]
		if _fits(m2, cur.x + k[0], cur.y - k[1]):
			cur.m = m2
			cur.r = nr
			cur.x += k[0]
			cur.y -= k[1]
			last_rot = true
			last_kick = ki
			_on_moved()
			_play("rotate")
			return


func _tspin_kind() -> int:
	# regla de las tres esquinas: 0 = no, 1 = mini, 2 = T-spin completo
	if cur.t != "T" or not last_rot:
		return 0
	var corners := [Vector2i(0, 0), Vector2i(2, 0), Vector2i(2, 2), Vector2i(0, 2)]  # sup-izq, sup-der, inf-der, inf-izq
	var filled := []
	for c in corners:
		var bx: int = cur.x + c.x
		var by: int = cur.y + c.y
		filled.append(bx < 0 or bx >= COLS or by >= ROWS or (by >= 0 and board[by][bx] != ""))
	if filled.count(true) < 3:
		return 0
	# las dos esquinas del lado al que apunta la T
	var front: Array = [[0, 1], [1, 2], [2, 3], [3, 0]][cur.r]
	if (filled[front[0]] and filled[front[1]]) or last_kick == 4:
		return 2
	return 1


func _hard_drop() -> void:
	if cur == null:
		return
	var from_y := cur.y
	var d := 0
	while _fits(cur.m, cur.x, cur.y + 1):
		cur.y += 1
		d += 1
	score += 2 * d
	shake = 5.0 + minf(d, 18.0) * 0.25
	_play("hard")
	_rumble(0.35, 0.1, 0.08)
	_shock(_cell_center(cur.x + 1, cur.y + 2), 0.008)
	run_dropped = true
	if d > 0:
		last_rot = false
	stats["drops"] += 1
	if stats["drops"] >= 500:
		_unlock("drops")
	var col := _piece_color(cur.t)
	# estela: una columna de luz por cada columna de la pieza, desde donde estaba hasta donde cae
	var tops := {}
	for c in _cells(cur, cur.y):
		tops[c.x] = mini(tops.get(c.x, 99), c.y)
		_burst(_cell_center(c.x, c.y) + Vector2(0, cell * 0.5), col, 3, 0.7)
	if d > 0:
		for x in tops:
			var y1 := maxi(HID, from_y + (tops[x] - cur.y))
			var y2: int = tops[x]
			if y2 > y1:
				trails.append([Rect2(board_pos + Vector2(x * cell, (y1 - HID) * cell), Vector2(cell, (y2 - y1) * cell)), 0.0, col])
	_lock()


func _do_hold() -> void:
	if cur == null or not can_hold:
		return
	var t := cur.t
	cur = _spawn(hold) if hold != "" else _spawn(_next_type())
	hold = t
	can_hold = false
	run_held = true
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
	var spin := _tspin_kind()
	lock_cells = _cells(cur, cur.y)
	lock_glow = 1.0
	run_pieces += 1
	for c in lock_cells:
		if c.y >= 0:
			board[c.y][c.x] = cur.t
		if c.y >= HID:
			above = false
	_play("lock")
	var spin_at := _cell_center(cur.x + 1, cur.y + 1)
	cur = null
	if above:
		_game_over()
		return
	var rows := []
	for r in ROWS:
		if not board[r].has(""):
			rows.append(r)
	var n := rows.size()
	var accent: Color = THEMES[scene_a]["accent"]
	if spin > 0:
		# T-spin: puntos propios, cuenten o no líneas
		var name: String = TSPIN_NAMES[n] if spin == 2 else ("T-SPIN MINI" if n == 0 else "MINI " + _t(TSPIN_NAMES[n]))
		_pop(_t(name), Color("d18bff").lerp(accent, 0.3), 0.0, -cell * 1.8)
		_play("tspin")
		_rumble(0.4, 0.5, 0.25)
		for i in 14:
			_burst(spin_at, Color("d18bff"), 1, 1.4)
		if n == 0:
			score += (TSPIN_PTS[0] if spin == 2 else TSPIN_MINI_PTS[0]) * level
	if n == 0:
		combo = -1
		_spawn_next()
		return
	if _top_row() <= HID + 2:
		_unlock("close")
	combo += 1
	run_max_combo = maxi(run_max_combo, combo + 1)
	var gain: int = [0, 100, 300, 500, 800][n] * level
	if spin == 2:
		gain = TSPIN_PTS[n] * level
		run_tspins += 1
		_unlock("tspin")
		if n == 3:
			_unlock("tspin3")
	elif spin == 1:
		gain = TSPIN_MINI_PTS[n] * level
		run_tspins += 1
	if n == 4:
		run_quads += 1
	# jugada difícil: cuádruple o T-spin con líneas; dos seguidas valen ×1,5
	var difficult := n == 4 or spin > 0
	var back_to_back := difficult and b2b
	if back_to_back:
		gain = int(gain * 1.5)
	b2b = difficult
	score += gain + (50 * combo * level if combo > 0 else 0)
	lines += n
	# cada combo sube el tono: la cadena suena cada vez más alta
	_play("clear%d" % n, 1.0 + 0.06 * maxi(combo, 0))
	if spin == 0:
		_pop(_t(NAMES[n]), GLOWS[n].lerp(accent, 0.35), 0.0)
	if back_to_back:
		_pop("BACK-TO-BACK", accent, 0.15, cell * 0.9)
	elif combo > 0:
		_pop("COMBO ×%d" % (combo + 1), Color("ff8fd0").lerp(accent, 0.3), 0.25, cell * 0.9)
	if n == 4:
		_rumble(0.6, 0.8, 0.35)
	var nl := mini(20, 1 + lines / 10)
	if nl > level:
		level = nl
		get_tree().create_timer(0.25).timeout.connect(_play.bind("level"))
		_pop(_t("NIVEL %d") % level, Color("ffd56b"), 0.5, -cell * 0.9)
	for r in rows:
		for c in COLS:
			_burst(_cell_center(c, r), _piece_color(board[r][c]), 5 if n < 4 else 8, 1.2 if n < 4 else 1.7)
	flash = 0.25 * n
	bg_pulse = 0.18 * n
	_shock(_cell_center(COLS / 2, rows[rows.size() / 2]), 0.012 * n + (0.02 if n == 4 or spin > 0 else 0.0))
	if n == 4:
		shake = 14.0
		hitstop = 90.0
	clearing = true
	clear_rows = rows
	clear_t = 0.0
	# logros de la jugada
	_unlock("first_line")
	if n == 4:
		_unlock("quad")
	if back_to_back:
		_unlock("b2b")
	if combo + 1 >= 5:
		_unlock("combo5")
	if lines >= 100:
		_unlock("lines100")
	if lines >= 40 and not run_held:
		_unlock("nohold")
	if lines >= 40 and not run_dropped:
		_unlock("patient")
	for lv in [10, 15, 20]:
		if level >= lv:
			_unlock("level%d" % lv)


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
	if _top_row() == ROWS:
		score += 2000 * level
		_pop(_t("¡TABLERO LIMPIO!"), THEMES[scene_a]["accent"], 0.0, -cell * 2.0)
		_rumble(0.7, 0.9, 0.5)
		_play("level")
		_unlock("perfect")
		flash = 1.2
		bg_pulse = 1.0
		hitstop = 120.0
		for i in 40:
			_burst(board_pos + Vector2(randf() * COLS * cell, randf() * VIS * cell), _piece_color(TYPES[i % 7]), 2, 1.5)
	_spawn_next()


func _start() -> void:
	board = _new_board()
	queue = []
	_refill()
	_refill()
	hold = ""
	score = 0
	shown_score = 0.0
	bumped_at = 0
	lines = 0
	level = 1
	combo = -1
	b2b = false
	run_held = false
	run_dropped = false
	run_pieces = 0
	run_time = 0.0
	run_streak = 0.0
	run_max_combo = 0
	run_quads = 0
	run_tspins = 0
	run_in_danger = false
	last_rot = false
	last_entry = -1
	run_themes = {scene_a: true}
	var hour: int = Time.get_datetime_dict_from_system()["hour"]
	if hour >= 1 and hour < 5:
		_unlock("night")
	parts.clear()
	trails.clear()
	lock_cells = []
	clearing = false
	soft = false
	das_dir = 0
	over_row = -1
	state = "playing"
	ov.visible = false
	stats["games"] += 1
	if stats["games"] >= 10:
		_unlock("games")
	_spawn_next()


func _game_over() -> void:
	if state == "over":
		return
	state = "over"
	cur = null
	over_row = ROWS - 1
	over_t = 0.0
	_play("over")
	_rumble(0.5, 0.6, 0.5)
	var prev_best := best
	var record := score > best
	if record:
		best = score
	# historial de las 10 mejores partidas
	var entry := {"score": score, "lines": lines, "level": level, "theme": scene_a,
		"date": Time.get_datetime_string_from_system(false, true).substr(0, 16)}
	history.append(entry)
	history.sort_custom(func(a, b): return int(a["score"]) > int(b["score"]))
	history = history.slice(0, 10)
	last_entry = history.find(entry)
	ui["prev_best"] = prev_best
	_save()
	get_tree().create_timer(0.9).timeout.connect(_show_overlay.bind("record" if record else "over"))


func _toggle_pause() -> void:
	if state == "playing":
		state = "paused"
		run_streak = 0.0
		_show_overlay("paused")
	elif state == "paused":
		state = "playing"
		ov.visible = false
	soft = false
	das_dir = 0


func _demo_stack() -> void:
	# pantalla de inicio: una pila de muestra detrás del menú
	for r in range(ROWS - 7, ROWS):
		var gap := randi() % COLS
		for c in COLS:
			if c != gap and randf() < 0.55 + (r - ROWS + 7) * 0.07:
				board[r][c] = TYPES[randi() % TYPES.size()]


# ================= bucle =================

func _process(delta: float) -> void:
	var dt := minf(delta, 0.05) * 1000.0
	var input_free := modal == null and not intro_on and Engine.get_process_frames() != modal_closed_at
	if input_free:
		if Input.is_action_just_pressed("mute"):
			_toggle_sound()
		if Input.is_action_just_pressed("bg"):
			_next_scene()
			if settings["theme"] >= 0:
				settings["theme"] = scene_b
				_save()
		if Input.is_action_just_pressed("fullscreen"):
			settings["fullscreen"] = not settings["fullscreen"]
			_apply_settings()
			_save()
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
	# pausa de impacto: un instante congelado tras los golpes grandes
	if hitstop > 0.0:
		hitstop -= dt
	else:
		_update(dt)
	_update_parts(dt)
	_update_motes(delta)
	_update_life(delta)
	_update_background(delta)
	for tr in trails:
		tr[1] += dt / 480.0
	trails = trails.filter(func(tr): return tr[1] < 1.0)
	lock_glow = maxf(0.0, lock_glow - dt / 160.0)
	flash = maxf(0.0, flash - dt / 400.0)
	if shake > 0.3 and settings["shake"]:
		shake_off = Vector2(randf_range(-0.5, 0.5) * shake, shake * 0.35 + randf_range(-0.25, 0.25) * shake)
		shake *= 0.85
	else:
		shake = 0.0
		shake_off = Vector2.ZERO
	view.queue_redraw()
	fx.queue_redraw()
	amb.queue_redraw()
	_update_hud(delta)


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
	run_time += dt / 1000.0
	run_streak += dt / 1000.0
	if run_streak >= 600.0:
		_unlock("marathon")
	if clearing:
		clear_t += dt
		if clear_t >= CLEAR_MS:
			_finish_clear()
		return
	if cur == null:
		return
	if das_dir != 0:
		das_t += dt
		if das_t >= float(settings["das"]):
			arr_t += dt
			var arr := maxf(1.0, float(settings["arr"]))
			while arr_t >= arr:
				arr_t -= arr
				if not _move(das_dir):
					arr_t = 0.0
					break
	var g := minf(_gravity(), 33.0) if soft else _gravity()
	drop_acc += dt
	while drop_acc >= g:
		drop_acc -= g
		if _fits(cur.m, cur.x, cur.y + 1):
			cur.y += 1
			last_rot = false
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


func _update_life(delta: float) -> void:
	# peligro: cuanto más cerca del techo, más roja la pantalla y más rápido late el corazón
	var target := 0.0
	if state == "playing":
		target = clampf(float(HID + 7 - _top_row()) / 6.0, 0.0, 1.0)
	danger = lerpf(danger, target, minf(1.0, delta * 3.0))
	if state == "playing":
		if danger > 0.8:
			run_in_danger = true
		elif run_in_danger and _top_row() >= HID + VIS / 2:
			_unlock("phoenix")
			run_in_danger = false
	if state == "playing" and danger > 0.35:
		heart_t -= delta
		if heart_t <= 0.0:
			heart_t = 1.0 - 0.45 * danger
			_play("heart")
			_rumble(0.0, 0.3 * danger, 0.12)
	# barrido de luz que recorre la pila cada pocos segundos
	sweep_t += delta
	if sweep_t > 7.0:
		sweep_t = 0.0
	# destellos sueltos sobre gemas asentadas
	sparkle_t -= delta
	if sparkle_t <= 0.0 and not settings["reduce"]:
		sparkle_t = randf_range(0.15, 0.45)
		var filled := []
		for r in range(HID, ROWS):
			for c in COLS:
				if board[r][c] != "" and board[r][c] != "X":
					filled.append(Vector2i(c, r))
		if not filled.is_empty():
			var p: Vector2i = filled[randi() % filled.size()]
			var at := board_pos + Vector2(p.x * cell + randf_range(0.2, 0.8) * cell, (p.y - HID) * cell + randf_range(0.2, 0.6) * cell)
			sparkles.append([at, 0.0, randf_range(0.18, 0.32) * cell])
	for sp in sparkles:
		sp[1] += delta / 0.6
	sparkles = sparkles.filter(func(sp): return sp[1] < 1.0)
	bg_pulse = maxf(0.0, bg_pulse - delta * 1.2)
	# música apagada en pausa o con un menú abierto; con peligro se va cerrando poco a poco
	var cut := 20000.0
	if state == "paused" or modal != null:
		cut = 700.0
	elif state == "playing":
		cut = lerpf(20000.0, 2200.0, danger)
	music_lp.cutoff_hz = lerpf(music_lp.cutoff_hz, cut, minf(1.0, delta * 4.0))


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and state == "playing":
		_toggle_pause()


# ================= dibujo =================

func _cell_center(c: int, r: int) -> Vector2:
	return board_pos + Vector2((c + 0.5) * cell, (r - HID + 0.5) * cell)


func _piece_color(t: String) -> Color:
	if t == "X" or t == "":
		return GRAY
	return Color(THEMES[scene_a]["gems"][TYPES.find(t)])


func _gem(t: String, r: Rect2, mod := Color.WHITE) -> void:
	# pinta la gema del ambiente actual y, durante el fundido, la del siguiente encima
	if t == "X":
		view.draw_texture_rect(gray_tex, r, false, mod)
		return
	var la: float = THEMES[scene_a]["lit"]
	view.draw_texture_rect(gem_tex[scene_a][t], r, false, Color(mod.r * la, mod.g * la, mod.b * la, mod.a))
	if bg_mix > 0.0 and gem_tex[scene_b].has(t):
		var lb: float = THEMES[scene_b]["lit"]
		view.draw_texture_rect(gem_tex[scene_b][t], r, false, Color(mod.r * lb, mod.g * lb, mod.b * lb, mod.a * bg_mix))
	if settings["colorblind"]:
		_draw_symbol(t, r, mod.a)


func _draw_symbol(t: String, r: Rect2, alpha: float) -> void:
	# una forma distinta por pieza para no depender del color
	var c := r.get_center()
	var s := r.size.x * 0.2
	var col := Color(1, 1, 1, 0.7 * alpha)
	var sh := Color(0, 0, 0, 0.35 * alpha)
	var w := maxf(1.5, r.size.x * 0.07)
	for pass_i in 2:
		var o := Vector2(1, 1) if pass_i == 0 else Vector2.ZERO
		var cc := sh if pass_i == 0 else col
		match t:
			"I": view.draw_line(c + o - Vector2(s, 0), c + o + Vector2(s, 0), cc, w)
			"O": view.draw_arc(c + o, s * 0.8, 0.0, TAU, 16, cc, w)
			"T": view.draw_polyline(PackedVector2Array([c + o + Vector2(0, -s), c + o + Vector2(s, s * 0.8), c + o + Vector2(-s, s * 0.8), c + o + Vector2(0, -s)]), cc, w)
			"S": view.draw_polyline(PackedVector2Array([c + o + Vector2(0, -s), c + o + Vector2(s, 0), c + o + Vector2(0, s), c + o + Vector2(-s, 0), c + o + Vector2(0, -s)]), cc, w)
			"Z":
				view.draw_line(c + o + Vector2(-s, -s), c + o + Vector2(s, s), cc, w)
				view.draw_line(c + o + Vector2(s, -s), c + o + Vector2(-s, s), cc, w)
			"J": view.draw_rect(Rect2(c + o - Vector2(s, s) * 0.75, Vector2(s, s) * 1.5), cc, false, w)
			"L":
				view.draw_line(c + o + Vector2(0, -s), c + o + Vector2(0, s), cc, w)
				view.draw_line(c + o + Vector2(-s, 0), c + o + Vector2(s, 0), cc, w)


func _draw_view() -> void:
	var o := board_pos + shake_off
	var s := cell
	var w := COLS * s
	var h := VIS * s
	view.draw_rect(Rect2(o, Vector2(w, h)), Color(0.03, 0.045, 0.09, 0.35))
	var grid := Color(THEMES[scene_a]["accent"], 0.05)
	for c in range(1, COLS):
		view.draw_line(o + Vector2(c * s, 0), o + Vector2(c * s, h), grid, 1.0)
	for r in range(1, VIS):
		view.draw_line(o + Vector2(0, r * s), o + Vector2(w, r * s), grid, 1.0)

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
				_clear_cell(t, Rect2(o + Vector2(c * s, y), Vector2(s, s)), k, c, r)
			else:
				_gem(t, Rect2(o + Vector2(c * s, y), Vector2(s, s)))
		if clr:
			_clear_row(Rect2(o + Vector2(0, y), Vector2(w, s)), k)

	_draw_trails(shake_off)
	if cur != null and state != "over":
		var col := _piece_color(cur.t)
		var gy := cur.y
		while _fits(cur.m, cur.x, gy + 1):
			gy += 1
		for c in (_cells(cur, gy) if settings["ghost"] else []):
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
				_gem(cur.t, Rect2(o + Vector2(c.x * s, (c.y - HID) * s), Vector2(s, s)), Color(1.3, 1.3, 1.3, a))

	if hold != "":
		_draw_mini(hold, hold_center, mcell, 1.0 if can_hold else 0.35)
	if state != "menu":
		for i in mini(int(settings["next"]), queue.size()):
			_draw_mini(queue[i], next_origin + Vector2(0, (i + 0.5) * mcell * 3.0), mcell * (1.0 if i == 0 else 0.85), 1.0 if i == 0 else 0.8)


func _draw_trails(o: Vector2) -> void:
	# estela de la caída rápida: cada estilo deja su propio rastro a lo largo del recorrido
	var style: String = THEMES[scene_a]["trail"]
	for tr in trails:
		var r: Rect2 = tr[0]
		r.position += o
		var tc: Color = tr[2]
		var age: float = tr[1]
		var life := 1.0 - age
		var sd0 := r.position.x * 0.13
		var cx := r.get_center().x
		var steps := maxi(1, int(r.size.y / (cell * 0.5)))
		match style:
			"smoke":  # lo-fi: humo cálido que se ondula y se disipa
				for i in steps * 3:
					var t := float(i) / (steps * 3)
					var y := r.position.y + r.size.y * t - age * cell * 0.5
					var x := cx + sin(t * 7.0 + age * 5.0 + sd0) * cell * 0.3 * (0.3 + age) + (_hash2(sd0, i) - 0.5) * cell * 0.3
					view.draw_circle(Vector2(x, y), cell * (0.25 + 0.4 * age) * (0.4 + 0.6 * t) * (0.7 + 0.6 * _hash2(i, sd0)), Color(0.95, 0.85, 0.78, 0.09 * life * t))
			"fire":  # dark fantasy: lengua de fuego de rojo a amarillo
				var w := r.size.x * (0.75 - 0.3 * age)
				var flick := sin(Time.get_ticks_msec() * 0.03 + sd0) * cell * 0.08
				var x0 := cx - w / 2.0
				view.draw_polygon(PackedVector2Array([Vector2(cx + flick, r.position.y), Vector2(x0 + w, r.end.y), Vector2(x0, r.end.y)]),
					PackedColorArray([Color(2.5, 0.4, 0.1, 0.0), Color(3.0, 1.4, 0.3, 0.8 * life), Color(3.0, 1.4, 0.3, 0.8 * life)]))
				view.draw_polygon(PackedVector2Array([Vector2(cx - flick, r.position.y + r.size.y * 0.4), Vector2(cx + w * 0.3, r.end.y), Vector2(cx - w * 0.3, r.end.y)]),
					PackedColorArray([Color(3.0, 2.0, 0.6, 0.0), Color(3.5, 3.0, 1.2, 0.9 * life), Color(3.5, 3.0, 1.2, 0.9 * life)]))
			"wire":  # synthwave: copias del contorno en neón, cian y magenta
				var n := int(r.size.y / cell)
				for i in n:
					var y := r.end.y - (i + 1) * cell
					var neon := Color(0.3, 2.2, 2.4) if i % 2 == 0 else Color(2.4, 0.3, 2.2)
					neon.a = life * (1.0 - float(i) / maxf(1.0, n)) * 0.9
					view.draw_rect(Rect2(Vector2(r.position.x + 3, y + 3), Vector2(cell - 6, cell - 6)), neon, false, 2.0)
			"petals":  # samurái: trazo de tinta roja y pétalos que se esparcen
				view.draw_line(Vector2(cx, r.position.y), Vector2(cx, r.end.y), Color(0.55, 0.05, 0.05, 0.7 * life), cell * 0.18 * life)
				for i in steps:
					var t := float(i) / steps
					var px := cx + (_hash2(sd0, i) - 0.5) * cell * (0.6 + 1.6 * age)
					var py := r.position.y + r.size.y * t + age * cell * 0.6
					var rot := _hash2(i, sd0) * TAU + age * 4.0
					var pts := PackedVector2Array()
					for k in 6:
						var ang := TAU * k / 6.0
						pts.append(Vector2(px, py) + Vector2(cos(ang) * cell * 0.13, sin(ang) * cell * 0.07).rotated(rot))
					view.draw_colored_polygon(pts, Color(1.0, 0.72, 0.82, life))
			"speed":  # manga: líneas de velocidad blancas y negras
				for i in 5:
					var lx := r.position.x + cell * (0.15 + 0.17 * i)
					var ln := r.size.y * (0.4 + 0.6 * _hash2(sd0, i))
					var lc := Color(0.02, 0.02, 0.03, 0.9 * life) if i % 2 == 0 else Color(3, 3, 3, 0.9 * life)
					view.draw_line(Vector2(lx, r.end.y - ln), Vector2(lx, r.end.y), lc, 2.5 if i % 2 == 0 else 1.5)
			"cloud":  # ballenas: nubecitas blancas que se hinchan
				var nc := maxi(2, steps / 2)
				for i in nc:
					var t := float(i) / nc
					var y := r.position.y + r.size.y * t + (_hash2(i, sd0) - 0.5) * cell * 0.4
					for k in 4:
						var off := Vector2((_hash2(sd0 + k, i) - 0.5) * cell * 0.7, (_hash2(i + k, sd0) - 0.5) * cell * 0.3)
						view.draw_circle(Vector2(cx, y) + off, cell * (0.22 + 0.25 * age) * (0.6 + 0.4 * t), Color(1.25, 1.25, 1.3, 0.16 * life * t))
			"comet":  # espacio: cola de cometa con polvo de estrellas
				var w := r.size.x * 0.3 * life
				view.draw_polygon(PackedVector2Array([Vector2(cx, r.position.y), Vector2(cx + w / 2.0, r.end.y), Vector2(cx - w / 2.0, r.end.y)]),
					PackedColorArray([Color(1.2, 1.2, 2.0, 0.0), Color(1.4, 1.3, 2.0, 0.55 * life), Color(1.4, 1.3, 2.0, 0.55 * life)]))
				for i in steps * 2:
					var sx := cx + (_hash2(sd0, i) - 0.5) * cell * 0.9
					var sy := r.position.y + r.size.y * _hash2(i, sd0)
					view.draw_circle(Vector2(sx, sy), 1.6, Color(3, 3, 3, life * _hash2(i, i + sd0)))
			"bubbles":  # abismo: burbujas que suben por el camino
				for i in steps:
					var t := float(i) / steps
					var bx := cx + (_hash2(sd0, i) - 0.5) * cell * 0.6 + sin(age * 8.0 + i) * cell * 0.08
					var by := r.position.y + r.size.y * t - age * cell * 1.2
					var br := cell * (0.06 + 0.1 * _hash2(i, sd0))
					view.draw_arc(Vector2(bx, by), br, 0.0, TAU, 12, Color(1.2, 2.0, 2.2, 0.8 * life), 1.5)
			_:
				var hot := Color(tc.r * 1.8, tc.g * 1.8, tc.b * 1.8, life * 0.55)
				view.draw_rect(r, hot)


func _clear_cell(t: String, r: Rect2, k: float, c: int, row: int) -> void:
	# cada estilo deshace la línea a su manera (k va de 0 a 1 durante la animación)
	var s := r.size.x
	var ctr := r.get_center()
	match THEMES[scene_a]["clear"]:
		"fade":  # lo-fi: se apaga suave y cae un poco
			_gem(t, Rect2(r.position + Vector2(0, s * 0.3 * k), r.size), Color(1.2, 1.1, 1.0, 1.0 - k))
		"burn":  # dark fantasy: se pone al rojo y se consume de arriba abajo
			var hh := s * (1.0 - k)
			_gem(t, Rect2(r.position + Vector2(0, s - hh), Vector2(s, hh)), Color(1.0 + 2.5 * k, 1.0 + 0.6 * k, 1.0 - 0.6 * k, 1.0))
		"glitch":  # synthwave: saltos horizontales con copias cian y magenta
			var jx := (_hash2(c * 7.0 + row, floor(k * 12.0)) - 0.5) * s * 0.9 * k
			var a := 1.0 - k * k
			_gem(t, Rect2(r.position + Vector2(jx - 4.0 * k * s / 10.0, 0), r.size), Color(0.2, 2.0, 2.0, a * 0.5))
			_gem(t, Rect2(r.position + Vector2(jx + 4.0 * k * s / 10.0, 0), r.size), Color(2.0, 0.2, 2.0, a * 0.5))
			_gem(t, Rect2(r.position + Vector2(jx, 0), r.size), Color(1.4, 1.4, 1.4, a))
		"slash":  # samurái: un tajo cruza la fila y cada bloque se parte en dos
			if k < 0.35:
				_gem(t, r, Color(1.2, 1.2, 1.2))
			else:
				var kk := (k - 0.35) / 0.65
				var tex: Texture2D = gem_tex[scene_a][t]
				var half := tex.get_size() * Vector2(1.0, 0.5)
				var mod := Color(1.3, 1.3, 1.3, 1.0 - kk)
				view.draw_texture_rect_region(tex, Rect2(r.position + Vector2(-s * 0.15 * kk, -s * 0.6 * kk), Vector2(s, s * 0.5)), Rect2(Vector2.ZERO, half), mod)
				view.draw_texture_rect_region(tex, Rect2(r.position + Vector2(s * 0.15 * kk, s * 0.5 + s * 0.6 * kk), Vector2(s, s * 0.5)), Rect2(Vector2(0, half.y), half), mod)
		"ink":  # manga: destello blanco con contorno grueso y luego estalla
			if k < 0.3:
				view.draw_rect(r.grow(-1), Color(3, 3, 3))
				view.draw_rect(r.grow(-2), Color(0, 0, 0), false, 3.0)
			else:
				var sc := 1.0 + (k - 0.3) * 0.8
				view.draw_rect(Rect2(ctr - r.size * sc / 2.0, r.size * sc), Color(0, 0, 0, 1.0 - k), false, 3.0)
		"puff":  # ballenas: se hincha como una nube y se desvanece
			var sc := 1.0 + 0.7 * k
			_gem(t, Rect2(ctr - r.size * sc / 2.0, r.size * sc), Color(1.0 + 0.4 * k, 1.0 + 0.4 * k, 1.0 + 0.4 * k, 1.0 - k))
		"warp":  # espacio: se estira como una estrella en hiperespacio
			var wv := s * (1.0 + 4.0 * k)
			var hv := s * (1.0 - 0.85 * k)
			_gem(t, Rect2(ctr - Vector2(wv, hv) / 2.0, Vector2(wv, hv)), Color(1.5, 1.5, 2.0, 1.0 - k))
		"pop":  # abismo: se encoge y suelta un anillo como una burbuja
			var sc := 1.0 - k
			_gem(t, Rect2(ctr - r.size * sc / 2.0, r.size * sc), Color(1.4, 1.6, 1.8, 1.0))
			view.draw_arc(ctr, s * (0.3 + 0.5 * k), 0.0, TAU, 18, Color(1.5, 2.0, 2.2, 1.0 - k), 2.0)
		_:
			var sc := 1.0 - k
			_gem(t, Rect2(ctr - r.size * sc / 2.0, r.size * sc), Color(1.6, 1.6, 1.6, 1.0 - k * 0.5))


func _clear_row(r: Rect2, k: float) -> void:
	# el destello de la fila también depende del estilo
	var ac: Color = THEMES[scene_a]["accent"]
	match THEMES[scene_a]["clear"]:
		"fade":
			view.draw_rect(r, Color(1.6, 1.3, 1.0, 0.35 * (1.0 - k)))
		"burn":
			view.draw_rect(Rect2(r.position + Vector2(0, r.size.y * k), Vector2(r.size.x, r.size.y * 0.25)), Color(3.0, 0.9, 0.2, 0.8 * (1.0 - k)))
		"glitch":
			for i in 4:
				var yy := r.position.y + r.size.y * _hash2(i, floor(k * 15.0))
				view.draw_rect(Rect2(Vector2(r.position.x, yy), Vector2(r.size.x, 2.0)), Color(2.5, 0.4, 2.5, 0.8 * (1.0 - k)))
		"slash":
			var x_end := r.size.x * minf(1.0, k / 0.35)
			var a := 1.0 if k < 0.35 else maxf(0.0, 1.0 - (k - 0.35) / 0.3)
			view.draw_line(r.position + Vector2(0, r.size.y * 0.5 + 3), r.position + Vector2(x_end, r.size.y * 0.5 - 3), Color(4, 4, 4, a), 3.0)
		"ink":
			view.draw_rect(r, Color(3, 3, 3, 0.6 * (1.0 - k)) if k < 0.15 else Color(0, 0, 0, 0.4 * (1.0 - k)))
		"puff":
			view.draw_rect(r, Color(1.5, 1.5, 1.6, 0.25 * (1.0 - k)))
		"warp":
			view.draw_rect(Rect2(r.position + Vector2(0, r.size.y * 0.5 - 1.5), Vector2(r.size.x, 3.0)), Color(2.5, 2.5, 3.5, 1.0 - k))
		"pop":
			view.draw_rect(r, Color(0.8, 1.8, 2.0, 0.2 * (1.0 - k)))
		_:
			var fc: Color = Color(1, 1, 1).lerp(ac, 0.3)
			view.draw_rect(Rect2(r.position + Vector2(0, r.size.y * k * 0.4), Vector2(r.size.x, r.size.y * (1.0 - k * 0.8))), Color(fc.r * 3.0, fc.g * 3.0, fc.b * 3.0, 0.9 * (1.0 - k)))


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
				_gem(t, Rect2(origin + Vector2((x - x0) * sz, (y - y0) * sz), Vector2(sz, sz)), Color(1, 1, 1, alpha))


func _additive_layer(cb: Callable) -> Node2D:
	var n := Node2D.new()
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	n.material = mat
	add_child(n)
	n.draw.connect(cb)
	return n


func _draw_fx() -> void:
	var o := shake_off
	var bo := board_pos + o
	# barrido de luz diagonal sobre la pila
	if sweep_t < 1.3 and not settings["reduce"]:
		var pos := lerpf(-4.0, float(COLS + VIS) + 4.0, sweep_t / 1.3)
		for r in range(HID, ROWS):
			for c in COLS:
				if board[r][c] == "" or board[r][c] == "X":
					continue
				var k := 1.0 - absf(float(c + r - HID) - pos) / 2.5
				if k > 0.0:
					fx.draw_rect(Rect2(bo + Vector2(c * cell, (r - HID) * cell), Vector2(cell, cell)), Color(1, 1, 1, 0.16 * k))
	# destellos sueltos: estrella de cuatro puntas
	for sp in sparkles:
		var p: Vector2 = sp[0] + o
		var age: float = sp[1]
		var sz: float = sp[2] * sin(PI * age)
		var c := Color(1.6, 1.6, 1.6, 0.9 * sin(PI * age))
		fx.draw_line(p - Vector2(sz, 0), p + Vector2(sz, 0), c, 1.5)
		fx.draw_line(p - Vector2(0, sz), p + Vector2(0, sz), c, 1.5)
		fx.draw_circle(p, sz * 0.18, c)
	# destello al asentar la pieza
	if lock_glow > 0.0:
		for c in lock_cells:
			if c.y >= HID:
				fx.draw_rect(Rect2(bo + Vector2(c.x * cell, (c.y - HID) * cell), Vector2(cell, cell)), Color(1, 1, 1, 0.35 * lock_glow))
	if flash > 0.0:
		var ac: Color = THEMES[scene_a]["accent"]
		fx.draw_rect(Rect2(bo, Vector2(COLS * cell, VIS * cell)), Color(ac, minf(0.35, flash * 0.3)))
	# borde del pozo que late en rojo cuando hay peligro
	if danger > 0.05:
		var beat := 0.55 + 0.45 * sin(Time.get_ticks_msec() / 1000.0 * TAU * (1.0 + danger))
		fx.draw_rect(Rect2(bo - Vector2(4, 4), Vector2(COLS * cell + 8, VIS * cell + 8)), Color(2.0, 0.25, 0.3, danger * beat * 0.8), false, 3.0)
	for p: Part in parts:
		var pc: Color = p.col
		var hc := Color(pc.r * 2.0, pc.g * 2.0, pc.b * 2.0, maxf(0.0, p.life))
		match p.shape:
			"ring": fx.draw_arc(p.pos, p.rad, 0.0, TAU, 14, hc, 1.4)
			"streak": fx.draw_line(p.pos, p.pos - p.vel * 2.5, hc, 1.6)
			_: fx.draw_circle(p.pos, p.rad, hc)


func _burst(at: Vector2, col: Color, n: int, sp: float) -> void:
	var k := cell / 30.0
	var style: String = THEMES[scene_a]["spark"]
	if settings["reduce"]:
		n = ceili(n / 2.0)
	for i in n:
		var p := Part.new()
		var ang := randf() * TAU
		var v := (0.6 + randf() * 2.6) * sp * k
		p.pos = at
		p.vel = Vector2(cos(ang) * v, sin(ang) * v - 1.6 * sp * k)
		p.dec = 0.014 + randf() * 0.02
		p.rad = (1.0 + randf() * 2.4) * k
		p.col = col
		match style:
			"snow":
				p.vel *= 0.6
				p.grav = 0.03
				p.col = col.lerp(Color.WHITE, 0.5)
				p.dec *= 0.7
			"ember":
				p.grav = -0.05
				p.col = col.lerp(Color("ffb36b"), 0.35)
			"bubble":
				p.vel *= 0.7
				p.grav = -0.08
				p.shape = "ring"
				p.rad *= 1.6
			"rain":
				p.grav = 0.3
				p.shape = "streak"
		parts.append(p)


func _update_parts(dt: float) -> void:
	var k := dt / 16.67
	for i in range(parts.size() - 1, -1, -1):
		var p: Part = parts[i]
		p.pos += p.vel * k
		p.vel.y += p.grav * k * cell / 30.0
		p.vel.x *= 0.99
		p.life -= p.dec * k
		if p.life <= 0.0:
			parts.remove_at(i)


# --- motas de ambiente: polvo estelar, nieve, brasas, burbujas o lluvia ---

func _respawn_mote(mo: Mote) -> void:
	var vs := get_viewport_rect().size
	mo.theme = scene_b if fading else scene_a
	var md: Dictionary = THEMES[mo.theme]["mote"]
	var sz: Vector2 = md["size"]
	var vel: Vector2 = md["vel"]
	mo.pos = Vector2(randf() * vs.x, randf() * vs.y)
	mo.vel = vel * randf_range(0.6, 1.4) * (1.0 + (level - 1) * 0.03)
	mo.size = randf_range(sz.x, sz.y)
	mo.dur = randf_range(3.0, 7.0)
	mo.prog = 0.0
	mo.phase = randf() * TAU


func _update_motes(delta: float) -> void:
	var vs := get_viewport_rect().size
	for mo: Mote in motes:
		var sway: float = THEMES[mo.theme]["mote"]["sway"]
		mo.prog += delta / mo.dur
		mo.pos += mo.vel * delta + Vector2(sin(mo.prog * 6.0 + mo.phase) * sway * delta, 0)
		mo.pos.x = fposmod(mo.pos.x, vs.x)
		mo.pos.y = fposmod(mo.pos.y, vs.y)
		if mo.prog >= 1.0:
			_respawn_mote(mo)


func _draw_amb() -> void:
	if settings["reduce"]:
		return
	for mo: Mote in motes:
		var md: Dictionary = THEMES[mo.theme]["mote"]
		var c: Color = md["col"]
		var a := sin(PI * mo.prog) * 0.6
		var hc := Color(c.r * 1.3, c.g * 1.3, c.b * 1.3, a)
		var t := Time.get_ticks_msec() / 1000.0
		var s := mo.size
		match md["shape"]:
			"ring": amb.draw_arc(mo.pos, s, 0.0, TAU, 12, hc, 1.0)
			"streak": amb.draw_line(mo.pos, mo.pos - mo.vel * 0.035, Color(hc, a * 0.45), s)
			"petal":
				# pétalo que gira mientras cae
				var rot := mo.phase + mo.prog * 9.0
				var pts := PackedVector2Array()
				for k in 8:
					var ang := TAU * k / 8.0
					var v := Vector2(cos(ang) * s, sin(ang) * s * maxf(0.2, 0.45 * absf(cos(rot * 0.7))))
					pts.append(mo.pos + v.rotated(rot))
				amb.draw_colored_polygon(pts, Color(c, a * 1.3))
			"bat", "bird":
				# alas que aletean: una V que se abre y se cierra
				var flap := sin(t * (14.0 if md["shape"] == "bat" else 6.0) + mo.phase)
				var wing := Vector2(s, -s * 0.6 * flap)
				var col := Color(c, minf(1.0, a * 1.6))
				var pts2 := PackedVector2Array([mo.pos - Vector2(wing.x, wing.y), mo.pos + Vector2(-s * 0.3, s * 0.25 if md["shape"] == "bat" else 0.0), mo.pos, mo.pos + Vector2(s * 0.3, s * 0.25 if md["shape"] == "bat" else 0.0), mo.pos + Vector2(wing.x, -wing.y)])
				amb.draw_polyline(pts2, col, 1.6 if md["shape"] == "bird" else 2.2)
			"star4":
				var k4 := s * (0.6 + 0.4 * sin(mo.prog * PI))
				amb.draw_line(mo.pos - Vector2(k4, 0), mo.pos + Vector2(k4, 0), Color(c, a), 1.5)
				amb.draw_line(mo.pos - Vector2(0, k4), mo.pos + Vector2(0, k4), Color(c, a), 1.5)
			_: amb.draw_circle(mo.pos, s * (0.8 + 0.2 * sin(mo.prog * 20.0 + mo.phase)), hc)


func _hash2(a: float, b: float) -> float:
	return fposmod(sin(a * 12.9898 + b * 78.233) * 43758.5453, 1.0)


func _gem_image(c: Color, s: int, style := "gem") -> Image:
	# un material distinto por estilo: gema, mate, obsidiana, neón, laca, viñeta, nube, cristal o medusa
	var img := Image.create(s, s, false, Image.FORMAT_RGBA8)
	var rad: float = {"matte": 0.2, "neon": 0.12, "lacquer": 0.08, "cel": 0.1, "cloud": 0.36, "crystal": 0.06, "jelly": 0.3}.get(style, 0.14)
	var b := 0.13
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
			var dx := u - 0.5
			var dy := v - 0.5
			match style:
				"matte":
					# papel suave: degradado de luz cálida y grano
					col = c.lerp(Color.WHITE, 0.18 * (1.0 - v)).darkened(0.18 * v)
					if sd > -0.07:
						col = col.darkened(0.14)
					col = col.lightened(0.12 * exp(-(pow(u - 0.32, 2.0) + pow(v - 0.28, 2.0)) * 30.0))
					col = col.lightened((_hash2(x, y) - 0.5) * 0.06)
				"obsidian":
					# roca negra con grietas que brillan del color de la pieza
					col = Color(0.07, 0.06, 0.09).lerp(c, 0.16).lightened(0.12 * (1.0 - v))
					var crack := absf(sin(u * 11.0 + sin(v * 7.0) * 2.0) * sin(v * 9.0 + sin(u * 5.0) * 1.5))
					if crack < 0.07:
						col = c.lightened(0.35)
					elif crack < 0.14:
						col = col.lerp(c, 0.5)
					if sd > -0.05:
						col = col.lerp(c, 0.55)
					if v < 0.2:
						col = col.lerp(Color.WHITE, 0.18 * (1.0 - v / 0.2))
				"neon":
					# tubo de neón: interior oscuro, borde brillante y una línea interior
					col = c.darkened(0.82)
					if sd > -0.075:
						col = c.lightened(0.35)
					elif absf(sd + 0.16) < 0.018:
						col = c.darkened(0.15)
					elif absf(dx) < 0.012 or absf(dy) < 0.012:
						col = col.lerp(c, 0.25)
				"lacquer":
					# laca con veta de madera y marco dorado
					col = c.darkened(0.1 * v).darkened(0.07 * (0.5 + 0.5 * sin(v * 42.0 + sin(u * 6.0) * 3.0)))
					if v > 0.1 and v < 0.32:
						col = col.lerp(Color.WHITE, 0.3 * (1.0 - (v - 0.1) / 0.22))
					if sd > -0.075:
						col = Color("d8b25a").lightened(0.25 * (1.0 - v)).darkened(0.2 * v)
					elif sd > -0.095:
						col = col.darkened(0.45)
				"cel":
					# dibujo de manga: color plano, sombra con trama, brillo duro y contorno negro
					col = c
					if u + v > 1.25:
						col = c.darkened(0.22)
						if (Vector2(fposmod(u * 7.0, 1.0), fposmod(v * 7.0, 1.0)) - Vector2(0.5, 0.5)).length() < 0.2:
							col = c.darkened(0.45)
					if u > 0.17 and u < 0.42 and v > 0.15 and v < 0.24:
						col = Color.WHITE
					if sd > -0.085:
						col = Color(0.05, 0.04, 0.06)
				"cloud":
					# nube esponjosa: blanca por arriba, sombra suave abajo
					col = c.lerp(Color.WHITE, 0.3 + 0.35 * (1.0 - v)).darkened(0.12 * v)
					col = col.lightened(0.05 * sin(u * 13.0) * sin(v * 13.0))
					if sd > -0.05:
						col = col.lerp(Color.WHITE, 0.35)
				"crystal":
					# cristal tallado: mesa central, cuatro facetas y destellos
					if maxf(absf(dx), absf(dy)) < 0.2:
						col = c.lightened(0.3 - 0.4 * (dx + dy))
					elif absf(dx) > absf(dy):
						col = c.lightened(0.12) if dx < 0.0 else c.darkened(0.3)
					else:
						col = c.lightened(0.45) if dy < 0.0 else c.darkened(0.5)
					if absf(absf(dx) - absf(dy)) < 0.012 and maxf(absf(dx), absf(dy)) > 0.2:
						col = col.lightened(0.4)
					if _hash2(x, y) > 0.985:
						col = Color.WHITE
				"jelly":
					# medusa translúcida: núcleo luminoso, borde brillante y burbujas
					var d := Vector2(dx, dy).length()
					col = c.darkened(0.25).lerp(c.lightened(0.55), clampf(1.0 - d * 2.3, 0.0, 1.0) * 0.75)
					alpha *= 0.82
					for bub in [[0.32, 0.36, 0.06], [0.64, 0.62, 0.04], [0.6, 0.3, 0.03]]:
						var bd := (Vector2(u, v) - Vector2(bub[0], bub[1])).length()
						if absf(bd - bub[2]) < 0.012:
							col = col.lightened(0.5)
					if sd > -0.045:
						col = c.lightened(0.6)
						alpha = clampf(-sd * s + 0.5, 0.0, 1.0)
				_:
					if u > b and u < 1.0 - b and v > b and v < 1.0 - b:
						# cara: degradado radial con faceta y brillo
						var dd := Vector2(u - 0.36, v - 0.32).length() / 0.62
						if dd < 0.45:
							col = c.lightened(0.45).lerp(c, dd / 0.45)
						else:
							col = c.lerp(c.darkened(0.32), clampf((dd - 0.45) / 0.55, 0.0, 1.0))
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
			if style in ["gem", "crystal", "lacquer", "obsidian"]:
				var spd := Vector2(u - 0.27, v - 0.23).length()
				if spd < 0.17:
					col = col.lerp(Color.WHITE, 0.95 * pow(1.0 - spd / 0.17, 2.0))
			if style in ["gem", "matte", "crystal", "cloud"] and sd > -0.03:
				col = col.darkened(0.45 if style != "cloud" else 0.12)
			col.a = alpha
			img.set_pixel(x, y, col)
	img.generate_mipmaps()
	return img

func _theme_images(i: int) -> Dictionary:
	var out := {}
	for k in TYPES.size():
		out[TYPES[k]] = _gem_image(Color(THEMES[i]["gems"][k]), 96, THEMES[i]["block"])
	return out


func _gems_ready(i: int, imgs: Dictionary) -> void:
	var d := {}
	for t in imgs:
		d[t] = ImageTexture.create_from_image(imgs[t])
	gem_tex[i] = d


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


func _build_post() -> void:
	# capa de postprocesado sobre el juego y por debajo de los menús
	var layer := CanvasLayer.new()
	layer.layer = 4
	add_child(layer)
	var r := ColorRect.new()
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	post_mat = ShaderMaterial.new()
	post_mat.shader = preload("res://post.gdshader")
	r.material = post_mat
	layer.add_child(r)


func _shock(at: Vector2, power: float) -> void:
	# onda de choque que deforma la pantalla desde un punto
	if settings["reduce"]:
		return
	shock_at = at / get_viewport_rect().size
	shock_power = power
	shock_t = 0.0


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
	ui["brand"] = _label("JOANBLOCKS", 30, Color(1.05, 1.2, 1.5))
	ui["lbl_hold"] = _label("RESERVA", 13, mute_col)
	ui["lbl_next"] = _label("SIGUIENTES", 13, mute_col)
	ui["lbl_help"] = _label("CONTROLES", 13, mute_col)
	ui["stat_k"] = []
	ui["stat_v"] = []
	for i in 4:
		ui["stat_k"].append(_label(["PUNTOS", "NIVEL", "LÍNEAS", "RÉCORD"][i], 13, mute_col))
		ui["stat_v"].append(_label("0", 34 if i == 0 else 26))
	ui["stat_v"][0].pivot_offset = Vector2(0, 22)
	ui["help_k"] = []
	ui["help_v"] = []
	for row in HELP:
		ui["help_k"].append(_label("", 15, Color.WHITE))
		ui["help_v"].append(_label(row[1], 15, Color(0.8, 0.84, 0.92)))
	ui["scene"] = _label("", 13, Color(0.85, 0.9, 1.0))
	_apply_texts()


func _t(s: String) -> String:
	return EN.get(s, s) if settings.get("lang", "es") == "en" else s


func _apply_texts() -> void:
	ui["lbl_hold"].text = _t("RESERVA")
	ui["lbl_next"].text = _t("SIGUIENTES")
	ui["lbl_help"].text = _t("CONTROLES")
	for i in 4:
		ui["stat_k"][i].text = _t(["PUNTOS", "NIVEL", "LÍNEAS", "RÉCORD"][i])
	for i in HELP.size():
		ui["help_v"][i].text = _t(HELP[i][1])
	_refresh_help()
	if ui.has("scene") and ui["scene"].text != "":
		ui["scene"].text = _t("ESTILO") + "  ·  " + _t(THEMES[scene_b]["name"]).to_upper()


func _key_name(action: String) -> String:
	for e in InputMap.action_get_events(action):
		if e is InputEventKey:
			var n := OS.get_keycode_string(e.physical_keycode)
			return _t(KEY_GLYPHS.get(n, n))
	return "—"


func _refresh_help() -> void:
	for i in HELP.size():
		var names := []
		for a in String(HELP[i][0]).split(" "):
			names.append(_key_name(a))
		ui["help_k"][i].text = " ".join(names)


func _apply_accent(c: Color) -> void:
	for k in ["lbl_hold", "lbl_next", "lbl_help", "ov_eyebrow", "scene"]:
		ui[k].label_settings.font_color = c.lerp(Color(0.7, 0.75, 0.85), 0.25)
	for l in ui["stat_k"]:
		l.label_settings.font_color = c.lerp(Color(0.7, 0.75, 0.85), 0.45)
	ui["brand"].label_settings.font_color = Color(c.r * 0.4 + 0.8, c.g * 0.4 + 0.8, c.b * 0.4 + 0.8)
	var sb: StyleBoxFlat = ui["ov_btn"].get_theme_stylebox("normal")
	sb.bg_color = c.lerp(Color.WHITE, 0.15)
	if ui_theme:
		(ui_theme.get_stylebox("grabber_area", "HSlider") as StyleBoxFlat).bg_color = c
		(ui_theme.get_stylebox("grabber_area_highlight", "HSlider") as StyleBoxFlat).bg_color = c.lightened(0.2)
		ui_theme.set_color("font_color", "TitleLabel", c.lerp(Color.WHITE, 0.2))


func _button(text: String, primary: bool) -> Button:
	var btn := Button.new()
	btn.text = text
	var sb := StyleBoxFlat.new()
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	var sbh := StyleBoxFlat.new()
	sbh.set_corner_radius_all(10)
	if primary:
		sb.bg_color = Color("5fd4f5")
		sbh.bg_color = Color(1, 1, 1, 0.92)
	else:
		sb.bg_color = Color(1, 1, 1, 0.08)
		sb.set_border_width_all(1)
		sb.border_color = Color(1, 1, 1, 0.25)
		sbh.bg_color = Color(1, 1, 1, 0.18)
		sbh.set_border_width_all(1)
		sbh.border_color = Color(1, 1, 1, 0.4)
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sbh)
	btn.add_theme_stylebox_override("pressed", sb)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_font_override("font", font)
	btn.add_theme_font_size_override("font_size", 20 if primary else 15)
	var fc := Color("04121a") if primary else Color(0.92, 0.95, 1.0)
	for k in ["font_color", "font_hover_color", "font_pressed_color"]:
		btn.add_theme_color_override(k, fc)
	btn.custom_minimum_size = Vector2(210, 54) if primary else Vector2(0, 40)
	btn.focus_mode = Control.FOCUS_NONE
	return btn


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
	var btn := _button("", true)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.pressed.connect(func(): _toggle_pause() if state == "paused" else _start())
	box.add_child(btn)
	ui["ov_btn"] = btn
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)
	var b_set := _button("AJUSTES", false)
	b_set.pressed.connect(_open_settings)
	row.add_child(b_set)
	var b_ach := _button("LOGROS", false)
	b_ach.pressed.connect(_open_achievements)
	row.add_child(b_ach)
	var b_his := _button("PARTIDAS", false)
	b_his.pressed.connect(_open_history)
	row.add_child(b_his)
	ui["ov_small"] = [b_set, b_ach, b_his]
	ui["ov_hint"] = _label("", 14, Color(0.6, 0.66, 0.76), box)
	for k in ["ov_eyebrow", "ov_title", "ov_text", "ov_score", "ov_hint"]:
		ui[k].horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui["ov_text"].autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func _show_overlay(mode: String) -> void:
	var t: Array = {
		"menu": ["PUZZLE DE GEMAS", "JOANBLOCKS", _t("Encaja las gemas que caen, completa líneas y aguanta la velocidad."), "JUGAR", "o pulsa Intro"],
		"paused": ["EN PAUSA", "PAUSA", _t("Respira. El pozo te espera."), "CONTINUAR", _t("o pulsa %s") % _key_name("pause")],
		"over": ["FIN DE LA PARTIDA", "GAME OVER", _run_summary(), "REINTENTAR", "o pulsa Intro"],
		"record": ["¡NUEVO RÉCORD!", "¡RÉCORD!", _run_summary(), "OTRA VEZ", "o pulsa Intro"],
	}[mode]
	ui["ov_mode"] = mode
	ui["ov_eyebrow"].text = _t(t[0])
	ui["ov_title"].text = _t(t[1])
	ui["ov_title"].label_settings.font_size = 64 if String(t[1]).length() <= 9 else 46
	ui["ov_text"].text = t[2]
	ui["ov_btn"].text = _t(t[3])
	ui["ov_hint"].text = _t(t[4])
	for b in ui["ov_small"]:
		b.text = _t(["AJUSTES", "LOGROS", "PARTIDAS"][ui["ov_small"].find(b)])
	ui["ov_score"].visible = mode == "over" or mode == "record"
	ui["ov_score"].text = _fmt(score)
	ov.visible = true


func _run_summary() -> String:
	# resumen de la partida y comparación con el récord anterior
	var secs := int(run_time)
	var pps := run_pieces / maxf(1.0, run_time)
	var lines_txt := "%s %d  ·  %s %d  ·  %s %d:%02d" % [_t("Líneas"), lines, _t("Nivel"), level, _t("Tiempo"), secs / 60, secs % 60]
	var detail := "%.2f %s  ·  %s %d\n%s %d  ·  T-spins %d" % [pps, _t("piezas/s"), _t("Combo máx."), run_max_combo, _t("Cuádruples"), run_quads, run_tspins]
	var prev: int = ui.get("prev_best", 0)
	var cmp := ""
	if prev > 0 and score <= prev:
		cmp = "\n" + _t("a %s de tu récord") % _fmt(prev - score)
	elif prev > 0:
		cmp = "\n%s: %s  (+%s)" % [_t("Tu récord"), _fmt(prev), _fmt(score - prev)]
	return lines_txt + "\n" + detail + cmp


func _pop(text: String, glow: Color, delay: float, dy := 0.0) -> void:
	var l := _label(text, int(cell * (1.1 if text.length() <= 9 else 0.8)), Color(glow.r * 1.6 + 0.3, glow.g * 1.6 + 0.3, glow.b * 1.6 + 0.3))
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


func _update_hud(delta: float) -> void:
	# el marcador sube rodando y da un pequeño salto con cada ganancia grande
	shown_score = minf(float(score), shown_score + maxf(1.0, (score - shown_score) * minf(1.0, delta * 9.0)))
	var sv: Label = ui["stat_v"][0]
	if score - bumped_at >= 100:
		bumped_at = score
		sv.scale = Vector2(1.18, 1.18)
		create_tween().tween_property(sv, "scale", Vector2.ONE, 0.25).set_ease(Tween.EASE_OUT)
	if state == "playing":
		if score >= 50000:
			_unlock("score50k")
		if score >= 200000:
			_unlock("score200k")
	var vals := [_fmt(int(shown_score)), str(level), str(lines), _fmt(maxi(best, score))]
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
	bg_vp.size = Vector2i(maxi(1, int(vs.x * 0.7)), maxi(1, int(vs.y * 0.7)))
	bg_rect.size = Vector2(bg_vp.size)
	bg_mat.set_shader_parameter("aspect", vs.x / vs.y)
	bg_mat.set_shader_parameter("res", Vector2(bg_vp.size))


func _next_scene(target := -1) -> void:
	if fading:
		return
	scene_b = target if target >= 0 else (scene_a + 1) % THEMES.size()
	if scene_b == scene_a:
		return
	if gem_tex[scene_b].is_empty():  # aún no ha llegado del hilo: generarlas ya
		_gems_ready(scene_b, _theme_images(scene_b))
	fading = true
	fade_t = 0.0
	_show_scene_name()
	var from: Color = THEMES[scene_a]["accent"]
	var to: Color = THEMES[scene_b]["accent"]
	create_tween().tween_method(_apply_accent, from, to, FADE_SECS)


func _show_scene_name() -> void:
	var l: Label = ui["scene"]
	l.text = _t("ESTILO") + "  ·  " + _t(THEMES[scene_b]["name"]).to_upper()
	l.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(5.0)
	tw.tween_property(l, "modulate:a", 0.35, 1.0)


func _update_background(delta: float) -> void:
	scene_clock += delta
	if settings["theme"] < 0 and not fading and scene_clock > SCENE_SECS:
		_next_scene()
	bg_mix = 0.0
	if fading:
		fade_t += delta / FADE_SECS
		bg_mix = smoothstep(0.0, 1.0, minf(fade_t, 1.0))
		if fade_t >= 1.0:
			scene_a = scene_b
			fading = false
			bg_mix = 0.0
			scene_clock = 0.0
			if state == "playing":
				run_themes[scene_a] = true
				if run_themes.size() >= THEMES.size():
					_unlock("tour")
	# el fondo se acelera con el nivel
	bg_time += delta * (1.0 + (level - 1) * 0.06 if state == "playing" else 1.0)
	bg_mat.set_shader_parameter("T", fmod(bg_time, 3600.0))
	bg_mat.set_shader_parameter("pulse", 0.0 if settings["reduce"] else bg_pulse)
	bg_mat.set_shader_parameter("danger", danger)
	bg_mat.set_shader_parameter("scene_a", float(scene_a))
	bg_mat.set_shader_parameter("scene_b", float(scene_b))
	bg_mat.set_shader_parameter("mix_t", bg_mix)
	# gradación de color de cada estilo, mezclada durante el fundido
	var pa: Array = THEMES[scene_a]["post"]
	var pb: Array = THEMES[scene_b]["post"]
	post_mat.set_shader_parameter("tint", Vector3(pa[0].r, pa[0].g, pa[0].b).lerp(Vector3(pb[0].r, pb[0].g, pb[0].b), bg_mix))
	post_mat.set_shader_parameter("lift", Vector3(pa[1].r, pa[1].g, pa[1].b).lerp(Vector3(pb[1].r, pb[1].g, pb[1].b), bg_mix))
	post_mat.set_shader_parameter("saturation", lerpf(pa[2], pb[2], bg_mix))
	post_mat.set_shader_parameter("contrast", lerpf(pa[3], pb[3], bg_mix))
	var calm := 0.0 if settings["reduce"] else 1.0
	post_mat.set_shader_parameter("aberration", lerpf(pa[4], pb[4], bg_mix) * calm + (0.004 * maxf(0.0, 1.0 - shock_t * 3.0) * calm))
	post_mat.set_shader_parameter("scanlines", lerpf(pa[5], pb[5], bg_mix) * calm)
	post_mat.set_shader_parameter("grain", lerpf(pa[6], pb[6], bg_mix))
	post_mat.set_shader_parameter("aspect", get_viewport_rect().size.x / get_viewport_rect().size.y)
	post_mat.set_shader_parameter("time", fmod(bg_time, 100.0))
	shock_t = minf(2.0, shock_t + delta * 1.6)
	post_mat.set_shader_parameter("shock_t", shock_t)
	post_mat.set_shader_parameter("shock_center", shock_at)
	post_mat.set_shader_parameter("shock_strength", shock_power)
	# los fondos claros (manga, ballenas) piden un cristal más opaco para que el texto se lea
	var glass := lerpf(float(THEMES[scene_a]["glass"]), float(THEMES[scene_b]["glass"]), bg_mix)
	for k in panels:
		panels[k].material.set_shader_parameter("tint", Color(0.04, 0.06, 0.11, glass + (0.05 if k == "well" else 0.0)))
	# música y sonido de fondo siguen al estilo con el mismo fundido
	for i in THEMES.size():
		var g := 0.0
		if i == scene_a:
			g = 1.0 - bg_mix
		if i == scene_b and fading:
			g = bg_mix
		# los estilos que no suenan se pausan para no decodificar 16 pistas a la vez
		for pl in [music_p[i], amb_p[i]]:
			if pl:
				pl.stream_paused = g <= 0.001
		if music_p[i]:
			# "gain" iguala el volumen de las canciones (medido: había hasta 20 dB de diferencia)
			music_p[i].volume_db = linear_to_db(maxf(g, 0.0001)) - 9.0 + float(THEMES[i]["gain"])
		if amb_p[i]:
			amb_p[i].volume_db = linear_to_db(maxf(g, 0.0001)) - 13.0


# ================= menús: ajustes y logros =================

func _build_ui_layer() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	ui_root = Control.new()
	ui_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ui_root)
	ui_theme = Theme.new()
	ui_theme.default_font = font
	ui_theme.default_font_size = 16
	ui_theme.set_color("font_color", "Label", Color(0.88, 0.91, 0.98))
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(0.05, 0.07, 0.12, 0.94)
	panel.set_corner_radius_all(16)
	panel.set_border_width_all(1)
	panel.border_color = Color(1, 1, 1, 0.14)
	panel.set_content_margin_all(28)
	panel.shadow_color = Color(0, 0, 0, 0.5)
	panel.shadow_size = 30
	ui_theme.set_stylebox("panel", "PanelContainer", panel)
	var card := StyleBoxFlat.new()
	card.bg_color = Color(1, 1, 1, 0.05)
	card.set_corner_radius_all(10)
	card.set_content_margin_all(12)
	ui_theme.set_stylebox("panel", "Card", card)
	ui_theme.set_type_variation("Card", "PanelContainer")
	ui_theme.set_type_variation("TitleLabel", "Label")
	ui_theme.set_font_size("font_size", "TitleLabel", 26)
	ui_theme.set_type_variation("SectionLabel", "Label")
	ui_theme.set_font_size("font_size", "SectionLabel", 12)
	ui_theme.set_color("font_color", "SectionLabel", Color(0.6, 0.66, 0.78))
	var track := StyleBoxFlat.new()
	track.bg_color = Color(1, 1, 1, 0.12)
	track.set_corner_radius_all(3)
	track.content_margin_top = 3
	track.content_margin_bottom = 3
	ui_theme.set_stylebox("slider", "HSlider", track)
	for k in ["grabber_area", "grabber_area_highlight"]:
		var fill := StyleBoxFlat.new()
		fill.bg_color = Color("7fe3ff")
		fill.set_corner_radius_all(3)
		fill.content_margin_top = 3
		fill.content_margin_bottom = 3
		ui_theme.set_stylebox(k, "HSlider", fill)
	var btn := StyleBoxFlat.new()
	btn.bg_color = Color(1, 1, 1, 0.08)
	btn.set_corner_radius_all(8)
	btn.set_border_width_all(1)
	btn.border_color = Color(1, 1, 1, 0.2)
	btn.content_margin_left = 12
	btn.content_margin_right = 12
	btn.content_margin_top = 6
	btn.content_margin_bottom = 6
	var btnh: StyleBoxFlat = btn.duplicate()
	btnh.bg_color = Color(1, 1, 1, 0.18)
	for k in ["normal", "pressed", "focus"]:
		ui_theme.set_stylebox(k, "Button", btn)
		ui_theme.set_stylebox(k, "OptionButton", btn)
	ui_theme.set_stylebox("hover", "Button", btnh)
	ui_theme.set_stylebox("hover", "OptionButton", btnh)
	ui_theme.set_color("font_color", "Button", Color(0.94, 0.96, 1.0))
	ui_theme.set_color("font_hover_color", "Button", Color.WHITE)
	var pm := StyleBoxFlat.new()
	pm.bg_color = Color(0.07, 0.09, 0.15, 0.98)
	pm.set_corner_radius_all(8)
	pm.set_content_margin_all(6)
	ui_theme.set_stylebox("panel", "PopupMenu", pm)
	ui_root.theme = ui_theme


func _open_modal(title: String) -> VBoxContainer:
	_close_modal(false)
	modal = Control.new()
	modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.add_child(modal)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(720, 0)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	var head := HBoxContainer.new()
	box.add_child(head)
	var tl := Label.new()
	tl.text = _t(title)
	tl.theme_type_variation = "TitleLabel"
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(tl)
	ui["modal_title"] = tl
	var close := Button.new()
	close.text = _t("CERRAR  (Esc)")
	close.focus_mode = Control.FOCUS_NONE
	close.pressed.connect(_close_modal)
	head.add_child(close)
	modal.modulate.a = 0.0
	create_tween().tween_property(modal, "modulate:a", 1.0, 0.15)
	return box


func _close_modal(save := true) -> void:
	if modal == null:
		return
	modal.queue_free()
	modal = null
	rebinding = ""
	modal_closed_at = Engine.get_process_frames()
	if save:
		_save()


func _section(box: VBoxContainer, text: String) -> void:
	var l := Label.new()
	l.text = _t(text)
	l.theme_type_variation = "SectionLabel"
	box.add_child(l)


func _row(parent: Control, text: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	var l := Label.new()
	l.text = _t(text)
	l.custom_minimum_size.x = 240
	h.add_child(l)
	parent.add_child(h)
	return h


func _slider(parent: Control, text: String, key: String, lo: float, hi: float, step: float, fmt: Callable) -> void:
	var h := _row(parent, text)
	var s := HSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = step
	s.value = settings[key]
	s.custom_minimum_size.x = 240
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.focus_mode = Control.FOCUS_NONE
	h.add_child(s)
	var v := Label.new()
	v.text = fmt.call(s.value)
	h.add_child(v)
	s.value_changed.connect(func(x: float):
		settings[key] = x
		v.text = fmt.call(x)
		_apply_settings())


func _toggle(parent: Control, text: String, key: String) -> void:
	var h := _row(parent, text)
	var c := CheckButton.new()
	c.button_pressed = settings[key]
	c.focus_mode = Control.FOCUS_NONE
	c.toggled.connect(func(on: bool):
		settings[key] = on
		_apply_settings())
	h.add_child(c)


func _open_settings() -> void:
	var box := _open_modal("AJUSTES")
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 36)
	box.add_child(cols)
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 10)
	cols.add_child(left)
	var pct := func(x: float) -> String: return "%d %%" % roundi(x * 100.0)
	var ms := func(x: float) -> String: return "%d ms" % roundi(x)
	_section(left, "SONIDO")
	_slider(left, "Música", "music", 0.0, 1.0, 0.05, pct)
	_slider(left, "Efectos", "sfx", 0.0, 1.0, 0.05, pct)
	_slider(left, "Sonido de ambiente", "ambient", 0.0, 1.0, 0.05, pct)
	_section(left, "CONTROL")
	_slider(left, "Retardo al mantener (DAS)", "das", 60.0, 300.0, 5.0, ms)
	_slider(left, "Velocidad de repetición (ARR)", "arr", 0.0, 80.0, 1.0, ms)
	_toggle(left, "Vibración del mando", "vibration")
	_section(left, "PANTALLA")
	var h := _row(left, "Estilo")
	var opt := OptionButton.new()
	opt.focus_mode = Control.FOCUS_NONE
	opt.add_item(_t("Automático (cambia cada 40 s)"), 0)
	for i in THEMES.size():
		opt.add_item(_t(THEMES[i]["name"]), i + 1)
	opt.selected = int(settings["theme"]) + 1
	opt.get_popup().theme = ui_theme
	opt.item_selected.connect(func(idx: int):
		settings["theme"] = idx - 1
		_apply_settings())
	h.add_child(opt)
	var hl := _row(left, "Idioma")
	var lang := OptionButton.new()
	lang.focus_mode = Control.FOCUS_NONE
	lang.add_item("Español", 0)
	lang.add_item("English", 1)
	lang.selected = 1 if settings["lang"] == "en" else 0
	lang.get_popup().theme = ui_theme
	lang.item_selected.connect(func(idx: int):
		settings["lang"] = "en" if idx == 1 else "es"
		_apply_texts()
		if ov.visible:
			_show_overlay(ui.get("ov_mode", "menu"))
		_open_settings.call_deferred())
	hl.add_child(lang)
	_toggle(left, "Vibración de pantalla", "shake")
	_toggle(left, "Pantalla completa", "fullscreen")

	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 8)
	cols.add_child(right)
	_section(right, "JUEGO")
	_toggle(right, "Pieza fantasma", "ghost")
	_slider(right, "Piezas siguientes", "next", 1.0, 5.0, 1.0, func(x: float) -> String: return str(int(x)))
	_toggle(right, "Modo daltónico (símbolos)", "colorblind")
	_toggle(right, "Reducir efectos", "reduce")
	_section(right, "TECLAS  ·  pulsa una para cambiarla")
	for a in REMAP:
		var r := HBoxContainer.new()
		var l := Label.new()
		l.text = _t(a[1])
		l.custom_minimum_size.x = 190
		r.add_child(l)
		var b := Button.new()
		b.text = _key_name(a[0])
		b.custom_minimum_size.x = 120
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func():
			if rebind_btn and is_instance_valid(rebind_btn):
				rebind_btn.text = _key_name(rebinding)
			rebinding = a[0]
			rebind_btn = b
			b.text = _t("Pulsa una tecla…"))
		r.add_child(b)
		right.add_child(r)
	var reset := Button.new()
	reset.text = _t("Restablecer teclas")
	reset.focus_mode = Control.FOCUS_NONE
	reset.pressed.connect(func():
		keys = DEFAULT_KEYS.duplicate(true)
		_setup_input()
		_refresh_help()
		_open_settings())
	right.add_child(reset)


func _input(event: InputEvent) -> void:
	if modal == null:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if rebinding != "":
			if event.physical_keycode != KEY_ESCAPE:
				# la tecla se quita de cualquier otra acción para que no haya dos con la misma
				for a in REMAP:
					keys[a[0]] = keys[a[0]].filter(func(k): return k != event.physical_keycode)
				keys[rebinding] = [event.physical_keycode]
				_setup_input()
				_refresh_help()
			if is_instance_valid(rebind_btn):
				rebind_btn.text = _key_name(rebinding)
			rebinding = ""
			get_viewport().set_input_as_handled()
		elif event.physical_keycode == KEY_ESCAPE:
			_close_modal()
			get_viewport().set_input_as_handled()


func _open_achievements() -> void:
	var box := _open_modal(_t("LOGROS") + "  ·  %d / %d" % [unlocked.size(), ACH.size()])
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	box.add_child(grid)
	for a in ACH:
		var got: bool = unlocked.has(a[0])
		var card := PanelContainer.new()
		card.theme_type_variation = "Card"
		card.custom_minimum_size = Vector2(320, 0)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 12)
		card.add_child(h)
		var star := Label.new()
		star.text = "★" if got else "☆"
		star.add_theme_font_size_override("font_size", 26)
		star.add_theme_color_override("font_color", THEMES[scene_a]["accent"] if got else Color(0.4, 0.44, 0.52))
		h.add_child(star)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 2)
		h.add_child(v)
		var secret: bool = a[3] and not got
		var n := Label.new()
		n.text = _t("Logro oculto") if secret else _t(a[1])
		v.add_child(n)
		var d := Label.new()
		d.text = _t("Sigue jugando para descubrirlo.") if secret else _t(a[2])
		d.add_theme_font_size_override("font_size", 13)
		d.add_theme_color_override("font_color", Color(0.62, 0.67, 0.78))
		v.add_child(d)
		if not got:
			card.modulate = Color(1, 1, 1, 0.55)
		grid.add_child(card)


func _open_history() -> void:
	var box := _open_modal("MEJORES PARTIDAS")
	if history.is_empty():
		var l := Label.new()
		l.text = _t("Aún no hay partidas.")
		box.add_child(l)
		return
	var grid := GridContainer.new()
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 28)
	grid.add_theme_constant_override("v_separation", 8)
	box.add_child(grid)
	for head in ["#", "Puntos", "Líneas", "Nivel", "Estilo", "Fecha"]:
		var l := Label.new()
		l.text = _t(head).to_upper()
		l.theme_type_variation = "SectionLabel"
		grid.add_child(l)
	var ac: Color = THEMES[scene_a]["accent"]
	for i in history.size():
		var e: Dictionary = history[i]
		var cells := [str(i + 1), _fmt(int(e["score"])), str(e["lines"]), str(e["level"]), _t(THEMES[int(e["theme"])]["name"]), String(e["date"]).replace("T", "  ")]
		for v in cells:
			var l := Label.new()
			l.text = v
			if i == last_entry:
				l.add_theme_color_override("font_color", ac)
			grid.add_child(l)


func _rumble(weak: float, strong: float, secs: float) -> void:
	if not settings["vibration"]:
		return
	for pad in Input.get_connected_joypads():
		Input.start_joy_vibration(pad, weak, strong, secs)


func _unlock(id: String) -> void:
	if unlocked.has(id):
		return
	unlocked[id] = true
	_save()
	for a in ACH:
		if a[0] == id:
			toasts.append(a)
	_next_toast()


func _next_toast() -> void:
	if toast_busy or toasts.is_empty():
		return
	toast_busy = true
	var a: Array = toasts.pop_front()
	_play("achievement")
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	var ac: Color = THEMES[scene_a]["accent"]
	sb.bg_color = Color(0.05, 0.07, 0.12, 0.95)
	sb.set_corner_radius_all(12)
	sb.set_border_width_all(1)
	sb.border_color = Color(ac, 0.7)
	sb.set_content_margin_all(14)
	sb.shadow_color = Color(ac, 0.35)
	sb.shadow_size = 18
	panel.add_theme_stylebox_override("panel", sb)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	panel.add_child(h)
	var star := Label.new()
	star.text = "★"
	star.add_theme_font_size_override("font_size", 30)
	star.add_theme_color_override("font_color", ac)
	h.add_child(star)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	h.add_child(v)
	var k := Label.new()
	k.text = _t("LOGRO DESBLOQUEADO")
	k.add_theme_font_size_override("font_size", 11)
	k.add_theme_color_override("font_color", ac)
	v.add_child(k)
	var n := Label.new()
	n.text = _t(a[1])
	n.add_theme_font_size_override("font_size", 19)
	v.add_child(n)
	var d := Label.new()
	d.text = _t(a[2])
	d.add_theme_font_size_override("font_size", 12)
	d.add_theme_color_override("font_color", Color(0.65, 0.7, 0.8))
	v.add_child(d)
	ui_root.add_child(panel)
	await get_tree().process_frame
	var vs := get_viewport_rect().size
	panel.position = Vector2(vs.x + 10, 24.0)
	var tw := create_tween()
	tw.tween_property(panel, "position:x", vs.x - panel.size.x - 24, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(3.2)
	tw.tween_property(panel, "position:x", vs.x + 10, 0.3).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		panel.queue_free()
		toast_busy = false
		_next_toast())


func _apply_settings() -> void:
	for pair in [["Music", "music"], ["SFX", "sfx"], ["Ambient", "ambient"]]:
		var i := AudioServer.get_bus_index(pair[0])
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(float(settings[pair[1]]), 0.0001)))
	var mode := DisplayServer.window_get_mode()
	var is_fs := mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	if settings["fullscreen"] != is_fs:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if settings["fullscreen"] else DisplayServer.WINDOW_MODE_WINDOWED)
	var t := int(settings["theme"])
	if t >= 0 and t != scene_a and not fading:
		_next_scene(t)


# ================= entrada =================

func _setup_input() -> void:
	for a in DEFAULT_KEYS:
		if not InputMap.has_action(a):
			InputMap.add_action(a)
		InputMap.action_erase_events(a)
		for k in keys[a]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			InputMap.action_add_event(a, e)
		for b in PAD_KEYS.get(a, []):
			var j := InputEventJoypadButton.new()
			j.button_index = b
			InputMap.action_add_event(a, j)


# ================= sonido (sintetizado) =================

func _setup_buses() -> void:
	for b in ["Music", "SFX", "Ambient"]:
		if AudioServer.get_bus_index(b) == -1:
			AudioServer.add_bus()
			var i := AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, b)
			AudioServer.set_bus_send(i, "Master")
	# filtro de la música (se cierra en la pausa y con el peligro) y limitador para que nada sature
	music_lp = AudioEffectLowPassFilter.new()
	music_lp.cutoff_hz = 20000.0
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Music"), music_lp)
	AudioServer.add_bus_effect(0, AudioEffectHardLimiter.new())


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
			2: s = (1.0 if ph < 0.5 else -1.0) * 0.5
			_: s = 2.0 * ph - 1.0
		buf[idx] += s * v * minf(1.0, i / (0.008 * sr)) * pow(1.0 - t, decay)


func _wav(buf: PackedFloat32Array, sr: int, loop := false) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(buf.size() * 2)
	for i in buf.size():
		bytes.encode_s16(i * 2, int(clampf(buf[i], -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = sr
	w.stereo = false
	w.data = bytes
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = buf.size()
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
		p.bus = "SFX"
		add_child(p)
		players.append(p)
	# [frecuencia, duración, onda(0 seno,1 triángulo,2 cuadrada,3 sierra), volumen, retardo, deslizamiento]
	sfx["move"] = _synth([[540, 0.035, 1, 0.12, 0, 0]])
	sfx["rotate"] = _synth([[760, 0.06, 1, 0.16, 0, 1000]])
	sfx["lock"] = _synth([[150, 0.1, 0, 0.35, 0, 80]])
	sfx["hard"] = _synth([[95, 0.2, 0, 0.6, 0, 42], [2400, 0.04, 2, 0.04, 0, 0]])
	sfx["hold"] = _synth([[440, 0.09, 0, 0.2, 0, 660]])
	sfx["tspin"] = _synth([[330, 0.25, 1, 0.15, 0, 660], [494, 0.3, 1, 0.12, 0.05, 988], [1319, 0.45, 0, 0.1, 0.12, 0]])
	sfx["heart"] = _synth([[62, 0.13, 0, 0.55, 0, 40], [56, 0.15, 0, 0.4, 0.17, 36]])
	sfx["achievement"] = _synth([[784, 0.15, 1, 0.15, 0, 0], [988, 0.15, 1, 0.15, 0.08, 0], [1175, 0.15, 1, 0.15, 0.16, 0], [1568, 0.5, 0, 0.13, 0.24, 0]])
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


func _gen_assets() -> void:
	# hilo de fondo: primero el estilo actual, luego el resto (sonido de ambiente y gemas)
	var order := [scene_a]
	for i in THEMES.size():
		if i != scene_a:
			order.append(i)
	# orden: audio del estilo actual, luego las gemas de todos (para que cambiar de estilo no tenga que
	# esperarlas) y por último el audio del resto. Todo lo pesado se hace aquí, fuera del hilo principal.
	_load_audio(scene_a)
	for i in order:
		if i != scene_a:
			_gems_ready.call_deferred(i, _theme_images(i))
	for i in order:
		if i != scene_a:
			_load_audio(i)


func _load_audio(i: int) -> void:
	var song: AudioStream = load(THEMES[i]["music"])
	if song and "loop" in song:
		song.loop = true
	_audio_ready.call_deferred(i, song, _wav(_amb_buf(i), ASR, true))


func _audio_ready(i: int, song: AudioStream, amb_stream: AudioStreamWAV) -> void:
	# canción del estilo (archivo CC0 en res://music) y su sonido de ambiente sintetizado
	for spec in [[music_p, song, "Music"], [amb_p, amb_stream, "Ambient"]]:
		if spec[1] == null:
			continue
		var p := AudioStreamPlayer.new()
		p.stream = spec[1]
		p.volume_db = -80.0
		p.bus = spec[2]
		add_child(p)
		p.play()
		spec[0][i] = p


func _normalize(buf: PackedFloat32Array, rms_target: float) -> void:
	var acc := 0.0
	for v in buf:
		acc += v * v
	var rms := sqrt(acc / maxf(1.0, buf.size()))
	if rms > 0.0:
		var k := rms_target / rms
		for i in buf.size():
			buf[i] *= k


func _amb_buf(i: int) -> PackedFloat32Array:
	# sonido de fondo de cada estilo, hecho con ruido filtrado: lluvia y vinilo, viento y fuego,
	# zumbido, viento con campanillas, cigarras, viento con cantos de ballena, espacio y profundidad
	var L := 8 * ASR
	var F := int(0.4 * ASR)
	var buf := PackedFloat32Array()
	buf.resize(L + F)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234 + i
	var lp := 0.0
	var lp2 := 0.0
	for k in L + F:
		var t := float(k) / ASR
		var w := rng.randf() * 2.0 - 1.0
		var s := 0.0
		match i:
			0:
				lp += (w - lp) * 0.3
				s = (w - lp) * 0.6 + (2.5 if rng.randf() < 0.0004 else 0.0)
			1:
				var cut := 0.02 + 0.04 * (0.5 + 0.5 * sin(TAU * t / 8.0))
				lp += (w - lp) * cut
				lp2 += (lp - lp2) * cut
				s = lp2 * (0.6 + 0.4 * sin(TAU * t / 4.0)) + (1.2 * w if rng.randf() < 0.002 else 0.0)
			2:
				lp += (w - lp) * 0.008
				s = lp + sin(TAU * 50.0 * t) * 0.004
			3:
				var cut3 := 0.015 + 0.02 * (0.5 + 0.5 * sin(TAU * t / 8.0))
				lp += (w - lp) * cut3
				lp2 += (lp - lp2) * cut3
				s = lp2
			4:
				lp += (w - lp) * 0.5
				s = (w - lp) * (0.5 + 0.5 * sin(TAU * 28.0 * t)) * (0.4 + 0.6 * pow(0.5 + 0.5 * sin(TAU * t / 8.0), 2.0))
			5:
				lp += (w - lp) * 0.02
				lp2 += (lp - lp2) * 0.02
				s = lp2
			6:
				lp += (w - lp) * 0.01
				s = (sin(TAU * 55.0 * t) * 0.5 + sin(TAU * 82.5 * t + sin(t * 0.7)) * 0.3) * (0.6 + 0.4 * sin(TAU * t / 8.0)) * 0.05 + lp
			_:
				lp += (w - lp) * 0.004
				s = lp + sin(TAU * 40.0 * t) * 0.01
		buf[k] = s
	for k in F:  # costura sin clic: el final se funde con el principio
		var a := float(k) / F
		buf[k] = buf[k] * a + buf[L + k] * (1.0 - a)
	buf.resize(L)
	_normalize(buf, 0.1)
	match i:
		3:  # campanillas de viento (furin)
			for b in 6:
				_tone(buf, ASR, 1800.0 + rng.randf() * 900.0, 1.4, 0, 0.05, rng.randf() * 8.0, 0, 4.0)
		5:  # cantos de ballena: notas graves que se deslizan
			for b in 2:
				var at := 1.0 + b * 4.0
				_tone(buf, ASR, 170.0, 1.6, 0, 0.12, at, 120.0, 0.6)
				_tone(buf, ASR, 120.0, 1.4, 0, 0.1, at + 1.5, 240.0, 0.8)
		7:  # burbujas sueltas
			for b in 9:
				_tone(buf, ASR, 500.0 + rng.randf() * 500.0, 0.09, 0, 0.12, rng.randf() * 8.0, 1500.0)
	return buf


func _play(name: String, pitch := 1.0) -> void:
	for p in players:
		if not p.playing:
			p.stream = sfx[name]
			p.pitch_scale = pitch
			p.play()
			return
	players[0].stream = sfx[name]
	players[0].pitch_scale = pitch
	players[0].play()


func _toggle_sound() -> void:
	muted = not muted
	AudioServer.set_bus_mute(0, muted)
