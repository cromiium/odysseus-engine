extends VBoxContainer

@onready var wood_label: RichTextLabel		= %WoodLabel
@onready var stone_label: RichTextLabel      = %StoneLabel
@onready var coal_label: RichTextLabel       = %CoalLabel
@onready var copper_ore_label: RichTextLabel = %CopperOreLabel
@onready var tin_ore_label: RichTextLabel    = %TinOreLabel
@onready var copper_label: RichTextLabel = %CopperLabel
@onready var tin_label: RichTextLabel    = %TinLabel
@onready var dae_drone_label: RichTextLabel = %DaeDroneLabel
@onready var furnace_label: RichTextLabel = %FurnaceLabel
@onready var foundry_label: RichTextLabel = %FoundryLabel
@onready var temple_athena_label: RichTextLabel = %TempleAthenaLabel


func _ready() -> void:
	# Listen for resource or structure changes
	GameManager.resource_changed.connect(_on_resource_changed)
	GameManager.structure_changed.connect(_on_structure_changed)

	# Initialize with current values
	for resource_id in GameManager.rawResources.keys():
		var amount = GameManager.rawResources[resource_id]["amount"]
		_on_resource_changed(resource_id, amount)
	for resource_id in GameManager.refinedResources.keys():
		var amount = GameManager.refinedResources[resource_id]["amount"]
		_on_resource_changed(resource_id, amount)
	for structure_id in GameManager.structures.keys():
		var amount = GameManager.structures[structure_id]["amount"]
		_on_structure_changed(structure_id, amount)

func _on_resource_changed(resource_id: String, new_amount: int) -> void:
	match resource_id:
		"wood":
			wood_label.text = "Wood: " + str(new_amount)
		"stone":
			stone_label.text = "Stone: " + str(new_amount)
		"coal":
			coal_label.text = "Coal: " + str(new_amount)
		"copper_ore":
			copper_ore_label.text = "Copper Ore: " + str(new_amount)
		"tin_ore":
			tin_ore_label.text = "Tin Ore: " + str(new_amount)
		"copper":
			copper_label.text = "Copper Bars: " + str(new_amount)
		"tin":
			tin_label.text = "Tin Bars: " + str(new_amount)
			
func _on_structure_changed(structure_id: String, new_amount: int) -> void:
	match structure_id:
		"daedalus_drone":
			dae_drone_label.text = "Daedalus Drone: " + str(new_amount)
		"furnace":
			furnace_label.text = "Furnace: " + str(new_amount)
		"foundry":
			foundry_label.text = "Foundry: " + str(new_amount)
		"temple_of_athena":
			temple_athena_label.text = "Temple of Athena: " + str(new_amount)
			
