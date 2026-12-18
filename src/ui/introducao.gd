
extends Control

@onready var texto_historia: RichTextLabel = $TextoHistoria
@onready var botao_continuar: Button = $botaoContinuar

var historia_inicial := """São Luís guarda histórias que o tempo não conseguiu apagar.

Entre casarões antigos, ruas estreitas e fachadas cobertas de azulejos, existem lendas que atravessam gerações. Algumas são contadas em voz baixa. Outras são esquecidas de propósito.

Durante muito tempo, a cidade seguiu sua rotina, como se nada estivesse errado. Mas algo parece estar mudando. Há sinais de que um segredo antigo ainda permanece escondido sob suas ruas.

E talvez algumas verdades nunca devessem ser descobertas.

"""

var historia_detetive := """Alguns dias depois, um detetive recebe um chamado incomum.

Relatos sobre acontecimentos estranhos nas ruas do Centro Histórico começaram a chamar a atenção. Moradores falavam sobre ruídos durante a noite, desaparecimentos e sinais de que algo estava escondido sob a cidade.

Sem saber exatamente o que encontraria, ele aceita investigar o caso.

Sua primeira pista o leva ao coração de São Luís.

A investigação começa agora."""

var velocidade := 0.05
var tempo_acumulado := 0.0
var etapa := 0

func _ready() -> void:
	texto_historia.text = historia_inicial
	texto_historia.visible_characters = 0

	botao_continuar.hide()
	botao_continuar.pressed.connect(_on_botao_continuar_pressed)

func _process(delta: float) -> void:
	if texto_historia.visible_characters < texto_historia.get_total_character_count():
		tempo_acumulado += delta

		if tempo_acumulado >= velocidade:
			texto_historia.visible_characters += 1
			tempo_acumulado = 0.0
	else:
		botao_continuar.show()

func _on_botao_continuar_pressed() -> void:
	if etapa == 0:
		etapa = 1
		texto_historia.text = historia_detetive
		texto_historia.visible_characters = 0
		tempo_acumulado = 0.0
		botao_continuar.hide()
	else:
		get_tree().change_scene_to_file("res://src/levels/level1/fase_1.tscn")
