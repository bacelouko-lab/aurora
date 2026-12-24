## Testes sem interface. Uso:
##   godot --headless --path . res://tests/run_tests.tscn
extends Node

const WEAPON := EquipmentItem.Slot.WEAPON
const HEAD := EquipmentItem.Slot.HEAD
const BACK := EquipmentItem.Slot.BACK

var _checks := 0
var _failures := 0
var _arena: Arena
var _hero: Hero


func _ready() -> void:
	seed(3)
	process_mode = Node.PROCESS_MODE_ALWAYS
	_arena = preload("res://arena/arena.tscn").instantiate()
	add_child(_arena)
	_hero = _arena.hero
	for foe: Foe in _arena.foes:
		foe.contact_damage = 0
	await _frames(5)
	_test_items()
	await _test_movement()
	await _test_combo()
	await _test_air_attack_and_dash()
	await _test_swaps_do_not_disturb_animation()
	await _test_grip_and_sockets()
	await _test_hurt()
	_test_bag()
	await _test_skills()
	await _test_inventory()
	_test_portability()
	print("%d verificacoes, %d falhas" % [_checks, _failures])
	get_tree().quit(1 if _failures > 0 else 0)


func _check(condition: bool, message: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		printerr("FALHOU: ", message)


func _frames(count: int) -> void:
	for _i: int in count:
		await get_tree().physics_frame


func _key(action: StringName, pressed: bool) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = pressed
	Input.parse_input_event(event)


func _tap(action: StringName) -> void:
	_key(action, true)
	await _frames(2)
	_key(action, false)


func _reset() -> void:
	for action: StringName in HeroInput.ACTIONS:
		_key(action, false)
	_hero.global_position = Vector2(300, 0)
	_hero.velocity = Vector2.ZERO
	_hero.visual.facing = 1.0
	_hero.stats.restore()
	await _frames(60)


func _state() -> DollAnimator.State:
	return _hero.visual.animator.state


func _test_items() -> void:
	var ids: Dictionary[StringName, bool] = {}
	for item: EquipmentItem in ItemDatabase.all():
		_check(String(item.id).begins_with("item."), "id fora do padrao: %s" % item.id)
		_check(not ids.has(item.id), "id repetido: %s" % item.id)
		ids[item.id] = true
		_check(not item.display_name.is_empty(), "sem nome: %s" % item.id)
		var visual := item.create_visual()
		_check(not visual.layers().is_empty(), "sem camadas: %s" % item.id)
		for layer: StringName in visual.layers():
			_check(layer in CharacterRig.LAYERS, "camada inexistente em %s" % item.id)
	_check(ItemDatabase.by_slot(WEAPON).size() >= 3, "faltam armas")
	_check(ItemDatabase.by_slot(HEAD).size() >= 2, "faltam itens de cabeca")
	_check(ItemDatabase.by_slot(BACK).size() >= 3, "faltam itens de costas")


func _test_movement() -> void:
	await _reset()
	_check(_state() == DollAnimator.State.IDLE, "deveria estar parado")
	var start := _hero.global_position.x
	_key(&"hero_right", true)
	await _frames(45)
	_check(_state() == DollAnimator.State.RUN, "deveria estar correndo")
	_check(_hero.global_position.x > start + 100.0, "nao andou")
	_key(&"hero_jump", true)
	await _frames(4)
	_check(_state() == DollAnimator.State.JUMP, "deveria estar pulando")
	var saw_fall := false
	for _i: int in 60:
		await _frames(1)
		saw_fall = saw_fall or _state() == DollAnimator.State.FALL
	_check(saw_fall, "nunca entrou em queda")
	_check(_hero.is_on_floor(), "nao voltou ao chao")


func _test_combo() -> void:
	await _reset()
	_hero.global_position.x = _arena.foes[0].global_position.x - 90.0
	var seen: Array[StringName] = []
	var hits: Array[int] = [0]
	var count := func(_hit: HeroHit, _move: AttackMove) -> void: hits[0] += 1
	_hero.hit_landed.connect(count)
	for _i: int in 110:
		if _i % 6 == 0 and seen.size() < 3:
			_key(&"hero_attack", true)
		elif _i % 6 == 3:
			_key(&"hero_attack", false)
		await _frames(1)
		if _hero.is_attacking():
			var id := _hero.visual.animator.attack.id
			if id not in seen:
				seen.append(id)
	_hero.hit_landed.disconnect(count)
	_check(seen == ([&"slash_down", &"slash_up", &"heavy_slam"] as Array[StringName]), "ordem do combo: %s" % [seen])
	_check(hits[0] >= 3, "acertos no boneco: %d" % hits[0])


func _test_air_attack_and_dash() -> void:
	await _reset()
	_key(&"hero_jump", true)
	await _frames(12)
	await _tap(&"hero_attack")
	_check(_hero.is_attacking() and _hero.visual.animator.attack.id == &"air_slash", "ataque no ar")
	await _reset()
	await _tap(&"hero_dash")
	_check(_state() == DollAnimator.State.DASH, "dash com Shift")
	await _reset()
	await _tap(&"hero_right")
	await _frames(3)
	await _tap(&"hero_right")
	_check(_state() == DollAnimator.State.DASH, "dash com toque duplo")


## Compara a mesma sequencia com e sem trocas: as poses tem de ser identicas.
func _test_swaps_do_not_disturb_animation() -> void:
	for scenario: String in ["correndo", "pulando", "combo"]:
		var plain := _simulate(scenario, false)
		var swapped := _simulate(scenario, true)
		var worst := 0.0
		for i: int in plain.size():
			worst = maxf(worst, plain[i].distance_to(swapped[i]))
		_check(worst < 0.001, "troca mexeu na animacao (%s): %f" % [scenario, worst])
	await _reset()
	_key(&"hero_right", true)
	await _frames(40)
	for action: StringName in [&"hero_weapon_1", &"hero_cycle_head", &"hero_cycle_back", &"hero_weapon_3", &"hero_cycle_head", &"hero_cycle_back"]:
		var before := _hero.visual.animator.time
		await _tap(action)
		_check(_state() == DollAnimator.State.RUN and _hero.visual.animator.time > before, "corrida reiniciou com %s" % action)
	_check(_hero.visual.equipment.get_equipped(WEAPON).id == &"item.sword_fire", "tecla 3 equipa a espada de fogo")
	await _reset()


func _simulate(scenario: String, swap: bool) -> Array[Vector2]:
	var visual: PaperDoll = preload("res://character/paper_doll.tscn").instantiate()
	add_child(visual)
	seed(9)
	visual.equipment.equip(ItemDatabase.by_slot(WEAPON)[1])
	var animator := visual.animator
	var trace: Array[Vector2] = []
	for frame: int in 90:
		if frame == 5:
			match scenario:
				"correndo": animator.play(DollAnimator.State.RUN)
				"pulando": animator.play(DollAnimator.State.JUMP)
		if scenario == "combo" and frame % 25 == 5:
			animator.play_attack(AttackLibrary.combo()[mini(frame / 25, 2)], 1.0)
		if swap and frame % 7 == 0:
			visual.equipment.cycle(frame / 7 % 3, frame % 14 == 0)
		visual.advance(1.0 / 60.0, RigMotion.new(Vector2(400, 0)))
		var j := visual.rig.joints
		trace.append_array([j.hand_f, j.head.origin, j.ankle_b, j.weapon_socket.x * 100.0])
	visual.free()
	return trace


## Em todos os golpes e com todas as armas, o cabo fica no centro da mao.
func _test_grip_and_sockets() -> void:
	var visual: PaperDoll = preload("res://character/paper_doll.tscn").instantiate()
	add_child(visual)
	var moves := AttackLibrary.combo().duplicate()
	moves.append(AttackLibrary.air())
	for skill: HeroSkill in _hero.skills:
		moves.append(skill.move())
	for weapon: EquipmentItem in ItemDatabase.by_slot(WEAPON):
		visual.equipment.equip(weapon)
		for slot_item: EquipmentItem in ItemDatabase.by_slot(HEAD) + ItemDatabase.by_slot(BACK):
			visual.equipment.equip(slot_item)
		for move: AttackMove in moves:
			visual.animator.play_attack(move, weapon.attack_speed)
			var worst := 0.0
			for _i: int in 40:
				visual.advance(1.0 / 60.0, RigMotion.new())
				var grip := visual.rig.layer(&"GearWeapon").get_child(0) as Node2D
				worst = maxf(worst, grip.position.distance_to(visual.rig.joints.hand_f))
				var hat := visual.rig.layer(&"GearHead").get_child(0) as Node2D
				worst = maxf(worst, hat.position.distance_to(visual.rig.joints.head.origin))
			_check(worst < 0.01, "%s soltou da mao em %s: %f" % [weapon.id, move.id, worst])
	for slot: EquipmentItem.Slot in EquipmentItem.Slot.values():
		visual.equipment.unequip(slot)
	for layer: StringName in CharacterRig.LAYERS:
		_check(visual.rig.layer(layer).get_child_count() == 0, "sobrou peca em %s" % layer)
	visual.free()
	await _frames(1)


func _test_hurt() -> void:
	await _reset()
	var health := _hero.stats.health
	_hero.take_damage(20, _hero.global_position + Vector2(40, 0))
	_check(_state() == DollAnimator.State.HURT, "animacao de dano")
	_check(_hero.stats.health < health, "perde vida")
	await _frames(90)


## Bolsa sem tela: nada some, nada duplica, 20 espacos.
func _test_bag() -> void:
	var bag := _hero.bag
	_check(HeroBag.CAPACITY == 20, "a bolsa tem 20 espacos")
	_check(ItemDatabase.all().size() == 20, "20 itens no banco")
	_check(_owned() == 20, "todos os itens na bolsa ou no corpo: %d" % _owned())
	for item: EquipmentItem in ItemDatabase.all():
		bag.equip_item(item)
		_check(_hero.visual.equipment.get_equipped(item.slot) == item and bag.find(item) < 0, "equipar tira da bolsa: %s" % item.id)
		_check(_owned() == 20, "item perdido ou repetido com %s" % item.id)
	for slot: EquipmentItem.Slot in EquipmentItem.Slot.values():
		_check(bag.unequip(slot), "guardar slot %d" % slot)
	_check(bag.is_full() and bag.count() == 20, "bolsa cheia com 20")
	_check(not bag.add(ItemDatabase.all()[0]), "bolsa cheia recusa o 21o item")
	var first := bag.item_at(0)
	bag.equip_from(0)
	_check(bag.item_at(0) == null, "espaco liberado ao equipar")
	var other := ItemDatabase.by_slot(first.slot).filter(func(i: EquipmentItem) -> bool: return i != first)[0] as EquipmentItem
	var at := bag.find(other)
	bag.equip_from(at)
	_check(bag.item_at(at) == first, "a troca devolve ao mesmo espaco")
	bag.move(at, 0)
	_check(bag.item_at(0) == first and bag.item_at(at) == null, "mover para espaco vazio")
	bag.add(other)
	_check(bag.is_full() and not bag.unequip(other.slot), "bolsa cheia nao deixa desequipar")
	_check(_hero.visual.equipment.get_equipped(other.slot) == other, "o item continua no corpo")
	bag._cells[bag.find(other)] = null
	bag.sort()
	_check(_owned() == 20, "organizar nao perde itens")


func _owned() -> int:
	var seen: Dictionary[StringName, bool] = {}
	var total := 0
	for i: int in HeroBag.CAPACITY:
		if _hero.bag.item_at(i):
			seen[_hero.bag.item_at(i).id] = true
			total += 1
	for slot: EquipmentItem.Slot in EquipmentItem.Slot.values():
		var item := _hero.visual.equipment.get_equipped(slot)
		if item:
			seen[item.id] = true
			total += 1
	return total if total == seen.size() else -1


func _test_skills() -> void:
	var rising := _hero.skills[0]
	var charge := _hero.skills[1]
	var slime := _arena.foes[1]
	_check(_hero.skills.size() == 2 and rising.id == &"skill.rising_slash" and charge.id == &"skill.charge", "as 2 habilidades do Aprendiz")
	await _reset()
	await _face(slime, 80.0)
	var energy := _hero.stats.energy
	await _tap(&"hero_skill_1")
	_check(_hero.current_skill() == rising, "Corte Ascendente comeca")
	_check(_hero.stats.energy <= energy - rising.energy_cost + 2.0, "gasta energia")
	var top := 0.0
	for _i: int in 60:
		await _frames(1)
		top = minf(top, slime.global_position.y)
	_check(top < -120.0, "inimigo vai para o alto: %f" % top)
	_check(slime.health < slime.max_health, "Corte Ascendente causa dano")
	_check(_hero.cooldown_left(rising) > 0.0, "entra em recarga")
	await _tap(&"hero_skill_1")
	await _frames(3)
	_check(_hero.current_skill() == null, "nao repete durante a recarga")
	await _reset()
	await _face(slime, 100.0)
	var start := _hero.global_position.x
	var foe_start := slime.global_position.x
	await _tap(&"hero_skill_2")
	await _frames(40)
	_check(_hero.global_position.x > start + 110.0, "Investida avanca: %f" % (_hero.global_position.x - start))
	_check(slime.global_position.x > foe_start + 110.0, "Investida empurra: %f" % (slime.global_position.x - foe_start))
	await _frames(220)
	_hero.stats.energy = 2.0
	await _tap(&"hero_skill_2")
	await _frames(3)
	_check(_hero.current_skill() == null, "sem energia nao usa")
	await _reset()
	await _tap(&"hero_skill_1")
	var before := _hero.visual.animator.time
	await _tap(&"hero_cycle_head")
	_check(_hero.current_skill() == rising and _hero.visual.animator.time > before, "troca de item no meio da habilidade")
	await _frames(60)


func _face(foe: Foe, gap: float) -> void:
	_hero.global_position = Vector2(1200, 0)
	await _frames(2)
	foe.health = foe.max_health
	foe.velocity = Vector2.ZERO
	foe.global_position = Vector2(1200 + gap, 0)


func _test_inventory() -> void:
	await _reset()
	await _tap(&"hero_inventory")
	var panel := _arena.inventory
	_check(panel.visible and get_tree().paused, "inventario abre e pausa")
	_check(panel.bag_cells.size() == 20 and panel.body_cells.size() == 3, "20 espacos na bolsa e 3 no corpo")
	for item: EquipmentItem in ItemDatabase.all():
		if _hero.bag.find(item) < 0:
			continue
		await _click(panel.bag_cells[_hero.bag.find(item)])
		_check(_hero.visual.equipment.get_equipped(item.slot) == item, "clique equipa %s" % item.id)
		_check(panel._preview.equipment.get_equipped(item.slot) == item, "previa de %s" % item.id)
	for cell: BagCell in panel.body_cells:
		await _click(cell)
		_check(_hero.visual.equipment.get_equipped(cell.slot) == null, "clique guarda slot %d" % cell.slot)
	var helm := ItemDatabase.get_item(&"item.helm_knight")
	await _drag(panel.bag_cells[_hero.bag.find(helm)], panel.body_cells[WEAPON])
	_check(_hero.visual.equipment.get_equipped(WEAPON) == null, "elmo nao entra no espaco da arma")
	await _drag(panel.bag_cells[_hero.bag.find(helm)], panel.body_cells[HEAD])
	_check(_hero.visual.equipment.get_equipped(HEAD) == helm, "arrastar para o corpo equipa")
	var free := _hero.bag.find(null)
	await _drag(panel.body_cells[HEAD], panel.bag_cells[free])
	_check(_hero.bag.item_at(free) == helm, "arrastar do corpo guarda no espaco escolhido")
	var a := _hero.bag.item_at(0)
	var b := _hero.bag.item_at(7)
	await _drag(panel.bag_cells[0], panel.bag_cells[7])
	_check(_hero.bag.item_at(0) == b and _hero.bag.item_at(7) == a, "arrastar troca os lugares")
	_check(_owned() == 20, "nada se perdeu na tela")
	await _tap(&"hero_inventory")
	_check(not panel.visible and not get_tree().paused, "inventario fecha")


func _drag(from: Control, to: Control) -> void:
	var start := from.get_global_rect().get_center()
	var finish := to.get_global_rect().get_center()
	await _mouse(start, true)
	for i: int in 6:
		var event := InputEventMouseMotion.new()
		event.position = start.lerp(finish, (i + 1) / 6.0)
		event.global_position = event.position
		event.relative = (finish - start) / 6.0
		event.button_mask = MOUSE_BUTTON_MASK_LEFT
		get_viewport().push_input(event, true)
		await _frames(1)
	await _mouse(finish, false)


func _mouse(at: Vector2, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed
	event.position = at
	event.global_position = at
	get_viewport().push_input(event, true)
	await _frames(1)


## Clique de mouse de verdade no centro do espaco.
func _click(target: Control) -> void:
	for pressed: bool in [true, false]:
		await _mouse(target.get_global_rect().get_center(), pressed)


## character/ e equipment/ nao podem depender do resto do prototipo, e o
## personagem nao usa nenhuma imagem ou modelo 3D.
func _test_portability() -> void:
	for folder: String in ["res://character", "res://equipment"]:
		for file: String in _files(folder):
			if file.get_extension() in ["gd", "tscn", "tres"]:
				var text := FileAccess.get_file_as_string(file)
				for banned: String in ["res://arena", "res://ui", "res://player", "res://tools"]:
					_check(not text.contains(banned), "%s depende de %s" % [file, banned])
			_check(file.get_extension() not in ["png", "jpg", "webp", "svg", "glb", "gltf", "obj", "fbx"], "imagem/modelo: %s" % file)


func _files(folder: String) -> Array[String]:
	var out: Array[String] = []
	for file: String in DirAccess.get_files_at(folder):
		out.append(folder.path_join(file))
	for sub: String in DirAccess.get_directories_at(folder):
		out.append_array(_files(folder.path_join(sub)))
	return out
