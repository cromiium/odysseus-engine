extends Button

@export var structure_id:String;
@export var increment:int = 1;
@export var cooldown:float = 1.0;
@onready var timer:Timer = $Timer;
@onready var cooldown_overlay: ColorRect = $CooldownOverlay


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.pressed.connect(_on_pressed)
	timer.timeout.connect(_on_cooldown_over)
	timer.wait_time = cooldown
	
	disabled = false
	modulate = Color(1, 1, 1, 1)
	cooldown_overlay.visible = false

func _on_pressed():
	if disabled:
		return
	var started := GameManager.try_craft_structure(structure_id, increment)
	if !started:
		return
	disabled = true
	modulate = Color(0.6, 0.6, 0.6, 1.0)
	cooldown_overlay.visible = true
	cooldown_overlay.size = size
	cooldown_overlay.position = Vector2.ZERO
	timer.start()
	
func _process(delta: float) -> void:
	if disabled and timer.is_stopped() == false:
		var ratio := timer.time_left / timer.wait_time
		# ratio goes from 1 -> 0 over the cooldown

		# We want the dark overlay to shrink from RIGHT to LEFT,
		# revealing the button from left to right.
		var width := size.x * ratio

		cooldown_overlay.size = Vector2(width, size.y)
		cooldown_overlay.position = Vector2(size.x - width, 0)
	
func _increment() -> void:
	GameManager.add_structure(structure_id, increment)

func _on_cooldown_over() -> void:
	GameManager.finish_structure_craft(structure_id, increment)
	disabled = false
	modulate = Color(1, 1, 1, 1)
	cooldown_overlay.visible = false
