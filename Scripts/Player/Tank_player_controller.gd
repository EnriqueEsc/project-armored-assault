extends Node
class_name Tank_player_controller

signal aim_to(point: Vector3)

@onready var tank_rigid: Tank_Rigid = null
@onready var tank_camera: Tank_camera = $Camera3D

@onready var HUD_Lock_on: Sprite2D = $HUD/HUD_Player/Icon/Lock_on
var HUD_aim: Array[Sprite2D] = []
var HUD_aim_3D: Array[Sprite3D] = []
var HUD_Shoot_Ready: Array[TextureProgressBar] = []
var HUD_Shoot_Ready_3D: Array[Sprite3D] = []
var HUD_height_line: Array[Line2D] = []


@onready var HUD_AP: RichTextLabel = $HUD/HUD_Player/HUD_AP
@onready var HUD_Score: RichTextLabel = $HUD/HUD_Player/HUD_Score
@onready var HUD_Velocimeter: RichTextLabel = $HUD/HUD_Player/HUD_Velocimeter
@onready var HUD_Objectives: RichTextLabel = $HUD/HUD_Player/HUD_Objectives
@onready var HUD_Consumables: RichTextLabel = $HUD/HUD_Player/HUD_Consumables

@onready var HUD_AP_Bar: ProgressBar = $HUD/HUD_Player/HUD_AP_Bar

@onready var HUD_Boss_info: HUD_Boss_Info = $HUD/HUD_Player/HUD_Boss_Info

@onready var HUD_Death_Screen: Control = $HUD/Death_Screen
@onready var HUD_Victory_Screen: Control = $HUD/Victory


@onready var HUD_Map: Map_Visualization = $HUD/HUD_Player/Map

@onready var HUD_Aim_box: HUD_Aim_Box = null

@onready var pause_menu: Pause_menu = $Pause_menu

@export var color: Color = Color.GREEN

@export var max_armor_points: int = 120


@onready var HUD_dialog: HUD_Dialog = $HUD/HUD_Player/HUD_Dialog

@onready var HUD_Black_screen: ColorRect = $HUD/HUD_Player/Black_screen/HUD_Black_Screen
@onready var HUD_Mission_info: Typing_Text = $HUD/HUD_Player/Black_screen/HUD_Black_Screen/Mission_info

@onready var HUD_minimap: HUD_Minimap = $HUD/HUD_Player/HUD_Minimap

var mission_finished = false
var is_destroyed = false

var aim_point_scale_ref: float = 7.5
var aim_point_original_scale: Vector2 = Vector2.ONE

var aim_guideline: bool = false
var aim_3d: bool = false
var third_person: bool = false

@export var hit_marker_time: float = 2.0

var targeted_enemies: Array[Vehicle_Rigid] = []

var lock_on: bool = false
var enemy_locked: NodeInGameData = null

var bellow_75: bool = true
var bellow_50: bool = true
var bellow_25: bool = true
var bellow_15: bool = true
var bellow_5: bool = true

var ready_to_shoot: bool = true

var transition_to_game: bool = false

enum Move_Types {AXIAL,DIRECTIONAL,TO_POINTER,SKATING}
var move_type: Move_Types = Move_Types.AXIAL

var controller_move: bool = false
var controller_aim: bool = false
var aim_dir_input: Vector2 = Vector2(3.0,0.0)
var aim_dir_3d: Vector3 = Vector3.ZERO

var mouse_visible: bool = false

const PROGRESS_RADIAL = preload("res://Shaders/progress_bar_radial_3d.gdshader")

var map_icon: Sprite3D = null


signal main_weapon_shoot
signal secondary_weapon_shoot

signal main_shoot_signal_auto
signal main_shoot_signal_semi

signal secondary_shoot_signal_auto
signal secondary_shoot_signal_semi

var pointer_pos: Vector3 = Vector3.ZERO

var aim_assist_type: Settings_Manager.Aim_Assist_Type = Settings_Manager.Aim_Assist_Type.NONE

static var MAIN_SYSTEMS_LOC: String = "CHARACTERS.MAIN_SYS"
static var RHINO_LOC: String = "CHARACTERS.RHINO"
static var AP: String = "AP"
static var CONSUMABLES: String = "Cons"
static var SCORE: String = "Scr"
static var SKATING: String = "Skt"
static var DEPLOYED: String = "Dpd"

signal mission_end_signal(value: bool)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var tank_load
	var tank_data
	if Settings_Manager.INSTANCE.current_tank_used_in_game:
		tank_data = Settings_Manager.INSTANCE.current_tank_used_in_game
		
	elif ResourceLoader.exists("res://Data/Tanks/tank.tres"):
		tank_data = load("res://Data/Tanks/tank.tres") as Tank_Data
	elif ResourceLoader.exists("res://Data/Tanks/tank.remap"):
		tank_data = load("res://Data/Tanks/tank.remap") as Tank_Data
		
	if ResourceLoader.exists("res://Prefabs/Player/"+tank_data.filename+".tscn"):
		tank_load = load("res://Prefabs/Player/"+tank_data.filename+".tscn")
		
	else:
		tank_load = load("res://Prefabs/Player/tank.tscn")
		
		
		
			#tank_data = load("res://Data/Tanks/tank.tres") as Tank_Data
	
	tank_rigid = tank_load.instantiate() as Tank_Rigid
	
	if tank_rigid:
		for c in tank_rigid.get_children():
			if c is Sprite3D:
				c.layers = 2
				for ch in c.get_children():
					if ch is MeshInstance3D:
						ch.layers = 2
	
	add_child(tank_rigid)
	
	#tank_rigid.global_rotation = Vector3.ZERO
	print(" POSITION TANK ",rad_to_deg(tank_rigid.global_rotation.y))
	
	tank_rigid.tank_Data = tank_data
	tank_rigid.tank_Data._apply_values(tank_rigid)
	
	tank_rigid.add_to_group("Player")
	self.add_to_group("Player")
	
	
	tank_rigid.hp_changed.connect(update_AP)
	tank_rigid.score_changed.connect(update_Score)
	tank_rigid.velocimeter.connect(update_Velocimeter)
	tank_rigid.ap_percent.connect(update_AP_Bar)
	
	$HUD/Death_Screen/HUD_Score2.text = "[color=red][font_size=38]"+LocalizationManager.get_text("COMMON_TERMS.DEAD").to_upper()+"[/font_size]

