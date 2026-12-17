extends Mission

var boss_killed: bool = false
var boss: Drone_Rigid = null


static var OBJECTIVE: String = "Obj"
static var OBJECTIVE1: String = "Obj1"
static var OBJECTIVE2: String = "Obj2"
static var OBJECTIVE3: String = "Obj3"

func _set_objectives() -> void:
	var enemies = get_tree().get_nodes_in_group("Enemy")
	for e in enemies:
		if is_instance_of(e, Drone_Rigid):
			for c in e.get_children():
				if c is Drone_AI and c.is_boss:
					boss = e
					e.gets_disabled.connect(boss_dies)
	
	
	for i in 20:
		await get_tree().physics_frame
	
	
	
	if exfil_zone:
		exfil_zone.visible = false
	
	_update_current_objectives()
	
	
	await get_tree().create_timer(3.0).timeout
	display_dialog_by_index(0)
	display_dialog_by_index(1)
	display_dialog_by_index(2)
	get_tree().root.find_child("HUD_Boss_Info", true, false)


func _set_objectives_text() -> void:
	
	OBJECTIVE = LocalizationManager.get_text("REGULAR_EXPRESIONS.PLURAL_NORMAL",{"value":LocalizationManager.get_text("COMMON_TERMS.OBJECTIVE")})
	OBJECTIVE1 = LocalizationManager.get_text("GENERIC_OBJECTIVES.KILL",{"object": "["+boss.vehicle_pilot_name+"]"})
	OBJECTIVE2 = LocalizationManager.get_text("GENERIC_OBJECTIVES.GO_TO",{"object": LocalizationManager.get_text("COMMON_TERMS.EXFIL")})
	OBJECTIVE3 = LocalizationManager.get_text("ADVICES.BLUE_ZONE")


func _update_current_objectives() -> void:
	
	if not boss_killed:
	
		objectives_text = ^"[font_size=22]{obj}:[/font_size]
		> {obj1}"
		
		objectives_text = objectives_text.format({"obj": OBJECTIVE,"obj1": OBJECTIVE1,"ctk": boss.vehicle_pilot_name})
	
	else:
		
		if not exfil_zone.visible:
			exfil_zone.visible = true
		
		
			display_dialog_by_index(3)
			display_dialog_by_index(4)
			display_dialog_by_index(5)
		
	
		objectives_text = ^"[font_size=22]{obj}:[/font_size]
		>>> {obj1} ({obj2})"
		objectives_text = objectives_text.format({"obj":OBJECTIVE,"obj1":OBJECTIVE2,"obj2":OBJECTIVE3})
	#_check_success_conditions()
		
	
	_send_objectives_update()


func _object_enters_exfil_zone(object: Node3D) -> void:
	if player.tank_rigid == (object as Tank_Rigid):
		player_is_in_exfil_zone = true
		_check_success_conditions()

func boss_dies() -> void:
	boss_killed = true
	_update_current_objectives()

func _check_success_conditions() -> void:
	
	if boss_killed:
		display_dialog_by_index(6)

		_mission_succeeded()



func _additional_rewards_to_player() -> void:
	var reward: Tank_Data = Save_File_Manager.INSTANCE.get_random_tank_reward()
	var add_text: String = ""
	
	if reward == null:
		add_text = "1000 " + LocalizationManager.get_text("COMMON_TERMS.POINTS") 
	if Save_File_Manager.INSTANCE.check_has_tank(reward):
		add_text = " ("+LocalizationManager.get_text("COMMON_TERMS.ALREADY_OWNED") +") -> "+ LocalizationManager.get_text("COMMON_TERMS.CONVERTED_TO")  +" 1000 " + LocalizationManager.get_text("COMMON_TERMS.POINTS") 
	if reward != null:
		Save_File_Manager.INSTANCE.unlock_tank(reward)
	
	mission_results = {
		"SCORE" : player.tank_rigid.score,
		"TANKS_UNLOCKED" : reward.tank_Name + add_text
	}

func _create_results_dictionary() -> void:
	Save_File_Manager.INSTANCE.LAST_MISSION_RESULTS = mission_results
