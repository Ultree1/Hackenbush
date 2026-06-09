extends Node
const IP_ADDRESS: String = "localhost"
const PORT : int = 2912
var peer: WebSocketMultiplayerPeer
var url = "ws://127.0.0.1:" + str(PORT)

func start_server() -> void:
	peer = WebSocketMultiplayerPeer.new()
	peer.create_server(PORT)
	multiplayer.multiplayer_peer = peer 

func start_client() -> void:
		peer = WebSocketMultiplayerPeer.new()
		peer.create_client(url)
		print(peer.get_unique_id())
		multiplayer.multiplayer_peer = peer
		
