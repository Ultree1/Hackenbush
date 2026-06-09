# GraphRenderer.gd
class_name GraphRenderer extends Node2D

@export var ground_marker: Marker2D
@export var node_count: int
@export var edge_count: int

@export var _physics: GraphLayoutManager
@export var _input: GraphInputHandler

var node_visuals: Dictionary = {}
var edge_visuals: Dictionary = {}
var game: HackenbushGame = HackenbushGame.new()

var node_visual_scene = preload("res://Scenes/Visuals/hackenbush_node_visual.tscn")
var edge_visual_scene = preload("res://Scenes/Visuals/hackenbush_edge_visual.tscn")



func _ready() -> void:
	# pass shared references to sub-managers
	_physics.init(node_visuals, edge_visuals, ground_marker, game)
	_input.init(node_visuals, edge_visuals)

	# Wire input handler signals
	_input.node_drag_started.connect(_on_node_drag_started)
	_input.node_drag_stopped.connect(_on_node_drag_stopped)
	_input.edge_drag_started.connect(_on_edge_drag_started)
	_input.edge_drag_stopped.connect(_on_edge_drag_stopped)
	_input.edge_clicked.connect(_on_edge_clicked)
	
	game.graph.graph_changed.connect(_on_graph_changed)
	game.graph.generate_game(node_count, edge_count)

	for node in game.graph.nodes:
		_create_node_visual(game.graph.nodes[node])
	for edge in game.graph.edges:
		_create_edge_visual(game.graph.edges[edge])

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("ui_accept"):
		_on_graph_changed()
	#Straighten all edges / remove bendiness
	if Input.is_action_just_pressed("ui_middle_click"):
		for edge in edge_visuals.values():
			edge.straighten_line()
			edge.update_collision()
	#Toggle physics / force directed graph mode
	if Input.is_action_just_pressed("ui_f_key"):
		_physics.toggle_auto_layout()
	_physics.tick(delta)

func _on_graph_changed() -> void:

	for node in node_visuals.keys():
		_erase_node_visual(node)
		
	for node in game.graph.nodes:
		_create_node_visual(game.graph.nodes[node])
	for edge in game.graph.edges:
		_create_edge_visual(game.graph.edges[edge])
	
	if _physics._auto_layout:
		_physics.toggle_auto_layout()
		_physics.toggle_auto_layout() 

#Create a new node visual from a HackenbushNode resource
func _create_node_visual(node: HackenbushNode, node_pos: Vector2 = Vector2.ZERO) -> void:
	var visual = node_visual_scene.instantiate()
	if node_pos.is_equal_approx(Vector2.ZERO):
		var view_rect = get_viewport_rect()
		node_pos.x = randi_range(0, view_rect.size.x)
		node_pos.y = randi_range(ground_marker.global_position.y, 0)
	#If the node is grounded, set its position to the middle of the screen
	if (game.graph.ground_nodes.values().has(node)):
		node_pos.x = get_viewport_rect().get_center().x
		node_pos.y = ground_marker.global_position.y
	visual.global_position = node_pos
	visual.id = node.id
	# Wire the node input signals to the input handler
	visual.node_stop_dragged.connect(_input.register_node_hover.unbind(1))
	visual.node_hovered.connect(_input.register_node_hover)
	visual.node_unhovered.connect(_input.unregister_node_hover)
	node_visuals[node.id] = visual
	add_child(visual)

#Creates a new edge visual from a HackenbushEdge resource
func _create_edge_visual(edge: HackenbushEdge) -> void:
	var visual = edge_visual_scene.instantiate()
	visual.node_a = node_visuals[edge.node_a]
	visual.node_b = node_visuals[edge.node_b]
	visual.color = edge.color
	visual.id = edge.id
	visual.edge_hovered.connect(_input.register_edge_hover)
	visual.edge_unhovered.connect(_input.unregister_edge_hover)
	edge_visuals[edge.id] = visual
	add_child(visual)

#Erases a node visual and all of the edge visuals connected to it
func _erase_node_visual(node_id: String) -> void:
	var edge_list = game.graph.nodes[node_id].connections
	for edge in edge_list:
		_erase_edge_visual(edge.id)
	if is_instance_valid(node_visuals[node_id]):
		print("node erased")
		node_visuals[node_id].erase()
		node_visuals.erase(node_id)

func _erase_edge_visual(edge_id: String) -> void:
	if edge_visuals.has(edge_id):
		edge_visuals[edge_id].erase()
		edge_visuals.erase(edge_id)

func _erase_ungrounded_nodes() -> void:
	for node in game.graph.get_unreachable_nodes():
		_erase_node_visual(node.id)
	game.graph.erase_unreachable_nodes()

# ---- Input handler responses ----

func _on_node_drag_started(node_id: String) -> void:
	var node = node_visuals[node_id]
	node.click_origin = get_global_mouse_position()
	node.dragging = true
	node.offset = node.global_position - get_global_mouse_position()
	for edge in game.graph.nodes[node_id].connections:
		edge_visuals[edge.id].updating = true
		edge_visuals[edge.id].disable_collision()

func _on_node_drag_stopped(node_id: String) -> void:
	var node = node_visuals[node_id]
	node.dragging = false
	for edge in game.graph.nodes[node_id].connections:
		if not _physics._auto_layout:
			edge_visuals[edge.id].updating = false
			edge_visuals[edge.id].update_collision()

func _on_edge_drag_started(edge_id: String) -> void:
	var edge = edge_visuals[edge_id]
	edge.click_origin = get_global_mouse_position()
	edge.dragging = true
	edge.disable_collision()

func _on_edge_drag_stopped(edge_id: String) -> void:
	var edge = edge_visuals[edge_id]
	edge.dragging = false
	edge.update_collision()

func _on_edge_clicked(edge_id: String) -> void:
	game.request_cut_action.rpc(edge_id)
		#_erase_edge_visual(edge_id)
		#_erase_ungrounded_nodes()
