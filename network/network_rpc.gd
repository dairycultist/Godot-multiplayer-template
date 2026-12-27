extends Node

# `network_rpc.gd` provides RPC for fundamental operations on the network
# (just sending PDO updates for now).

# The client/server nodes use this to reflect RPCs off of since they can't do
# it off themselves. Also allows us to consolidate logic together across both
# so it's nice

@rpc("any_peer", "call_remote", "reliable")
func update_pdo(pdo: Dictionary[String, Variant]):
	
	# client performs and emits signal for updating the PDO
	if multiplayer.is_server():
		Network.server_remote_pdo.set(multiplayer.get_remote_sender_id(), pdo)
		Network.server_remote_pdo_updated.emit(multiplayer.get_remote_sender_id(), pdo)
	else:
		Network.client_remote_pdo.set(multiplayer.get_remote_sender_id(), pdo)
		Network.client_remote_pdo_updated.emit(multiplayer.get_remote_sender_id(), pdo)
