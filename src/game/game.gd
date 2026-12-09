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
@export var initial_player_spawn_marker: StringName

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

var _pending_exit: MapExit

@onready var _camera := $Camera as BoundedCamera
@onready var _game_ui := $GameUI as GameUI

@onready var _no_player_turn_passer := $NoPlayerTurnPasser as Timer


func _ready() -> void:
	if not initial_map_data:
		push_error("initial_map_data not set")
		return
	if not initial_player_spawn_marker:
		push_error("player_span_marker not set")
		return
	if not player_data:
		push_error("player_data not set")
		return

	_init_player()

	var map_data := initial_map_data.instantiate() as DesignMap
	_load_map(map_data, initial_player_spawn_marker)
	map_data.free()

	_run()


func _init_player() -> void:
	_player = Actor.create_actor(player_data)
	_player.name = _PLAYER_NODE_NAME

	var controller := PlayerController.new()
	_player.set_controller(controller)
	controller.player_input_requested.connect(_start_player_turn)

	_game_ui.set_player(_player, controller)
	_player.remote_transform.remote_path = _camera.get_path()

	_player.moved.connect(_on_player_moved)


func _load_map(map_data: DesignMap, player_spawn_marker: StringName) -> void:
	#_turn_clock.clear()
	_pending_exit = null

	if _player.map:
		assert(_player.map == _map)
		_map.remove_actor(_player)

	_map.load_map(map_data)

	var cell := _map.get_marker_cell(player_spawn_marker)
	_map.add_actor(_player, cell)

	_camera.bounds = _map.get_pixel_rect()


func _run() -> void:
	while _player.stats.is_alive:
		await _turn_clock.take_turn()
		if _pending_exit:
			await _switch_map()
	_no_player_turn_passer.start()


func _switch_map() -> void:
	if _map.animations_running:
		await _map.animations_finished

	var next_map := _pending_exit.load_map()
	_load_map(next_map, _pending_exit.target_marker)


func _start_player_turn() -> void:
	_interaction_tracker.update(_player)
	_game_ui.set_player_input_active(
		_interaction_tracker.use_object_targeting_data
	)


func _on_map_actor_added(actor: Actor) -> void:
	_turn_clock.add_turn_taker(actor.turn_taker)


func _on_map_actor_removed(actor: Actor) -> void:
	_turn_clock.remove_turn_taker(actor.turn_taker)
	if actor != _player:
		actor.queue_free()


func _on_player_moved(_old_cell: Vector2i) -> void:
	var exit := _map.get_exit(_player.cell_rect)
	if exit:
		_pending_exit = exit


func _on_no_player_turn_passer_timeout() -> void:
	await _turn_clock.take_turn()
	_no_player_turn_passer.start()
