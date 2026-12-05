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
		return _actor_layer.actors


var useable_objects: Array[UseableObject]:
	get:
		return _useable_object_layer.objects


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

@onready var _terrain_layer := $TerrainLayer as TerrainLayer
@onready var _useable_object_layer := $UseableObjectLayer as UseableObjectLayer
@onready var _actor_layer := $ActorLayer as ActorLayer
@onready var _exit_layer := $ExitLayer as ExitLayer
@onready var _marker_layer := $MarkerLayer as MarkerLayer


func _ready() -> void:
	_terrain_layer.terrain_library = terrain_library
	_animation_tracker.animation_started.connect(animation_started.emit)
	_animation_tracker.animations_finished.connect(animations_finished.emit)


func load_map(design_map: DesignMap) -> void:
	_clear()

	for tilemap in design_map.terrain:
		_terrain_layer.add_child(tilemap)
	_terrain_layer.update_dimensions()

	for object in design_map.useable_objects:
		_add_useable_object(object)
	for actor in design_map.actors:
		add_actor(actor, actor.origin_cell)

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
	return _actor_layer.get_actor_on_cell(cell)


func actor_can_enter_cell(
		actor: Actor, cell: Vector2i,
		ignore_other_actors: bool, ignore_closed_doors: bool
		) -> bool:
	return _terrain_layer.actor_can_enter_cell(actor, cell) \
		and _actor_layer.actor_can_enter_cell( \
			actor, cell, ignore_other_actors) \
		and _useable_object_layer.actor_can_enter_cell( \
			actor, cell, ignore_closed_doors)


func get_actors_in_rect(rect: Rect2i) -> Array[Actor]:
	return _actor_layer.get_actors_in_rect(rect)


func get_actors_on_cells(cells: Array[Vector2i]) -> Array[Actor]:
	return _actor_layer.get_actors_on_cells(cells)


#endregion Actors

func get_useable_object_on_cell(cell: Vector2i) -> UseableObject:
	return _useable_object_layer.get_object_on_cell(cell)


func get_terrain(cell: Vector2i) -> Terrain:
	return _terrain_layer.get_terrain(cell)

#region Exits

func get_exit(rect: Rect2i) -> MapExit:
	return _exit_layer.get_overlapping_exit(rect)

#endregion

#region Markers

func has_marker(marker_name: StringName) -> bool:
	return _marker_layer.has_marker(marker_name)


func get_marker_cell(marker_name: StringName) -> Vector2i:
	return _marker_layer.get_marker_cell(marker_name)

#endregion Markers

func _clear() -> void:
	for actor in actors:
		remove_actor(actor)
		actor.queue_free()

	_clear_layer(_terrain_layer)
	_clear_layer(_useable_object_layer)
	_clear_layer(_marker_layer)


func _add_useable_object(object: UseableObject) -> void:
	_useable_object_layer.add_child(object)
	object.set_map(self)


static func _clear_layer(layer: Node) -> void:
	while layer.get_child_count() > 0:
		var c := layer.get_child(0)
		layer.remove_child(c)
		c.free()
