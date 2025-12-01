extends Button

@export_file("*.tscn") var scene_requested: String

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.pressed.connect(_on_pressed)


func _on_pressed() -> void:
	print(scene_requested)
	if get_tree().current_scene.scene_file_path != scene_requested:
		get_tree().change_scene_to_file(scene_requested)
