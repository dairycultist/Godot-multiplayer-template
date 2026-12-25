extends Node

# The client/server nodes use this to reflect RPCs off of since they can't do
# it off themselves. Also allows us to consolidate logic together across both
# so it's nice

@rpc("any_peer", "call_remote", "reliable")
func register_pdo(pdo: Dictionary[String, Variant]):
	
	if multiplayer.is_server():
		Network.server_node.remote_pdo.set(multiplayer.get_remote_sender_id(), pdo)
	else:
		Network.client_node.remote_pdo.set(multiplayer.get_remote_sender_id(), pdo)
		Network.client_node.remote_pdo_registered.emit(multiplayer.get_remote_sender_id(), pdo)

@rpc("any_peer", "call_local", "reliable")
func change_map(map_path: String):
	
	var map = load(map_path).instantiate()
	var map_parent
	
	if multiplayer.is_server():
		map.get_node("ClientOnly").queue_free()
		map_parent = Network.server_node.get_node("Map")
	else:
		map.get_node("ServerOnly").queue_free()
		map_parent = Network.client_node.get_node("Map")
	
	# delete current map
	for child in map_parent.get_children():
		child.queue_free()
	
	map_parent.add_child(map)
