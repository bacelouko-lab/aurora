## Guarda pecas rigidas ja prontas, uma versao por faixa de angulo, para a
## sombra continuar do lado certo quando a peca gira sem redesenhar tudo.
class_name LitCache
extends RefCounted

const STEP := PI / 12.0

var _arts: Dictionary[Vector3i, InkArt] = {}


## [param build] recebe (art, giro) e desenha a peca; giro converte a direcao
## da luz para o espaco da peca: LUZ.rotated(giro).
func fetch(piece: int, angle: float, build: Callable, variant: int = 0) -> InkArt:
	var bucket := posmod(roundi(angle / STEP), 24)
	var key := Vector3i(piece, bucket, variant)
	if not _arts.has(key):
		var art := InkArt.new()
		build.call(art, -bucket * STEP)
		_arts[key] = art.bake()
	return _arts[key]
