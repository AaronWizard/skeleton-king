@icon("uid://b4cbcyaoxspyt")
@tool
class_name MapExit
extends SquareTileObject

## An exit to another map marker.
##
## An exit to another map marker. The player actor is moved to the specified
## marker and, possibly, specified map when they overlap. MapExits block all
## other actors.

## The [DesignMap] scene to load. If not set, the player will be sent to a
## marker on the current map.
@export var target_map: PackedScene


## Name of the marker on the target map where the player will be placed.
@export var target_marker: StringName:
	set(value):
		target_marker = value
		update_configuration_warnings()


## True if the map exit has a target marker set.
var has_destination: bool:
	get:
		return not target_marker.is_empty()


func _get_configuration_warnings() -> PackedStringArray:
	var result := PackedStringArray()
	if not target_marker or target_marker.is_empty():
		result.append("Target marker not set")
	return result
