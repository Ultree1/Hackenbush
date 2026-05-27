class_name HackenbushNodeVisual extends Node2D
@export var sprite : Sprite2D
@export var circleCollider : CollisionShape2D

@export var erase_animation_time : float

var id : String
var dragging : bool = false
var click_origin : Vector2
var offset : Vector2 = Vector2.ZERO


signal node_dragged
signal node_stop_dragged
signal node_clicked
func _process(delta: float) -> void:
	if(dragging):
		global_position = get_global_mouse_position() + offset
		

func _on_click_radius_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		if(event.pressed):
			click_origin = get_global_mouse_position()
			get_viewport().set_input_as_handled()
			dragging = true
			node_dragged.emit(self.id)
			offset = global_position - get_global_mouse_position()

			
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if not event.pressed:
			dragging = false
			node_stop_dragged.emit(self.id)
			if get_global_mouse_position().is_equal_approx(click_origin):
				node_clicked.emit(self.id)
				print("node ", id, " clicked")
	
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
	sprite.modulate = Color(2.0,2.0,2.0,2.0)

func _on_click_radius_mouse_exited() -> void:
	sprite.modulate = Color(1.0,1.0,1.0,1.0)
