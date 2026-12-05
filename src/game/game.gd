class_name Game
extends Node

## The main game scene.
##
## The main game scene. Keeps track of the player, current map, and overall game
## state.

const _PLAYER_NODE_NAME := "Player"

## The [DesignMap] to load on game start.
@export var initial_map_data: PackedScene

## The initial map marker to place the player actor at. The player's origin cell
## is set to the marker's origin cell.
@export var player_span_marker: StringName

## The actor data to initialize the player actor with.
@export var player_data: ActorData


## The player's current map.
var map: Map:
	get:
		return _map


@onready var _map := $Map as Map


var _player: Actor

var _turn_clock := TurnClock.new()
var _interaction_tracker := InteractionTracker.new()

@onready var _camera := $Camera as BoundedCamera
@onready var _game_ui := $GameUI as GameUI

@onready var _no_player_turn_passer := $NoPlayerTurnPasser as Timer


func _ready() -> void:
	if not initial_map_data:
		push_error("initial_map_data not set")
		return

	_init_player()
	_load_map(initial_map_data, player_span_marker)
	_run()


func _init_player() -> void:
	_player = Actor.create_actor(player_data)
	_player.name = _PLAYER_NODE_NAME

	var controller := PlayerController.new()
	_player.set_controller(controller)
	controller.player_input_requested.connect(_start_player_turn)

	_game_ui.set_player(_player, controller)

	_player.remote_transform.remote_path = _camera.get_path()


func _load_map(packed_map_data: PackedScene,
		player_spawn_marker: StringName) -> void:
	_turn_clock.clear()

	if _player.map:
		assert(_player.map == _map)
		_map.remove_actor(_player)

	var map_data: DesignMap = packed_map_data.instantiate()
	_map.load_map(map_data)
	map_data.free()

	var cell := _map.get_marker_cell(player_spawn_marker)
	_map.add_actor(_player, cell)

	_camera.bounds = _map.get_pixel_rect()


func _run() -> void:
	while _player.stats.is_alive:
		await _turn_clock.take_turn()
	_no_player_turn_passer.start()


func _start_player_turn() -> void:
	_interaction_tracker.update(_player)
	_game_ui.set_player_input_active(
		_interaction_tracker.use_object_targeting_data
	)


func _on_map_actor_added(actor: Actor) -> void:
	_turn_clock.add_turn_taker(actor.turn_taker)


func _on_map_actor_removed(actor: Actor) -> void:
	_turn_clock.remove_turn_taker(actor.turn_taker)


func _on_no_player_turn_passer_timeout() -> void:
	await _turn_clock.take_turn()
	_no_player_turn_passer.start()
