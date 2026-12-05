class_name TutorialJogo
extends CanvasLayer

# =====================================================================
# Tutorial.tscn — telas que cobrem a janela inteira. Cada tela mostra os 3
# blocos do esboço (imagem + texto) ao mesmo tempo:
#
#   +--------------------------+--------------------------+
#   |   [ A ]  imagem          |  [ B ]  imagem           |
#   |                          |         texto B          |
#   |          texto A         |  [ C ] imagem | texto C  |
#   |                          |                          |
#   +--------------------------+--------------------------+
#
# Nos blocos A e B a imagem fica em cima e o texto embaixo; no C a imagem
# fica ao lado do texto. O texto ocupa mais espaço que a imagem.
#
# Cena: só um nó raiz CanvasLayer com este script. A interface inteira é
# montada por código (nada para desenhar no editor).
#
# No Inspetor:
#   paginas               -> uma PaginaTutorial por tela (blocos A, B e C,
#                            cada um com imagem e texto; bloco vazio some)
#   abrir_na_primeira_vez -> ligado só na instância do Escritorio.tscn
#   sempre_abrir_para_teste-> abre em TODA troca de cena (só para testar o
#                            visual); desligue antes de exportar o jogo
#   resetar_marca_ao_iniciar_jogo -> a cada Play apaga a marca de "já visto"
#                            uma vez; testa a 1ª execução de verdade; desligue
#                            antes de exportar o jogo
#
# Abrir de qualquer lugar (sem referência no Inspetor):
#   get_tree().call_group("tutorial", "abrir")
#
# Na 1ª execução (abertura automática) o botão de sair aparece em destaque:
# "Pular" nas primeiras telas e "Concluir" na última. Aberto pelo Quadro, é
# um "Fechar" normal.
#
# Anterior/Próximo (e as setas do teclado) trocam de tela; com uma tela só,
# esses botões somem. Fecha com o botão Fechar ou com o clique direito. "Primeira vez" fica
# gravado em user://netetive.cfg. Para ver o tutorial de novo: apague esse
# arquivo (Projeto > Abrir pasta de dados do usuário) ou chame
# TutorialJogo.resetar_primeira_vez() uma vez.
# =====================================================================

signal aberto
signal fechado

const ARQUIVO_CONFIG := "user://netetive.cfg"
const SECAO := "tutorial"
const CHAVE_VISTO := "primeira_vez_visto"
const CAMINHO_TEMA := "res://Temas/12.tres"
const MARGEM_PAINEL := 6.0
const TAMANHO_FONTE := 18

# Botão de sair em destaque (só na primeira execução): laranja, o mesmo tom
# de alerta usado no HUD de prazo.
const COR_DESTAQUE := Color(0.95, 0.58, 0.18)
const COR_DESTAQUE_HOVER := Color(1.0, 0.72, 0.35)
const COR_TEXTO_DESTAQUE := Color(0.09, 0.12, 0.22)
const TAMANHO_FONTE_DESTAQUE := 22
const TAMANHO_MINIMO_DESTAQUE := Vector2(170, 46)

# Posição de cada bloco, em fração da área do tutorial: Rect2(x, y, largura, altura).
# Ajuste aqui para mexer no layout sem tocar no resto do código.
#   A: coluna esquerda inteira (imagem em cima, texto embaixo)
#   B: coluna direita, em cima, bloco maior (imagem em cima, texto embaixo)
#   C: coluna direita, embaixo (imagem à esquerda, texto ao lado)
const LAYOUT_BLOCOS := [
	{"imagem": Rect2(0.01, 0.01, 0.48, 0.44), "texto": Rect2(0.01, 0.47, 0.48, 0.52)},
	{"imagem": Rect2(0.51, 0.01, 0.48, 0.28), "texto": Rect2(0.51, 0.30, 0.48, 0.30)},
	{"imagem": Rect2(0.51, 0.62, 0.22, 0.37), "texto": Rect2(0.74, 0.62, 0.25, 0.37)},
]

@export var paginas: Array[PaginaTutorial] = []

@export_group("Abertura")
@export var abrir_na_primeira_vez: bool = false
@export var sempre_abrir_para_teste: bool = false
# Para testar a "primeira vez" de verdade: a cada execução do jogo (Play), apaga
# a marca de "já visto" uma única vez, na primeira cena que carregar. O tutorial
# abre sozinho no início e NÃO reabre nas trocas de cena seguintes. Desligue
# antes de exportar o jogo.
@export var resetar_marca_ao_iniciar_jogo: bool = false

# Vale para a execução inteira do jogo (sobrevive às trocas de cena).
static var _ja_resetou_nesta_execucao: bool = false

var _blocos: Array[Dictionary] = []   # {moldura: Panel, imagem: TextureRect, texto: Label}
var _indice: int = 0
var _label_pagina: Label
var _btn_anterior: Button
var _btn_proximo: Button
var _btn_sair: Button
var _modo_primeira_vez: bool = false   # true = aberto sozinho na 1ª execução (botão em destaque)


