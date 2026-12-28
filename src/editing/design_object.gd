@tool
@abstract
class_name DesignTileObject
extends TileObject

## An object placed on a [DesignMap].
##
## An object placed on a [DesignMap]. Meant to represent a runtime object on a
## [Map] that's created when the map is loaded.

var _sprite: Sprite2D


func _ready() -> void:
	if Engine.is_editor_hint():
		var anchor := TileObjectAnchor.new()
		anchor.anchor = Vector2(0.5, 0.5)
		add_child(anchor)
		move_child(anchor, 0)

		_sprite = Sprite2D.new()
		anchor.add_child(_sprite)

		_update_sprite()


## Update the sprite.[br]
## For internal use, such as when updating a property that changes the sprite.
func _update_sprite() -> void:
	if Engine.is_editor_hint() and is_node_ready():
		_sprite.texture = _get_sprite_texture()


## Get the current sprite texture.
@abstract func _get_sprite_texture() -> Texture2D
