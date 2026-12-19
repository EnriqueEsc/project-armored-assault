extends Node
class_name Mission

@export var player_spawn: Node3D = null
@export var exfil_zone: Area3D = null

var player: Tank_player_controller = null
var objectives_text: String = ""

var briefing_text: String = "Sample_text"

var player_is_in_exfil_zone = false

var effects_manager: Effects_Manager = Effects_Manager.new()

var occlusion_manager: OcclusionManager = OcclusionManager.new()

var dialog_manager: Dialog_Manager = null

signal mission_finished(result: bool)
signal update_objectives(objectives: String)

var fade_time: float = 3.0
var time_since_fade: float = 0.0

var fading_factor: float = 0.0

var black_screen: ColorRect = null
var mission_info_text: Typing_Text = null
var player_dialog: HUD_Dialog = null

var mission_results: Dictionary = {}

var mission_data: Mission_Data = null


var active_entities: Array = []
var entities_are_active: bool = false

static var INSTANCE: Mission = null

var dial: Dictionary = {}

var mission_file_name: String = ""

var dialogs: Array[Dictionary] = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	singleton()
	


func singleton() -> void:
	if(Mission.INSTANCE != null):
		queue_free()
		return
	Mission.INSTANCE = self
	
	
	
	set_process(false)
	
	add_child(effects_manager)
	
	add_child(occlusion_manager)
	
	await get_tree().physics_frame
	
	
	_spawn_player()
	
	activate_active_entities(false)
	#_get_active_entities()
	
	_link_player()
	
	_set_objectives()
	_set_objectives_text()
	load_all_dialogs()
	
	SettingsManager.apply_SSR()
	
	Save_File_Manager.INSTANCE.LAST_MISSION_RESULTS = mission_results

func _mission_failed() -> void:
	mission_finished.emit(false)

func _mission_succeeded() -> void:
	black_screen.visible = true
	time_since_fade = 0.0
	fading_factor = - fading_factor
	mission_info_text.set_text_to_type("...."+LocalizationManager.get_text("COMMON_TERMS.THE_END").to_pascal_case()+"....")
	set_process(true)
	mission_finished.emit(true)
	_add_score_to_player()
	_additional_rewards_to_player()
	_create_results_dictionary()

func _update_current_objectives() -> void:
	pass

func _send_objectives_update() -> void:
	update_objectives.emit(objectives_text)

func _set_objectives() -> void:
	pass

func _set_objectives_text() -> void:
	pass

func _process(delta: float) -> void:
	time_since_fade += delta
	black_screen.color.a -= fading_factor * delta
	mission_info_text.modulate.a -= fading_factor * delta
	#print("AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA")
	if time_since_fade > fade_time:
		if fading_factor > 0.0:
			black_screen.visible = false
			player.set_process(true)
			player.transition_to_game = false
			activate_active_entities(true)
		player_dialog.start_mission()
		set_process(false)

func _link_player() -> void:
	#player = get_tree().get_first_node_in_group("Player").get_parent() as Tank_player_controller
	
	if not player:
		return
	
	player.tank_rigid.call_deferred("add_to_group","Player")
	
	player.mission_end_signal.connect(mission_transcition)
	
	if player_spawn:
		player.call_deferred("set_global_position", player_spawn.global_position)
		player.call_deferred("set_global_rotation", player_spawn.global_rotation)
	else:
		player.call_deferred("set_global_position", Vector3(0,10,0))
		
		player.call_deferred("set_global_rotation", Vector3(0,0,0))
	
	if exfil_zone:
		exfil_zone.body_entered.connect(_object_enters_exfil_zone)
		exfil_zone.body_exited.connect(_object_exits_exfil_zone)
	
	update_objectives.connect(player.update_Objectives)
	mission_finished.connect(player.finish_mission)
	
	dialog_manager = Dialog_Manager.INSTANCE
	dialog_manager.player = player
	
	black_screen = player.HUD_Black_screen
	mission_info_text = player.HUD_Mission_info
	player_dialog = player.HUD_dialog
	fading_factor = black_screen.color.a / fade_time
	
	player.set_process(false)
	activate_active_entities(false)
	player.transition_to_game = true
	
	mission_data = Save_File_Manager.INSTANCE.current_mission
	
	if mission_data:
		mission_file_name = mission_data.mission_file_path_name
	
	#set_process(true)
	if mission_data and mission_info_text:
		_show_mission_info()
		mission_info_text.finished_typing.connect(set_process.bind(true))
		return
	
	
	player.set_process(true)
	activate_active_entities(true)
	player.transition_to_game = false
	black_screen.visible = false
	

