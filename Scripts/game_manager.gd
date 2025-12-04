extends Node

func _ready() -> void:
	load_game()
	
func _process(delta: float) -> void:
	pass
	

const SAVE_PATH:String = "user://save.json"

var unlocks := {
	"drones" : false
}

var rawResources := {
	"wood": {"amount": 0, "mining_time": 1.0},
	"stone": {"amount": 0, "mining_time": 1.5},
	"coal": {"amount": 0, "mining_time": 2.0},
	"copper_ore": {"amount": 0, "mining_time": 2.5},
	"tin_ore": {"amount": 0, "mining_time": 2.5},
}

var refinedResources:= {
	"charcoal": {"amount": 0, "crafting_time": 2.0},
	"copper": {"amount": 0, "crafting_time": 2.0},
	"tin": {"amount": 0, "crafting_time": 2.0},
}

var structures:= {
	"daedalus_drone": {
		"mining_speed": 0.25,
		"amount": 0
	},
	"furnace": {
		"amount": 0
	},
	"foundry": {
		"amount": 0
	},
	"temple_of_athena": {
		"amount": 0
	}
}


var structure_recipes:= {
	"daedalus_drone": {
		"raw": {
			"wood": 10,
			"stone": 10
		},
		"refined": {}
	},
	"furnace": {
		"raw":{
			"stone": 10
		},
		"refined": {}
	},
	"foundry": {
		"raw":{
			"stone": 20,
			"coal" : 10,
			"bronze": 5
		},
		"refined":{}
	}
}

var resource_recipes:= {
	"copper": {
		"raw":{
			"copper_ore": 2,
			"coal": 1
		},
		"refined":{}
		},
	"tin": {
		"raw":{
			"tin_ore": 2,
			"coal": 1
		},
		"refined":{}
	}
}

signal resource_changed(resource_id:String, new_amount:int)
signal structure_changed(structure_id:String, new_amount:int)
signal unlock_changed(unlock:String, value:bool)

func add_resource(resource_id: String, increment: int) -> void:
	if rawResources.has(resource_id):
		rawResources[resource_id]["amount"] += increment
		emit_signal("resource_changed", resource_id, rawResources[resource_id]["amount"])
	else:
		push_warning("Resource not found: %s" % resource_id)
		
func try_refine_resource(resource_id:String, structure:String, increment:int) -> bool:
	if !refinedResources.has(resource_id):
		push_warning("Resource not found: %s" % resource_id)
		return false
	if !resource_recipes.has(resource_id):
		push_warning("No recipe found for resource: %s" % resource_id)
		return false
		
	var recipe:Dictionary = resource_recipes[resource_id]
	var missing:Array[String] = []
	
	#Check Raw Resources
	for raw_resource_id in recipe["raw"]:
		var cost: int = recipe["raw"][raw_resource_id] * increment
		var have: int = rawResources.get(raw_resource_id, {"amount": 0})["amount"]
		if have < cost:
			missing.append("%s (need %d more)" % [raw_resource_id, cost - have])

	#Check Refined Resources
	for refined_resource_id in recipe["refined"]:
		var cost: int = recipe["refined"][refined_resource_id] * increment
		var have: int = refinedResources.get(refined_resource_id, {"amount": 0})["amount"]
		if have < cost:
			missing.append("%s (need %d more)" % [refined_resource_id, cost - have])

	#If Any Missing → Fail
	if missing.size() > 0:
		var msg := "Not enough resources to craft %s:\n- %s" % [
			resource_id,
			"\n- ".join(missing)
		]
		print(msg)
		#TODO: emit a custom signal here to show this in UI instead of print()
		return false

	#Spend Raw Resources
	for raw_resource_id in recipe["raw"]:
		var cost: int = recipe["raw"][raw_resource_id] * increment
		rawResources[raw_resource_id]["amount"] -= cost
		emit_signal("resource_changed", raw_resource_id, rawResources[raw_resource_id]["amount"])

	#Spend Refined Resources
	for refined_resource_id in recipe["refined"]:
		var cost: int = recipe["refined"][refined_resource_id] * increment
		refinedResources[resource_id]["amount"] -= cost
		emit_signal("resource_changed", refined_resource_id, refinedResources[refined_resource_id]["amount"])
		
	return true

func finish_refine_resource(resource_id: String, increment: int) -> void:
	if !refinedResources.has(resource_id):
		push_warning("Resource not found when finishing craft: %s" % resource_id)
		return

	refinedResources[resource_id]["amount"] += increment
	emit_signal("resource_changed", resource_id, refinedResources[resource_id]["amount"])
	

