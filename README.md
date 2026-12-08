# Project Aurora

Action RPG 2D side-scroll para PC (Steam), feito em **Godot 4.7**. Lança offline e é construído para virar online.

## Documentos do projeto

- GDD v1.0: https://claude.ai/artifact/9gtcDnSFyUBTW4QxRNgB6a
- Arquitetura Godot 4: https://claude.ai/artifact/2jYDjLxPSMfVcuwzNUpNVN
- Roadmap e backlog técnico: https://claude.ai/artifact/6YYTo633FPogDadxb9yegD

## Como abrir

1. Instale o [Godot 4.7.2](https://godotengine.org/download) (versão padrão, não a .NET).
2. Clone o repositório e abra a pasta no Godot (Importar → `project.godot`).
3. Aperte F5. O jogo abre na sala de testes do combate.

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
| `tools/` | Scripts de linha de comando (validador de dados) |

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

As teclas usam a posição física, então funcionam igual em teclados ABNT2 e US.

## Estado atual: M1 (protótipo de combate)

Na sala de testes você controla o personagem provisório (retângulo claro) contra:

- **Boneco de dano** (laranja): não ataca, regenera, mostra dano total e DPS.
- **Slimes de teste** (verdes): patrulham, perseguem e dão uma investida telegrafada (piscam antes).
- **Brutamontes** (roxo): lento, com **super armor** durante o ataque (contorno laranja).

O que testar:
- Combo do GDD: Z → Z → U → DD → Z → Espaço → I.
- Juggle: U (Corte Ascendente) lança o alvo; pule (W) e continue com Z no ar. O alvo fica mais pesado a cada golpe e cai depois do limite.
- Especial (Ç): só sai com a barra de energia cheia (contorno amarelo no personagem). Enche ao acertar e ao apanhar.
- Esquiva (Espaço) tem invencibilidade; durante a recarga ela gasta 25 de energia.
- F4 mostra as hitboxes.

Todos os números (frame data, velocidades, dano) estão em `data/combat/` e `data/enemies/`.
Para gerar imagens de um combo roteirizado: `godot --rendering-driver opengl3 --script res://tools/capture_combat.gd`.
