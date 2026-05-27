extends Node2D

@export var ground_marker : Marker2D
@export var node_count : int
@export var edge_count : int

var node_visuals : Dictionary = {}
var edge_visuals : Dictionary = {}

var nodes_under_mouse : Array = []
var hovering_node_id : int
var hovering_edge_id : int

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
		
	if(Input.is_action_just_pressed("ui_middle_click")):
		for edge in edge_visuals.values():
			edge.straighten_line()
			edge.update_collision()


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
	
	#new_node_visual.node_clicked.connect(node_clicked)
	#new_node_visual.node_dragged.connect(node_dragged)
	new_node_visual.node_stop_dragged.connect(node_stop_dragged)
	new_node_visual.node_hovered.connect(node_hovered)
	new_node_visual.node_unhovered.connect(node_unhovered)
	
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
	new_edge_visual.edge_hovered.connect(edge_hovered)
	new_edge_visual.edge_unhovered.connect(edge_unhovered)

	
	edge_visuals[edge.id] = new_edge_visual
	add_child(new_edge_visual)
	
func node_clicked(node_id : String):
	pass

#ONLY ERASES VISUAL, DOES NOT CHANGE GAME DATA
func erase_node_visual(node_id : String, edge_list : Array[HackenbushEdge]):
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
	var node_visual = node_visuals[node_id]
	node_visual.click_origin = get_global_mouse_position()
	node_visual.dragging = true
	node_visual.offset = node_visual.global_position - get_global_mouse_position()
	
	for edge in game.nodes[node_id].connections:
		edge_visuals[edge.id].updating = true
		edge_visuals[edge.id].disable_collision()

func node_stop_dragged(node_id : String):
	print(node_id, " stopped dragging!")
	var node = node_visuals[node_id]
	node.dragging = false
	if get_global_mouse_position().is_equal_approx(node.click_origin):
		node_clicked(node_id)
		print("node ", node.id, " clicked")
	for edge in game.nodes[node_id].connections:
		edge_visuals[edge.id].updating = false
		edge_visuals[edge.id].update_collision()
	
func node_hovered(node : NodeVisual):
	nodes_under_mouse.append(node)
	print(nodes_under_mouse)
	
func node_unhovered(node : NodeVisual):
	nodes_under_mouse.erase(node)
	print(nodes_under_mouse)


var currently_hovered_node = null
var currently_dragging_node = null
func _unhandled_input(event: InputEvent) -> void:
	

	if(event is InputEventMouseMotion or not is_instance_valid(currently_hovered_node)):
		update_hovered()
	
	if (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		if(event.pressed):
			if(currently_hovered_node == null):
				print("No hovered nodes, returning.")
				return
				
			print("node is of class ", currently_hovered_node.get_class() )
			if(currently_hovered_node is NodeVisual):
				#move dragged node to back of parent's child tree (so it is rendered above its siblings)
				currently_hovered_node.get_parent().move_child(currently_hovered_node, -1)
				currently_dragging_node = currently_hovered_node
				node_dragged(currently_hovered_node.id)
			
			if(currently_hovered_node is EdgeVisual):
				currently_hovered_node.get_parent().move_child(currently_hovered_node, -1)
				currently_dragging_node = currently_hovered_node
				edge_dragged(currently_hovered_node.id)
				

		if not event.pressed:
			if(currently_dragging_node != null and currently_dragging_node is NodeVisual):
				node_stop_dragged(currently_dragging_node.id)
			if(currently_dragging_node != null and currently_dragging_node is EdgeVisual):
				edge_stop_dragged(currently_dragging_node.id)
				if get_global_mouse_position().is_equal_approx(currently_dragging_node.click_origin):
					edge_clicked(currently_dragging_node.id)
					print("edge ", currently_dragging_node.id, " clicked")

				
				currently_dragging_node = null

func update_hovered() -> void:
	# Filter out any deleted nodes safely first
	var max_index : int = -99999
	var max_tree_index : int = -99999
	var top_node = null
	for current in nodes_under_mouse:
		if(is_instance_valid(current)):
			if(current.z_index > max_index):
				top_node = current
				max_index = current.z_index
			
		if(current.z_index == max_index):
			if(current.get_parent() == top_node.get_parent()):
				top_node = current if (current.get_index() > top_node.get_index()) else top_node
			else:
				top_node = top_node if top_node.is_greater_than(current) else current
				
	if(top_node != null):
		if(top_node != currently_hovered_node and currently_hovered_node != null):
			currently_hovered_node.modulate = Color(1.0,1.0,1.0,1.0)
		top_node.modulate = Color(2.0,2.0,2.0,1.0,)
		currently_hovered_node = top_node
	else:
		if(currently_hovered_node != null):
			currently_hovered_node.modulate = Color(1.0,1.0,1.0,1.0)
			currently_hovered_node = null

func edge_dragged(edge_id : String):
	var edge = edge_visuals[edge_id]
	edge.click_origin = get_global_mouse_position()
	edge.dragging = true
	edge.offset = global_position - get_global_mouse_position()
	edge.disable_collision()
	print("edge ",currently_hovered_node.id," dragged!")

func edge_stop_dragged(edge_id : String):
	var edge : EdgeVisual = edge_visuals[edge_id]
	edge.dragging = false
	edge.update_collision()

	
func edge_hovered(edge : EdgeVisual):
	nodes_under_mouse.append(edge)
	pass
	
func edge_unhovered(edge : EdgeVisual):
	nodes_under_mouse.erase(edge)
	pass
	
func erase_edge_visual(edge_id : String):
	print("erasing edge " , edge_id, "!")
	if(edge_visuals.has(edge_id)):
		var edge_visual : Node2D = edge_visuals[edge_id]
		edge_visual.erase()
		edge_visuals.erase(edge_id)
	else:
		print("Edge was already freed by previous node")
		return
	
func edge_clicked(edge_id : String):
	print("visualizer received edge click from", edge_id)
	game.cut_edge(edge_id)
	erase_edge_visual(edge_id)
	erase_ungrounded_nodes()
	
func erase_ungrounded_nodes():
	var ungrounded_nodes : Array = game.get_unreachable_nodes()
	print(ungrounded_nodes)
	for node in ungrounded_nodes:
		print("NODE CONNECTIONS: ", node.connections)
		erase_node_visual(node.id, node.connections)
	game.erase_unreachable_nodes()
