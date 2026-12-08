# Project Aurora

Action RPG 2D side-scroll para PC (Steam), feito em **Godot 4.7**. Lança offline e é construído para virar online.

## Documentos do projeto

- GDD v1.0: https://claude.ai/artifact/9gtcDnSFyUBTW4QxRNgB6a
- Arquitetura Godot 4: https://claude.ai/artifact/2jYDjLxPSMfVcuwzNUpNVN
- Roadmap e backlog técnico: https://claude.ai/artifact/6YYTo633FPogDadxb9yegD

## Como abrir

1. Instale o [Godot 4.7.2](https://godotengine.org/download) (versão padrão, não a .NET).
2. Instale o [Git LFS](https://git-lfs.com) e rode `git lfs install` uma vez.
3. Clone o repositório e abra a pasta no Godot (Importar → `project.godot`).
4. Aperte F5. O jogo abre na sala de testes. F3 mostra/esconde o overlay de debug.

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
| Pular | Espaço | A |
| Auto ataque | J | X |
| Dash | K | RB |
| Esquiva | L | B |
| Skills 1 a 4 | U, I, O, P | LB + X/Y/A/B |
| Skill especial | Ç (ABNT2) / ; (US) | RT |
| Poção HP / MP | 1 / 2 | Direcional cima / baixo |
| Interagir | W ou seta para cima | Y |
| Menu / Inventário | Esc / Tab | Start / Select |
| Debug | F3 | — |

As teclas usam a posição física, então funcionam igual em teclados ABNT2 e US.
