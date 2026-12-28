@icon("uid://be6muuqddenou")
@tool
class_name DesignDoor
extends RectTileObject


@export var data: DynamicObjectData:
	set(value):
		data = value
		_update_data()


@export var is_closed := true:
	set(value):
		is_closed = value
		_update_data()


@export var is_locked = false


var _sprite: Sprite2D


func _ready() -> void:
	if Engine.is_editor_hint():
		var anchor := TileObjectAnchor.new()
		anchor.anchor = Vector2(0.5, 0.5)
		add_child(anchor)
		move_child(anchor, 0)

		_sprite = Sprite2D.new()
		anchor.add_child(_sprite)
	_update_data()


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


func _update_data() -> void:
	if not is_node_ready():
		return

	_sprite.texture = data.get_state(is_closed).sprite if data else null
	cell_dimensions = data.size if data else Vector2i.ONE


func _grid_colour() -> Color:
	return Color.DARK_RED


func _origin_colour() -> Color:
	return Color.RED
