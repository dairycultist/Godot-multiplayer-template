extends Node
class_name Client

func _on_peer_connected(id: int):
	# send our player data object to the newly connected user
	$RPC.rpc_id(id, "register_pdo", Network.local_pdo)

func _on_peer_disconnected(id: int):
	# deregister that player's data object
	var pdo = Network.remote_pdo.get(id)
	Network.remote_pdo.erase(id)
	Network.remote_pdo_deregistered.emit(id, pdo)

func _on_connected_to_server():
	# broadcast our player data object
	$RPC.rpc("register_pdo", Network.local_pdo)

func _on_connection_failed():
	Network.leave_server("Server did not respond.")

func _on_server_disconnected():
	Network.leave_server("Server shut down by itself.")
