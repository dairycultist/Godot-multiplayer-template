extends Node
class_name Client

var local_pdo: Dictionary[String, Variant]
## remote peer ID to their pdo
var remote_pdo: Dictionary[int, Dictionary]

var _connected := false

func _process(_delta: float) -> void:
	
	if not _connected:
		return
	
	if Input.is_action_just_pressed("escape"):
		if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			$CanvasLayer/EscapeMenu.visible = false
		else:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			$CanvasLayer/EscapeMenu.visible = true
	
	$CanvasLayer/PlayerList.text = local_pdo.get("username") + " (YOU)"
	
	for key in remote_pdo.keys():
		$CanvasLayer/PlayerList.text += "\n" + remote_pdo.get(key).get("username")

func _on_peer_connected(id: int):
	# send our player data object to the newly connected user
	$RPC.rpc_id(id, "register_pdo", local_pdo)

func _on_peer_disconnected(id: int):
	# deregister that player's data object
	remote_pdo.erase(id)

func _on_connected_to_server():
	
	_connected = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	$CanvasLayer/AwaitingServerMenu.queue_free()
	
	# broadcast our player data object
	$RPC.rpc("register_pdo", local_pdo)

func _on_connection_failed():
	Network.leave_server("Server did not respond.")

func _on_server_disconnected():
	Network.leave_server("Server shut down by itself.")
