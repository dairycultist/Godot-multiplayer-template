extends Node

func _ready() -> void:
	Network.server_peer_connected.connect(_on_peer_connected)
	Network.server_peer_disconnected.connect(_on_peer_disconnected)

func _on_peer_connected(_id: int):
	pass

func _on_peer_disconnected(_id: int):
	pass