func _ready() -> void:
	layer = 20
	add_to_group("popups")     # devolve o cursor nativo ao cursor virtual
	add_to_group("tutorial")   # qualquer script abre via call_group
	_montar_ui()
	hide()

	if resetar_marca_ao_iniciar_jogo and not _ja_resetou_nesta_execucao:
		_ja_resetou_nesta_execucao = true
		resetar_primeira_vez()

	if abrir_na_primeira_vez:
		var ja_visto := _ja_foi_visto()
		if sempre_abrir_para_teste or not ja_visto:
			print("Tutorial: abrindo sozinho (já visto: %s, sempre_abrir_para_teste: %s)" % [ja_visto, sempre_abrir_para_teste])
			_abrir(true)
			# Grava já na abertura: o tutorial automático aparece uma única vez,
			# mesmo que o jogador feche o jogo no meio. Depois só pelo Quadro.
			if visible:
				_marcar_como_visto()


# ---------------- API pública ----------------

func abrir() -> void:
	_abrir(false)


# primeira_vez = true só quando o tutorial abre sozinho na 1ª execução:
# nesse caso o botão de sair aparece em destaque ("Pular" / "Concluir").
func _abrir(primeira_vez: bool) -> void:
	if visible:
		return
	if paginas.is_empty():
		push_warning("Tutorial: nenhuma tela configurada no Inspetor (Paginas).")
		return
	_modo_primeira_vez = primeira_vez
	_mostrar_pagina(0)
	show()
	aberto.emit()


func fechar() -> void:
	if not visible:
		return
	hide()
	_marcar_como_visto()
	fechado.emit()


# Útil para testes: faz o tutorial voltar a abrir na próxima execução.
static func resetar_primeira_vez() -> void:
	var cfg := ConfigFile.new()
	cfg.load(ARQUIVO_CONFIG)
	cfg.set_value(SECAO, CHAVE_VISTO, false)
	cfg.save(ARQUIVO_CONFIG)


# ---------------- Interface ----------------

func _montar_ui() -> void:
	# Raiz que bloqueia cliques para o que estiver atrás do tutorial.
	var raiz := Control.new()
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(raiz)

	var escurecer := ColorRect.new()
	escurecer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	escurecer.color = Color(0, 0, 0, 0.65)
	escurecer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(escurecer)

	# Painel que cobre a janela inteira, com uma margem pequena.
	var painel := PanelContainer.new()
	painel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	painel.offset_left = MARGEM_PAINEL
	painel.offset_top = MARGEM_PAINEL
	painel.offset_right = -MARGEM_PAINEL
	painel.offset_bottom = -MARGEM_PAINEL
	if ResourceLoader.exists(CAMINHO_TEMA):
		painel.theme = load(CAMINHO_TEMA) as Theme
	raiz.add_child(painel)

	var margem := MarginContainer.new()
	for lado in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margem.add_theme_constant_override(lado, 8)
	painel.add_child(margem)

	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 8)
	margem.add_child(caixa)

	# Área onde os 3 blocos (A, B, C) são posicionados por fração.
	var area := Control.new()
	area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	area.custom_minimum_size = Vector2(0, 100)
	caixa.add_child(area)
	for posicoes in LAYOUT_BLOCOS:
		_blocos.append(_criar_bloco(area, posicoes["imagem"], posicoes["texto"]))

	var barra := HBoxContainer.new()
	barra.alignment = BoxContainer.ALIGNMENT_CENTER
	caixa.add_child(barra)

	barra.add_theme_constant_override("separation", 16)

	_btn_anterior = _criar_botao("Anterior", _on_anterior)
	barra.add_child(_btn_anterior)

	_label_pagina = Label.new()
	barra.add_child(_label_pagina)

	_btn_proximo = _criar_botao("Próximo", _on_proximo)
	barra.add_child(_btn_proximo)

	_btn_sair = _criar_botao("Fechar", fechar)
	barra.add_child(_btn_sair)


func _criar_botao(rotulo: String, acao: Callable) -> Button:
	var botao := Button.new()
	botao.text = rotulo
	botao.focus_mode = Control.FOCUS_NONE   # Espaço/Enter não reaciona o último botão
	botao.pressed.connect(acao)
	return botao


func _criar_bloco(area: Control, rect_imagem: Rect2, rect_texto: Rect2) -> Dictionary:
	var moldura := Panel.new()
	_ancorar(moldura, rect_imagem)
	moldura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.09, 0.12, 0.22)
	estilo.border_color = Color(0.03, 0.04, 0.08)
	estilo.set_border_width_all(3)
	moldura.add_theme_stylebox_override("panel", estilo)
	area.add_child(moldura)

	var imagem := TextureRect.new()
	imagem.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	imagem.offset_left = 3.0
	imagem.offset_top = 3.0
	imagem.offset_right = -3.0
	imagem.offset_bottom = -3.0
	imagem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	imagem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	imagem.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	imagem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	moldura.add_child(imagem)

	var texto := Label.new()
	_ancorar(texto, rect_texto)
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto.clip_text = true   # texto que não cabe é cortado, nunca vaza da área
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	texto.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	texto.add_theme_font_size_override("font_size", TAMANHO_FONTE)
	texto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	area.add_child(texto)

	return {"moldura": moldura, "imagem": imagem, "texto": texto}


