# Project Aurora

Action RPG 2D side-scroll para PC (Steam), feito em **Godot 4.7**. Lança offline e é construído para virar online.

## Documentos do projeto

- GDD v1.0: https://claude.ai/artifact/9gtcDnSFyUBTW4QxRNgB6a
- Arquitetura Godot 4: https://claude.ai/artifact/2jYDjLxPSMfVcuwzNUpNVN
- Roadmap e backlog técnico: https://claude.ai/artifact/6YYTo633FPogDadxb9yegD

## Como abrir

1. Instale o [Godot 4.7.2](https://godotengine.org/download) (versão padrão, não a .NET).
2. Clone o repositório e abra a pasta no Godot (Importar → `project.godot`).
3. Aperte F5. O jogo abre na sala de testes com o seu personagem salvo.

## Comandos úteis

```bash
# Importar (necessário na primeira vez e no CI)
godot --headless --import

# Testes
godot --headless -s addons/gut/gut_cmdln.gd -gconfig=res://.gutconfig.json

# Validar dados (IDs duplicados, referências quebradas)
godot --headless --script res://tools/validate_data.gd
```

## Estrutura

| Pasta | Conteúdo |
| --- | --- |
| `core/` | Lógica pura, sem tela. Futura base do servidor. **Não pode depender de `gameplay/` nem de `presentation/`.** |
| `gameplay/` | Nós que vivem no mundo: atores, combate, mapas, IA |
| `presentation/` | UI, efeitos, áudio, visual do personagem, debug |
| `data/` | Definições (`.tres`) e tabelas de balanceamento |
| `scenes/` | Cenas montadas: boot, sala de testes, mapas |
| `tests/` | Testes GUT |
| `art/` | Peças de arte prontas para o jogo (nomes por ID, ex.: `art/equip/weapon/dagger_beginner.png`) |
| `localization/` | Textos do jogo (`strings.csv`, pt_BR) |
| `tools/` | Scripts de linha de comando (validador de dados, capturas) |

## Controles padrão

| Ação | Teclado | Controle |
| --- | --- | --- |
| Mover | A/D ou setas | Analógico esquerdo / direcional |
| Pular | W | A |
| Descer da plataforma | S | Baixo + A |
| Auto ataque | Z | X |
| Dash | Toque duplo em A ou D | RB |
| Esquiva | Espaço | B |
| Skills 1 a 4 | U, I, O, P | LB + X/Y/A/B |
| Skill especial | Ç (ABNT2) / ; (US) | RT |
| Poção HP / MP | 1 / 2 | Direcional cima / baixo |
| Interagir | Y | Y |
| Menu / Inventário | Esc / Tab | Start / Select |
| Debug / hitboxes / recolocar monstros | F3 / F4 / F5 | — |
| Teste: +EXP / soltar item / salvar / trocar aparência | F6 / F7 / F8 / F9 | — |

As teclas usam a posição física, então funcionam igual em teclados ABNT2 e US.

## Visual feito por código (experimento)

Arena `scenes/dev/vector_arena.tscn`: o Aprendiz desenhado e animado só com código, sem imagem nenhuma. Abra a cena no editor e aperte **F6** (rodar a cena atual). F5 roda o jogo normal.

- `presentation/procedural/`: desenho vetorial com contorno e sombra (`VectorDraw`), esqueleto de ossos (`ApprenticeRig`), poses e golpes (`ApprenticePoses`, `ApprenticeMoves`), animador que lê o `Player` (`ApprenticeAnimator`), rastro da espada, efeitos de impacto, boneco de treino e cenário em parallax.
- Usa o mesmo `Player`, `CommandBus` e os mesmos `AttackData` do jogo: tempos de golpe, hit-stop e dano continuam em `data/`.
- Visual do Aprendiz: modelo "Aprendiz de Fantasia em Traje Azul e Dourado" (túnica creme com painéis azul-marinho e debrum dourado, calça larga, botas altas). Prévia: `docs/art/aprendiz_azul_dourado_preview.png`, gerada com `godot --path . --script res://tools/render_apprentice_preview.gd -- saida.png`.
- Capturas e vídeo do roteiro: `godot --rendering-driver opengl3 --script res://tools/capture_vector_arena.gd` (com `--write-movie arena.avi --fixed-fps 60` grava vídeo).

## Estado atual: M2 (núcleo de RPG)

O personagem agora é o Aprendiz desenhado (Skeleton2D com as peças do Art Bible) e é salvo.

- **Save**: na primeira vez o jogo cria um Aprendiz no slot 1. Salva sozinho ao subir de nível, ao fechar a janela do personagem, a cada minuto se algo mudou e ao fechar o jogo (F8 salva na hora). Arquivo: `user://saves/slot_0.json` (no Windows, `%APPDATA%\Godot\app_userdata\Project Aurora\saves`), com backup `.bak` e verificação de integridade.
- **EXP e nível**: monstros dão EXP (Geleia 25, Brutamontes 90; o boneco não dá). Cada nível dá 5 pontos de atributo e 1 de skill. Curva em `data/balance/exp_curve.csv`.
- **Janela do personagem (Tab)**: equipamento (9 posições), inventário (40 espaços), atributos com "+", skills com "+" e atalhos U I O P. O jogo pausa enquanto ela está aberta. Passe o mouse num item para ver os atributos.
- **Reset**: grátis, só na cidade. A sala de testes conta como cidade por enquanto.
- **Loot**: monstros soltam ouro, poções e equipamentos. Nome na cor da raridade (branco comum, verde incomum, azul raro com feixe de luz). Incomum tem 1–2 afixos, raro 3–4. SOR aumenta a chance de raridade. Basta encostar para pegar.
- **Poções**: 1 (HP) e 2 (MP). O Aprendiz começa com 5 poções vermelhas.
- **Morte**: o personagem renasce na entrada. Do nível 11 em diante perde 5% do EXP do nível (nunca perde nível).
- **Skills do Aprendiz**: Corte Ascendente (nível 1), Investida (nível 3), Lâmina Furiosa (especial), Vigor e Foco (passivas). Cada nível de skill aumenta o dano em 10%.
- **Visual**: corpo masculino ou feminino, 3 cabelos e 3 cores (F9 percorre as 18 combinações até a tela de criação do M3). A arma e o Topo equipados aparecem no personagem.

Critério do M2: matar monstros, ir do nível 1 ao 5, distribuir pontos, pegar e equipar itens com afixos, ver o visual mudar, fechar o jogo e voltar com tudo salvo.

Números de regra ficam em `data/balance/main.tres` (atributos derivados, raridade, penalidade) e nos `.tres` de itens, afixos, skills e tabelas de loot.
Folha de poses do personagem: `godot --rendering-driver opengl3 --script res://tools/capture_character.gd`.

## Mapa 1 (Campos de Aurora), prévia com a arte final

Na sala de treino, vá até o portal no canto direito e aperte **Y**. O Mapa 1 tem chão, plataformas de madeira e de cogumelo, fundo com parallax e 9 Gotinhas, que dão EXP e itens e renascem em 6 s. Lá o reset de pontos fica bloqueado, porque o mapa conta como instância. O portal da esquerda volta para a sala de treino.
Captura: `godot --rendering-driver opengl3 --script res://tools/capture_map.gd`.

HUD e efeitos usam a arte do Art Bible (`art/ui`, `art/vfx`). A fonte é a Fredoka (licença OFL, em `art/fonts/OFL.txt`).

## M1 (protótipo de combate)

Na sala de testes você enfrenta:

- **Boneco de dano** (laranja): não ataca, regenera, mostra dano total e DPS.
- **Geleias** (verdes): patrulham, perseguem e dão uma investida telegrafada (piscam antes).
- **Brutamontes** (roxo): lento, com **super armor** durante o ataque (contorno laranja).

O que testar:
- Combo do GDD: Z → Z → U → DD → Z → Espaço → I (a Investida libera no nível 3).
- Juggle: U (Corte Ascendente) lança o alvo; pule (W) e continue com Z no ar. O alvo fica mais pesado a cada golpe e cai depois do limite.
- Especial (Ç): só sai com a barra de energia cheia. Enche ao acertar e ao apanhar.
- Esquiva (Espaço) tem invencibilidade; durante a recarga ela gasta 25 de energia.
- F4 mostra as hitboxes.

Frame data, velocidades e monstros ficam em `data/combat/` e `data/enemies/`.
Para gerar imagens de um combo roteirizado: `godot --rendering-driver opengl3 --script res://tools/capture_combat.gd`.
