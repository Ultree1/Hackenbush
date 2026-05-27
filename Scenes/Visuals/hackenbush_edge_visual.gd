extends Node2D
@export var path : Path2D
@export var line : Line2D
@export var mouseArea : Area2D
@export var lineCollider : CollisionPolygon2D
@export var line_collider_width : int
@export var line_collider_node_spacing : int
@export var erase_animation_time : float

var node_a : Node2D
var node_b : Node2D
var color : int
var id : String

var dragging : bool
var updating : bool
var click_origin : Vector2
var offset : Vector2

signal edge_dragged
signal edge_stop_dragged
signal edge_clicked

static var colorDict : Dictionary = {
	0 : Color(0.18, 0.263, 1.0, 1.0),
	1 : Color(0.88, 0.132, 0.132, 1.0),
	2 : Color(0.189, 0.7, 0.189, 1.0)
}

func _ready() -> void:
	update_collision()
	
	if(node_a.id == "0"):
		print("CONNECTED TO GROUND")
		#line.points[0].y = 720
	if(node_b.id == "0"):
		print("CONNECTED TO GROUND")
		#line.points[1].y = 720
	

func _process(delta: float) -> void:
	if(updating):
		line.points[0] = node_a.global_position
		line.points[1] = node_b.global_position

func erase_animation() -> void:
	modulate = Color(1.0, 1.0, 1.0, 1.0)
	
	var tween = get_tree().create_tween()
	tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(self, "modulate", Color(0.0, 0.0, 0.0, 0.0), erase_animation_time)
	tween.parallel().tween_property(self, "position", position - Vector2(0, -100), erase_animation_time)
	#tween.parallel().tween_property(self, "rotation", rotation + randf_range(-1,1), erase_animation_time)
	tween.tween_callback(queue_free)



func erase() -> void:
	disable_collision()
	erase_animation()

func update_collision() -> void:
	line.points[0] = node_a.global_position
	line.points[1] = node_b.global_position
	line.default_color = colorDict[color]
	var direction_a = (node_b.global_position - node_a.global_position).normalized()
	var point_a = node_a.global_position + direction_a*line_collider_node_spacing
	var point_b = node_b.global_position - direction_a*line_collider_node_spacing
	var baked_points : PackedVector2Array = PackedVector2Array([point_a, point_b])
	lineCollider.polygon = Geometry2D.offset_polyline(baked_points, line_collider_width)[0]

func disable_collision() -> void:
	lineCollider.polygon = PackedVector2Array([])

func _on_line_hitbox_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		if(event.pressed):
			click_origin = get_global_mouse_position()
			get_viewport().set_input_as_handled()
			dragging = true
			edge_dragged.emit(self.id)
			offset = global_position - get_global_mouse_position()
			print("edge ",id," dragged!")

			
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if not event.pressed:
			dragging = false
			edge_stop_dragged.emit(self.id)
			if get_global_mouse_position().is_equal_approx(click_origin):
				edge_clicked.emit(self.id)
				print("edge ", id, " clicked")


func _on_line_hitbox_mouse_entered() -> void:
	line.modulate = Color(2.0,2.0,2.0,2.0)


func on_line_hitbox_mouse_exited() -> void:
	line.modulate = Color(1.0, 1.0, 1.0, 1.0)