# Posiciona um Control por fração da área pai: Rect2(x, y, largura, altura).
func _ancorar(controle: Control, fracao: Rect2) -> void:
	controle.anchor_left = fracao.position.x
	controle.anchor_top = fracao.position.y
	controle.anchor_right = fracao.end.x
	controle.anchor_bottom = fracao.end.y
	controle.offset_left = 0.0
	controle.offset_top = 0.0
	controle.offset_right = 0.0
	controle.offset_bottom = 0.0


func _mostrar_pagina(indice: int) -> void:
	_indice = clampi(indice, 0, paginas.size() - 1)
	var pagina: PaginaTutorial = paginas[_indice]
	var conteudo := [
		[pagina.imagem_a, pagina.texto_a],
		[pagina.imagem_b, pagina.texto_b],
		[pagina.imagem_c, pagina.texto_c],
	]
	for i in range(_blocos.size()):
		var imagem_bloco: Texture2D = conteudo[i][0]
		var texto_bloco: String = conteudo[i][1]
		var bloco: Dictionary = _blocos[i]
		bloco["imagem"].texture = imagem_bloco
		bloco["texto"].text = texto_bloco
		bloco["moldura"].visible = imagem_bloco != null
		bloco["texto"].visible = texto_bloco != ""

	# Com uma tela só, a navegação não aparece.
	var varias := paginas.size() > 1
	_btn_anterior.visible = varias
	_btn_proximo.visible = varias
	_label_pagina.visible = varias
	_label_pagina.text = "%d / %d" % [_indice + 1, paginas.size()]
	_btn_anterior.disabled = _indice == 0
	_btn_proximo.disabled = _indice >= paginas.size() - 1
	_atualizar_botao_sair()


# Na primeira execução o botão de sair vira "Pular" (telas 1..N-1) e
# "Concluir" (última tela), maior e em laranja. Aberto pelo Quadro, é só um
# "Fechar" normal.
func _atualizar_botao_sair() -> void:
	if not _modo_primeira_vez:
		_btn_sair.text = "Fechar"
		_btn_sair.custom_minimum_size = Vector2.ZERO
		for estado in ["normal", "hover", "pressed"]:
			_btn_sair.remove_theme_stylebox_override(estado)
		_btn_sair.remove_theme_font_size_override("font_size")
		_btn_sair.remove_theme_color_override("font_color")
		_btn_sair.remove_theme_color_override("font_hover_color")
		return

	var ultima := _indice >= paginas.size() - 1
	_btn_sair.text = "Concluir" if ultima else "Pular"
	_btn_sair.custom_minimum_size = TAMANHO_MINIMO_DESTAQUE
	_btn_sair.add_theme_font_size_override("font_size", TAMANHO_FONTE_DESTAQUE)
	_btn_sair.add_theme_color_override("font_color", COR_TEXTO_DESTAQUE)
	_btn_sair.add_theme_color_override("font_hover_color", COR_TEXTO_DESTAQUE)
	_btn_sair.add_theme_stylebox_override("normal", _estilo_destaque(COR_DESTAQUE))
	_btn_sair.add_theme_stylebox_override("hover", _estilo_destaque(COR_DESTAQUE_HOVER))
	_btn_sair.add_theme_stylebox_override("pressed", _estilo_destaque(COR_DESTAQUE_HOVER))


func _estilo_destaque(cor: Color) -> StyleBoxFlat:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = cor
	estilo.border_color = Color(0.03, 0.04, 0.08)
	estilo.set_border_width_all(3)
	estilo.set_corner_radius_all(3)
	estilo.content_margin_left = 14
	estilo.content_margin_right = 14
	estilo.content_margin_top = 6
	estilo.content_margin_bottom = 6
	return estilo


func _on_anterior() -> void:
	if _indice > 0:
		_mostrar_pagina(_indice - 1)


func _on_proximo() -> void:
	if _indice < paginas.size() - 1:
		_mostrar_pagina(_indice + 1)


# _input (não _unhandled_input): a raiz com mouse_filter = Stop consome o
# clique antes. O set_input_as_handled() impede que o mesmo clique direito
# também faça outro script (ex.: o do Quadro) voltar ao Escritório.
func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("clique_direito"):
		fechar()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_right"):
		_on_proximo()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_left"):
		_on_anterior()
		get_viewport().set_input_as_handled()


# ---------------- Primeira vez (gravado em disco) ----------------

func _ja_foi_visto() -> bool:
	var cfg := ConfigFile.new()
	if cfg.load(ARQUIVO_CONFIG) != OK:
		return false
	var visto: bool = cfg.get_value(SECAO, CHAVE_VISTO, false)
	return visto


func _marcar_como_visto() -> void:
	var cfg := ConfigFile.new()
	cfg.load(ARQUIVO_CONFIG)   # se não existir, começa vazio; não apaga outras seções
	cfg.set_value(SECAO, CHAVE_VISTO, true)
	cfg.save(ARQUIVO_CONFIG)
