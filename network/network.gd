extends Node

# `network.gd` provides helpers for hosting, joining, and leaving a server,
# as well as changing maps locally.
# DON'T use this to get information about the network; use the local
# "multiplayer" property instead (because the host has both the server and
# the client, and this property tells you which one a given node is).
# DO use this to easily fetch server_node and client_node (the root node of
# either environment) and connect to multiplayer API signals.

var _server := ENetMultiplayerPeer.new()
var _client := ENetMultiplayerPeer.new()

var _server_api: MultiplayerAPI
var _client_api: MultiplayerAPI

# TODO maybe also want server_map_root and client_map_root
var _server_root: Node
var _client_root: Node

## (Server-side) Emitted when a client connects to the server.
signal server_peer_connected(id: int)
## (Server-side) Emitted when a client disconnects from the server.
signal server_peer_disconnected(id: int)

## (Client-side) Emitted when another client connects to the server. Before
## being emitted, an empty PDO is added to remote_pdo under the given id.
signal client_peer_connected(id: int)
## (Client-side) Emitted when another client disconnects from the server. Only
## after being emitted is their PDO in remote_pdo removed.
signal client_peer_disconnected(id: int)
## (Client-side) Emitted when the client successfully connects to the server.
## This is only useful in the init_map, because the server can only change the
## map you're on after you've connected and this has been emitted.
signal client_connected_to_server()
## (Client-side) Emitted when the client fails to connect to the server. This is
## only useful in the init_map.
signal client_connection_failed()
## (Client-side) Emitted when the server shuts down. The client is responsible
## for then calling Network.leave_server().
signal client_server_disconnected()

## (Server-side) A mapping from remote peer IDs to their respective client's PDO.
var server_remote_pdo: Dictionary[int, Dictionary]

## (Client-side) The PDO of the client local to this machine.
var client_local_pdo: Dictionary[String, Variant]
## (Client-side) A mapping from remote peer IDs to their respective client's PDO.
var client_remote_pdo: Dictionary[int, Dictionary]

# TODO var server/client_gdo: Dictionary[String, Variant]

@warning_ignore("unused_signal")
signal server_remote_pdo_updated(id: int, new_pdo: Dictionary[String, Variant])
@warning_ignore("unused_signal")
signal client_remote_pdo_updated(id: int, new_pdo: Dictionary[String, Variant])

## Hosts a new server. The map server_init_map is loaded on the server before it
## goes up, and the map client_init_map is loaded on the client before it attempts
## to connect to the server.
func host_server(client_init_map: Resource, server_init_map: Resource,\
	pdo: Dictionary[String, Variant], port: int) -> Error:
	
	# create a local server
	var result := _server.create_server(port, 8)
	
	if result != Error.OK:
		return result
	
	# create a client to connect to the local server
	result = _client.create_client("127.0.0.1", port)
	
	if result != Error.OK:
		_server.close()
		return result
	
	# set up scene's multiplayer, waiting for both its children to enter the
	# tree (but not yet call _ready) so we can set up their path's multiplayer API
	get_tree().change_scene_to_file("res://network/empty_networked_scene.tscn")
	await get_tree().root.child_entered_tree
	await get_tree().current_scene.child_entered_tree
	await get_tree().current_scene.child_entered_tree
	
	_set_up_server()
	_set_up_client(pdo)
	
	change_map(server_init_map, true)
	change_map(client_init_map, false)
	
	return Error.OK

## Hosts a new server. The map client_init_map is loaded on the client before it
## attempts to connect to the server.
func join_server(client_init_map: Resource, pdo: Dictionary[String, Variant],\
	address: String, port: int) -> Error:
	
	# create a client to connect to the remote server
	var result := _client.create_client(address, port)
	
	if result != Error.OK:
		return result
	
	# set up scene's multiplayer, waiting for both its children to enter the
	# tree (but not yet call _ready) so we can set up their path's multiplayer API
	get_tree().change_scene_to_file("res://network/empty_networked_scene.tscn")
	await get_tree().root.child_entered_tree
	await get_tree().current_scene.child_entered_tree
	await get_tree().current_scene.child_entered_tree
	
	get_tree().current_scene.get_node("Server").queue_free() # destroy server node, we don't need it
	_set_up_client(pdo)
	
	change_map(client_init_map, false)
	
	return Error.OK

