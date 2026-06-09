extends MultiplayerSpawner

@export var network_player : PackedScene

func _ready() -> void:
	multiplayer.peer_connected.connect(create_game)

func create_game(id: int) -> void:
	if multiplayer.is_server(): 
		var game: Node2D = network_player.instantiate()
		game.name = str(id)
		print(game.name)
		get_node(spawn_path).call_deferred("add_child", game)
	else:
		enter_game(id)
	
	

func enter_game(id : int) -> void:
	pass