"+LocalizationManager.get_text("ADVICES.TO_RESPAWN",{"value":"[LeftClick]\n"})+"[/color]"
	
	
	$HUD/Victory/HUD_Score2.text = "[color=green][font_size=38]"+LocalizationManager.get_text("COMMON_TERMS.VICTORY").to_upper()+"[/font_size]

"+LocalizationManager.get_text("ADVICES.BACK_TO_MM",{"value":"[LeftClick]\n"})+"[/color]"
	
	
	
	HUD_Death_Screen.visible = false
	HUD_Victory_Screen.visible = false
	HUD_Map.visible = false
	HUD_Boss_info.show_boss_info()
	
	HUD_minimap.set_player(tank_rigid.ingame_data)
	
	HUD_Lock_on.visible = lock_on
	
	#tank_rigid.shoot_recharge.connect(shoot_ready)
	
	tank_rigid.shakes.connect(tank_camera.start_shake)
	
	#tank_rigid.max_armor_points = max_armor_points
	#tank_rigid.armor_points = max_armor_points
	
	tank_rigid.current_team = Basic_AI.Team.ALLY
	
	update_HUD()
	
	var sub_viewports_scale: int = 1
	

	tank_camera.player = tank_rigid
	
	
	#await get_tree().physics_frame
	#Node.print_orphan_nodes()
	#change_HUD_color(color)
	
	tank_rigid.embraces_damage.connect(dialog_hit)
	tank_rigid.shoot_signal.connect(dialog_fire)
	tank_rigid.gets_crushed.connect(dialog_building_collapsing)
	
	
	
	
	await get_tree().physics_frame
	
	aim_guideline = Settings_Manager.INSTANCE.aim_guideline
	aim_3d = Settings_Manager.INSTANCE.aim_3d
	third_person = Settings_Manager.INSTANCE.third_person
	
	move_type = Settings_Manager.INSTANCE.move_type
	
	controller_aim = Settings_Manager.INSTANCE.controller_aim
	
	mouse_visible = Settings_Manager.INSTANCE.mouse_visible
	
	aim_assist_type = Settings_Manager.INSTANCE.aim_assist_type
	
	HUD_Aim_box = HUD_Aim_Box.new()
	$HUD/HUD_Player.call_deferred("add_child", HUD_Aim_box)
	$HUD/HUD_Player.call_deferred("move_child",HUD_Aim_box,0)
	HUD_Aim_box.draw_aim_box_basic(aim_assist_type,100.0,color)
	HUD_Aim_box.hit_marker_time = hit_marker_time
	if Tank_camera.INSTANCE:
		Tank_camera.INSTANCE.hud_aim_box = HUD_Aim_box
	
	#tank_rigid.tank_mode_changed.connect(update_tank_mode)
	if HUD_Aim_box:
		tank_rigid.tank_mode_changed.connect(HUD_Aim_box.update_tank_mode)
	
	if not mouse_visible:
		Input.mouse_mode = Input.MOUSE_MODE_CONFINED_HIDDEN
	
	for t in tank_rigid.vehicle_turrets:
		
		aim_to.connect(t.rotate_turret_to_point_3d)
		
		
		for i in 15:
			await get_tree().process_frame
		var index = HUD_Aim_box.create_indicator(t.turret_priority,t.fire_mode)
		t.shoot_recharge.connect(HUD_Aim_box.set_indicator_fill.bind(t.turret_priority,index,t.fire_mode))
		
		
		
		if t.turret_priority == Vehicle_turret.Turret_Priority.Secondary:
			continue
		
		var new_aim = Sprite2D.new()
		new_aim.texture = load("res://Sprites/Test/MousePointer.png")
		var new_ready = TextureProgressBar.new()
		new_ready.texture_progress = load("res://Sprites/Test/ShootingPoint.png")
		var new_line = Line2D.new()
		new_line.width = 3
		new_line.points = [Vector2(0,0),Vector2(0,0)]
		
		$HUD/HUD_Player.add_child(new_aim)
		$HUD/HUD_Player.move_child(new_aim,0)
		$HUD/HUD_Player.add_child(new_line)
		$HUD/HUD_Player.move_child(new_line,0)
		new_aim.add_child(new_ready)
		new_aim.scale = Vector2(0.15,0.15)
		new_ready.fill_mode = TextureProgressBar.FILL_CLOCKWISE
		new_ready.scale = Vector2(1.3,1.3)
		new_ready.position = Vector2(-166.667,-166.667)
		
		
		HUD_aim.append(new_aim)
		#new_aim.visible = false
		HUD_Shoot_Ready.append(new_ready)
		HUD_height_line.append(new_line)
		
		
		
		var new_aim_3d = Sprite3D.new()
		new_aim_3d.texture = load("res://Sprites/Test/MousePointer.png")
		new_aim_3d.scale = Vector3(0.4,0.4,0.4)
		new_aim_3d.no_depth_test = true
		
		var new_ready_3d = Sprite3D.new()
		new_ready_3d.texture = load("res://Sprites/Test/ShootingPoint.png")
		new_ready_3d.scale = Vector3(1.2,1.2,1.2)
		new_ready_3d.no_depth_test = true
		
		#new_aim_3d.set_layer_mask_value(1, false)
		#new_aim_3d.set_layer_mask_value(11, true)
		new_aim_3d.render_priority = 100
		new_ready_3d.render_priority = 99
		new_aim_3d.layers = 2
		
		get_tree().current_scene.add_child(new_aim_3d)
		new_aim_3d.add_child(new_ready_3d)
		HUD_aim_3D.append(new_aim_3d)
		var mat = ShaderMaterial.new()
		mat.shader = PROGRESS_RADIAL
		mat.render_priority = 99
		mat.set_shader_parameter("texture_albedo", new_ready_3d.texture)
		new_ready_3d.material_override = mat
		new_ready_3d.layers = 2
		new_ready_3d.rotation.x = deg_to_rad(180)
		HUD_Shoot_Ready_3D.append(new_ready_3d)
		
		if aim_3d:
			new_aim.visible = false
			t.target.connect(target_enemy.bind(new_aim_3d))
			new_ready.visible = false
		else:
			new_aim_3d.visible = false
			t.target.connect(target_enemy_2d.bind(new_aim))
		
		t.shoot_recharge.connect(shoot_ready.bind(HUD_aim_3D.size()-1))
		
	
	for t in tank_rigid.vehicle_turrets:
		if not t.turret_barrel.is_empty():
			match t.turret_barrel[0].fire_mode:
				Turret_Weapon.Fire_Mode.AUTO:
					match t.turret_priority:
						Vehicle_turret.Turret_Priority.Main:
							main_shoot_signal_auto.connect(t.shoot)
						Vehicle_turret.Turret_Priority.Secondary:
							secondary_shoot_signal_auto.connect(t.shoot)
						_:
							secondary_shoot_signal_auto.connect(t.shoot)
				_:
					match t.turret_priority:
						Vehicle_turret.Turret_Priority.Main:
							main_shoot_signal_semi.connect(t.shoot)
						Vehicle_turret.Turret_Priority.Secondary:
							secondary_shoot_signal_semi.connect(t.shoot)
						_:
							secondary_shoot_signal_semi.connect(t.shoot)
	
	
	MAIN_SYSTEMS_LOC = LocalizationManager.get_text("CHARACTERS.MAIN_SYS")
	RHINO_LOC = LocalizationManager.get_text("CHARACTERS.RHINO")
	AP = LocalizationManager.get_text("COMMON_TERMS.AP")
	CONSUMABLES = LocalizationManager.get_text("COMMON_TERMS.REPAIR_KITS")
	SCORE = LocalizationManager.get_text("COMMON_TERMS.SCORE")
	SKATING = LocalizationManager.get_text("VEHICLE_MODES.SKATING")
	DEPLOYED = LocalizationManager.get_text("VEHICLE_MODES.DEPLOYED")
	
	if not HUD_aim.is_empty():
		aim_point_original_scale = HUD_aim[0].scale
	
	pause_menu.game_state.connect(show_HUD)
	pause_menu.color_change.connect(change_HUD_color)
	pause_menu.set_color(color)
	
	if third_person:
		tank_camera.reparent(tank_rigid,true)
		tank_camera.position = Vector3(0,0.328,-1)
		tank_camera.rotation_degrees = Vector3(0,180,0)

	tank_rigid.hits_enemy.connect(hits_enemy)
	
	var consumable = RepairKit.new(tank_rigid) as Consumable
	if consumable:
		tank_rigid.consumable = consumable
		consumable.consumed.connect(update_consumables_label)
		consumable.consumed.emit(consumable.remaining_uses)
	
	await get_tree().process_frame
	HUD_dialog.add_to_buffer(Dialog_data.new(MAIN_SYSTEMS_LOC,LocalizationManager.get_text("TANK_STATE_DIALOG.START.MAIN_SYS"),color,"main_systems"))
	
	for i in 10:
		await get_tree().physics_frame
	map_icon = tank_rigid.create_map_icon()
	map_icon.modulate = color
	
	var atch = Save_File_Manager.INSTANCE.current_attachment
	
	if atch:
		atch = atch.duplicate()
	
	if atch:
		tank_rigid.add_child(atch)
		tank_rigid.attachment = atch
		atch.position -= Vector3(0,0,0.5)
		if tank_rigid.attachment:
			tank_rigid.attachment.master_vehicle = tank_rigid
			tank_rigid.attachment.shakes.connect(tank_rigid.shakes.emit)
		
	tank_rigid.update_stencil_color(Color.GREEN)
	tank_rigid.tank_mode_changed.emit(tank_rigid.current_mode)

