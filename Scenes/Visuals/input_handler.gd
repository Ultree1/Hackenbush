# GraphInputHandler.gd
class_name GraphInputHandler extends Node2D

signal node_drag_started(node_id: String)
signal node_drag_stopped(node_id: String)
signal node_clicked(node_id: String)
signal edge_drag_started(edge_id: String)
signal edge_drag_stopped(edge_id: String)
signal edge_clicked(edge_id: String)

var node_visuals: Dictionary
var edge_visuals: Dictionary

var _nodes_under_mouse: Array = []
var _currently_hovered = null
var _currently_holding = null

func init(nv: Dictionary, ev: Dictionary) -> void:
	node_visuals = nv
	edge_visuals = ev

func register_node_hover(node: NodeVisual) -> void:
	_nodes_under_mouse.append(node)
	_update_hovered()

func unregister_node_hover(node: NodeVisual) -> void:
	_nodes_under_mouse.erase(node)
	_update_hovered()

func register_edge_hover(edge: EdgeVisual) -> void:
	_nodes_under_mouse.append(edge)
	_update_hovered()

func unregister_edge_hover(edge: EdgeVisual) -> void:
	_nodes_under_mouse.erase(edge)
	_update_hovered()
	
const CLICK_RADIUS_THRESHOLD : float = 5.0

#evil ass nightmare input handler function
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion or not is_instance_valid(_currently_hovered):
		_update_hovered()

	#If left clicked, then:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if _currently_hovered == null:
				return
			#Move the currently hovered object to the front of its parent's tree
			#Then make it the currently held object
			_currently_hovered.get_parent().move_child(_currently_hovered, -1)
			_currently_holding = _currently_hovered

			if _currently_hovered is NodeVisual:
				node_drag_started.emit(_currently_hovered.id)
			elif _currently_hovered is EdgeVisual:
				edge_drag_started.emit(_currently_hovered.id)
			print(_currently_holding)

		#If left click released:
		if not event.pressed:
			if _currently_holding is NodeVisual:
				node_drag_stopped.emit(_currently_holding.id)
			elif _currently_holding is EdgeVisual:
				edge_drag_stopped.emit(_currently_holding.id)
				#If the mouse hasn't moved outside the click radius threshold, also emit edge_clicked
				var drag_distance = get_global_mouse_position().distance_to(_currently_holding.click_origin)
				if drag_distance < CLICK_RADIUS_THRESHOLD:
					print("EDGE CLICKED - ID: ", _currently_holding.id)
					edge_clicked.emit(_currently_holding.id)
			_currently_holding = null

#Called each frame, determines which object is "on top" and should be selected when clicked.
func _update_hovered() -> void:
	var max_index = -99999
	var top_node = null
	#Cycles through each object under the mouse
	for current in _nodes_under_mouse:
		if not is_instance_valid(current):
			continue
		#If the z_index of the object is greater, it takes priority and updates max_index
		if current.z_index > max_index:
			top_node = current
			max_index = current.z_index
		#If the z_index of the object is the same as the max_index:
		elif current.z_index == max_index and top_node != null:
			if current.get_parent() == top_node.get_parent():
				#Then decide which object gets priority based on their position in the tree
				top_node = current if current.get_index() > top_node.get_index() else top_node
			else:
				top_node = top_node if top_node.is_greater_than(current) else current

	#If the currently hovered node has changed, modulate it back to normal
	if top_node != _currently_hovered:
		if _currently_hovered != null:
			_currently_hovered.modulate = Color(1, 1, 1, 1)
		_currently_hovered = top_node
	
	#Set the currently hovered node (if it exists) to a brighter tone
	if _currently_hovered != null:
		_currently_hovered.modulate = Color(2, 2, 2, 1)
