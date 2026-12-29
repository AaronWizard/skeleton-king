class_name DoorActionFactory
extends TargetedActionFactory

var _actor: Actor


func _init(p_actor: Actor) -> void:
	_actor = p_actor


func create_action(target: Vector2i) -> TurnAction:
	var door := _actor.map.get_door(target)
	return UseDoorAction.new(_actor, door)
