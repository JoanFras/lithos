extends SceneTree
## Genera icon.png e icon.ico a partir de la misma gema del juego.
## Uso: godot --headless --path . --script res://tools/make_icon.gd

func _init() -> void:
	var game = load("res://main.gd").new()
	var gem: Image = game._gem_image(Color("38d6ff"), 256)
	gem.clear_mipmaps()
	gem.save_png("res://icon.png")
	# ICO con varias resoluciones, cada una guardada como PNG (válido desde Windows Vista)
	var sizes := [16, 32, 48, 64, 128, 256]
	var pngs := []
	for s in sizes:
		var img := gem.duplicate()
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
