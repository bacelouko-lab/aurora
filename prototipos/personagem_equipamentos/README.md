# Aprendiz: protótipo de equipamentos visíveis

Personagem 2D chibi desenhado só por código (vetor) no Godot, com arma, cabeça e
costas trocáveis a qualquer momento. Projeto independente do jogo principal.
Não há nenhuma imagem, sprite sheet ou modelo 3D no personagem.

## Como rodar

1. Abra o Godot 4.7, clique em **Importar** e escolha o `project.godot` desta pasta.
2. Aperte **F5**. A cena principal é `res://arena/arena.tscn`.

## Controles

| Tecla | Ação |
|---|---|
| A/D ou setas | andar (engata a corrida sozinho) |
| W ou seta para cima | pular (segurar pula mais alto) |
| Z ou J | atacar; repetir faz o combo de 3 golpes; no ar, ataque aéreo |
| X ou K | **Corte Ascendente**: joga o inimigo para o alto (8 de energia, recarga de 3 s) |
| C ou L | **Investida**: avança empurrando o inimigo (10 de energia, recarga de 4 s) |
| Shift ou toque duplo em A/D | dash (gasta energia) |
| 1 / 2 / 3 | adaga / espada curta / espada de fogo |
| 4 / 5 | alternar cabeça / costas |
| I ou Tab | inventário (Esc também fecha) |

## Inventário

A bolsa tem 20 espaços, mais os 3 do corpo (arma, cabeça e costas). Clicar em um item
equipa, e o que estava no corpo volta para o mesmo espaço. Clicar no corpo guarda na
bolsa. Também dá para arrastar entre os espaços. Passar o mouse mostra a ficha com a
diferença para o item equipado. O fundo do espaço indica a raridade: creme é comum,
verde é incomum e azul é raro.

A arena entrega os 20 itens de uma vez. Com mais de 23 itens no banco, os que não
couberem ficam de fora. `tests/run_tests.gd` confere o total de 20: atualize ao criar itens.

## Habilidades

Os números ficam em `player/skills/*.tres` e as poses em `AttackLibrary.skill()`. IDs,
dano, custo, recarga e empurrão vêm de `class_novice` no Aurora. O pulo do herói no Corte Ascendente
e a invulnerabilidade durante as habilidades são próprios deste protótipo, e aqui as
duas já começam liberadas (no Aurora, a Investida pede nível 3).

## Onde fica cada coisa

| Pasta | Conteúdo |
|---|---|
| `character/paper_doll.tscn` e `.gd` | o personagem visual, porta de entrada para outros jogos |
| `character/parts/` | desenho do corpo: cabeça, cabelo, tronco, braço, perna e paleta de cores |
| `character/rig/` | esqueleto, pontos de encaixe, ordem das camadas e ferramentas de vetor |
| `character/animation/` | poses, golpes e animador |
| `equipment/items/` | **dados dos itens**, um `.tres` por item |
| `equipment/visuals/` | desenho dos equipamentos |
| `equipment/equipment_manager.gd` | equipar e desequipar |
| `player/` | teclado, física, vida, combate, bolsa e habilidades do herói |
| `arena/`, `ui/` | cenário, inimigos, efeitos, HUD e inventário |
| `docs/capturas/` | capturas, GIF e vídeo |

`character/` e `equipment/` não dependem das outras pastas (há um teste para isso).

## Adicionar um equipamento

**Reaproveitando um desenho** (outra espada, outra capa):

1. Duplique um arquivo de `equipment/items/`, por exemplo `weapon_2_short_sword.tres`.
2. Troque `id` (único, no formato `item.nome`), `display_name`, cores e medidas em `visual_params`.
3. Ajuste `offset`, `rotation_degrees` e `scale` se precisar. Em armas, `reach` deve ser igual a `length`.

O item aparece no inventário sozinho. As teclas 1 a 3 pegam as três primeiras armas
na ordem do nome do arquivo.

**Com desenho novo:** crie em `equipment/visuals/` um script que herde de
`EquipmentVisual`, com `layers()` (em quais camadas desenha) e `paint()` (o desenho,
com a origem no ponto de encaixe). `tick()` é opcional, para partes que balançam.
Aponte o campo `visual` do `.tres` para ele.

| Slot | Camadas | Origem |
|---|---|---|
| Arma | `GearWeapon` | centro da mão, lâmina para +x |
| Cabeça | `GearHead`, `GearHeadBehind` | base do pescoço |
| Costas | `GearBack`, `GearBackFar`, `GearTorso` (alças e fecho) | costas |

Em itens de cabeça, `hair_style` escolhe como o cabelo se acomoda.

## Levar para outro projeto Godot

1. Copie `character/` e `equipment/` para a raiz do outro projeto (com os `.uid`).
   Se mudar de lugar, atualize `FOLDER` em `equipment/item_database.gd`.
2. Instancie `character/paper_doll.tscn` dentro do seu personagem.
3. A cada quadro de física, informe o estado e o movimento:

```gdscript
@onready var doll: PaperDoll = $PaperDoll

func _physics_process(delta: float) -> void:
	doll.facing = 1.0 # ou -1.0
	doll.animator.play(DollAnimator.State.RUN)
	var local := Vector2(velocity.x * doll.facing, velocity.y) / doll.scale.x
	doll.advance(delta, RigMotion.new(local, is_on_floor()))

func attack() -> void:
	doll.animator.play_attack(AttackLibrary.combo()[0], 1.0)

func wear() -> void:
	doll.equipment.equip(ItemDatabase.get_item(&"item.sword_fire"))
```

Para levar também controle e combate, copie `player/`. Os alvos ficam na camada de
física 4 e precisam de `take_hit(hit: HeroHit)`, `shove(speed: float)` e `hit_center() -> Vector2`.
Ligue o MSAA 2D (Projeto > Configurações > Rendering > Anti Aliasing), senão as
bordas ficam serrilhadas.

## Testes e ferramentas

```
godot --headless --path . --fixed-fps 60 res://tests/run_tests.tscn
godot --path . --fixed-fps 60 res://tools/demo.tscn -- docs/capturas fotos
godot --path . res://tools/bench.tscn
```

## Limitações

- Sem som.
- Os golpes são os mesmos para todas as armas; mudam velocidade, alcance, dano e rastro.
- O personagem é visto sempre em 3/4 de lado e é espelhado ao virar, então a arma troca de mão visualmente.
- O equipamento e a bolsa não são salvos entre partidas.
