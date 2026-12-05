class_name PaginaTutorial
extends Resource

# =====================================================================
# Uma página do tutorial, no layout do esboço:
#
#   +--------------------------+--------------------------+
#   |   [ A ]  imagem grande   |  [ B ] imagem   texto B  |
#   |          texto A         |  vertical       (ao lado)|
#   |                          |                          |
#   |                          |  [ C ] imagem larga      |
#   |                          |        texto C           |
#   +--------------------------+--------------------------+
#
# Cada bloco tem imagem e texto. Bloco sem imagem e sem texto some, então
# uma página pode usar só o A, o A e o C, etc.
# Criada direto no Inspetor do Tutorial.tscn (Paginas -> Novo PaginaTutorial).
# =====================================================================

@export_group("Bloco A — grande, texto embaixo")
@export var imagem_a: Texture2D
@export_multiline var texto_a: String = ""

@export_group("Bloco B — vertical, texto ao lado")
@export var imagem_b: Texture2D
@export_multiline var texto_b: String = ""

@export_group("Bloco C — largo, texto embaixo")
@export var imagem_c: Texture2D
@export_multiline var texto_c: String = ""
