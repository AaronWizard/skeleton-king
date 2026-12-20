@icon("uid://cbnjt51pc0ii7")
@tool
@abstract
class_name TileObject
extends Node2D

## A node aligned with a grid.
##
## A node aligned with a grid.[br]
## It may have a width and size, and its origin cell
## is its [b]top left[/b] cell. For the purposes of y-sorting, its true pixel
## position is at its [b]bottom left[/b].

## Emitted when the object's cell size or tile size changes.
signal dimensions_changed

#region Exports

@export_group("Position and size")

## The object's [b]top left[/b] cell.[br]
## [br]
## The pixel position is the object's [b]bottom left[/b] point.
@export var origin_cell: Vector2i:
	get:
		@warning_ignore("integer_division")
		return (Vector2i(position) / tile_size) - Vector2i(0, _cell_size.y)
	set(value):
		var old_cell := origin_cell

		_set_position(value)

		if old_cell != origin_cell:
			_origin_cell_changed(old_cell)


## The size in pixels of the grid cells the tile object is aligned to.
@export var tile_size := Vector2i(12, 12):
	set(value):
		var old_size := tile_size
		var current_origin := origin_cell

		tile_size = value.maxi(1)

		_set_position(current_origin)
		if old_size != tile_size:
			dimensions_changed.emit()
			queue_redraw()


@export_group("Editor")

## Whether or not to show the grid in-game.
@export var show_grid_in_game := false:
	set(value):
		if show_grid_in_game != value:
			show_grid_in_game = value
			queue_redraw()

#endregion Exports

#region Properties

## The size of the tile object in cells.
var cell_size: Vector2i:
	get:
		return _cell_size


## The rectangle the tile object covers on the grid.
var cell_rect: Rect2i:
	get:
		return get_rect_at_cell(origin_cell)


## Get a pixel point based on an anchor point scaled to the tile object's
## dimensions.[br]
## When [param anchor] is (0, 0), get the object's top left pixel point.[br]
## When [param anchor] is (1, 1), get the object's bottom right pixel point.
func get_local_point(anchor: Vector2) -> Vector2:
	var footprint := Vector2(_cell_size * tile_size)
	return Vector2(anchor.x * footprint.x, (anchor.y - 1.0) * footprint.y)

#endregion

var _cell_size := Vector2i.ONE


func _draw() -> void:
	if not Engine.is_editor_hint() and not show_grid_in_game:
		return

	var grid_colour := _grid_colour()

	for x in range(_cell_size.x + 1):
		var line_x := x * tile_size.x
		var line_y_end := -_cell_size.y * tile_size.y
		draw_line(
			Vector2(line_x, 0), Vector2(line_x, line_y_end), grid_colour
		)
	for y in range(_cell_size.y + 1):
		var line_x_end := _cell_size.x * tile_size.x
		var line_y := (y - _cell_size.y) * tile_size.y
		draw_line(
			Vector2(0, line_y), Vector2(line_x_end, line_y), grid_colour
		)

	var origin_rect := Rect2(
		Vector2(0, -_cell_size.y * tile_size.y), tile_size
	)
	draw_rect(origin_rect, _origin_colour(), false)


## Checks if [param cell] is covered by the tile object.
func covers_cell(cell: Vector2i) -> bool:
	return cell_rect.has_point(cell)


## Gets the cell positions the tile object currently covers.
func get_covered_cells() -> Array[Vector2i]:
	return get_covered_cells_at_cell(origin_cell)


## Gets the cell positions the tile object would cover if its
## [member origin_cell] was equal to [param cell].
func get_covered_cells_at_cell(cell: Vector2i) -> Array[Vector2i]:
	return TileGeometry.cells_in_rect(get_rect_at_cell(cell))


## Get the rectangle the tile object would cover on the grid with an origin of
## [param cell].
func get_rect_at_cell(cell: Vector2i) -> Rect2i:
	return Rect2i(cell, cell_size)


func _set_position(new_origin_cell: Vector2i) -> void:
	position = (new_origin_cell + Vector2i(0, _cell_size.y)) * tile_size

#region Internally used

## Gets the width and height in cells.[br]
## [br]
## For internal use.
func _get_cell_size() -> Vector2i:
	return _cell_size


## Sets the width and height in cells.[br]
## [br]
## For internal use.
func _set_cell_size(size: Vector2i) -> void:
	var old_size := _cell_size
	var current_origin := origin_cell

	_cell_size = size.maxi(1)
	if old_size != _cell_size:
		# Pixel position depends on cell size
		_set_position(current_origin)
		dimensions_changed.emit()
		queue_redraw()

#endregion Internally used

#region Size changes

## Called when the origin cell changed.[br]
## [br]
## Can be overridden.
func _origin_cell_changed(_old_cell: Vector2i) -> void:
	pass

#endregion Size changes

#region Editor

## The colour of the grid outlines in the editor.[br]
## [br]
## Can be overridden.
func _grid_colour() -> Color:
	return Color.BLUE


## The colour of the outlines surrounding the origin cell in the editor.[br]
## [br]
## Can be overridden.
func _origin_colour() -> Color:
	return Color.CORNFLOWER_BLUE


#endregion Editor