func color_HUD() -> void:
		#HUD_aim.modulate = color
		#HUD_mouse.modulate = color
		HUD_Score.modulate = color
		HUD_AP.modulate = color
		HUD_Velocimeter.modulate = color
		HUD_Objectives.modulate = color
		HUD_Consumables.modulate = color
		HUD_AP_Bar.modulate = color
		#HUD_Hitmarker.modulate = color
		HUD_Boss_info.color_boss_info(color)
		HUD_minimap.update_color(color)
		
		if HUD_Aim_box:
			HUD_Aim_box.change_color(color)
		
		
		for l in HUD_height_line:
			l.modulate = color
		
		for a in HUD_aim:
			a.modulate = color
		
		for a in HUD_aim_3D:
			a.modulate = color
		
		for s in HUD_Shoot_Ready_3D:
			s.material_override.set_shader_parameter("tint", color)

func shoot_ready(charge: float, is_reloading: bool, index: int) -> void:
	#print("SOOOT ",charge)
	#for s in HUD_Shoot_Ready:
	#	s.value = charge
	#if tank_rigid.vehicle_turrets[index].turret_priority != Vehicle_turret.Turret_Priority.Main:
	#	return
	
	if not HUD_Shoot_Ready.is_empty():
		HUD_Shoot_Ready[index].value = charge
	
	#for s in HUD_Shoot_Ready_3D:
		#print(charge)
	#	s.material_override.set_shader_parameter("progress", charge/100.0)
		#s.value = charge
	
	
	if not HUD_Shoot_Ready_3D.is_empty():
		HUD_Shoot_Ready_3D[index].material_override.set_shader_parameter("progress", charge/100.0)
	
	if charge > 99 and not ready_to_shoot:
		ready_to_shoot = true
		var crew_speak: int = randi_range(0,4)
		if crew_speak == 0:
			#var dialogs: Array[String] = ["Weapons loaded.","Ready to shoot"]
			HUD_dialog.add_to_buffer_ambient(Dialog_data.new(RHINO_LOC+" 3",LocalizationManager.get_text("CREW_AMBIENT_DIALOG.RELOAD.RHINO3"),color,"rhino3"))
		
		

