@icon("uid://qd00bs8lhyes")
@tool
class_name Actor
extends SquareTileObject

## An actor.
##
## An actor on a [Map]. Actors take turns by being controlled by an
## [ActorController]. Actors have stats, a set of abilities, and a stamina
## value.

const _ACTOR_SCENE := preload("uid://bcifsfm6gsylc")

## The actor's origin cell has changed.
signal moved(old_cell: Vector2i)
## The actor has changed to a new map or has been removed from its old one.
signal map_changed(old_map: Map)

## The actor took damage or was healed.
signal stamina_changed(delta: int)
## The actor has died. Emiited after both it has run out of stamina and when any
## death animations have finished.
signal died(damage_info: DamageInfo)


## The [ActorData] describing the actor.
@export var data: ActorData:
	set(value):
		data = value
		_init_data()

#region Properties

## The actor's current map.
var map: Map:
	get:
		return _map_tracker.get_map()
	set(value):
		var old_map := map
		if _map_tracker.set_map(value):
			map_changed.emit(old_map)


## The actor's [TurnTaker]
var turn_taker: TurnTaker:
	get:
		return $TurnTaker as TurnTaker


## The actor's sprite.
var sprite: ActorSprite:
	get:
		return _sprite


## The actor's stats.
var stats: Stats:
	get:
		return _stats


## The actor's current stamina.
var stamina: int:
	get:
		return _stamina


## True if the actor is alive.
var is_alive: bool:
	get:
		return _stamina > 0


## The actor's abilities.
var abilities: ActorAbilities:
	get:
		return _abilities


## A [RemoteTransform2D] centered on the actor's sprite. Can attach a camera to
## this.
var remote_transform: RemoteTransform2D:
	get:
		return %RemoteTransform as RemoteTransform2D

#endregion Properties

var _map_tracker := ParentMapTracker.new(self)

var _stats: Stats
var _abilities := ActorAbilities.new(self)
var _controller: ActorController

var _stamina: int

@onready var _sprite: ActorSprite = $TileObjectAnchor/ActorSprite
@onready var _stamina_bar: Range = %StaminaBar


## Creates a new actor from actor data.
static func create_actor(p_data: ActorData) -> Actor:
	var actor := _ACTOR_SCENE.instantiate() as Actor
	actor.data = p_data
	return actor


## True if [param actor_a] and [param actor_b] are enemies, false otherwise.
static func are_enemies(actor_a: Actor, actor_b: Actor) -> bool:
	return (actor_a != actor_b) \
			and (actor_a.data.faction != actor_b.data.faction)


func _origin_cell_changed(old_cell: Vector2i) -> void:
	moved.emit(old_cell)


## Sets the actor's controller.
func set_controller(controller: ActorController) -> void:
	if _controller == controller:
		return

	if _controller:
		remove_child(_controller)
		_controller.actor = null
		_controller = null

	_controller = controller

	if _controller:
		add_child(_controller)
		_controller.actor = self

#region Stamina and damage

## Heal the actor.
func heal(amount: int) -> void:
	_modify_stamina(amount)


## Damage the actor. The actor is removed from the map if it dies.
func take_damage(damage_info: DamageInfo, hit_anim: ActorSprite.StandardAnims,
		death_anim: ActorSprite.StandardAnims) -> void:
	if not is_alive:
		# You don't need to kill them twice.
		return

	_modify_stamina(-damage_info.amount)

	remote_transform.update_position = false

	if is_alive:
		await sprite.play_standard_anim(
			ActorSprite.AnimInfo.new(hit_anim, damage_info.direction, 0)
		)
	else:
		await sprite.play_standard_anim(
			ActorSprite.AnimInfo.new(death_anim, damage_info.direction, 0)
		)
		died.emit(damage_info)
		map.remove_actor(self)

	remote_transform.update_position = true


#endregion Stamina and damage

func _init_data() -> void:
	if not data:
		return

	cell_length = data.size

	if not is_node_ready():
		await ready

	_sprite.texture = data.sprite
	_stats = Stats.new(data.base_stats)
	_stamina = _stats.max_stamina

	_stamina_bar.max_value = stats.max_stamina
	_stamina_bar.value = _stamina
	_stamina_bar.visible = stats.max_stamina != _stamina


func _modify_stamina(amount: int) -> void:
	var old_stamina := _stamina

	_stamina = clampi(_stamina + amount, 0, stats.max_stamina)

	var delta := _stamina - old_stamina
	if delta != 0:
		stamina_changed.emit(delta)
		_update_stamina_bar()


func _on_turn_taker_turn_started() -> void:
	if _sprite.animation_playing:
		await _sprite.animation_finished

	var action: TurnAction = null
	if _controller:
		@warning_ignore("redundant_await")
		action = await _controller.get_turn_action()
	turn_taker.choose_action(action)


func _update_stamina_bar() -> void:
	_stamina_bar.value = _stamina
	_stamina_bar.visible = stats.max_stamina != _stamina
