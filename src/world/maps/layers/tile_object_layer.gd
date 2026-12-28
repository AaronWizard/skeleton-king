@tool
class_name TileObjectLayer
extends Node2D

## A collection of [TileObject] nodes.


func _get_configuration_warnings() -> PackedStringArray:
	var result := PackedStringArray()
	for c in get_children():
		if not c is TileObject:
			result.append("'%s' is not of type 'TileObject'" % c)
	return result


## Get the tile object if any that overlaps [param cell].[br]
## Assumes that tile objects do not overlap with each other. If they do overlap,
## gets the bottommost tile object.
func get_object_on_cell(cell: Vector2i) -> TileObject:
	var result: TileObject = null
	for t: TileObject in get_children():
		if t.covers_cell(cell):
			result = t
			break
	return result


## Get the tile objects that overlaps at least one cell in [param cells].
func get_objects_on_cells(
		cells: Array[Vector2i],
		objects_to_ignore: Array[TileObject] = []) -> Array[TileObject]:
	var object_set: Dictionary[TileObject, bool] = {}
	for c in cells:
		var tile_object := get_object_on_cell(c)
		if tile_object and (tile_object not in objects_to_ignore):
			object_set[tile_object] = true
	var result: Array[TileObject] = []
	result.assign(object_set.keys())
	return result


## Get the tile objects that intersect with [param rect].
func get_objects_in_rect(
		rect: Rect2i,
		objects_to_ignore: Array[TileObject] = []) -> Array[TileObject]:
	var result: Array[TileObject] = []
	for t: TileObject in get_children():
		if (t not in objects_to_ignore) and t.cell_rect.intersects(rect):
			result.append(t)
	return result


## True if [param object] would overlap other objects if its
## [member TileObject.origin_cell] was [param cell].
func object_would_overlap_others_at_cell(object: TileObject, cell: Vector2i) \
		-> bool:
	var other_objects := get_objects_in_rect(
			object.get_rect_at_cell(cell), [object])
	return not other_objects.is_empty()
