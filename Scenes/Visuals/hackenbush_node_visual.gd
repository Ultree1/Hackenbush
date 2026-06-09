class_name NodeVisual extends Node2D
@export var sprite : Sprite2D
@export var circleCollider : CollisionShape2D

@export var erase_animation_time : float

var id : String
var dragging : bool = false
var click_origin : Vector2
var offset : Vector2 = Vector2.ZERO
var velocity : Vector2 = Vector2.ZERO

signal node_dragged
signal node_stop_dragged
signal node_hovered
signal node_unhovered

func _process(delta: float) -> void:
	if(dragging):
		global_position = get_global_mouse_position() + offset
		velocity = Vector2.ZERO
	global_position += velocity*delta
	
		

func _on_click_radius_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	pass
	
func mark(color : Color = Color.RED) -> void:
	sprite.modulate = color

func erase_animation() -> void:
	modulate = Color(1.0, 1.0, 1.0, 1.0)
	
	var tween = get_tree().create_tween()
	tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(self, "modulate", Color(0.0, 0.0, 0.0, 0.0), erase_animation_time)
	tween.parallel().tween_property(self, "position", position - Vector2(0, -100), erase_animation_time)
	tween.tween_callback(queue_free)

func erase() -> void:
	disable_collision()
	erase_animation()

func disable_collision() -> void:
	circleCollider.shape = null

func _on_click_radius_mouse_entered() -> void:
	node_hovered.emit(self)


func _on_click_radius_mouse_exited() -> void:
	node_unhovered.emit(self)
