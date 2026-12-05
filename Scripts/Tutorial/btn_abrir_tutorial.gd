extends TextureButton

# =====================================================================
# Botão que abre o Tutorial. Serve a qualquer botão do Quadro.tscn
# (ex.: o TB_Tutorial_1). Acha o tutorial pelo grupo "tutorial", sem
# referência no Inspetor.
# =====================================================================

func _ready() -> void:
	# O is_connected evita erro se o sinal já estiver ligado pelo editor.
	if not pressed.is_connected(_on_pressed):
		pressed.connect(_on_pressed)


func _on_pressed() -> void:
	get_tree().call_group("tutorial", "abrir")
