extends Node

# The client/server nodes use this to reflect RPCs off of since they can't do
# it off themselves. Also allows us to consolidate logic together across both
# so it's nice

@rpc("any_peer", "call_remote", "reliable")
func register_pdo(pdo: Dictionary[String, Variant]):
	
	if multiplayer.is_server():
		Network.server_node.remote_pdo.set(multiplayer.get_remote_sender_id(), pdo)
		print("Server got ", pdo.get("username"))
	else:
		Network.client_node.remote_pdo.set(multiplayer.get_remote_sender_id(), pdo)
		print("Client got ", pdo.get("username"))
