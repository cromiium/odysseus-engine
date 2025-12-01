extends Node

var unlocks := {
	"drones" : false
}

var rawResources := {
	"wood": 0,
	"stone": 0,
	"coal": 0,
	"copper": 0,
	"tin": 0,
}

var refinedResources:= {
	"wood": 0,
	"stone": 0,
	"coal": 0,
	"copper": 0,
	"tin": 0,
}

var structures:= {
	"daedalus_drone": 0,
	"furnace": 0,
	"foundry": 0,
	"temple_of_athena": 0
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
			"copper": 2,
			"coal": 1
		},
		"refined":{}
		},
	"tin": {
		"raw":{
			"tin": 2,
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
		rawResources[resource_id] += increment
		emit_signal("resource_changed", resource_id, rawResources[resource_id])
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
		var have: int = rawResources.get(raw_resource_id, 0)
		if have < cost:
			missing.append("%s (need %d more)" % [raw_resource_id, cost - have])

	#Check Refined Resources
	for refined_resource_id in recipe["refined"]:
		var cost: int = recipe["refined"][refined_resource_id] * increment
		var have: int = refinedResources.get(refined_resource_id, 0)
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
		rawResources[raw_resource_id] -= cost
		emit_signal("resource_changed", raw_resource_id, rawResources[raw_resource_id])

	#Spend Refined Resources
	for refined_resource_id in recipe["refined"]:
		var cost: int = recipe["refined"][refined_resource_id] * increment
		refinedResources[resource_id] -= cost
		emit_signal("resource_changed", refined_resource_id, refinedResources[refined_resource_id])
		
	return true

func finish_refine_resource(resource_id: String, increment: int) -> void:
	if !refinedResources.has(resource_id):
		push_warning("Resource not found when finishing craft: %s" % resource_id)
		return

	refinedResources[resource_id] += increment
	emit_signal("resource_changed", resource_id, refinedResources[resource_id])
	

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
		var have: int = rawResources.get(resource_id, 0)
		if have < cost:
			missing.append("%s (need %d more)" % [resource_id, cost - have])

	#Check Refined Resources
	for resource_id in recipe["refined"]:
		var cost: int = recipe["refined"][resource_id] * increment
		var have: int = refinedResources.get(resource_id, 0)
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
		rawResources[resource_id] -= cost
		emit_signal("resource_changed", resource_id, rawResources[resource_id])

	#Spend Refined Resources
	for resource_id in recipe["refined"]:
		var cost: int = recipe["refined"][resource_id] * increment
		refinedResources[resource_id] -= cost
		emit_signal("resource_changed", resource_id, refinedResources[resource_id])
		
	return true
	
func finish_structure_craft(structure_id: String, increment: int) -> void:
	if !structures.has(structure_id):
		push_warning("Structure not found when finishing craft: %s" % structure_id)
		return

	structures[structure_id] += increment
	emit_signal("structure_changed", structure_id, structures[structure_id])
	#Unlock Logic
	if structure_id == "daedalus_drone" and structures["daedalus_drone"] > 0:
		unlock_feature("drones")

func unlock_feature(feature: String) -> void:
	if unlocks.get(feature, false):
		return

	unlocks[feature] = true
	emit_signal("unlock_changed", feature, true)
