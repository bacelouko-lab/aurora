## Le tabelas CSV simples (primeira linha = cabecalho, separador virgula).
class_name CsvTable
extends RefCounted


## Retorna uma lista de dicionarios coluna -> texto.
static func read(path: String) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("[CsvTable] nao abriu %s" % path)
		return rows
	var header := file.get_csv_line()
	while not file.eof_reached():
		var line := file.get_csv_line()
		if line.size() < header.size() or line[0].strip_edges().is_empty():
			continue
		var row := {}
		for i in header.size():
			row[header[i].strip_edges()] = line[i].strip_edges()
		rows.append(row)
	return rows