func leave_server(reason: String = "") -> void:
	
	_server_api = null
	_client_api = null
	
	server_remote_pdo.clear()
	
	client_local_pdo.clear()
	client_remote_pdo.clear()
	
	get_tree().change_scene_to_file("res://title.tscn")
	await get_tree().scene_changed
	
	_client.close()
	_server.close()
	
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	if reason != "":
		get_tree().current_scene.get_node("DisconnectedPopup").visible = true
		get_tree().current_scene.get_node("DisconnectedPopup/Center/Panel/Vertical/Reason").text = reason

func _set_up_server():
	
	_server_api = SceneMultiplayer.new()
	_server_api.multiplayer_peer = _server
	
	_server_root = get_tree().current_scene.get_node("Server")
	_server_root.get_tree().set_multiplayer(_server_api, _server_root.get_path())
	
	_server_api.peer_connected.connect(func (id: int):
		# create an empty remote PDO entry for them
		server_remote_pdo.set(id, {})
		# emit
		server_peer_connected.emit(id)
	)
	_server_api.peer_disconnected.connect(func (id: int):
		# emit
		server_peer_disconnected.emit(id)
		# after all the connected functions complete, erase that player's remote
		# PDO entry
		server_remote_pdo.erase(id)
	)

func _set_up_client(pdo: Dictionary[String, Variant]):
	
	_client_api = SceneMultiplayer.new()
	_client_api.multiplayer_peer = _client
	
	_client_root = get_tree().current_scene.get_node("Client")
	_client_root.get_tree().set_multiplayer(_client_api, _client_root.get_path())
	
	client_local_pdo = pdo
	
	_client_api.peer_connected.connect(func (id: int):
		# send our local PDO to the newly connected user
		_client_root.get_node("NetworkRPC").rpc_id(id, "update_pdo", client_local_pdo)
		# create an empty remote PDO entry for them
		client_remote_pdo.set(id, {})
		# emit
		client_peer_connected.emit(id)
	)
	_client_api.peer_disconnected.connect(func (id: int):
		# emit
		client_peer_disconnected.emit(id)
		# after all the connected functions complete, erase that player's remote
		# PDO entry
		client_remote_pdo.erase(id)
	)
	_client_api.connected_to_server.connect(func ():
		# broadcast our local PDO
		_client_root.get_node("NetworkRPC").rpc("update_pdo", client_local_pdo)
		# emit
		client_connected_to_server.emit()
	)
	_client_api.connection_failed.connect(client_connection_failed.emit)
	_client_api.server_disconnected.connect(client_server_disconnected.emit)

# this is a network helper and not an RPC because you should make your own
# RPC to handle map changes; usually it's not gonna be as simple as "just change
# the map"; consider "I want you to first update your PDO, then load this map in
# the background; you should set yourself to a loading screen while you do that"
# TODO when changing maps make sure paths are the same so RPCs work regardless
# of where in the map you put them
func change_map(map_resource: Resource, is_server_else_client: bool):
	
	var map = map_resource.instantiate()
	var map_parent
	
	if is_server_else_client:
		map.get_node("ClientOnly").queue_free()
		map.remove_child(map.get_node("ClientOnly")) # so it never enters the scene tree and calls _ready
		map_parent = _server_root.get_node("Map")
	else:
		map.get_node("ServerOnly").queue_free()
		map.remove_child(map.get_node("ServerOnly"))
		map_parent = _client_root.get_node("Map")
	
	# delete current map
	for child in map_parent.get_children():
		child.queue_free()
	
	map_parent.add_child(map)
