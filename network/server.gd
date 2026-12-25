extends Node
class_name Server

var remote_pdo: Dictionary[int, Dictionary]

func _on_peer_connected(id: int):
	
	# spawn the player locally (automatically replicated on clients through MultiplayerSpawner)
	var player = load("res://player/player.tscn").instantiate()
	player.name = "Player" + str(id)
	$Players.add_child(player, true)

func _on_peer_disconnected(id: int):
	
	# despawn the player locally (automatically replicated on clients through MultiplayerSpawner)
	$Players.get_node("Player" + str(id)).queue_free()
