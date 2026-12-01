extends SceneTree
## Genera icon.png e icon.ico de JoanBlocks: una J hecha con cuatro gemas sobre una placa oscura.
## Uso: godot --headless --path . --script res://tools/make_icon.gd

func _init() -> void:
	var game = load("res://main.gd").new()
	var S := 256
	var icon := Image.create(S, S, false, Image.FORMAT_RGBA8)
	# placa redondeada con degradado y un borde de luz
	var rad := 46.0
	for y in S:
		for x in S:
			var qx := absf(x + 0.5 - S / 2.0) - (S / 2.0 - rad)
			var qy := absf(y + 0.5 - S / 2.0) - (S / 2.0 - rad)
			var sd := Vector2(maxf(qx, 0.0), maxf(qy, 0.0)).length() + minf(maxf(qx, qy), 0.0) - rad
			var a := clampf(0.5 - sd, 0.0, 1.0)
			if a <= 0.0:
				continue
			var t := float(y) / S
			var col := Color("1b2a4a").lerp(Color("0a0f1c"), t)
			if sd > -5.0:
				col = col.lerp(Color("7fe3ff"), 0.55)
			col.a = a
			icon.set_pixel(x, y, col)
	# la J: tres gemas en columna a la derecha y una abajo a la izquierda
	var cell := 62
	var cells := [[1, 0, "38d6ff"], [1, 1, "c77dff"], [1, 2, "ff4f8b"], [0, 2, "ffd166"]]
	var ox := (S - cell * 2) / 2
	var oy := (S - cell * 3) / 2
	for c in cells:
		var g: Image = game._gem_image(Color(c[2]), cell)
		g.clear_mipmaps()
		icon.blend_rect(g, Rect2i(0, 0, cell, cell), Vector2i(ox + c[0] * cell, oy + c[1] * cell))
	icon.save_png("res://icon.png")
	# ICO con varias resoluciones, cada una guardada como PNG (válido desde Windows Vista)
	var sizes := [16, 32, 48, 64, 128, 256]
	var pngs := []
	for s in sizes:
		var img := icon.duplicate()
		img.resize(s, s, Image.INTERPOLATE_LANCZOS)
		pngs.append(img.save_png_to_buffer())
	var f := FileAccess.open("res://icon.ico", FileAccess.WRITE)
	f.store_16(0)
	f.store_16(1)
	f.store_16(sizes.size())
	var offset := 6 + 16 * sizes.size()
	for i in sizes.size():
		var s: int = sizes[i]
		f.store_8(0 if s == 256 else s)
		f.store_8(0 if s == 256 else s)
		f.store_8(0)
		f.store_8(0)
		f.store_16(1)
		f.store_16(32)
		f.store_32(pngs[i].size())
		f.store_32(offset)
		offset += pngs[i].size()
	for p in pngs:
		f.store_buffer(p)
	f.close()
	game.free()
	print("icon.png e icon.ico listos")
	quit()
