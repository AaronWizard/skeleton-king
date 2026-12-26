class_name DamageEffect
extends AbilityEffect


func run(data: AbilityData) -> void:
	if not data.target_actor or not data.target_actor.is_alive:
		return

	var direction := _get_attack_direction(data)
	var damage_info := DamageFormula.attack(
			data.source_actor, data.target_actor, direction)
	await data.target_actor.take_damage(
		damage_info,
		ActorSprite.StandardAnims.HIT_AIMED,
		ActorSprite.StandardAnims.DEATH_AIMED
	)


func utility_score(data: AbilityData) -> float:
	if not data.target_actor or not data.target_actor.is_alive:
		return 0.0

	var direction := _get_attack_direction(data)
	var damage_info := DamageFormula.attack(
			data.source_actor, data.target_actor, direction)

	var initial_stamina := data.target_actor.stamina
	var final_stamina := maxi(0, initial_stamina - damage_info.amount)
	return 1.0 - (float(final_stamina) / float(initial_stamina))


static func _get_attack_direction(data: AbilityData) -> Vector2:
	var direction: Vector2i
	if data.target_type == TargetType.Type.ACTOR:
		direction = \
				data.target_actor.origin_cell - data.source_actor.origin_cell
	else:
		direction = data.target_cell - data.source_actor.origin_cell
	return direction
