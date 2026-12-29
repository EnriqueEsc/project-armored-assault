extends Attachment

var drone: Drone_AI = null
var drone_body: Drone_Rigid = null

var drone_pref = preload("res://Prefabs/Enemy/enemy_drone.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	drone_body = drone_pref.instantiate()
	for c in drone_body.get_children():
		if c is Drone_AI:
			drone = c
			drone.current_team = drone.Team.ALLY
			drone.auto_occlude = false
			call_deferred("add_child",drone_body)
			drone_body.set_process(false)
			drone.set_process(false)
	if not drone:
		drone = Drone_AI.new()
		drone.current_team = drone.Team.ALLY
		drone.auto_occlude = false
		call_deferred("add_child",drone_body)
		drone_body.call_deferred("add_child",drone)
	#drone_body.call_deferred("set_process",false)
	#drone_body.call_deferred("set_physics_process",false)
	drone_body.max_armor_points *= 3
	drone_body.armor_points = drone_body.max_armor_points
	drone_body.is_kamikaze = false
	drone_body.call_deferred("set_global_position",global_position)
	drone_body.call_deferred("set_global_rotation",global_rotation)
	#drone_body.call_deferred("set_rotation",Vector3(0,-90,0))
	#drone.call_deferred("set_process",false)
	#drone.call_deferred("set_physics_process",false)
	drone_body._switch_collision(false)
	drone_body.gets_disabled.connect(reparent_drone.bind(false))

func reparent_drone(b: bool) -> void:
	print(b)
	#print("HP ",drone_body.max_armor_points, " ",drone_body.max_armor_points)
	
	drone_body.call_deferred("set_process",b)
	drone_body.call_deferred("set_physics_process",b)
	drone.call_deferred("set_process",b)
	drone.call_deferred("set_physics_process",b)
	if b:
		drone_body.activate()
	else:
		if drone_body.ingame_data:
			drone_body.ingame_data.deactivate()
		drone_body.visible = false
	drone_body._switch_collision(b)
	drone_body.call_deferred("set_global_position",global_position)
	drone_body.call_deferred("set_global_rotation",global_rotation)
	
	if b:
		drone_body.call_deferred("reparent",get_tree().current_scene)
		drone_body.static_model = false
		drone.current_state = drone.AI_State.INVESTIGATING
		drone.get_closest_foe()
	else:
		for t in drone_body.vehicle_turrets:
			
			for w in t.turret_barrel:
				if w.heat_effect:
					w.overheat = false
					w.heat_effect.one_shot = true
					w.current_heat = 0.0
		drone_body.static_model = true
		drone_body.call_deferred("reparent",self)
		#drone_body.armor_points = drone_body.max_armor_points
		drone_body.take_heal(drone_body.max_armor_points,master_vehicle,master_vehicle.global_position)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _attachment_function() -> void:
	reparent_drone(true)




func calculate_charge(delta: float) -> void:
	#print(time_passed," | ",cooldown," | ",percent)
	if percent >= min_percent_to_use:
		return
	time_passed += delta
	if cooldown <= 0.0:
		percent = min_percent_to_use
		shoot_recharge.emit(percent)
		return
	
	
	percent = time_passed / cooldown
	percent = clampf(percent,0,1)
	percent *= 100
	shoot_recharge.emit(percent)
	if percent >= 100.0:
		reparent_drone(false)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _use_attachment() -> void:
	print(percent," ",min_percent_to_use)
	if percent < min_percent_to_use:
		return
	#if master_vehicle:
	#	master_vehicle.boost(10)
	_attachment_function()
	time_passed = 0.0
	percent = 0.0
