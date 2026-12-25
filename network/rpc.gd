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

# when a player joins, the server tells them to load a map. the map is responsible for
# spawning player actors either when the map is loaded (for PDOs we already have) or when
# we receive a new PDO (should make a signal for that)
@rpc("any_peer", "call_local", "reliable")
func change_map(map_path: String):
	
	# TODO delete the current map (just free all of "Map" 's children)
	
	var map = load(map_path).instantiate()
	var map_parent = Network.server_node.get_node("Map") if multiplayer.is_server() else Network.client_node.get_node("Map")
	
	for child in map_parent.get_children():
		child.queue_free()
	
	if multiplayer.is_server():
		map.get_node("ClientOnly").queue_free()
	else:
		map.get_node("ServerOnly").queue_free()
	
	map_parent.add_child(map)
