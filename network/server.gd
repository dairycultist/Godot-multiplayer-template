extends Node
class_name Server

func _ready() -> void:
	Network.server_peer_connected.connect(_on_peer_connected)
	Network.server_peer_disconnected.connect(_on_peer_disconnected)
	
	if Network.server_node: # scuffed since we don't want this to run if we're just gonna delete it
		$RPC.change_map("res://maps/test_map.tscn")

func _on_peer_connected(id: int):
	$RPC.rpc_id(id, "change_map", "res://maps/test_map.tscn")

func _on_peer_disconnected(_id: int):
	pass
