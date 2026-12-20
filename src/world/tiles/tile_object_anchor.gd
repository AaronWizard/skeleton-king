@icon("uid://cbnjt51pc0ii7")
@tool
class_name TileObjectAnchor
extends Node2D

## An anchor in a [TileObject].
##
## An anchor in a [TileObject]. Aligns itself to a parent tile object based on
## an anchor point scaled to the parent's size. Maintains its alignment as the
## parent's dimensions change.

## The anchor point, relative to the dimensions of the parent tile object.[br]
## [br]
## Examples:[br]
## - (0.5, 0.5): Center[br]
## - (0.5, 1.0): Bottom centre
@export var anchor := Vector2(0.5, 0.5):  # centre; (0.5, 1) = bottom centre
	set(value):
		anchor = value
		_update_position()


var _tile_object: TileObject


func _get_configuration_warnings() -> PackedStringArray:
	var result := PackedStringArray()
	if get_parent() is not TileObject:
		result.append('Parent is not a TileObject')
	return result


func _enter_tree() -> void:
	_tile_object = get_parent() as TileObject
	if _tile_object:
		_tile_object.dimensions_changed.connect(_update_position)
	_update_position()


func _exit_tree() -> void:
	if _tile_object:
		_tile_object.dimensions_changed.disconnect(_update_position)
		_tile_object = null


func _update_position() -> void:
	if _tile_object:
		position = _tile_object.get_local_point(anchor)