func _physics_process(delta: float) -> void:
	if not third_person:
		tank_camera.move_cam(tank_rigid.position, delta)
	if third_person:
		var stick_input = Input.get_vector("Aim_Left", "Aim_Right", "Aim_Up", "Aim_Down")
		if stick_input.length_squared() > 0.04:
			stick_input = stick_input.normalized() * 5.0
		#Input.warp_mouse(get_viewport().get_mouse_position() + stick_input)
		
	#tank_rigid.allign_with_floor(delta)
	
	if transition_to_game:
		return
	
	if pause_menu.visible:
		return
	
	#print(tank_camera.get_mouse_3d_pos())
	
	
	
	
	if lock_on:
		#print(enemy_locked)
		if is_instance_valid(enemy_locked):
			pointer_pos = enemy_locked.parent_node.global_position
		#HUD_mouse.position = tank_camera.unproject_position(pointer_pos)
		if HUD_Aim_box:
			HUD_Aim_box.position = tank_camera.unproject_position(pointer_pos)
	else:
		if controller_aim:
		#pointer_pos = tank_camera.get_mouse_3d_pos()
		#HUD_mouse.position = get_viewport().get_mouse_position()
			#aim_dir_input = Input.get_vector("Aim_Left","Aim_Right","Aim_Up","Aim_Down").normalized() * 3 if Input.get_vector("Aim_Left","Aim_Right","Aim_Up","Aim_Down").length_squared() > 0.2 else aim_dir_input
			
			var aim_input: Vector2 = Input.get_vector("Aim_Left","Aim_Right","Aim_Up","Aim_Down")
			if aim_input.length_squared() > 0.2:
				aim_dir_input = aim_dir_input.normalized()
			aim_dir_3d = tank_rigid.global_position + Vector3(aim_dir_input.x,0.0,aim_dir_input.y)
			pointer_pos = aim_dir_3d
			#HUD_mouse.position = tank_camera.unproject_position(pointer_pos)
			if HUD_Aim_box:
				HUD_Aim_box.position = tank_camera.unproject_position(pointer_pos)
		else:
			var stick_input = Input.get_vector("Aim_Left", "Aim_Right", "Aim_Up", "Aim_Down")
			if stick_input.length_squared() > 0.04:
				stick_input = stick_input.normalized() * 5.0
				Input.warp_mouse(get_viewport().get_mouse_position() + stick_input)
			
			pointer_pos = tank_camera.get_mouse_3d_pos()
			#HUD_mouse.position = get_viewport().get_mouse_position()
			if HUD_Aim_box:
				HUD_Aim_box.position = get_viewport().get_mouse_position()
	#HUD_aim.scale = aim_new_scale
	
	#print(tank_rigid.get_aim_point_3d())
	var counter: int = 0
	for a in HUD_aim:
		
		var aim_point = tank_rigid.get_aim_point_3d(counter, tank_rigid.vehicle_turrets[counter].sight_pos.global_position.distance_to(pointer_pos))
		
		var height_ground_pos = aim_point
		height_ground_pos.y = tank_rigid.global_position.y
		
		#print(tank_camera.global_position.y - (aim_point.y))
		
		#print("HUD ",tank_rigid.vehicle_turrets[counter].sight_pos.global_position," ",tank_rigid.vehicle_turrets[counter].sight_pos.global_rotation_degrees)
		
		var aim_new_scale = (aim_point_scale_ref / (tank_camera.global_position.y - (aim_point.y))) * aim_point_original_scale
		HUD_aim[counter].scale = aim_new_scale
		
		HUD_aim[counter].position = tank_camera.unproject_position(tank_rigid.get_aim_point_3d(counter, tank_rigid.vehicle_turrets[counter].sight_pos.global_position.distance_to(pointer_pos)))
		
		if aim_guideline:
			HUD_height_line[counter].points = [tank_camera.unproject_position(tank_rigid.vehicle_turrets[counter].sight_pos.global_position),HUD_aim[counter].position,tank_camera.unproject_position(height_ground_pos)]
		else:
			HUD_height_line[counter].points = [tank_camera.unproject_position(height_ground_pos),HUD_aim[counter].position]
		
		
		var point = tank_rigid.get_aim_point_3d(counter, tank_rigid.vehicle_turrets[counter].sight_pos.global_position.distance_to(pointer_pos))
		var normal = tank_rigid.get_aim_point_3d_normal(counter)
		HUD_aim_3D[counter].position = point
		
		var up = Vector3.UP
		if abs(normal.dot(Vector3.UP)) > 0.99:
			up = Vector3.FORWARD
		HUD_aim_3D[counter].look_at(HUD_aim_3D[counter].position + normal, up, true)
		#HUD_aim_3D[counter].position = point + normal * 0.01
		
		
		
		counter += 1
	#HUD_aim.position = tank_rigid.get_aim_point(get_viewport().get_mouse_position())
	
	#HUD_height_line.points = [tank_camera.unproject_position(height_ground_pos),HUD_aim.position]
	

