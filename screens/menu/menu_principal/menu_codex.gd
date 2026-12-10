# menu_codex.gd
extends Control

const MENU_PRINCIPAL_SCENE: String = "res://screens/menu/menu_principal/menu_principal.tscn"
const LIVRO_ABERTO_FRAME: int = 3
const ABAS_ORDEM: Array[String] = ["clinico", "dicas", "ataques"]
const ABA_ALTURA_INATIVA: float = 30.0
const ABA_ALTURA_ATIVA: float = 36.0
const COR_TEXTO_ABA_ATIVA: Color = Color(0.11, 0.09, 0.08, 1.0)
const COR_TEXTO_ABA_INATIVA: Color = Color(0.23, 0.18, 0.13, 1.0)
var pronto: bool = false

@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var livro_sprite: Sprite2D = $LivroSprite
@onready var conteudo_livro: Control = $ConteudoLivro

# Elementos da Página Esquerda (Boss)
@onready var boss_sprite: Sprite2D = $ConteudoLivro/PaginaEsquerda/VBoxContainer/BossSpriteContainer/BossSprite
@onready var boss_nome_label: Label = $ConteudoLivro/PaginaEsquerda/VBoxContainer/BossNomeLabel
@onready var boss_subtitulo_label: Label = $ConteudoLivro/PaginaEsquerda/VBoxContainer/BossSubtituloLabel
@onready var boss_tag_label: Label = $ConteudoLivro/PaginaEsquerda/VBoxContainer/BossTagLabel
@onready var btn_lutar: Button = $ConteudoLivro/PaginaEsquerda/VBoxContainer/BtnLutar
@onready var boss_resumo_label: RichTextLabel = $ConteudoLivro/PaginaEsquerda/VBoxContainer/BossResumoLabel

# Elementos da Página Direita (Psicoeducação, Dicas & Ataques)
@onready var scroll_container: ScrollContainer = $ConteudoLivro/PaginaDireita/ScrollContainer
@onready var texto_psicoeducativo: RichTextLabel = $ConteudoLivro/PaginaDireita/ScrollContainer/TextoPsicoeducativo
@onready var abas_superiores: HBoxContainer = $ConteudoLivro/PaginaDireita/AbasSuperiores
@onready var btn_aba_clinico: Button = $ConteudoLivro/PaginaDireita/AbasSuperiores/BtnAbaClinico
@onready var btn_aba_dicas: Button = $ConteudoLivro/PaginaDireita/AbasSuperiores/BtnAbaDicas
@onready var btn_aba_ataques: Button = $ConteudoLivro/PaginaDireita/AbasSuperiores/BtnAbaAtaques

# Controles de Navegação (Embaixo)
@onready var btn_anterior: Button = $NavegacaoInferior/HBoxContainer/BtnAnterior
@onready var btn_proximo: Button = $NavegacaoInferior/HBoxContainer/BtnProximo
@onready var indicador_pagina: Label = $NavegacaoInferior/HBoxContainer/IndicadorPagina
@onready var btn_voltar: Button = $NavegacaoInferior/BtnVoltar

# Estado de navegação, abas e animação do Boss
var current_boss_index: int = 0
var current_frame_index: int = 0
var frame_timer: float = 0.0
var carregando_pagina: bool = false
var aba_atual: String = "clinico"
var _texturas_cache: Dictionary = {}
var _aba_tween: Tween
var _style_aba_ativa: StyleBoxFlat
var _style_aba_ativa_hover: StyleBoxFlat
var _style_aba_inativa: StyleBoxFlat
var _style_aba_inativa_hover: StyleBoxFlat
var _style_aba_focus: StyleBoxEmpty

