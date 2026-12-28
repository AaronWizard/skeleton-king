@icon("uid://qd00bs8lhyes")
@tool
class_name DesignActor
extends DesignTileObject

## A design version of an actor for placing in [DesignMap] scenes while creating
## levels.


@export var data: ActorData:
	set(value):
		data = value
		_update_sprite()
		_set_cell_size(Vector2i(data.size, data.size) if data else Vector2i.ONE)


@export var controller_scene: PackedScene


func _get_configuration_warnings() -> PackedStringArray:
	var result := PackedStringArray()
	if not data:
		result.append("No ActorData")
	return result


func create_actor() -> Actor:
	var actor := Actor.create_actor(data)
	actor.name = name
	actor.origin_cell = origin_cell

	if controller_scene:
		var controller := controller_scene.instantiate() as ActorController
		actor.set_controller(controller)

	return actor


func _get_sprite_texture() -> Texture2D:
	return data.sprite if data else null


func _grid_colour() -> Color:
	return Color.ORANGE


func _origin_colour() -> Color:
	return Color.YELLOW
