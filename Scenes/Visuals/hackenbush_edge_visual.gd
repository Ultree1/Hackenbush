class_name EdgeVisual extends Node2D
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
var bendiness : Vector2 = Vector2.INF

signal edge_dragged
signal edge_stop_dragged
signal edge_clicked
signal edge_hovered
signal edge_unhovered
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

		if(bendiness.is_equal_approx(Vector2.INF)):
			straighten_line()
		else:
			line.points = _bake_bezier(node_a.global_position, bendiness, node_b.global_position)
	if(dragging):
		bendiness = _control_from_midpoint(node_a.global_position, get_global_mouse_position(), node_b.global_position)
		line.points = _bake_bezier(node_a.global_position, bendiness, node_b.global_position)
		
func _control_from_midpoint(pos_a: Vector2, mouse: Vector2, pos_b: Vector2) -> Vector2:
	return (mouse - 0.25 * pos_a - 0.25 * pos_b) / 0.5
		
func _bake_bezier(pos_a: Vector2, control: Vector2, pos_b: Vector2) -> PackedVector2Array:
	var points = PackedVector2Array()
	var steps = 12  # low enough to be cheap, high enough to look smooth
	for i in range(steps + 1):
		var t = i / float(steps)
		var p = (1 - t) * (1 - t) * pos_a + 2 * (1 - t) * t * control + t * t * pos_b
		points.append(p)
	return points

func straighten_line() -> void:
	bendiness = Vector2.INF
	line.points = [node_a.global_position, node_b.global_position]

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
	line.points[line.points.size()-1] = node_b.global_position
	line.default_color = colorDict[color]
	var baked_points : PackedVector2Array 
	for point in line.get_point_count():
		baked_points.append(line.get_point_position(point))
	lineCollider.polygon = Geometry2D.offset_polyline(baked_points, line_collider_width)[0]

func disable_collision() -> void:
	lineCollider.polygon = PackedVector2Array([])

func _on_line_hitbox_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		if(event.pressed):
			print("edge click origin is ", click_origin)

			
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if not event.pressed:
				pass


func _on_line_hitbox_mouse_entered() -> void:
	edge_hovered.emit(self)


func on_line_hitbox_mouse_exited() -> void:
	edge_unhovered.emit(self)
