extends Node

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	Network.client_server_disconnected.connect(_on_server_disconnected)
	
	# "spawn player actors" when the map is loaded (for PDOs that are already registered)
	_refresh_player_list()
	
	# "spawn/update/despawn player actors" when we receive a new PDO
	Network.client_peer_connected.connect(func (_id: int):
		_refresh_player_list()
	)
	Network.client_remote_pdo_updated.connect(func (_id: int, _new_pdo):
		_refresh_player_list()
	)
	Network.client_peer_disconnected.connect(func (id: int):
		_refresh_player_list(id)
	)

func _process(_delta: float) -> void:
	
	if Input.is_action_just_pressed("escape"):
		if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			$CanvasLayer/EscapeMenu.visible = false
		else:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			$CanvasLayer/EscapeMenu.visible = true

func _on_server_disconnected():
	Network.leave_server("Server shut down by itself.")

func _refresh_player_list(id_to_ignore: int = 0):
	
	$CanvasLayer/PlayerList.text = Network.client_local_pdo.get("username") + " (YOU)"
	
	for id in Network.client_remote_pdo.keys():
		if id == id_to_ignore:
			continue
		var pdo = Network.client_remote_pdo.get(id)
		if not pdo.is_empty():
			$CanvasLayer/PlayerList.text += "\n" + Network.client_remote_pdo.get(id).get("username")
