extends Node
class_name Client

var local_pdo: Dictionary[String, Variant]
## remote peer ID to their pdo
var remote_pdo: Dictionary[int, Dictionary]

var _connected := false

func _process(_delta: float) -> void:
	
	if not _connected:
		return

func _on_peer_connected(id: int):
	# send our player data object to the newly connected user
	$RPC.rpc_id(id, "register_pdo", local_pdo)

func _on_peer_disconnected(id: int):
	# deregister that player's data object
	remote_pdo.erase(id)

func _on_connected_to_server():
	
	_connected = true
	
	# broadcast our player data object
	$RPC.rpc("register_pdo", local_pdo)

func _on_connection_failed():
	Network.leave_server("Server did not respond.")

func _on_server_disconnected():
	Network.leave_server("Server shut down by itself.")
