@tool
@icon("uid://xme0hjv8mgiu")
class_name DynamicObjectData
extends Resource

## The data for a dynamic object.
##
## The data for a dynamic object. Specifies a [DynamicObjectState] for each
## state, which determiens the object's sprite and terrain properties when in
## that state. Also defines the object's size in cells.

## The state when the object is "on".
@export var state_on: DynamicObjectState:
	set(value):
		state_on = value
		emit_changed()


## The state when the object is "off".
@export var state_off: DynamicObjectState:
	set(value):
		state_off = value
		emit_changed()


## The object's size in cells.
@export var size := Vector2i.ONE:
	set(value):
		if size != value:
			size = value
			emit_changed()


func get_state(state_toggle: bool) -> DynamicObjectState:
	if state_toggle:
		return state_on
	else:
		return state_off
