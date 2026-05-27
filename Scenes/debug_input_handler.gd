extends Node
var game : HackenbushGraph = HackenbushGraph.new()
func _process(delta: float) -> void:
	if(Input.is_action_just_pressed("ui_accept")):
		print(game)
		game.create_node()
	if(Input.is_action_just_pressed("ui_cancel")):
		#print("edge created")
		#game.create_edge()
		pass
