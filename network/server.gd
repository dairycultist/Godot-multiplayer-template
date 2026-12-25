extends Node
class_name Server

var remote_pdo: Dictionary[int, Dictionary]

func _ready() -> void:
	$RPC.change_map("res://maps/test_map.tscn")

func _on_peer_connected(id: int):
	$RPC.rpc_id(id, "change_map", "res://maps/test_map.tscn")

func _on_peer_disconnected(_id: int):
	pass
