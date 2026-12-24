## Vida, energia e experiencia do heroi.
class_name HeroStats
extends Node

signal changed
signal leveled_up(level: int)

@export var max_health := 120
@export var max_energy := 100.0
@export var energy_regen := 20.0
@export var base_attack := 10

var health := 120
var energy := 100.0
var level := 1
var experience := 0


func _ready() -> void:
	health = max_health


func _process(delta: float) -> void:
	if energy < max_energy:
		energy = minf(energy + energy_regen * delta, max_energy)
		changed.emit()


func experience_needed() -> int:
	return 40 + (level - 1) * 30


func spend_energy(amount: float) -> bool:
	if energy < amount:
		return false
	energy -= amount
	changed.emit()
	return true


func hurt(amount: int) -> void:
	health = maxi(health - amount, 0)
	changed.emit()


func restore() -> void:
	health = max_health
	energy = max_energy
	changed.emit()


func gain_experience(amount: int) -> void:
	experience += amount
	while experience >= experience_needed():
		experience -= experience_needed()
		level += 1
		max_health += 10
		base_attack += 2
		health = max_health
		leveled_up.emit(level)
	changed.emit()
