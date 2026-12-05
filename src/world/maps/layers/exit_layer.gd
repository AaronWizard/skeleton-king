class_name ExitLayer
extends Node2D


## Get the first map exit that overlaps [param rect]. Returns null if nothing
## intersects [param rect].
func get_overlapping_exit(rect: Rect2i) -> MapExit:
	var result: MapExit = null
	for exit: MapExit in get_children():
		if exit.cell_rect.intersects(rect):
			result = exit
			break
	return result
