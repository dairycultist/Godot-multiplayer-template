extends Node

# TODO when initializing a map make sure paths are the same so RPCs work regardless
# of where in the map you put them

# The client/server nodes use this to reflect RPCs off of since they can't do
# it off themselves. Also allows us to consolidate logic together across both
# so it's nice

@rpc("any_peer", "call_remote", "reliable")
func register_pdo(pdo: Dictionary[String, Variant]):
	
	# ignore PDOs that aren't remote (i.e. this PDO is of client on this machine)
	if Network.is_id_local(multiplayer.get_remote_sender_id()):
		return
	
	# client registers and emits signal for registering the PDO
	if not multiplayer.is_server():
		Network.remote_pdo.set(multiplayer.get_remote_sender_id(), pdo)
		Network.remote_pdo_registered.emit(multiplayer.get_remote_sender_id(), pdo)