func add_text_to_buffer(name: String, dialog: String, char_image: String = "default"):
	var new_dialog = Dialog_data.new(name,dialog,color,char_image)
	HUD_dialog.add_to_buffer(new_dialog)

func add_text_to_buffer_max_prior(name: String, dialog: String, char_image: String = "default"):
	var new_dialog = Dialog_data.new(name,dialog,color,char_image)
	HUD_dialog.add_to_buffer_max_prior(new_dialog)

func add_text_to_buffer_low_prior(name: String, dialog: String, char_image: String = "default"):
	var new_dialog = Dialog_data.new(name,dialog,color,char_image)
	HUD_dialog.add_to_buffer_low_prior(new_dialog)



func add_text_to_buffer_ambient(name: String, dialog: String, char_image: String = "default"):
	var new_dialog = Dialog_data.new(name,dialog,color,char_image)
	HUD_dialog.add_to_buffer_ambient(new_dialog)


func display_text(name: String, dialog: String, char_image: String = "default"):
	var new_dialog = Dialog_data.new(name,dialog,color,char_image)
	HUD_dialog.display_dialog(new_dialog)

func add_dialog_to_buffer(dialog: Dialog_data):
	HUD_dialog.add_to_buffer(dialog)


func add_dialog_to_buffer_max_prior(dialog: Dialog_data):
	HUD_dialog.add_to_buffer_max_prior(dialog)
	
func add_dialog_to_buffer_low_prior(dialog: Dialog_data):
	HUD_dialog.add_to_buffer_low_prior(dialog)
	
func add_dialog_to_buffer_ambient(dialog: Dialog_data):
	HUD_dialog.add_to_buffer_ambient(dialog)

func display_dialog(dialog: Dialog_data):
	HUD_dialog.display_dialog(dialog)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	if pause_menu.visible:
		return
	
	if is_destroyed:
		if Input.is_action_just_pressed("Main_Shoot"):
			get_tree().reload_current_scene()
		return
	
	if mission_finished:
		if Input.is_action_just_pressed("Main_Shoot"):
			#get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")
			#get_tree().change_scene_to_file("res://Scenes/after_mission.tscn")
			mission_end_signal.emit(true)
		return
	
	if Input.is_action_just_pressed("Reload"):
		get_tree().reload_current_scene()
		return
	
	if Input.is_action_just_pressed("Use_Consumable"):
		tank_rigid.use_consumable()
		return
	
	var node = tank_camera.last_enemy_inside_box
	if is_instance_valid(node) and enemy_locked != node:
		enemy_locked = node
	elif not is_instance_valid(node) and enemy_locked != null:
		enemy_locked = null
	
	var input_dir := Input.get_vector("Left","Right","Forward","Backward")
	
	#print(get_viewport().get_mouse_position())
	
	
	if Input.is_action_just_pressed("Main_Shoot"):
		main_shoot_signal_semi.emit()
	
	if Input.is_action_pressed("Main_Shoot"):
		main_shoot_signal_auto.emit()
	
	
	if Input.is_action_just_pressed("Secondary_Shoot"):
		secondary_shoot_signal_semi.emit()
	
	if Input.is_action_pressed("Secondary_Shoot"):
		secondary_shoot_signal_auto.emit()
	
	
	
	
	if Input.is_action_just_pressed("Attachment"):
		var mouse_pos = tank_camera.get_mouse_3d_pos()
		var obj_node: Node3D = null
		if lock_on:
			mouse_pos = pointer_pos
		if enemy_locked:
			mouse_pos = enemy_locked.pre_position
			obj_node = enemy_locked.parent_node
		tank_rigid.use_attachment(mouse_pos,obj_node)
	
	
	match move_type:
		Move_Types.AXIAL:
			tank_rigid.move(input_dir, delta)
		Move_Types.DIRECTIONAL:
			controller_movement(input_dir,delta)
		Move_Types.TO_POINTER:
			movement_towards_point(input_dir,delta)
		Move_Types.SKATING:
			movement_skating(input_dir, delta)
	
	
	#tank_rigid.rotate_turret_to_point(get_viewport().get_mouse_position())
	
	#tank_rigid.rotate_turret_to_point_3d(tank_camera.get_mouse_3d_pos())
	if lock_on:
		var corr: float = 0.0
			
		match move_type:
			Move_Types.AXIAL:
				corr = (abs(tank_rigid.turning_velocity * 10.0)/tank_rigid.max_turn_velocity)
			_:
				corr = (tank_rigid.velocity.length()/(tank_rigid.current_speed + 1.5)) * 0.3
			
			#print(tank_rigid.velocity.length()," | ",tank_rigid.current_speed)
			#print(abs(tank_rigid.turning_velocity * 10.0)/tank_rigid.max_turn_velocity)
		var data = null
		if enemy_locked:
			aim_to.emit(enemy_locked.parent_node.global_position,enemy_locked,corr)
	else:
		if controller_aim:
			var data = null
			if enemy_locked:
				aim_to.emit(aim_dir_3d,enemy_locked,100.0)
		else:
			var corr: float = 0.0
			
			match move_type:
				Move_Types.AXIAL:
					corr = (abs(tank_rigid.turning_velocity * 10.0)/tank_rigid.max_turn_velocity)
				_:
					corr = (tank_rigid.velocity.length()/(tank_rigid.current_speed + 1.5)) * 0.3
			
			#print(tank_rigid.velocity.length()," | ",tank_rigid.current_speed)
			#print(abs(tank_rigid.turning_velocity * 10.0)/tank_rigid.max_turn_velocity)
			var data = enemy_locked if is_instance_valid(enemy_locked) else null 
			
			'''
			if enemy_locked:
				aim_to.emit(tank_camera.get_mouse_3d_pos(),enemy_locked,corr)
			else:
				aim_to.emit(tank_camera.get_mouse_3d_pos(),null,corr)
			'''
			#aim_to.emit(tank_camera.get_mouse_3d_pos(),enemy_locked,corr)
			aim_to.emit(tank_camera.get_mouse_3d_pos(),data,corr)
		#print("AIM ",aim_dir," ",aim_dir.length_squared())
	
	if Input.is_action_just_pressed("Map"):
		HUD_Map.visible = not HUD_Map.visible
	
	if Input.is_action_just_pressed("Boost"):
		tank_rigid.quick_boost()
	
	if Input.is_action_just_pressed("Special_Action"):
		if tank_rigid.special_action():
			change_move_type()
	
	if Input.is_action_just_pressed("LockOn"):
		lock_on = !lock_on
		if not lock_on:
			enemy_locked = null
			HUD_Lock_on.visible = lock_on
			return
		var lock = tank_camera.get_closest_enemy_to_mouse(tank_camera.get_mouse_3d_pos())
		if lock:
			enemy_locked = lock.ingame_data
			if enemy_locked.parent_node.gets_disabled.is_connected(untarget_enemy.bind(enemy_locked)):
				lock_on = false
				enemy_locked.parent_node.gets_disabled.disconnect(untarget_enemy.bind(enemy_locked))
				#enemy_locked = null
			enemy_locked.parent_node.gets_disabled.connect(untarget_enemy.bind(enemy_locked))
			lock_on = true
		else:
			lock_on = false
			enemy_locked = null
		HUD_Lock_on.visible = lock_on
	

