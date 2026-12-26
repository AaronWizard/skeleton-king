@tool
class_name ActorSprite
extends Node2D

## An actor's sprite.
##
## An actor's sprite. Has the sprite texture, facing, and a set of animations.

## Animation has started.
signal animation_started
## Animation has finished.
signal animation_finished

## When the action animation is playing, emitted when the animation has reached
## its "hit" frame.
signal action_frame_reached

## The the possible facings for an actor sprite.
enum Facing { EAST, WEST }

## The set of built-in animations.
enum StandardAnims {
	MOVE_STEP,
	ACTION_AIMED,
	HIT_AIMED,
	DEATH_AIMED
}

const _STANDARD_ANIMS: Dictionary[StandardAnims, StringName] = {
	StandardAnims.MOVE_STEP: &"move_step",
	StandardAnims.ACTION_AIMED: &"action_aimed",
	StandardAnims.HIT_AIMED: &"hit_aimed",
	StandardAnims.DEATH_AIMED: &"death_aimed"
}


## The sprite texture.
@export var texture: Texture2D:
	get:
		if not is_node_ready():
			await ready
		return _sprite.texture
	set(value):
		if not is_node_ready():
			await ready
		_sprite.texture = value


## The sprite's current facing.
@export var facing: Facing:
	get:
		if not is_node_ready():
			await ready
		var result := Facing.EAST
		if _sprite.flip_h:
			result = Facing.WEST
		return result
	set(value):
		if not is_node_ready():
			await ready
		_sprite.flip_h = value == Facing.WEST


## The sprite's offset from its origin in cells.
@export var cell_offset: Vector2:
	get:
		return _offset_direction * _offset_distance
	set(value):
		_offset_direction = value.normalized()
		_offset_distance = value.length()
		_set_cell_offset()


## The normalized vector from the sprite's origin to its current offset.
@export var offset_direction: Vector2:
	get:
		return _offset_direction
	set(value):
		_offset_direction = value.normalized()
		_set_cell_offset()


## The distance between the sprite's origin and its current offset in cells.
@export var offset_distance: float:
	get:
		return _offset_distance
	set(value):
		_offset_distance = value
		_set_cell_offset()


## True if an animation is playing.
var animation_playing: bool:
	get:
		return _animation_playing


var _offset_direction := Vector2.ZERO
var _offset_distance := 0.0
var _animation_playing := false

@onready var _sprite: Sprite2D = $Sprite
@onready var _animation_player: AnimationPlayer = $AnimationPlayer


## Resets the sprite's offset to its origin.
func reset_offset() -> void:
	_offset_direction = Vector2.ZERO
	_offset_distance = 0.0
	_set_cell_offset()


## Play a standard animation.
func play_standard_anim(anim_info: AnimInfo) -> void:
	_signal_anim_start()

	offset_distance = anim_info.offset_distance
	offset_direction = anim_info.offset_direction

	_animation_player.play(_STANDARD_ANIMS[anim_info.anim])
	if _animation_player.is_playing():
		await _animation_player.animation_finished

	_signal_anim_end()


func _set_cell_offset() -> void:
	if not is_node_ready():
		await ready
	_sprite.position = offset_direction * offset_distance \
			* Vector2(TileObject.TILE_SIZE)


func _set_facing_from_offset_direction() -> void:
	if offset_direction.x < 0:
		facing = Facing.WEST
	elif offset_direction.x > 0:
		facing = Facing.EAST


func _signal_anim_start() -> void:
	_animation_playing = true
	animation_started.emit()


func _signal_anim_end() -> void:
	_animation_playing = false
	animation_finished.emit()


func _signal_action_frame() -> void:
	action_frame_reached.emit()


class AnimInfo:
	var anim: StandardAnims
	var offset_direction: Vector2
	var offset_distance: float

	func _init(p_anim: StandardAnims, p_offset_direction: Vector2,
			p_offset_distance: float) -> void:
		anim = p_anim
		offset_direction = p_offset_direction
		offset_distance = p_offset_distance
