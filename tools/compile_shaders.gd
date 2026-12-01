extends SceneTree
## Compila todos los .gdshader del proyecto para detectar errores. Uso: godot --headless --path . --script res://tools/compile_shaders.gd

func _initialize() -> void:
	for path in ["res://background.gdshader", "res://glass.gdshader", "res://post.gdshader"]:
		print("compiling ", path)
		var shader := load(path) as Shader
		shader.get_shader_uniform_list()
	print("Compiled shaders")
	quit(0)
