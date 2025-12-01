extends VBoxContainer

@export var resource_id:String:
    set(value):
        resource_id = value
        $FurnaceMenuContainer/SmeltButton.resource_id = value
@export var increment:int:
    set(value):
        increment = value
        $FurnaceMenuContainer/SmeltButton.increment = value
@export var cooldown: float:
    set(value):
        cooldown = value
        $FurnaceMenuContainer/SmeltButton.cooldown = value
@export var button_text: String:
    set(value):
        button_text = value
        $FurnaceMenuContainer/SmeltButton.text = value

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
    pass
    
func _on_pressed() -> void:
    pass