func change_move_type() -> void:
	if Settings_Manager.INSTANCE.move_type == Move_Types.TO_POINTER:
		return
	
	if move_type != Move_Types.SKATING:
		move_type = Move_Types.SKATING
		return
	
	move_type = Settings_Manager.INSTANCE.move_type
	

func controller_movement(target_pos: Vector2, delta: float) -> void:
	var next_pos: Vector3 = tank_rigid.global_position + Vector3(target_pos.x,0.0,target_pos.y)
	
	#print(target_pos)
	
	if target_pos == Vector2.ZERO:
		tank_rigid.move(Vector2.ZERO, delta)
		return
	
	var dir_to_path = tank_rigid.global_position.direction_to(next_pos)
	dir_to_path.y = 0.0
	dir_to_path = dir_to_path.normalized()
	
	var forward = tank_rigid.global_transform.basis.z.normalized()
	var angle = forward.signed_angle_to(dir_to_path, tank_rigid.global_basis.y)
	
	var input_x: float = -clamp(angle, -1.0, 1.0)
	
	input_x = clamp(input_x, -1.0, 1.0)
	
	var input_y: float = 1.0 if abs(angle) < 1.8 else 0.0
	
	#print(input_x,",",input_y)
	tank_rigid.move(Vector2(input_x, -input_y), delta)


func movement_towards_point(target_pos: Vector2, delta: float) -> void:
	
	if target_pos == Vector2.ZERO:
		tank_rigid.move(Vector2.ZERO, delta)
		return
	
	var mouse_pos = tank_camera.get_mouse_3d_pos()
	
	if lock_on or controller_aim:
		mouse_pos = pointer_pos
		
	mouse_pos.y = tank_rigid.global_position.y
	var aux = tank_rigid.global_position.direction_to(mouse_pos)
	aux.y = 0.0
	aux = aux.normalized()
	var ang = Vector3.FORWARD.signed_angle_to(aux,Vector3.UP)
	var next_pos: Vector3 = Vector3(target_pos.x,0.0,target_pos.y).rotated(tank_rigid.global_basis.y.normalized(),ang).normalized()
	#var next_pos: Vector3 = tank_rigid.global_position + Vector3(target_pos.x,0.0,target_pos.y) + mouse_pos
	#print(target_pos)

	
	var forward = tank_rigid.global_transform.basis.z.normalized()
	var angle = forward.signed_angle_to(next_pos, tank_rigid.global_basis.y)
	
	
	var input_x: float = -clamp(angle, -1.0, 1.0)
	
	input_x = clamp(input_x, -1.0, 1.0)
	
	
	var input_y: float = 1.0 if abs(angle) < 1.8 else 0.0
	
	
	#print(input_x,",",input_y,""," ",rad_to_deg(y_angle))
	tank_rigid.move(Vector2(input_x, -input_y), delta)


