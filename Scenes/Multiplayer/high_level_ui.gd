extends Control

@export var main_menu : PanelContainer
@export var margin : MarginContainer
@export var vbox : VBoxContainer

func _on_server_pressed() -> void:
	main_menu.hide()
	HighLevelNetworkHandler.start_server()


func _on_client_pressed() -> void:
	main_menu.hide()
	HighLevelNetworkHandler.start_client()
