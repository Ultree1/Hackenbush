extends Node2D

@export var ground_marker : Marker2D
@export var node_count : int
@export var edge_count : int

var node_visuals : Dictionary = {}
var edge_visuals : Dictionary = {}

var node_visual_scene = preload("res://Scenes/Visuals/hackenbush_node_visual.tscn")
var edge_visual_scene = preload("res://Scenes/Visuals/hackenbush_edge_visual.tscn")
var game : HackenbushGraph = HackenbushGraph.new()


func _ready() -> void:
	game.generate_game(node_count, edge_count)
	for node in game.nodes:
		create_node_visual(game.nodes[node])
	for edge in game.edges:
		create_edge_visual(game.edges[edge])

func _process(delta: float) -> void:

	if(Input.is_action_just_pressed("ui_accept")):
		var group : Array[HackenbushNode] = game.get_reachable_nodes()
		for node in node_visuals:
			if is_instance_valid(node_visuals[node]):
				var visual = node_visuals[node]
				visual.mark(Color.RED)
		for node in group:
				node_visuals[node.id].mark(Color.GREEN)
		print(group)
		
	if(Input.is_action_just_pressed("ui_cancel")):
		pass
		

func create_node_visual(node : HackenbushNode, node_pos : Vector2 = Vector2.ZERO):
	var new_node_visual = node_visual_scene.instantiate()
	
	if(node_pos.is_equal_approx(Vector2.ZERO)):	
		var view_rect = get_viewport_rect()
		node_pos.x = randi_range(0, view_rect.size.x)
		node_pos.y = randi_range(ground_marker.global_position.y, 0)
		
	if(node.id == "0"):
		node_pos.x = get_viewport_rect().get_center().x
		node_pos.y = ground_marker.global_position.y
		
	new_node_visual.global_position = node_pos
	new_node_visual.id = node.id
	
	new_node_visual.node_clicked.connect(node_clicked)
	new_node_visual.node_dragged.connect(node_dragged)
	new_node_visual.node_stop_dragged.connect(node_stop_dragged)
	
	node_visuals[node.id] = new_node_visual
	add_child(new_node_visual)

func create_edge_visual(edge : HackenbushEdge):
	var new_edge_visual = edge_visual_scene.instantiate()
	var node_a_id = edge.node_a
	var node_b_id = edge.node_b
	var node_a_visual = node_visuals[node_a_id]
	var node_b_visual = node_visuals[node_b_id]
	
	new_edge_visual.node_a = node_a_visual
	new_edge_visual.node_b = node_b_visual
	new_edge_visual.color = edge.color
	new_edge_visual.id = edge.id

	new_edge_visual.edge_dragged.connect(edge_dragged)
	new_edge_visual.edge_stop_dragged.connect(edge_stop_dragged)
	new_edge_visual.edge_clicked.connect(edge_clicked)
	
	edge_visuals[edge.id] = new_edge_visual
	add_child(new_edge_visual)
	
func node_clicked(node_id : String):
	#var edge_list = game.erase_node(node_id)
	#erase_node_visual(node_id, edge_list)
	pass

#ONLY ERASES VISUAL, DOES NOT CHANGE GAME DATA
func erase_node_visual(node_id : String, edge_list : Array[HackenbushEdge]):
	#this doesn't work for culling ungrounded nodes cuz the game's node is already deleted by the time we 
	#call this function for the visual. figure out a solution.
	print(node_id)
	for edge in edge_list:
		var edge_id = edge.id
		print(edge_id," edge visual deleted")
		erase_edge_visual(edge_id)
		
	if is_instance_valid(node_visuals[node_id]):
		node_visuals[node_id].erase()
		node_visuals.erase(node_id)
	
func node_dragged(node_id : String):
	print(node_id, " is dragging!")
	for edge in game.nodes[node_id].connections:
		edge_visuals[edge.id].updating = true
		edge_visuals[edge.id].disable_collision()

func node_stop_dragged(node_id : String):
	print(node_id, " stopped dragging!")
	for edge in game.nodes[node_id].connections:
		edge_visuals[edge.id].updating = false
		edge_visuals[edge.id].update_collision()

func edge_dragged(edge_id : String):
	pass

func edge_stop_dragged(edge_id : String):
	pass
	
func erase_edge_visual(edge_id : String):
	print("erasing edge " , edge_id, "!")
	var edge_visual : Node2D = edge_visuals[edge_id]
	edge_visual.erase()
	edge_visuals.erase(edge_visual)
	
func edge_clicked(edge_id : String):
	print("visualizer received edge click from", edge_id)
	game.cut_edge(edge_id)
	erase_edge_visual(edge_id)
	erase_ungrounded_nodes()
	
func erase_ungrounded_nodes():
	var ungrounded_nodes : Array = game.get_unreachable_nodes()
	for node in ungrounded_nodes:
		erase_node_visual(node.id, node.connections)
	game.erase_unreachable_nodes()
