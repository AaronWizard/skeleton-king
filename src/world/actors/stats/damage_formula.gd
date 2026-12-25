class_name DamageFormula

## The formula for actors taking damage.

## Determine the damage done to [param target] when attacked by [param source].
static func attack(source: Actor, _target: Actor, direction: Vector2) \
		-> DamageInfo:
	return DamageInfo.new(source.stats.attack, source, direction)
