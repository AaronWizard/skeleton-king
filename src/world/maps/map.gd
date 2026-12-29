@icon("uid://33e4vppa4045")
class_name Map
extends Node2D

signal actor_added(actor: Actor)
signal actor_removed(actor: Actor)

signal animation_started
signal animations_finished

@export var terrain_library: TerrainLibrary


var actors: Array[Actor]:
	get:
		var result: Array[Actor] = []
		result.assign(_actor_layer.get_children())
		return result


var animations_running: bool:
	get:
		return _animation_tracker.animations_running


var mouse_cell: Vector2i:
	get:
		return _terrain_layer.mouse_cell


var events: MapEvents:
	get:
		return _map_events


var _map_events := MapEvents.new()
var _animation_tracker := AnimationTracker.new()

@onready var _terrain_layer: TerrainLayer = $TerrainLayer
@onready var _actor_layer: TileObjectLayer = $ActorLayer
@onready var _door_layer: TileObjectLayer = $DoorLayer
@onready var _exit_layer: TileObjectLayer = $ExitLayer
@onready var _marker_layer: TileObjectLayer = $MarkerLayer


func _ready() -> void:
	_terrain_layer.terrain_library = terrain_library
	_animation_tracker.animation_started.connect(animation_started.emit)
	_animation_tracker.animations_finished.connect(animations_finished.emit)


func load_map(design_map: DesignMap) -> void:
	_clear()

	for tilemap in design_map.terrain:
		_terrain_layer.add_child(tilemap)
	_terrain_layer.update_dimensions()

	for actor in design_map.actors:
		add_actor(actor, actor.origin_cell)

	for door in design_map.doors:
		_door_layer.add_child(door)
	for exit in design_map.exits:
		_exit_layer.add_child(exit)
	for marker in design_map.markers:
		_marker_layer.add_child(marker)


func get_pixel_rect() -> Rect2i:
	return _terrain_layer.get_pixel_rect()


func get_cell_rect() -> Rect2i:
	return _terrain_layer.get_cell_rect()

#region Actors

func add_actor(actor: Actor, cell: Vector2i) -> void:
	actor.origin_cell = cell
	_actor_layer.add_child(actor)
	actor.map = self
	_animation_tracker.observe_actor(actor)
	actor_added.emit(actor)


func remove_actor(actor: Actor) -> void:
	if actor not in _actor_layer.get_children():
		push_error("Actor '%s' not on this map" % actor.name)
		return
	_actor_layer.remove_child(actor)
	actor.map = null
	_animation_tracker.unobserve_actor(actor)
	actor_removed.emit(actor)


func get_actor_on_cell(cell: Vector2i) -> Actor:
	return _actor_layer.get_object_on_cell(cell) as Actor


func actor_can_enter_cell(
		actor: Actor, cell: Vector2i,
		ignore_other_actors: bool, _ignore_closed_doors: bool
		) -> bool:
	if not _terrain_layer.actor_can_enter_cell(actor, cell):
		return false
	if ignore_other_actors:
		return true
	if _actor_layer.object_would_overlap_others_at_cell(actor, cell):
		return false

	var doors := _door_layer.get_objects_in_rect(actor.get_rect_at_cell(cell))
	for d: Door in doors:
		if d.blocks_move:
			return false

	return true


func get_actors_in_rect(rect: Rect2i) -> Array[Actor]:
	var result: Array[Actor] = []
	result.assign(_actor_layer.get_objects_in_rect(rect))
	return result


func get_actors_on_cells(cells: Array[Vector2i]) -> Array[Actor]:
	var result: Array[Actor] = []
	result.assign(_actor_layer.get_objects_on_cells(cells))
	return result


#endregion Actors

func get_terrain(cell: Vector2i) -> Terrain:
	return _terrain_layer.get_terrain(cell)


func get_door(cell: Vector2i) -> Door:
	return _door_layer.get_object_on_cell(cell) as Door


func get_exit(rect: Rect2i) -> MapExit:
	var exits := _exit_layer.get_objects_in_rect(rect)
	return exits.front() as MapExit if not exits.is_empty() else null

#endregion

#region Markers

func has_marker(marker_name: StringName) -> bool:
	return _marker_layer.has_node(NodePath(marker_name))


func get_marker_cell(marker_name: StringName) -> Vector2i:
	var marker := _marker_layer.get_node(NodePath(marker_name)) as TileObject
	return marker.origin_cell if marker else Vector2i.ONE

#endregion Markers

func _clear() -> void:
	for actor in actors:
		remove_actor(actor)
		actor.queue_free()

	_clear_layer(_terrain_layer)
	_clear_layer(_marker_layer)


static func _clear_layer(layer: Node) -> void:
	while layer.get_child_count() > 0:
		var c := layer.get_child(0)
		layer.remove_child(c)
		c.free()