func _show_mission_info() -> void:
	mission_info_text.set_text_to_type(LocalizationManager.get_text("COMMON_TERMS.MISSION_INTEL")+":

"+ LocalizationManager.get_text("COMMON_TERMS.OPERATION") +": "+ LocalizationManager.get_text("MISSIONS."+mission_file_name+"."+ mission_data.operation_name)+"
"+ LocalizationManager.get_text("COMMON_TERMS.DATE") +": "+ LocalizationManager.get_text("MISSIONS."+mission_file_name+"."+ mission_data.operation_date)+"
			  ")

func _check_success_conditions() -> void:
	pass

func _spawn_player() -> void:
	var tank_load = load("res://Prefabs/Player/player_controller.tscn")
	
	player = tank_load.instantiate() as Tank_player_controller
	
	get_tree().current_scene.add_child(player)

func _object_enters_exfil_zone(object: Node3D) -> void:
	if player.tank_rigid == (object as Tank_Rigid):
		player_is_in_exfil_zone = true

func _object_exits_exfil_zone(object: Node3D) -> void:
	if player.tank_rigid == (object as Tank_Rigid):
		player_is_in_exfil_zone = false

func _add_score_to_player() -> void:
	Save_File_Manager.INSTANCE.score_record(player.tank_rigid.score)

func _additional_rewards_to_player() -> void:
	pass

func _create_results_dictionary() -> void:
	Save_File_Manager.INSTANCE.LAST_MISSION_RESULTS = mission_results


'''
func _get_active_entities() -> void:
	active_entities = []
	#create_strike_hazard()
	#print("SEXOOO cosocoso")
	
	var entities = get_tree().get_nodes_in_group("Enemy")
	entities.append_array(get_tree().get_nodes_in_group("Player"))
	var emplacements: Array[Emplacement] = []
	var tanks: Array[Tank_Rigid] = []
	var counter: int = 1
	for e in entities:
		if is_instance_of(e, Emplacement):
			for c in e.get_children():
				if is_instance_of(c,TurretAI):
					active_entities.append(c)
		if is_instance_of(e, Vehicle_Rigid):
			for c in e.get_children():
				if is_instance_of(c,Basic_AI):
					active_entities.append(c)
	activate_active_entities(false)
'''

func add_entity(entity: Node) -> void:
	#print("SIUUUUUUUUUU ",entities_are_active)
	if (not entity is TurretAI) and (not entity is Basic_AI):
		return
	if active_entities.has(entity):
		return
	active_entities.append(entity)
	entity.set_process(entities_are_active)

func remove_entity(entity: Node) -> void:
	if (not entity is TurretAI) and (not entity is Basic_AI):
		return
	if not active_entities.has(entity):
		return
	active_entities.erase(entity)
	

func activate_active_entities(active: bool) -> void:
	#print("SEXOOOOO ",active_entities)
	entities_are_active = active
	for i in active_entities:
		if is_instance_valid(i):
			i.set_process(entities_are_active)


func display_dialog(path: String) -> void:
	dial = LocalizationManager.get_dict(path)
	#print("SEXO",dial)
	if not dial.has_all(["CHARACTER","DIALOG","SPRITE"]):
		return
	dialog_manager.add_text_to_buffer(dial["CHARACTER"],dial["DIALOG"],dial["SPRITE"])


func display_dialog_by_index(index: int) -> void:
	if index < 0 or index >= dialogs.size():
		return
	dial = dialogs[index]
	if not dial.has_all(["CHARACTER","DIALOG","SPRITE"]):
		return
	dialog_manager.add_text_to_buffer(dial["CHARACTER"],dial["DIALOG"],dial["SPRITE"])

func load_all_dialogs() -> void:
	var path: String = "MISSIONS."+mission_file_name
	dialogs = []
	#print("SEXOOOO ",path)
	var keys: PackedStringArray = LocalizationManager.get_dialog_keys(path)
	for key in keys:
		dialogs.append(LocalizationManager.get_dict(path +"." + key))
	#print("SEXOOOO ",path," ",keys," ",dialogs," ",LocalizationManager.get_dialog_keys(path))

func mission_transcition(value: bool = false) -> void:
	if not value:
		return
	if not mission_data:
		get_tree().change_scene_to_file("res://Scenes/after_mission.tscn")
		return
	
	var index: int = mission_data.current_section
	match mission_data.after_sections[index]:
		mission_data.AfterSection.NONE:
			index += 1
			mission_data.current_section = index
			Save_File_Manager.INSTANCE.current_mission = mission_data
			return
		mission_data.AfterSection.MAIN_MENU:
			index += 1
			mission_data.current_section = index
			Save_File_Manager.INSTANCE.current_mission = mission_data
			get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")
			return
		mission_data.AfterSection.DEBRIEFING:
			index += 1
			mission_data.current_section = index
			Save_File_Manager.INSTANCE.current_mission = mission_data
			get_tree().change_scene_to_file("res://Scenes/after_mission.tscn")
			return
		mission_data.AfterSection.CUTSCENE:
			index += 1
			mission_data.current_section = index
			Save_File_Manager.INSTANCE.current_mission = mission_data
			#get_tree().change_scene_to_file("res://Scenes/after_mission.tscn")
			return
