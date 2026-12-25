class_name Stats


var max_stamina: int:
	get:
		return _base_stats.max_stamina


var attack: int:
	get:
		return _base_stats.attack


var _base_stats: BaseStats


func _init(p_base_stats: BaseStats) -> void:
	_base_stats = p_base_stats