func movement_skating(target_pos: Vector2, delta: float) -> void:
	
	#if target_pos == Vector2.ZERO:
	#	tank_rigid.move(Vector2.ZERO, delta)
	#	return
	
	var mouse_pos = tank_camera.get_mouse_3d_pos()
	if lock_on or controller_aim:
		mouse_pos = pointer_pos
	
	mouse_pos.y = tank_rigid.global_position.y
	
	
	var dir_to_path = tank_rigid.global_position.direction_to(mouse_pos)
	dir_to_path.y = 0.0
	dir_to_path = dir_to_path.normalized()
	
	var forward = tank_rigid.global_transform.basis.z.normalized()
	var angle = forward.signed_angle_to(dir_to_path, tank_rigid.global_basis.y)
	
	var input_x: float = -clamp(angle, -1.0, 1.0)
	
	input_x = clamp(input_x, -1.0, 1.0)
	
	var input_y: float = 1.0 if abs(angle) < 1.8 else 0.0
	
	input_y *= -target_pos.y
	
	#print(target_pos," | ",input_x,",",input_y)
	tank_rigid.move(Vector2(input_x, -input_y), delta, target_pos.x)




func update_HUD() -> void:
	update_AP(tank_rigid.armor_points)
	update_Score(tank_rigid.score)

func update_AP(ap: int) -> void:
	var final_text = (str(ap) +" ") + AP
	if HUD_AP.text == final_text:
		return
	HUD_AP.text = final_text
	
	if ap <= 0:
		destruction()

func change_HUD_color(c: Color) -> void:
	if color == c:
		return
	color = c
	color_HUD()

func update_Score(score: int) -> void:
	var final_text = SCORE + ": "+str(score)
	if HUD_Score.text == final_text:
		return
	HUD_Score.text = (final_text)

func update_Velocimeter(velocity: float) -> void:
	var final_vel = "%.2f" % (velocity * 5)
	var final_text = final_vel+" Km/h"
	if HUD_Velocimeter.text == final_text:
		return
	HUD_Velocimeter.text = (final_text)

func update_Objectives(objectives: String) -> void:
	HUD_Objectives.text = objectives

func update_AP_Bar(percent: float) -> void:
	if is_equal_approx(HUD_AP_Bar.value,percent):
		return
	
	HUD_AP_Bar.value = percent
	percent = int(percent)
	if percent <= 75 and bellow_75:
		HUD_dialog.add_to_buffer_ambient(Dialog_data.new(MAIN_SYSTEMS_LOC,LocalizationManager.get_text("TANK_STATE_DIALOG.BELLOW_75.MAIN_SYS",{"value":percent},true),color,"main_systems"))
		bellow_75 = false
		return
	
	if percent <= 50 and bellow_50:
		HUD_dialog.add_to_buffer_low_prior(Dialog_data.new(MAIN_SYSTEMS_LOC,LocalizationManager.get_text("TANK_STATE_DIALOG.BELLOW_75.MAIN_SYS",{"value":percent},true),color,"main_systems"))
		bellow_50 = false
		return
	
	if percent <= 25 and bellow_25:
		
		HUD_dialog.add_to_buffer(Dialog_data.new(MAIN_SYSTEMS_LOC,LocalizationManager.get_text("TANK_STATE_DIALOG.BELLOW_25.MAIN_SYS",{"value":percent},true),color,"main_systems"))
		bellow_25 = false
		return
	
	if percent <= 15 and bellow_15:
		HUD_dialog.add_to_buffer(Dialog_data.new(MAIN_SYSTEMS_LOC,LocalizationManager.get_text("TANK_STATE_DIALOG.BELLOW_15.MAIN_SYS",{"value":percent},true),color,"main_systems"))
		bellow_15 = false
		return
	
	if percent <= 5 and bellow_5:
		HUD_dialog.display_dialog(Dialog_data.new(MAIN_SYSTEMS_LOC,LocalizationManager.get_text("TANK_STATE_DIALOG.BELLOW_5.MAIN_SYS",{"value":percent},true),color,"main_systems"))
		bellow_5 = false
		return
		
	if percent <= 0:
		HUD_dialog.display_dialog(Dialog_data.new(MAIN_SYSTEMS_LOC,LocalizationManager.get_text("TANK_STATE_DIALOG.DESTROYED.MAIN_SYS",{"value":percent},true),color,"main_systems"))
		return

func dialog_fire() -> void:
	ready_to_shoot = false
	var crew_speak: int = randi_range(0,2)
	if crew_speak == 0:
		HUD_dialog.add_to_buffer_ambient(Dialog_data.new(RHINO_LOC+" 3",LocalizationManager.get_text("CREW_AMBIENT_DIALOG.SHOOTING.RHINO3"),color,"rhino3"))

	

func dialog_hit(damage: int) -> void:
	if damage < 10:
		return
	#var dialogs: Array[String] = ["The hull is getting crushed","Evade!!!.","We will need a new tank after this mission.","I don't want to die, do something!"]
	var crew_speak: int = randi_range(0,4)
	
	if crew_speak == 0:
		HUD_dialog.add_to_buffer_low_prior(Dialog_data.new(RHINO_LOC + " 2",LocalizationManager.get_text("CREW_AMBIENT_DIALOG.TAKE_DAMAGE.RHINO2"),color,"rhino2"))


func show_HUD(state: bool) -> void:
	
	if is_destroyed or mission_finished:
		state = false
		HUD_Boss_info.update_boss_active(state)
	
	if not mouse_visible:
		if state:
			Input.mouse_mode = Input.MOUSE_MODE_CONFINED_HIDDEN
		else:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	#HUD_aim.visible = state
	#HUD_mouse.visible = state
	HUD_Score.visible = state
	HUD_AP.visible = state
	HUD_Velocimeter.visible = state
	HUD_Objectives.visible = state
	HUD_Consumables.visible = state
	HUD_AP_Bar.visible = state
	HUD_Boss_info.show_boss_info()
	#HUD_height_line.visible = state
	HUD_Map.visible = false
	HUD_minimap.visible = state
	
	if HUD_Aim_box:
		HUD_Aim_box.show_visible(state)
	
	HUD_dialog.visible = (state and HUD_dialog.is_active) or mission_finished
	
	for l in HUD_height_line:
		l.visible = state
	
	if aim_3d:
		for a in HUD_aim_3D:
			a.visible = state
		return
	
	for a in HUD_aim:
		a.visible = state

