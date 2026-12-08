# Regras do projeto Aurora (para quem programa, humano ou IA)

## Versão e linguagem
- Godot 4.7.x, GDScript com tipagem estática. Variável sem tipo é **erro** (configurado no projeto), inclusive variável de `for`.
- Não usar C#.

## Regras de ouro da arquitetura
1. `core/` não conhece tela: nunca referencia `res://gameplay` nem `res://presentation` (há um teste que falha se isso acontecer).
2. Números de balanceamento ficam em `data/`, nunca fixos no código.
3. Moeda, EXP, itens e pontos só mudam por serviços em `core/services/`, que registram a origem.
4. Toda definição de dados herda de `GameData` e tem `id` estável no formato `<tipo>.<nome>` (ex.: `item.sword_wood`). Save e código usam o ID, nunca o caminho.
5. Cenas pequenas e compostas por componentes. Comunicação por sinais e pelo `EventBus`; nada de `get_node("/root/...")` fora dos autoloads.
6. Ações do jogador viram comandos (`CommandBus`, a partir do M1) para o online futuro.

## Estilo
- `snake_case` para arquivos, funções e variáveis; `PascalCase` para classes; `UPPER_CASE` para constantes.
- Um script por classe, com `class_name` e comentário de cabeçalho (`##`) dizendo a responsabilidade.
- Funções com mais de ~40 linhas devem ser divididas.

## Antes de terminar uma mudança
```bash
godot --headless --import
godot --headless --script res://tools/validate_data.gd
godot --headless -s addons/gut/gut_cmdln.gd -gconfig=res://.gutconfig.json
```
Toda lógica nova em `core/` vem com teste em `tests/`.
