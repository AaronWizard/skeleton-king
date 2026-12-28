@icon("uid://be6muuqddenou")
@tool
class_name DesignDoor
extends DesignTileObject


@export var data: DynamicObjectData:
	set(value):
		data = value
		_update_sprite()
		_set_cell_size(data.size if data else Vector2i.ONE)


@export var is_closed := true:
	set(value):
		is_closed = value
		_update_sprite()


@export var is_locked = false


func _get_configuration_warnings() -> PackedStringArray:
	var result := PackedStringArray()
	if not data:
		result.append("No DynamicObjectData")
	return result


func create_door() -> Door:
	var door := Door.create_door(data)
	door.name = name
	door.origin_cell = origin_cell

	door.is_closed = is_closed
	door.is_locked = is_locked

	return door


func _get_sprite_texture() -> Texture2D:
	return data.get_state(is_closed).sprite if data else null


func _grid_colour() -> Color:
	return Color.DARK_RED


func _origin_colour() -> Color:
	return Color.RED