func try_craft_structure(structure_id: String, increment: int) -> bool:
	# Error checking
	if !structures.has(structure_id):
		push_warning("Structure not found: %s" % structure_id)
		return false

	if !structure_recipes.has(structure_id):
		push_warning("No recipe found for structure: %s" % structure_id)
		return false

	var recipe: Dictionary = structure_recipes[structure_id]
	var missing: Array[String] = []

	#Check Raw Resources
	for resource_id in recipe["raw"]:
		var cost: int = recipe["raw"][resource_id] * increment
		var have: int = rawResources.get(resource_id, {"amount": 0})["amount"]
		if have < cost:
			missing.append("%s (need %d more)" % [resource_id, cost - have])

	#Check Refined Resources
	for resource_id in recipe["refined"]:
		var cost: int = recipe["refined"][resource_id] * increment
		var have: int = refinedResources.get(resource_id, {"amount": 0})["amount"]
		if have < cost:
			missing.append("%s (need %d more)" % [resource_id, cost - have])

	#If Any Missing → Fail
	if missing.size() > 0:
		var msg := "Not enough resources to craft %s:\n- %s" % [
			structure_id,
			"\n- ".join(missing)
		]
		print(msg)
		#TODO: emit a custom signal here to show this in UI instead of print()
		return false

	#Spend Raw Resources
	for resource_id in recipe["raw"]:
		var cost: int = recipe["raw"][resource_id] * increment
		rawResources[resource_id]["amount"] -= cost
		emit_signal("resource_changed", resource_id, rawResources[resource_id]["amount"])

	#Spend Refined Resources
	for resource_id in recipe["refined"]:
		var cost: int = recipe["refined"][resource_id] * increment
		refinedResources[resource_id]["amount"] -= cost
		emit_signal("resource_changed", resource_id, refinedResources[resource_id]["amount"])
		
	return true
	
func finish_structure_craft(structure_id: String, increment: int) -> void:
	if !structures.has(structure_id):
		push_warning("Structure not found when finishing craft: %s" % structure_id)
		return

	structures[structure_id]["amount"] += increment
	emit_signal("structure_changed", structure_id, structures[structure_id])
	#Unlock Logic
	if structure_id == "daedalus_drone" and structures["daedalus_drone"] > 0:
		unlock_feature("drones")

func unlock_feature(feature: String) -> void:
	if unlocks.get(feature, false):
		return

	unlocks[feature] = true
	emit_signal("unlock_changed", feature, true)
	
func get_save_data() -> Dictionary:
	return {
		"unlocks": unlocks,
		"rawResources": rawResources,
		"refinedResources": refinedResources,
		"structures": structures,
		# If you add more systems (tech tree, player stats, etc),
		# just add them here.
	}
func save_game() -> void:
	print("Saving please do not exit...")
	print("Gathering Data")
	var data := get_save_data()
	var json := JSON.stringify(data)
	print("Stringified data")
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("Failed to open save file for writing at: %s" % SAVE_PATH)
		return

	file.store_string(json)
	file.close()
	print("Game saved to: ", SAVE_PATH)

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		print("No save file found, starting new game.")
		return

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_warning("Failed to open save file for reading at: %s" % SAVE_PATH)
		return

	var content := file.get_as_text()
	file.close()

	var result = JSON.parse_string(content)
	if typeof(result) != TYPE_DICTIONARY:
		push_warning("Save file is corrupted or invalid JSON.")
		return

	var data: Dictionary = result

	# Safely restore each section if it exists
	if data.has("unlocks"):
		unlocks = data["unlocks"]
	if data.has("rawResources"):
		rawResources = data["rawResources"]
	if data.has("refinedResources"):
		refinedResources = data["refinedResources"]
	if data.has("structures"):
		structures = data["structures"]

	print("Game loaded from: ", SAVE_PATH)

	# After loading, notify UI so HUD updates
	_notify_all_changed()

func _notify_all_changed() -> void:
	# Notify resource HUDs
	for resource_id in rawResources.keys():
		emit_signal("resource_changed", resource_id, rawResources[resource_id]["amount"])

	for resource_id in refinedResources.keys():
		emit_signal("resource_changed", resource_id, refinedResources[resource_id]["amount"])

	# Notify structure HUDs
	for structure_id in structures.keys():
		emit_signal("structure_changed", structure_id, structures[structure_id])

	# Notify unlock listeners
	for unlock_key in unlocks.keys():
		emit_signal("unlock_changed", unlock_key, unlocks[unlock_key])
