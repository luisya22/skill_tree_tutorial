class_name DamagePopUp
extends Label

var velocity: Vector2 = Vector2.ZERO
var fade_speed: float = 2.0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass
	
func spawn(is_player: bool) -> void:
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	grow_horizontal = GROW_DIRECTION_BOTH
	grow_vertical = GROW_DIRECTION_BOTH
	position = Vector2.ZERO
	
	
	velocity = Vector2(randf_range(-60, 60), randf_range(-120, -220))
	
	var colors = []
	if is_player:
		colors = [Color.CORNFLOWER_BLUE, Color.GOLD, Color.MEDIUM_PURPLE]
		add_theme_font_size_override("font_size", 35)
		add_theme_color_override("font_outline_color", Color.BLACK)
		add_theme_constant_override("outline_size", 6)
	else:
		colors = [Color.RED]
		add_theme_font_size_override("font_size", 45)
		add_theme_color_override("font_outline_color", Color.BLACK)
		add_theme_constant_override("outline_size", 6)
	
	modulate = colors[randi() % colors.size()]
	
	
	
	var tween = create_tween()
	tween.tween_interval(0.2)
	tween.tween_property(self, "modulate:a", 0.0, 0.4)
	tween.tween_callback(queue_free)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position += velocity * delta
