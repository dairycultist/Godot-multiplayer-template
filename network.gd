extends Node

# This script provides helpers for hosting, joining, and leaving a server.
# DON'T use this to get information about the network; use the local
# "multiplayer" property instead (because the host has both the server and
# the client, and this property tells you which one a given node is).

# The server and client code focus on game logic.

# player data object; data like their username and stuff
class PDO:
	var username: String
	
	@warning_ignore("shadowed_variable")
	func _init(username: String) -> void:
		self.username = username

var _server := ENetMultiplayerPeer.new()
var _client := ENetMultiplayerPeer.new()

var _server_api: MultiplayerAPI
var _client_api: MultiplayerAPI

var server_node: Server
var client_node: Client

func host_server(map: PackedScene, pdo: PDO, port: int) -> Error:
	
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
	
	_set_up_server(map)
	_set_up_client(map, pdo)
	
	return Error.OK

func join_server(map: PackedScene, pdo: PDO, address: String, port: int) -> Error:
	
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
	_set_up_client(map, pdo)
	
	return Error.OK

func leave_server(reason: String = "") -> void:
	
	server_node = null
	client_node = null
	
	_server_api = null
	_client_api = null
	
	get_tree().change_scene_to_file("res://network/title.tscn")
	await get_tree().scene_changed
	
	_client.close()
	_server.close()
	
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	if reason != "":
		get_tree().current_scene.get_node("DisconnectedPopup").visible = true
		get_tree().current_scene.get_node("DisconnectedPopup/Center/Host/Vertical/Reason").text = reason

func _set_up_server(map: PackedScene):
	
	_server_api = SceneMultiplayer.new()
	_server_api.multiplayer_peer = _server
	
	server_node = get_tree().current_scene.get_node("Server")
	server_node.get_tree().set_multiplayer(_server_api, server_node.get_path())
	
	_server_api.peer_connected.connect(server_node._on_peer_connected)
	_server_api.peer_disconnected.connect(server_node._on_peer_disconnected)
	
	var server_map := map.instantiate()
	server_map.get_node("ClientOnly").queue_free()
	server_node.add_child(server_map)

func _set_up_client(map: PackedScene, pdo: PDO):
	
	_client_api = SceneMultiplayer.new()
	_client_api.multiplayer_peer = _client
	
	client_node = get_tree().current_scene.get_node("Client")
	client_node.get_tree().set_multiplayer(_client_api, client_node.get_path())
	client_node.local_pdo = pdo
	
	_client_api.peer_connected.connect(client_node._on_peer_connected)
	_client_api.peer_disconnected.connect(client_node._on_peer_disconnected)
	_client_api.connected_to_server.connect(client_node._on_connected_to_server)
	_client_api.connection_failed.connect(client_node._on_connection_failed)
	_client_api.server_disconnected.connect(client_node._on_server_disconnected)
	
	var client_map := map.instantiate()
	client_map.get_node("ServerOnly").queue_free()
	client_node.add_child(client_map)
