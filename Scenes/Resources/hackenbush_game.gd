class_name HackenbushGame extends Node

var graph : HackenbushGraph = HackenbushGraph.new()
var players : Dictionary = {}
var turn_number : int = 0

signal turn_changed(peer_id : int)
signal game_over(winner_id : int)

func _ready() -> void:
	players[multiplayer.get_unique_id()] = players.size()
	multiplayer.peer_connected.connect(on_peer_connected)
	multiplayer.peer_disconnected.connect(on_peer_disconnected)
func _is_turn(player_id : int) -> bool:
	return( players[player_id] % 2 == turn_number % 2)
	
@rpc("any_peer", "call_local", "reliable")
func request_cut_action(edge_id : String) -> void:
	var player_id = multiplayer.get_remote_sender_id()
	if(_is_turn(player_id)):
		print("valid! edge ID = ", edge_id, " and player number = ", players[player_id])
	else:
		print("Invalid!")
	

#connection handling junk
func on_peer_connected(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	# send full game state to the new peer
	sync_full_state.rpc_id(peer_id, graph.serialize(), turn_number)

func on_peer_disconnected(peer_id: int) -> void:
	# handle abandon/pause logic here
	pass

#Host to client functions
@rpc("authority", "call_local", "reliable")
func sync_full_state(data: Dictionary, turn: int) -> void:
	if multiplayer.is_server():
		return
	graph = HackenbushGraph.deserialize(data)
	turn_number = turn
	graph.graph_changed.emit()  # trigger renderer rebuild
