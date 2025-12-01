extends VBoxContainer

@export var resource_id:String:
	set(value):
		resource_id = value
		$ResourceButton.resource_id = value
@export var increment:int:
	set(value):
		increment = value
		$ResourceButton.increment = value
@export var cooldown: float:
	set(value):
		cooldown = value
		$ResourceButton.cooldown = value
@export var button_text: String:
	set(value):
		button_text = value
		$ResourceButton.text = value
@onready var drone_panel := $DronePanel

func _ready() -> void:
	#hide drones until unlocked
	GameManager.unlock_changed.connect(_on_unlock_changed)
	_update_visibility()
	
func _on_unlock_changed(feature:String, value: bool) -> void:
	if feature == "drones":
		_update_visibility()
	
func _update_visibility() -> void:
	$DronePanel.visible = GameManager.unlocks["drones"]
