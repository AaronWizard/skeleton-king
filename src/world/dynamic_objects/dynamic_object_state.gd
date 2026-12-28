@icon("uid://xme0hjv8mgiu")
class_name DynamicObjectState
extends Resource

## A state for a dynamic object.
##
## A state for a dynamic object. Defines its state and terrain properties.

## The object's sprite when in this state.
@export var sprite: Texture2D:
	set(value):
		sprite = value
		emit_changed()


## True if the object blocks actor movement when in this state.
@export var blocks_move := false

## True if the object blocks sight when in this state.
@export var blocks_sight := false
