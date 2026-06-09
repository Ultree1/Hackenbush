class_name HackenbushGraph extends Resource

const GROUNDED_NODE_ID = 0

var edges: Dictionary = {}
var nodes: Dictionary = {}
var ground_nodes : Dictionary = {}

var node_count = 0
var edge_count = 0

signal graph_changed()

func create_node(is_grounded : bool = false, node_id : String = str(node_count)) -> void:
	var new_node : HackenbushNode = HackenbushNode.new()
	new_node.id = node_id
	nodes[node_id] = new_node
	node_count += 1
	if(is_grounded):
		ground_nodes[node_id] = new_node
	

func create_edge(node_a_id : String, node_b_id : String, color : int = 0, edge_id : String = str(edge_count)) -> void:
	var new_edge : HackenbushEdge = HackenbushEdge.new()
	new_edge.id = edge_id
	new_edge.node_a = node_a_id
	new_edge.node_b = node_b_id
	new_edge.color = color
	edges[edge_id] = new_edge
	nodes[node_a_id].connections.append(new_edge)
	nodes[node_b_id].connections.append(new_edge)
	print(edges)
	edge_count += 1
	print("edge count is ", edge_count)

func generate_game(nodes : int, edges : int):
	create_node(true, "0")
	for i in range(0, nodes):
		create_node()
	for i in range(0, edges):
		var node_a = str(randi_range(0, nodes))
		var node_b = str(randi_range(0, nodes))
		var color = randi_range(0,2)
		create_edge(node_a, node_b, color)
	erase_unreachable_nodes()

func cut_edge(edge_id : String) -> void:
	var edge : HackenbushEdge = edges[edge_id]
	nodes[edge.node_a].connections.erase(edge)
	nodes[edge.node_b].connections.erase(edge)
	edges.erase(edge_id)
	
#returns an array of the node's connections
func erase_node(node_id : String) -> Array[HackenbushEdge]:
	var node : HackenbushNode = nodes[node_id]
	var edge_list = node.connections.duplicate()
	while node.connections.size() > 0:
		cut_edge(node.connections[0].id)
	nodes.erase(node_id)
	return edge_list

func is_grounded(node : HackenbushNode, visited_nodes : Dictionary = {node = true}) -> bool:
	if(node.id == "0"):
		return true
	
	if(visited_nodes.has(node.id)):
		return false
	visited_nodes[node.id] = true

	for edge in node.connections.size():
		var current : HackenbushNode = get_connected_node(node, edge)
		if(is_grounded(current, visited_nodes.duplicate())):
			return true
	
	return false
		
func get_path_to_ground(node : HackenbushNode, visited_nodes : Dictionary = {node = true}, node_path : Array[HackenbushNode] = []) -> Array[HackenbushNode]:
	#Base case, if ground then return the current node path
	if(node.id == "0"):
		node_path.append(node)
		return node_path
	
	#if we've already visited this node, return empty (false)
	if(visited_nodes.has(node.id)):
		return []
	#we have now visited this node
	visited_nodes[node.id] = true
	
	#check the connections of this node, for each connection, run the search.
	#if the connection is already visited, go back and check the next one.
	for edge in node.connections.size():
		var current : HackenbushNode = get_connected_node(node, edge)
		if(!get_path_to_ground(current, visited_nodes.duplicate(), node_path).is_empty()):
			node_path.append(current)
			return node_path
	
	return []
	
func get_reachable_nodes(node : HackenbushNode = nodes["0"], visited_nodes : Dictionary = {node = true}) -> Array[HackenbushNode]:
	var queue : Array[HackenbushNode] = [node]
	var return_array : Array[HackenbushNode] = []
	while(not queue.is_empty()):
		var current = queue.pop_front()
		return_array.append(current)
		for edge in current.connections.size():
			var connected = get_connected_node(current, edge)
			if not visited_nodes.has(connected):
				visited_nodes[connected] = true
				queue.push_back(connected)
	return return_array
	
func erase_unreachable_nodes() -> Array:
	var grounded_nodes : Array[HackenbushNode] = get_reachable_nodes()
	var ungrounded_nodes : Array = nodes.values()
	
	ungrounded_nodes = ungrounded_nodes.filter(func(node): return not grounded_nodes.has(node))
	for node in ungrounded_nodes:
		erase_node(node.id)
		
	return ungrounded_nodes
	
func get_unreachable_nodes() -> Array:
	var grounded_nodes : Array[HackenbushNode] = get_reachable_nodes()
	var ungrounded_nodes : Array = nodes.values()
	ungrounded_nodes = ungrounded_nodes.filter(func(node): return not grounded_nodes.has(node))
	return ungrounded_nodes
	
func get_connected_node(node : HackenbushNode, index : int) -> HackenbushNode:
	if(nodes[node.connections[index].node_a] == node):
		return nodes[node.connections[index].node_b]
	else:
		return nodes[node.connections[index].node_a]
			
	
func get_ungrounded_nodes() -> Array:
	for node in nodes:
		for edge in nodes[node].connecions:
			print(edge)
	
	return []
	
func serialize() -> Dictionary:
	var data = {"nodes" : {}, "edges" : {}, "ground_nodes" : ground_nodes }
	for id in nodes:
		var n = nodes[id]
		data.nodes[id] = {"id" : n.id, "connections" : n.connections}
	for id in edges:
		var e = edges[id]
		data.edges[id] = {"id" : e.id, "node_a" : e.node_a, "node_b" : e.node_b, "color" : e.color}
	return data

static func deserialize(data : Dictionary) -> HackenbushGraph:
	var graph : HackenbushGraph = HackenbushGraph.new()
	
	for id in data.nodes:
		var dict = data.nodes[id]
		var new_node : HackenbushNode = HackenbushNode.new()
		new_node.id = dict["id"]
		new_node.connections = dict["connections"]
		graph.nodes[id] = new_node
		
	for id in data.edges:
		var dict = data.edges[id]
		var new_edge : HackenbushEdge = HackenbushEdge.new()
		new_edge.id = dict["id"]
		new_edge.node_a = dict["node_a"]
		new_edge.node_b = dict["node_b"]
		new_edge.color = dict["color"]
		graph.edges[id] = new_edge

	if data.has("ground_nodes"):
		graph.ground_nodes = data["ground_nodes"]
	return graph
		
func get_height(node_id : String) -> void:
	pass
