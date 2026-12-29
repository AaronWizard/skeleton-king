class_name UseDoorAction
extends TurnAction

var _actor: Actor
var _door: Door


func _init(p_actor: Actor, p_door: Door) -> void:
	_actor = p_actor
	_door = p_door


func run() -> bool:
	if not TileGeometry.rects_are_adjacent(_actor.cell_rect, _door.cell_rect):
		Log.print(
			"Actor '%s' not adjacent to door '%s'" % [_actor.name, _door.name],
			Color.RED
		)
		return false
	if not _door:
		Log.print("No door set", Color.RED)
		return false
	return _door.try_use()
