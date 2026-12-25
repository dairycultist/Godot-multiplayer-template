extends Node

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(_delta: float) -> void:
	
	if Input.is_action_just_pressed("escape"):
		if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			$CanvasLayer/EscapeMenu.visible = false
		else:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			$CanvasLayer/EscapeMenu.visible = true
	
	$CanvasLayer/PlayerList.text = Network.client_node.local_pdo.get("username") + " (YOU)"
	
	for key in Network.client_node.remote_pdo.keys():
		$CanvasLayer/PlayerList.text += "\n" + Network.client_node.remote_pdo.get(key).get("username")
