extends Node

func _ready() -> void:
	Network.client_connected_to_server.connect(_on_connected_to_server)
	Network.client_connection_failed.connect(_on_connection_failed)

func _on_connected_to_server():
	Network.change_map(load("res://maps/test_map.tscn"), false)

func _on_connection_failed():
	Network.leave_server("Server did not respond.")
