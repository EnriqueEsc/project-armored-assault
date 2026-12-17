extends Mission


var min_emplacement_kills: int = 0
var current_emplacement_kills: int = 0

var min_tank_kills: int = 0
var current_tank_kills: int = 0

var min_desmadre: int = 0
var current_desmadre: int = 0



var drone: Plane_AI = null

var drone_pref = preload("res://Prefabs/Enemy/enemy_plane.tscn")

var strike_hazard_counter: float = 0.0

static var OBJECTIVE: String = "Obj"
static var OBJECTIVE1: String = "Obj1"
static var OBJECTIVE2: String = "Obj2"
static var OBJECTIVE3: String = "Obj3"
static var OBJECTIVE4: String = "Obj4"
static var OBJECTIVE5: String = "Obj5"

func _set_objectives_text() -> void:
	
	OBJECTIVE = LocalizationManager.get_text("REGULAR_EXPRESIONS.PLURAL_NORMAL",{"value":LocalizationManager.get_text("COMMON_TERMS.OBJECTIVE")})
	OBJECTIVE1 = LocalizationManager.get_text("GENERIC_OBJECTIVES.DESTROY",{"object": LocalizationManager.get_text("REGULAR_EXPRESIONS.PLURAL_NORMAL",{"value": LocalizationManager.get_text("VEHICLES.VEHICLE")}).to_lower()})
	OBJECTIVE2 = LocalizationManager.get_text("GENERIC_OBJECTIVES.DESTROY",{"object": LocalizationManager.get_text("REGULAR_EXPRESIONS.PLURAL_NORMAL",{"value": LocalizationManager.get_text("EMPLACEMENTS.EMPLACEMENT")}).to_lower()})
	OBJECTIVE3 = LocalizationManager.get_text("GENERIC_OBJECTIVES.SPREAD",{"object": LocalizationManager.get_text("COMMON_TERMS.CHAOS").to_lower()})
	OBJECTIVE4 = LocalizationManager.get_text("GENERIC_OBJECTIVES.GO_TO",{"object": LocalizationManager.get_text("COMMON_TERMS.EXFIL")})
	OBJECTIVE5 = LocalizationManager.get_text("ADVICES.BLUE_ZONE")
	
func _set_objectives() -> void:
	
	#create_strike_hazard()
		
	var enemies = get_tree().get_nodes_in_group("Enemy")
	var emplacements: Array[Emplacement] = []
	var tanks: Array[Tank_Rigid] = []
	var counter: int = 1
	for e in enemies:
		if is_instance_of(e, Emplacement):
			emplacements.append(e)
			e.gets_disabled.connect(emplacements_kill_count)
		if is_instance_of(e, Tank_Rigid):
			#print("SEXOOOO ",e)
			e.gets_disabled.connect(tanks_kill_count)
			tanks.append(e)
			e.vehicle_pilot_name = LocalizationManager.get_text(e.vehicle_pilot_name,{"info": " #"+str(counter)})
			counter += 1
	
	min_tank_kills = tanks.size() - 1
	min_emplacement_kills = emplacements.size()
	
	for i in 20:
		await get_tree().physics_frame
	
	
	
	var buildings = get_tree().get_nodes_in_group("Terrain")
	
	var blocks: Array[Building_Block_V2] = []
	for b in buildings:
		if b is Building_Block_V2:
			blocks.append(b)
	min_desmadre = blocks.size()/8
	
	for b in blocks:
		b.got_destroyed.connect(desmadre_count)
	
	if exfil_zone:
		exfil_zone.visible = false
	
	_update_current_objectives()
	
	
	await get_tree().create_timer(3.0).timeout
	
	#display_dialog("MISSIONS."+mission_file_name+".D001")
	#display_dialog("MISSIONS."+mission_file_name+".D002")
	#display_dialog("MISSIONS."+mission_file_name+".D003")
	display_dialog_by_index(0)
	display_dialog_by_index(1)
	display_dialog_by_index(2)


