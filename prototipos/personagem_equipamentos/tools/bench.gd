## Ferramenta: mede quanto custa desenhar cada camada do personagem.
## Uso: godot --headless --path . res://tools/bench.tscn
extends Node2D


func _ready() -> void:
	var visual: PaperDoll = preload("res://character/paper_doll.tscn").instantiate()
	add_child(visual)
	for id: StringName in [&"item.sword_fire", &"item.helm_knight", &"item.wings_feather"]:
		visual.equipment.equip(ItemDatabase.get_item(id))
	await get_tree().process_frame
	await get_tree().process_frame
	visual.set_process(false)
	var probe := RigLayer.new()
	add_child(probe)
	var slime := Slime.new()
	var dummy := TrainingDummy.new()
	probe.painter = func(ci: CanvasItem) -> void:
		var total := 0.0
		for layer_name: StringName in CharacterRig.LAYERS:
			var layer := visual.rig.layer(layer_name)
			var nodes: Array[Node] = [layer]
			nodes.append_array(layer.get_children())
			for node: RigLayer in nodes:
				if node.painter.is_valid():
					total += _measure("%s/%s" % [layer_name, node.name], func() -> void: node.painter.call(ci))
		print("personagem: %.2f ms" % total)
		_measure("slime", func() -> void: slime._paint(InkArt.new()))
		_measure("boneco", func() -> void: dummy._paint(InkArt.new()))
		_measure("esqueleto", func() -> void: visual.advance(0.016, RigMotion.new()))
	probe.queue_redraw()
	await get_tree().process_frame
	await get_tree().process_frame
	slime.free()
	dummy.free()
	get_tree().quit()


func _measure(label: String, action: Callable) -> float:
	var start := Time.get_ticks_usec()
	for _i: int in 40:
		action.call()
	var ms := (Time.get_ticks_usec() - start) / 40000.0
	print("%-34s %.3f ms" % [label, ms])
	return ms
