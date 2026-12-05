extends Node

# =====================================================================
# Tela inicial — clique em qualquer lugar para ir ao Escritório
# ---------------------------------------------------------------------
# Anexe ao nó raiz da cena da tela inicial (serve para Control, Node2D
# ou qualquer Node). Usa _input, então funciona mesmo que haja um
# TextureRect ou outro Control por cima da tela capturando o mouse.
# =====================================================================

@export_file("*.tscn") var cena_destino: String = "res://Scenes/Escritorio.tscn"

var _ja_clicou: bool = false   # evita trocar de cena duas vezes se clicar rápido


func _input(event: InputEvent) -> void:
	if _ja_clicou:
		return

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_ja_clicou = true
		get_viewport().set_input_as_handled()
		get_tree().change_scene_to_file(cena_destino)
