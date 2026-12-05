extends Node2D

# Quadro.tscn — só cuida de voltar ao Escritório. O tutorial agora é a
# cena Tutorial.tscn (grupo "tutorial"), aberta pelo botão do quadro.


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("clique_direito"):
		# Se o tutorial estiver aberto, o clique direito é dele (fecha o
		# tutorial) e não deve tirar o jogador do Quadro.
		if _tutorial_aberto():
			return
		voltar_para_escritorio()


func _tutorial_aberto() -> bool:
	for no in get_tree().get_nodes_in_group("tutorial"):
		if is_instance_valid(no) and no.visible:
			return true
	return false


func voltar_para_escritorio() -> void:
	get_tree().change_scene_to_file("res://Scenes/Escritorio.tscn")
