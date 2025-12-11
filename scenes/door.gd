extends Area2D

func _ready():
	connect("body_entered", _on_body_entered)

func _on_body_entered(body):
	if body.name == "Player":
		print("ENTERED: ", body.name)
		get_tree().change_scene_to_file("res://scenes/win.tscn")
