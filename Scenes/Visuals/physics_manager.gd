# GraphLayoutManager.gd
class_name GraphLayoutManager extends Node2D

var node_visuals: Dictionary
var edge_visuals: Dictionary
var ground_marker: Marker2D
var game: HackenbushGame

var _auto_layout: bool = false
var _temperature: float = 100.0
var target_length: float = 50
var node_repulsion: float = 3
var spring_constant: float = 100
var ground_repulsion_radius: float = 100
var repulsion_multiplier: float = 10

func init(nv: Dictionary, ev: Dictionary, gm: Marker2D, g: HackenbushGame) -> void:
	node_visuals = nv
	edge_visuals = ev
	ground_marker = gm
	game = g

func toggle_auto_layout() -> void:
	_auto_layout = not _auto_layout
	if _auto_layout:
		_temperature = 100.0
	for node in node_visuals.values():
		node.velocity = Vector2.ZERO
	for edge in edge_visuals.values():
		edge.updating = _auto_layout
		if _auto_layout:
			edge.disable_collision()
		else:
			edge.update_collision()

func tick(delta: float) -> void:
	if not _auto_layout:
		return
	apply_node_repulsion(delta)
	apply_edge_attraction(delta)
	apply_node_ground_repulsion(delta)
	apply_node_dampening()
	node_visuals["0"].velocity = Vector2.ZERO

func apply_node_repulsion(delta: float) -> void:
	var k = sqrt(get_viewport_rect().size.x * get_viewport_rect().size.y / node_visuals.size())
	for id_a in node_visuals.values():
		for id_b in node_visuals.values():
			if id_a == id_b:
				continue
			var delta_vector = id_a.global_position - id_b.global_position
			var dist = max(delta_vector.length(), 0.01)
			id_a.velocity += (delta_vector / dist * (k * k / dist)) * delta * node_repulsion

func apply_edge_attraction(delta: float) -> void:
	for edge in edge_visuals.values():
		var distance = edge.node_a.global_position.distance_to(edge.node_b.global_position)
		var force = (distance - target_length) * delta * spring_constant
		edge.node_a.velocity += force * edge.node_a.global_position.direction_to(edge.node_b.global_position)
		edge.node_b.velocity += force * edge.node_b.global_position.direction_to(edge.node_a.global_position)

func apply_node_dampening() -> void:
	for node in node_visuals.values():
		node.velocity *= 0.9

func apply_node_ground_repulsion(delta: float) -> void:
	for node in node_visuals.values():
		var dist_from_ground = ground_marker.global_position.y - node.global_position.y
		if dist_from_ground < ground_repulsion_radius:
			var penetration = ground_repulsion_radius - dist_from_ground
			node.velocity += Vector2.UP * repulsion_multiplier * (penetration * penetration) * delta