# Base de Dados Psicoeducativa dos Bosses
var bosses_data: Array[Dictionary] = [
	{
		"nome": "ANSIEDADE",
		"subtitulo": "Transtorno de Ansiedade Generalizada (TAG)",
		"tag": "HIPERVIGILÂNCIA",
		"arena_scene": "res://screens/cutscenes/cutscene_ansiedade/cutscene_caderno_ans.tscn",
		"resumo": "[shake rate=5.0 level=1 connected=1]\"Um alarme constante disparando sem incêndio, aprisionando a mente em um pensamento do pior cenário.\"[/shake]",
		"texture_path": "res://assets/images/game/fighters/ansiedade.png",
		"hframes": 4,
		"vframes": 6,
		"idle_frames": [0, 1, 2, 3],
		"frame_duration": 0.15,
		"sprite_scale": Vector2(3.6, 3.6),
		"sprite_offset": Vector2.ZERO,
		"sintomas_html": 
"[font_size=18][font_size=20][color=#7a241c]MECANISMO NEUROBIOLÓGICO[/color][/font_size]
Hiperativação da amígdala cerebral e do eixo HPA (hipotálamo-hipófise-adrenal), com menor modulação do córtex pré-frontal. O cérebro interpreta situações cotidianas ou incertas como ameaça imediata, liberando adrenalina e cortisol em excesso.

[font_size=20][color=#7a241c]MANIFESTAÇÕES FISIOLÓGICAS[/color][/font_size]
- Coração acelerado, palpitações e aperto no peito.
- Respiração curta e sensação de falta de ar.
- Tensão muscular contínua (ombros, mandíbula) e cefaleia.
- Tremores, suor frio, tontura e desconforto gástrico.

[font_size=20][color=#7a241c]MANIFESTAÇÕES COGNITIVAS[/color][/font_size]
- Catastrofização: antecipar sempre o pior desfecho (\"e se der tudo errado?\").
- Hipervigilância, intolerância à incerteza e busca de controle total.
- Ruminação mental incessante e paralisia para tomar decisões.[/font_size]",

		"dicas_html": 
"[font_size=18][font_size=20][color=#7a241c]COMPREENSÃO PSICOEDUCATIVA[/color][/font_size]
A ansiedade é um alarme protetivo descalibrado, não fraqueza. Na Terapia Cognitivo-Comportamental, entende-se que pensamentos alarmistas não são fatos e que evitar o medo o fortalece.

[font_size=20][color=#264d3b]DICAS PRÁTICAS[/color][/font_size]
- Respiração 4-6: inspire por 4s e solte o ar por 6s para acalmar o sistema nervoso.
- Ancoragem 5-4-3-2-1: nomeie 5 coisas que vê, 4 que toca, 3 sons, 2 cheiros e 1 gosto para voltar ao agora.
- Teste de realidade: pergunte a si mesmo qual evidência real sustenta o medo.

[font_size=20][color=#7a241c]ORIENTAÇÃO E APOIO[/color][/font_size]
Psicoterapia e avaliação psiquiátrica oferecem ótimo controle. Em momentos de crise intensa, ligue [color=#7a241c]188 (CVV - 24h, gratuito e sigiloso)[/color] ou procure uma UBS/CAPS.[/font_size]",

		"ataques_html": "[font_size=18][font_size=20][color=#7a241c]SINTOMAS EM COMBATE[/color][/font_size]
Cada golpe da Ansiedade traduz a urgência e a hipervigilância de uma crise em tempo real:

[color=#7a241c]Disparo de Preocupações:[/color] Lança projéteis direcionados em alta velocidade, simbolizando pensamentos intrusivos que perseguem o foco.
[color=#7a241c]Explosão de Pensamentos:[/color] Dispara uma onda radial de 12 projéteis ao redor, retratando o transbordamento súbito do pânico.
[color=#7a241c]Teleporte Imprevisível:[/color] Projeta 3 avisos antes de saltar pela arena, traduzindo a hipervigilância constante.
[color=#7a241c]Investida e Aceleração:[/color] Avança bruscamente quando há aproximação e reduz pausas ao perder vida, simulando a escalada da crise.

[color=#264d3b]Observação:[/color]
Leia os avisos de teleporte antes de gastar a esquiva e aproveite as breves pausas após a explosão de projéteis.[/font_size]"
	},
	{
		"nome": "DEPRESSÃO",
		"subtitulo": "Transtorno Depressivo Maior (TDM)",
		"tag": "ANERGIA & ANEDONIA",
		"arena_scene": "res://screens/cutscenes/cutscene_depressao/cutscene_caderno_dep.tscn",
		"resumo": "\"[font_size=18]Uma voz crítica silenciosa que apaga a cor dos dias, transformando gestos simples em um esforço enorme.[/font_size]\"",
		"texture_path": "res://assets/images/game/fighters/depressao.png",
		"hframes": 5,
		"vframes": 7,
		"idle_frames": [0, 1, 2, 3],
		"frame_duration": 0.35,
		"sprite_scale": Vector2(3.0, 3.0),
		"sprite_offset": Vector2.ZERO,
		"sintomas_html": 
"[font_size=18][font_size=20][color=#7a241c]MECANISMO NEUROBIOLÓGICO[/color][/font_size]
Alteração na sinalização de serotonina, dopamina e noradrenalina, associada à menor ativação de áreas frontais ligadas ao humor e à motivação. O circuito de recompensa perde sensibilidade, tornando o esforço diário mais custoso.

[font_size=20][color=#7a241c]MANIFESTAÇÕES FISIOLÓGICAS[/color][/font_size]
- Anergia e fadiga intensa: sensação de peso físico mesmo após dormir.
- Lentificação dos movimentos ou agitação corporal sem descanso.
- Alterações marcantes no sono como insônia ou excesso e no apetite.
- Dores difusas pelo corpo e queda da vitalidade geral.

[font_size=20][color=#7a241c]MANIFESTAÇÕES COGNITIVAS[/color][/font_size]
- Tríade Cognitiva: visão negativa de si, do mundo e do futuro.
- Anedonia: perda de interesse e prazer pelo que antes fazia sentido.
- Névoa mental, culpa desproporcional, autocrítica e desesperança.[/font_size]",

		"dicas_html": 
"[font_size=18][font_size=20][color=#7a241c]COMPREENSÃO PSICOEDUCATIVA[/color][/font_size]
Depressão não é preguiça nem falta de força de vontade, mas uma condição clínica tratável. Na Terapia Cognitivo-Comportamental, trabalha-se para quebrar a inércia sem esperar a motivação aparecer antes de agir.

[font_size=20][color=#264d3b]DICAS PRÁTICAS[/color][/font_size]
- Micro-passos: escolha a menor ação possível hoje, ex: abrir a janela, tomar banho, caminhar 5 min. A ação cria o impulso.
- Gentileza consigo: questione a culpa e fale consigo como falaria com um amigo em dor.
- Mantenha vínculos: evite enfrentar o isolamento sozinho, mesmo em conversas breves.

[font_size=20][color=#7a241c]ORIENTAÇÃO E APOIO[/color][/font_size]
O tratamento combina psicoterapia (Terapia Cognitivo-Comportamental e/ou Ativação Comportamental) e avaliação psiquiátrica. Se a dor parecer insuportável ou surgirem ideias de desistir, ligue [color=#7a241c]188 (CVV - 24h, gratuito e sigiloso)[/color], acesse cvv.org.br ou busque um CAPS/UPA.[/font_size]",

		"ataques_html": "[font_size=18][font_size=20][color=#7a241c]SINTOMAS EM COMBATE[/color][/font_size]
A batalha contra a Depressão transforma o peso corporal e a ruminação em ameaças constantes de controle de espaço:

[color=#7a241c]Massas de Lodo:[/color] Projéteis que reduzem sua velocidade pela metade, traduzindo a fadiga física e a sensação de peso no corpo.
[color=#7a241c]Gêiseres de Lodo:[/color] Erupções no solo com aviso prévio que imobilizam temporariamente, simbolizando o travamento de pensamentos e tomada de decisão e a apatia.
[color=#7a241c]Chuva de Lágrimas e Cortina de Lodo:[/color] Gotas e ondas terrestres que restringem o espaço seguro da arena, refletindo a tristeza profunda e a sensação de sufocamento emocional.
[color=#7a241c]Pensamentos Ruins:[/color] Abaixo de 50% de vida, tenta capturar o herói, exigindo esforço ativo para se soltar do ciclo de culpa e desesperança.

[color=#264d3b]Observação:[/color]
Use o dash para atravessar as massas de lodo sem sofrer lentidão, observe os sinais no chão antes dos gêiseres e mantenha distância na segunda fase para evitar o agarrão.[/font_size]"
	},
	{
		"nome": "TDAH",
		"subtitulo": "Déficit de Atenção com Hiperatividade",
		"tag": "DISFUNÇÃO EXECUTIVA",
		"arena_scene": "res://screens/cutscenes/cutscene_tdah/cutscene_caderno_tdah.tscn",
		"resumo": "\"[font_size=18]Dez pensamentos paralelos disputando prioridade, buscando estímulo enquanto perde o foco.[/font_size]\"",
		"texture_path": "res://assets/images/game/fighters/TDAH.png",
		"hframes": 6,
		"vframes": 2,
		"idle_frames": [0],
		"frame_duration": 0.12,
		"sprite_scale": Vector2(3.6, 3.6),
		"sprite_offset": Vector2.ZERO,
		"sintomas_html": 
"[font_size=18][font_size=20][color=#7a241c]MECANISMO NEUROBIOLÓGICO[/color][/font_size]
Condição do neurodesenvolvimento ligada à menor disponibilidade funcional de dopamina e noradrenalina nos circuitos frontoestriatais. Isso afeta as Funções Executivas, responsáveis por filtrar estímulos, planejar e regular impulsos.

[font_size=20][color=#7a241c]MANIFESTAÇÕES FISIOLÓGICAS[/color][/font_size]
- Inquietação motora (mexer mãos, pés ou levantar com frequência).
- Fadiga após longo esforço de autocontrole para parecer atento.
- Ritmo de sono irregular e busca física constante por movimento.
- Sobrecarga sensorial diante de excesso de ruídos, telas ou falas.

[font_size=20][color=#7a241c]MANIFESTAÇÕES COGNITIVAS[/color][/font_size]
- Desregulação do foco: alterna entre distração rápida e hiperfoco intenso.
- Cegueira temporal e falhas na memória de trabalho.
- Procrastinação por paralisia, impulsividade e autocrítica severa.[/font_size]",

		"dicas_html": 
"[font_size=18][font_size=20][color=#7a241c]COMPREENSÃO PSICOEDUCATIVA[/color][/font_size]
O TDAH não é falta de atenção ou de caráter, mas dificuldade em regular onde o foco pousa. Na Terapia Cognitivo-Comportamental, adaptamos o ambiente ao cérebro em vez de exigir força bruta da memória.

[font_size=20][color=#264d3b]DICAS PRÁTICAS[/color][/font_size]
- Externalize a mente: use alarmes visuais, listas curtas e lembretes à vista.
- Micro-metas: troque \"organizar tudo\" por \"arrumar por 5 minutos\" para destravar o início.
- Blocos curtos: trabalhe em ciclos de 15 a 25 min ou acompanhado.

[font_size=20][color=#7a241c]ORIENTAÇÃO E APOIO[/color][/font_size]
Avaliação com psiquiatra ou neurologista e TCC voltada a funções executivas trazem grande autonomia. Se a frustração gerar sofrimento agudo, busque uma UBS/CAPS ou ligue [color=#7a241c]188 (CVV - 24h, gratuito)[/color].[/font_size]",

		"ataques_html": 
"[font_size=18][font_size=20][color=#7a241c]SINTOMAS EM COMBATE[/color][/font_size]
O TDAH transforma sobrecarga sensorial, impulsividade e disfunção executiva em padrões velozes e imprevisíveis:

[color=#7a241c]Chuva de Distrações:[/color] Inunda a arena com 24 projéteis brilhantes e coloridos, mas apenas os vermelhos causam dano, forçando o cérebro a filtrar o perigo real no meio do caos visual e simulando a fadiga de processar ambientes hiperestimulantes.
[color=#7a241c]Inquietação Motora:[/color] Encolhe e ricocheteia até 8 vezes pelas paredes em altíssima velocidade sem focar no herói, representando a hiperatividade física e a mente que não consegue 'desligar'.
[color=#7a241c]Falha de Ignição / Surto em Leque (Disfunção Executiva):[/color] Carrega um ataque intenso, mas frequentemente sofre um curto-circuito no último instante e fica confuso, ilustrando a frustração de tentar iniciar uma ação planejada e travar.
[color=#7a241c]Quebra de Freio e Pêndulo :[/color] Alterna investidas com tempo incerto e oscilações aceleradas que culminam em 30 projéteis, refletindo a impulsividade e o acúmulo de estímulos que explode de uma vez.

[color=#264d3b]Observação:[/color]
Filtre as cores falsas durante a chuva de estímulos, priorize a esquiva geométrica no Pinball e aproveite as falhas de ignição para contra-atacar enquanto o chefe está confuso.[/font_size]"
	},
	{
		"nome": "BURNOUT",
		"subtitulo": "Síndrome do Esgotamento Profissional",
		"tag": "ESGOTAMENTO CRÔNICO",
		"arena_scene": "res://screens/cutscenes/cutscene_burnout/cutscene_caderno_burn.tscn",
		"resumo": "\"[font_size=18]Um motor que funcionou demais sem pausa até consumir o próprio combustível e fundir completamente, restando só exaustão.[/font_size]\"",
		"texture_path": "res://assets/images/game/fighters/burnout.png",
		"hframes": 4,
		"vframes": 3,
		"idle_frames": [0, 3],
		"frame_duration": 0.4,
		"sprite_scale": Vector2(3.3, 3.3),
		"sprite_offset": Vector2.ZERO,
		"sintomas_html": 
"[font_size=18][font_size=20][color=#7a241c]MECANISMO NEUROBIOLÓGICO[/color][/font_size]
Sobrecarga alostática prolongada: o estresse crônico no trabalho ou estudo mantém o eixo HPA em alerta até o colapso adaptativo. O excesso contínuo de cortisol desgasta circuitos de memória, regulação emocional e recuperação de energia.

[font_size=20][color=#7a241c]MANIFESTAÇÕES FISIOLÓGICAS[/color][/font_size]
- Exaustão profunda que não passa apenas com um fim de semana de sono.
- Insônia ou sono não reparador, tensão cervical e dores musculares.
- Palpitações, tonturas, problemas gástricos e queda de imunidade.
- Sensação física de travamento ao tentar iniciar obrigações.

[font_size=20][color=#7a241c]MANIFESTAÇÕES COGNITIVAS[/color][/font_size]
- Tríade da CID-11: esgotamento extremo, distanciamento ou cinismo defensivo e sensação de ineficácia.
- Névoa mental, esquecimentos e lentidão de raciocínio.
- Crenças rígidas de hiperexigência (\"se eu parar, tudo desaba\").[/font_size]",

		"dicas_html": 
"[font_size=18][font_size=20][color=#7a241c]COMPREENSÃO PSICOEDUCATIVA[/color][/font_size]
O Burnout não é fragilidade individual, mas o resultado de demandas contínuas sem recuperação real. Na TCC, revisa-se o perfeccionismo e o valor pessoal atrelado apenas à produtividade.

[font_size=20][color=#264d3b]DICAS PRÁTICAS[/color][/font_size]
- Descanso sem culpa: faça pausas longe de telas e cobranças; repouso é manutenção biológica.
- Estabeleça limites: negocie prazos, delegue tarefas e crie um ritual de fim de expediente.
- Recalibre exigências: pergunte se você cobraria de outra pessoa o mesmo ritmo que exige de si.

[font_size=20][color=#7a241c]ORIENTAÇÃO E APOIO[/color][/font_size]
Procure médico do trabalho, psiquiatra ou psicólogo para avaliar cuidados e possível afastamento. Em caso de colapso emocional, busque o CAPS/UBS ou ligue [color=#7a241c]188 (CVV - 24h, gratuito)[/color].[/font_size]",

		"ataques_html": 
"[font_size=18][font_size=20][color=#7a241c]SINTOMAS EM COMBATE[/color][/font_size]
O Burnout traduz a perda de clareza mental, o dreno contínuo de energia e o colapso por sobrecarga:

[color=#7a241c]Névoa de Fuligem:[/color] Nuvem espessa que escurece a visão e reduz sua velocidade pela metade, representando o nevoeiro mental, a dificuldade de concentração e a lentidão cognitiva.
[color=#7a241c]Feixe de Exaustão:[/color] Raio contínuo ligado ao herói que drena vida e dobra o tempo de recarga das suas ações, simulando a fadiga crônica de ter a energia sugada sem conseguir se recuperar.
[color=#7a241c]Chuva e Rajada de Brasas:[/color] Dispara leques incandescentes e cria poças de fogo no chão com aviso prévio, traduzindo explosões de irritabilidade e demandas contínuas que consomem o organismo.
[color=#7a241c]Colapso do Núcleo:[/color] Abaixo de 50% de vida, superaquece ameaçando um golpe fatal, mas 'engasga' e cai exausto (vulnerável a 1.5x de dano), refletindo a pane total quando os limites são ultrapassados.

[color=#264d3b]Observação:[/color]
Saia da névoa para recuperar visão e ritmo, afaste-se (ou ataque o chefe) para romper o feixe e guarde seus golpes para punir o estado Exausto.[/font_size]"
	}
]


func _ready() -> void:
	if scroll_container:
		scroll_container.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_configurar_estilos_abas()
	_conectar_botoes()
	_precarregar_texturas()
	
	if anim_player and anim_player.has_animation("abrir_caderno"):
		anim_player.play("abrir_caderno")
		await anim_player.animation_finished
	elif livro_sprite:
		livro_sprite.frame = LIVRO_ABERTO_FRAME
		
	exibir_boss(0, false)
	pronto = true
	

func _process(delta: float) -> void:
	if not pronto or carregando_pagina:
		return
	if current_boss_index < 0 or current_boss_index >= bosses_data.size() or not boss_sprite or not boss_sprite.texture:
		return

	var total_frames: int = boss_sprite.hframes * boss_sprite.vframes
	if total_frames <= 1:
		boss_sprite.frame = 0
		return

	var data: Dictionary = bosses_data[current_boss_index]
	var idle_frames: Array = data.get("idle_frames", [0])
	if idle_frames.is_empty():
		return

	frame_timer += delta
	var dur: float = data.get("frame_duration", 0.2)
	if frame_timer >= dur:
		frame_timer -= dur
		current_frame_index = (current_frame_index + 1) % idle_frames.size()
		var alvo: int = idle_frames[current_frame_index]
		if alvo >= 0 and alvo < total_frames:
			boss_sprite.frame = alvo

func _conectar_botoes() -> void:
	if btn_anterior and not btn_anterior.pressed.is_connected(_on_btn_anterior_pressed):
		btn_anterior.pressed.connect(_on_btn_anterior_pressed)
	if btn_proximo and not btn_proximo.pressed.is_connected(_on_btn_proximo_pressed):
		btn_proximo.pressed.connect(_on_btn_proximo_pressed)
	if btn_voltar and not btn_voltar.pressed.is_connected(_on_btn_voltar_pressed):
		btn_voltar.pressed.connect(_on_btn_voltar_pressed)
	if btn_lutar and not btn_lutar.pressed.is_connected(_on_btn_lutar_pressed):
		btn_lutar.pressed.connect(_on_btn_lutar_pressed)
	if btn_aba_clinico and not btn_aba_clinico.pressed.is_connected(_on_btn_aba_clinico_pressed):
		btn_aba_clinico.pressed.connect(_on_btn_aba_clinico_pressed)
	if btn_aba_dicas and not btn_aba_dicas.pressed.is_connected(_on_btn_aba_dicas_pressed):
		btn_aba_dicas.pressed.connect(_on_btn_aba_dicas_pressed)
	if btn_aba_ataques and not btn_aba_ataques.pressed.is_connected(_on_btn_aba_ataques_pressed):
		btn_aba_ataques.pressed.connect(_on_btn_aba_ataques_pressed)


func _configurar_estilos_abas() -> void:
	_style_aba_ativa = StyleBoxFlat.new()
	_style_aba_ativa.bg_color = Color(0.95, 0.89, 0.77, 1.0)
	_style_aba_ativa.border_color = Color(0.48, 0.34, 0.24, 1.0)
	_style_aba_ativa.border_width_left = 2
	_style_aba_ativa.border_width_top = 2
	_style_aba_ativa.border_width_right = 2
	_style_aba_ativa.border_width_bottom = 0
	_style_aba_ativa.corner_radius_top_left = 6
	_style_aba_ativa.corner_radius_top_right = 6
	_style_aba_ativa.content_margin_left = 8.0
	_style_aba_ativa.content_margin_right = 8.0
	_style_aba_ativa.content_margin_top = 6.0
	_style_aba_ativa.content_margin_bottom = 6.0
	_style_aba_ativa.shadow_color = Color(0.0, 0.0, 0.0, 0.3)
	_style_aba_ativa.shadow_size = 2
	_style_aba_ativa.shadow_offset = Vector2(1.0, 1.0)

	_style_aba_ativa_hover = _style_aba_ativa.duplicate() as StyleBoxFlat
	_style_aba_ativa_hover.bg_color = Color(0.98, 0.93, 0.83, 1.0)
	_style_aba_ativa_hover.border_color = Color(0.55, 0.38, 0.26, 1.0)

	_style_aba_inativa = StyleBoxFlat.new()
	_style_aba_inativa.bg_color = Color(0.68, 0.58, 0.45, 1.0)
	_style_aba_inativa.border_color = Color(0.35, 0.26, 0.19, 1.0)
	_style_aba_inativa.border_width_left = 1
	_style_aba_inativa.border_width_top = 2
	_style_aba_inativa.border_width_right = 1
	_style_aba_inativa.border_width_bottom = 2
	_style_aba_inativa.corner_radius_top_left = 6
	_style_aba_inativa.corner_radius_top_right = 6
	_style_aba_inativa.content_margin_left = 6.0
	_style_aba_inativa.content_margin_right = 6.0
	_style_aba_inativa.content_margin_top = 4.0
	_style_aba_inativa.content_margin_bottom = 4.0
	_style_aba_inativa.shadow_color = Color(0.0, 0.0, 0.0, 0.18)
	_style_aba_inativa.shadow_size = 1
	_style_aba_inativa.shadow_offset = Vector2(1.0, 1.0)

	_style_aba_inativa_hover = _style_aba_inativa.duplicate() as StyleBoxFlat
	_style_aba_inativa_hover.bg_color = Color(0.8, 0.71, 0.57, 1.0)
	_style_aba_inativa_hover.border_color = Color(0.45, 0.33, 0.24, 1.0)

	_style_aba_focus = StyleBoxEmpty.new()


func _precarregar_texturas() -> void:
	for data in bosses_data:
		var path: String = data.get("texture_path", "")
		if path != "" and ResourceLoader.exists(path):
			_texturas_cache[path] = load(path)


func _set_navegacao_bloqueada(bloqueada: bool) -> void:
	carregando_pagina = bloqueada
	if btn_anterior:
		btn_anterior.disabled = bloqueada
	if btn_proximo:
		btn_proximo.disabled = bloqueada
	if btn_lutar:
		btn_lutar.disabled = bloqueada
	if btn_aba_clinico:
		btn_aba_clinico.disabled = bloqueada
	if btn_aba_dicas:
		btn_aba_dicas.disabled = bloqueada
	if btn_aba_ataques:
		btn_aba_ataques.disabled = bloqueada


func exibir_boss(index: int, animar_transicao: bool = false) -> void:
	if index < 0 or index >= bosses_data.size():
		return

	current_boss_index = index
	current_frame_index = 0
	frame_timer = 0.0

	var data: Dictionary = bosses_data[current_boss_index]

	if animar_transicao and conteudo_livro:
		_set_navegacao_bloqueada(true)
		var tween_out: Tween = create_tween()
		tween_out.tween_property(conteudo_livro, "modulate:a", 0.0, 0.12)
		await tween_out.finished

		_atualizar_interface(data)

		var tween_in: Tween = create_tween()
		tween_in.tween_property(conteudo_livro, "modulate:a", 1.0, 0.15)
		await tween_in.finished
		_set_navegacao_bloqueada(false)
	else:
		if conteudo_livro:
			conteudo_livro.modulate.a = 1.0
		_atualizar_interface(data)


func virar_pagina(novo_indice: int, para_frente: bool) -> void:
	if novo_indice < 0 or novo_indice >= bosses_data.size() or carregando_pagina:
		return

	_set_navegacao_bloqueada(true)
	var anim_nome: String = "virar_pagina_proximo" if para_frente else "virar_pagina_anterior"

	if anim_player and anim_player.has_animation(anim_nome):
		anim_player.play(anim_nome)
	elif anim_player and anim_player.has_animation("virar_pagina_proximo"):
		if para_frente:
			anim_player.play("virar_pagina_proximo")
		else:
			anim_player.play_backwards("virar_pagina_proximo")

	if conteudo_livro:
		var tween_out: Tween = create_tween()
		tween_out.tween_property(conteudo_livro, "modulate:a", 0.0, 0.12)
		await tween_out.finished
	else:
		await get_tree().create_timer(0.12).timeout

	current_boss_index = novo_indice
	current_frame_index = 0
	frame_timer = 0.0
	_atualizar_interface(bosses_data[current_boss_index])

	await get_tree().create_timer(0.12).timeout

	if conteudo_livro:
		var tween_in: Tween = create_tween()
		tween_in.tween_property(conteudo_livro, "modulate:a", 1.0, 0.14)
		await tween_in.finished

	if anim_player and anim_player.is_playing():
		await anim_player.animation_finished

	if livro_sprite:
		livro_sprite.frame = LIVRO_ABERTO_FRAME

	_set_navegacao_bloqueada(false)


func _atualizar_interface(data: Dictionary) -> void:
	if indicador_pagina:
		indicador_pagina.text = "%d / %d" % [current_boss_index + 1, bosses_data.size()]

	if boss_nome_label:
		boss_nome_label.text = data.get("nome", "")
	if boss_subtitulo_label:
		boss_subtitulo_label.text = data.get("subtitulo", "")
	if boss_tag_label:
		boss_tag_label.text = data.get("tag", "")
	if boss_resumo_label:
		boss_resumo_label.text = data.get("resumo", "")

	if boss_sprite:
		boss_sprite.frame = 0
		var tex_path: String = data.get("texture_path", "")
		if _texturas_cache.has(tex_path):
			boss_sprite.texture = _texturas_cache[tex_path]
		elif ResourceLoader.exists(tex_path):
			boss_sprite.texture = load(tex_path)

		boss_sprite.hframes = data.get("hframes", 1)
		boss_sprite.vframes = data.get("vframes", 1)
		boss_sprite.scale = data.get("sprite_scale", Vector2(2.5, 2.5))
		boss_sprite.offset = data.get("sprite_offset", Vector2.ZERO)

		var total_frames: int = boss_sprite.hframes * boss_sprite.vframes
		var idle_frames: Array = data.get("idle_frames", [0])
		var primeiro_frame: int = idle_frames[0] if not idle_frames.is_empty() else 0
		boss_sprite.frame = clampi(primeiro_frame, 0, max(0, total_frames - 1))

	_atualizar_conteudo_aba(data)
	_atualizar_visual_abas(false)


func _atualizar_conteudo_aba(data: Dictionary) -> void:
	if texto_psicoeducativo:
		var chave_conteudo: String = "sintomas_html"
		if aba_atual == "dicas":
			chave_conteudo = "dicas_html"
		elif aba_atual == "ataques":
			chave_conteudo = "ataques_html"
		texto_psicoeducativo.text = data.get(chave_conteudo, "")

	if scroll_container:
		scroll_container.scroll_vertical = 0


func _selecionar_aba(nova_aba: String) -> void:
	if carregando_pagina or nova_aba == aba_atual:
		return
	if current_boss_index < 0 or current_boss_index >= bosses_data.size():
		return

	aba_atual = nova_aba
	_atualizar_conteudo_aba(bosses_data[current_boss_index])
	_atualizar_visual_abas(true)


func _atualizar_visual_abas(animar: bool = true) -> void:
	var mapa_abas: Dictionary = {
		"clinico": btn_aba_clinico,
		"dicas": btn_aba_dicas,
		"ataques": btn_aba_ataques
	}

	if _aba_tween and _aba_tween.is_valid():
		_aba_tween.kill()
		_aba_tween = null

	if animar:
		_aba_tween = create_tween().set_parallel(true)

	for chave: String in mapa_abas.keys():
		var botao: Button = mapa_abas[chave] as Button
		if not botao:
			continue

		var esta_ativa: bool = (chave == aba_atual)
		var altura_alvo: float = ABA_ALTURA_ATIVA if esta_ativa else ABA_ALTURA_INATIVA
		var cor_texto: Color = COR_TEXTO_ABA_ATIVA if esta_ativa else COR_TEXTO_ABA_INATIVA

		botao.add_theme_stylebox_override("normal", _style_aba_ativa if esta_ativa else _style_aba_inativa)
		botao.add_theme_stylebox_override("pressed", _style_aba_ativa)
		botao.add_theme_stylebox_override("hover", _style_aba_ativa_hover if esta_ativa else _style_aba_inativa_hover)
		botao.add_theme_stylebox_override("focus", _style_aba_focus)
		botao.add_theme_color_override("font_color", cor_texto)
		botao.add_theme_color_override("font_pressed_color", COR_TEXTO_ABA_ATIVA)
		botao.add_theme_color_override("font_hover_color", COR_TEXTO_ABA_ATIVA)

		if animar and _aba_tween:
			_aba_tween.tween_property(botao, "custom_minimum_size:y", altura_alvo, 0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		else:
			botao.custom_minimum_size.y = altura_alvo


func _on_btn_aba_clinico_pressed() -> void:
	_selecionar_aba("clinico")


func _on_btn_aba_dicas_pressed() -> void:
	_selecionar_aba("dicas")


func _on_btn_aba_ataques_pressed() -> void:
	_selecionar_aba("ataques")


func _on_btn_lutar_pressed() -> void:
	if carregando_pagina or current_boss_index < 0 or current_boss_index >= bosses_data.size():
		return
	var arena_path: String = bosses_data[current_boss_index].get("arena_scene", "")
	if arena_path != "" and ResourceLoader.exists(arena_path):
		get_tree().change_scene_to_file(arena_path)


func _on_btn_proximo_pressed() -> void:
	if carregando_pagina:
		return
	var prox: int = (current_boss_index + 1) % bosses_data.size()
	virar_pagina(prox, true)


func _on_btn_anterior_pressed() -> void:
	if carregando_pagina:
		return
	var ant: int = (current_boss_index - 1 + bosses_data.size()) % bosses_data.size()
	virar_pagina(ant, false)


func _on_btn_voltar_pressed() -> void:
	get_tree().change_scene_to_file(MENU_PRINCIPAL_SCENE)


func _unhandled_input(event: InputEvent) -> void:
	if carregando_pagina:
		return

	if event.is_action_pressed("ui_cancel"):
		_on_btn_voltar_pressed()
	elif event.is_action_pressed("ui_right") or event.is_action_pressed("move_right"):
		_on_btn_proximo_pressed()
	elif event.is_action_pressed("ui_left") or event.is_action_pressed("move_left"):
		_on_btn_anterior_pressed()
	elif event.is_action_pressed("ui_down"):
		var idx_atual: int = ABAS_ORDEM.find(aba_atual)
		var prox_aba: String = ABAS_ORDEM[(idx_atual + 1) % ABAS_ORDEM.size()]
		_selecionar_aba(prox_aba)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_up"):
		var idx_atual: int = ABAS_ORDEM.find(aba_atual)
		var ant_aba: String = ABAS_ORDEM[(idx_atual - 1 + ABAS_ORDEM.size()) % ABAS_ORDEM.size()]
		_selecionar_aba(ant_aba)
		get_viewport().set_input_as_handled()
