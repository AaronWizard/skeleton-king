class_name DamageInfo

## Information about damage done to an actor.

## The amount of damage done.
var amount: int

## The direction the attack came from. A direction Vector2.ZERO means no
## direction.
var direction: Vector2

## The attacking actor if any.
var source_actor: Actor


func _init(p_amount: int, p_source_actor: Actor = null,
		p_direction: Vector2 = Vector2.ZERO) -> void:
	amount = p_amount
	source_actor = p_source_actor
	direction = p_direction