func destruction() -> void:
		is_destroyed = true
		
		show_HUD(false)
		
		HUD_Death_Screen.visible = true
		
		return

func finish_mission(result: bool) -> void:
		mission_finished = true
		
		show_HUD(false)
		
		if result:
			
			HUD_Victory_Screen.visible = true
			tank_rigid.move(Vector2.ZERO,1)
			return
		
		destruction()
		return
	

func hits_enemy() -> void:
	if HUD_Aim_box:
		HUD_Aim_box.hits_enemy()
	dialog_hit_enemy()

func dialog_hit_enemy() -> void:
	
	var crew_speak: int = randi_range(0,2)
	if crew_speak == 0:
		var who: int = randi_range(0,2)
		if who == 0:
			#var dialogs: Array[String] = ["Beautiful.","Good shoot"]
			HUD_dialog.add_to_buffer_ambient(Dialog_data.new(RHINO_LOC + " 3",LocalizationManager.get_text("CREW_AMBIENT_DIALOG.SUCESSFUL_HIT.RHINO3"),color,"rhino3"))
			
		else:
			#var dialogs: Array[String] = ["Bullseye~","Take that!"]
			HUD_dialog.add_to_buffer_ambient(Dialog_data.new(RHINO_LOC + " 2",LocalizationManager.get_text("CREW_AMBIENT_DIALOG.SUCESSFUL_HIT.RHINO2"),color,"rhino2"))

func dialog_building_collapsing() -> void:
	
	var crew_speak: int = randi_range(0,1)
	if crew_speak == 0:
		var who: int = randi_range(0,2)
		if who == 0:
			#var dialogs: Array[String] = ["Get away from here!!!","The building is collapsing!"]
			HUD_dialog.add_to_buffer_low_prior(Dialog_data.new(RHINO_LOC + " 3",LocalizationManager.get_text("CREW_AMBIENT_DIALOG.GETTING_CRUSHED.RHINO3"),color,"rhino3"))
			
		else:
			#var dialogs: Array[String] = ["Holy shit...","We will die if we stay here, moveeee!!!"]
			HUD_dialog.add_to_buffer_low_prior(Dialog_data.new(RHINO_LOC + " 2",LocalizationManager.get_text("CREW_AMBIENT_DIALOG.GETTING_CRUSHED.RHINO2"),color,"rhino2"))


func target_enemy(e: Node3D, aim: Node3D) -> void:
	if not e:
		if aim.modulate != color:
			aim.modulate = color
			for c in aim.get_children():
				if not c is Sprite3D:
					continue
				c.material_override.set_shader_parameter("tint", aim.modulate)
	
		return
	if e is Vehicle_Rigid:
		e = e as Vehicle_Rigid
	elif e is Emplacement:
		e = e as Emplacement
	else:
		return
	
	if e.current_team != tank_rigid.current_team and aim.modulate != Color.RED:
		aim.modulate = Color.RED
		for c in aim.get_children():
			if not c is Sprite3D:
				continue
			c.material_override.set_shader_parameter("tint", aim.modulate)
	
	if tank_camera.check_enemy_visibility(e):
		e.update_stencil(2)
		return
	e.update_stencil(1)

func target_enemy_2d(e: Node3D, aim: Node2D) -> void:
	if not e:
		if aim.modulate != color:
			aim.modulate = color
		return
	e = e as Vehicle_Rigid
	
	
	if e.current_team != tank_rigid.current_team and aim.modulate != Color.RED:
		aim.modulate = Color.RED
	
	if tank_camera.check_enemy_visibility(e):
		e.update_stencil(2)
		return
	e.update_stencil(1)

func untarget_enemy(e: NodeInGameData) -> void:
	if not e:
		return
	if e == enemy_locked:
		enemy_locked.parent_node.gets_disabled.disconnect(untarget_enemy.bind(e))
		
		var lock = tank_camera.get_closest_enemy_to_mouse(enemy_locked.parent_node.global_position)
		if lock:
			if enemy_locked == lock.ingame_data:
				lock_on = false
				enemy_locked = null
				HUD_Lock_on.visible = lock_on
				return
				
			enemy_locked = lock.ingame_data
			if enemy_locked.parent_node.gets_disabled.is_connected(untarget_enemy.bind(enemy_locked)):
				lock_on = false
				enemy_locked = null
				HUD_Lock_on.visible = lock_on
				return
			enemy_locked.parent_node.gets_disabled.connect(untarget_enemy.bind(enemy_locked))
			lock_on = true
			HUD_Lock_on.visible = lock_on
		else:
			lock_on = false
			enemy_locked = null
			HUD_Lock_on.visible = lock_on
		
		return
		
		lock_on = false
		enemy_locked = null
		HUD_Lock_on.visible = lock_on


func update_tank_mode(mode: Tank_Rigid.TankModes) -> void:
	var text: String = ""
	match mode:
		Tank_Rigid.TankModes.MechBooster:
			text = SKATING
		Tank_Rigid.TankModes.SiegeDeployed:
			text = DEPLOYED
	#print("MODE ",mode," ",text)

func update_consumables_label(uses: int) -> void:
	var text: String = ""
	text = "x"+str(uses)+" " + CONSUMABLES
	if HUD_Consumables.text == text:
		return
	HUD_Consumables.text = text
	