func _update_current_objectives() -> void:
	
	if not (current_tank_kills >= min_tank_kills and current_emplacement_kills >= min_emplacement_kills and current_desmadre >= min_desmadre):
	
		objectives_text = ^"[font_size=22]{obj}:[/font_size]
		> {obj1} [{ctk}/{mtk}]
		> {obj2} [{cek}/{mek}]
		> {obj3} [{cd}/{md}]"
		
		objectives_text = objectives_text.format({
		"obj":OBJECTIVE,
		"obj1":OBJECTIVE1,
		"ctk": current_tank_kills, "mtk": min_tank_kills, 
		"obj2":OBJECTIVE2,
		"cek": current_emplacement_kills, "mek": min_emplacement_kills, 
		"obj3":OBJECTIVE3,
		"cd": current_desmadre, "md": min_desmadre})
	
	elif is_instance_valid(exfil_zone):
		
		if not exfil_zone.visible:
			exfil_zone.visible = true
		
			
			#display_dialog("MISSIONS."+mission_file_name+".D011")
			#display_dialog("MISSIONS."+mission_file_name+".D012")
			#display_dialog("MISSIONS."+mission_file_name+".D013")
			display_dialog_by_index(10)
			display_dialog_by_index(11)
			display_dialog_by_index(12)
		
		
		objectives_text = ^"[font_size=22]{obj}:[/font_size]
		>>> {obj1} ({obj2})"
		objectives_text = objectives_text.format({"obj":OBJECTIVE,"obj1":OBJECTIVE4,"obj2":OBJECTIVE5})
	
	_check_success_conditions()
	
	_send_objectives_update()


func emplacements_kill_count() -> void:
	if current_emplacement_kills > min_emplacement_kills:
		return
	current_emplacement_kills += 1
	
	if current_emplacement_kills == min_emplacement_kills:
		#display_dialog("MISSIONS."+mission_file_name+".D004")
		#display_dialog("MISSIONS."+mission_file_name+".D005")
		display_dialog_by_index(3)
		display_dialog_by_index(4)
	
	#print("Kills: ",current_tank_kills)
	
	_update_current_objectives()


func tanks_kill_count() -> void:
	if current_tank_kills > min_tank_kills:
		return
	current_tank_kills += 1
	
	if current_tank_kills == min_tank_kills:
		#display_dialog("MISSIONS."+mission_file_name+".D006")
		#display_dialog("MISSIONS."+mission_file_name+".D007")
		display_dialog_by_index(5)
		display_dialog_by_index(6)
	
	#print("Kills: ",current_tank_kills)
	
	_update_current_objectives()

func desmadre_count(block: Building_Block_V2, type: Building_Block_V2.Block_Types) -> void:
	if current_desmadre > min_desmadre:
		return
	current_desmadre += 1
	if current_desmadre == min_desmadre:
		#display_dialog("MISSIONS."+mission_file_name+".D008")
		#display_dialog("MISSIONS."+mission_file_name+".D009")
		display_dialog_by_index(7)
		display_dialog_by_index(8)
	_update_current_objectives()


func _object_enters_exfil_zone(object: Node3D) -> void:
	if player.tank_rigid == (object as Tank_Rigid):
		player_is_in_exfil_zone = true
		_check_success_conditions()

func _check_success_conditions() -> void:
	
	if current_tank_kills >= min_tank_kills and current_emplacement_kills >= min_emplacement_kills and current_desmadre >= min_desmadre and player_is_in_exfil_zone:
		#display_dialog("MISSIONS."+mission_file_name+".D010")
		display_dialog_by_index(9)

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
		"TANK_KILLS": current_tank_kills,
		"SCORE" : player.tank_rigid.score,
		"TANKS_UNLOCKED" : reward.tank_Name + add_text
	}

func _create_results_dictionary() -> void:
	Save_File_Manager.INSTANCE.LAST_MISSION_RESULTS = mission_results

	'''
func _physics_process(delta: float) -> void:
	strike_hazard_counter += delta
	if strike_hazard_counter >= 5.0:
		strike_hazard_counter = 0.0
		summon_strike_hazard()
	'''

func summon_strike_hazard() -> void:
	drone.plan_attack_route(Vector3(randf_range(-30.0,30.0),0.0,randf_range(-30.0,30.0)))

func create_strike_hazard() -> void:
	drone_pref = drone_pref.instantiate()
	for c in drone_pref.get_children():
		if c is Plane_AI:
			drone = c
			drone.current_team = drone.Team.ENEMY
			get_tree().current_scene.call_deferred("add_child",drone_pref)
			drone_pref.set_process(false)
			drone.set_process(false)
	if not drone:
		drone = Plane_AI.new()
		drone.current_team = drone.Team.ENEMY
		get_tree().current_scene.call_deferred("add_child",drone_pref)
		drone_pref.call_deferred("add_child",drone)
