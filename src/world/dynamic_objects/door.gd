@icon("uid://be6muuqddenou")
@tool
class_name Door
extends RectTileObject

const _DOOR_SCENE := preload("uid://b4whngebmcwo7")

@onready var _sprite: Sprite2D = $TileObjectAnchor/Sprite2D


@export var data: DynamicObjectData:
	set(value):
		data = value
		_update_data()


# The door is "on" when it's closed.
@export var is_closed := true:
	set(value):
		if not is_locked or Engine.is_editor_hint():
			is_closed = value
		_update_data()


## If true, the door can not be opened if closed nor closed if open.
@export var is_locked = false


var blocks_move: bool:
	get:
		return is_closed # TODO: Figure out what goes in DynamicObjectData


var blocks_sight: bool:
	get:
		return data.get_state(is_closed).blocks_sight if data else false


static func create_door(p_data: DynamicObjectData) -> Door:
	var door := _DOOR_SCENE.instantiate() as Door
	door.data = p_data
	return door


func _ready() -> void:
	_update_data()


func try_use() -> bool:
	var old_is_closed := is_closed
	is_closed = not is_closed
	return is_closed != old_is_closed


func _update_data() -> void:
	if not is_node_ready():
		return

	_sprite.texture = data.get_state(is_closed).sprite if data else null
	cell_dimensions = data.size if data else Vector2i.ONE
