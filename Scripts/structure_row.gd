extends VBoxContainer

@export var structure_id:String:
	set(value):
		structure_id = value
		$StructureButton.structure_id = value
@export var increment:int:
	set(value):
		increment = value
		$StructureButton.increment = value
@export var cooldown: float:
	set(value):
		cooldown = value
		$StructureButton.cooldown = value
@export var button_text: String:
	set(value):
		button_text = value
		$StructureButton.text = value

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass
	
func _on_pressed() -> void:
	pass
