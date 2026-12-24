## Um golpe entregue a um alvo. Alvos implementam take_hit(hit: HeroHit) e
## hit_center() -> Vector2.
class_name HeroHit
extends RefCounted

var damage := 1
var critical := false
var knockback := Vector2.ZERO
var stop := 0.05
var element := &"none"
var position := Vector2.ZERO
