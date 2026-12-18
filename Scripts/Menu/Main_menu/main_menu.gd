extends Menu

@onready var main_menu_window: Control = $Main_menu_buttons
@onready var mission_list_button: Button = $Main_menu_buttons/Buttons/Mission_list
@onready var settings_button: Button = $Main_menu_buttons/Buttons/Settings
@onready var quit_game_button: Button = $Main_menu_buttons/Buttons/Quit_game

@onready var mission_list_window: Control = $Mission_list
@onready var mission_buttons_grid: GridContainer = $Mission_list/Buttons/Mission_selection_container/Mission_button_container
@onready var back_to_main_menu: Button = $Mission_list/Buttons/Back

@onready var briefing_window: Control = $Mission_Briefing
@onready var briefing_text: Typing_Text = $Mission_Briefing/Briefing_text
@onready var to_tank_selection: Button = $Mission_Briefing/Tank_selection
@onready var back_to_mission_list: Button = $Mission_Briefing/Back

@onready var tank_selection_window: Control = $Tank_selection_menu
@onready var tank_buttons_grid: GridContainer = $Tank_selection_menu/Tank_selection_container/Tank_button_container
@onready var attachment_selection_text: RichTextLabel = $Tank_selection_menu/Buttons/Attachment_text
@onready var attachment_selection: OptionButton = $Tank_selection_menu/Buttons/Attachment_selection
@onready var tank_info_text: RichTextLabel = $Tank_selection_menu/Tank_info
@onready var tank_preview_rect: TextureRect = $Tank_selection_menu/Preview_Rect
@onready var tank_selection_back: Button = $Tank_selection_menu/Buttons/Back
@onready var start_mission_button: Button = $Tank_selection_menu/Buttons/Start_mission

@onready var credits_button: Button = $Main_menu_buttons/Buttons/Credits
@onready var credits_window: Control = $Credits
@onready var credits_back_button: Button = $Credits/Buttons/Back


@onready var settings_window: Control = $Settings_Menu
@onready var fullscreen_option: SettingsOption = $Settings_Menu/Video/Cont/Cont/Fullscreen

@onready var aim_3d_option: SettingsOption = $Settings_Menu/Gameplay/Cont/Cont/Aim3D
@onready var aim_guideline_option: SettingsOption = $Settings_Menu/Gameplay/Cont/Cont/AimGuideline
@onready var aim_limited_option: SettingsOption = $Settings_Menu/Gameplay/Cont/Cont/AimLimited
@onready var third_person_option: SettingsOption = $Settings_Menu/Gameplay/Cont/Cont/ThirdPerson
@onready var use_csg_option: SettingsOption = $Settings_Menu/Video/Cont/Cont/UseCSG
@onready var see_trough_option: SettingsOption = $Settings_Menu/Gameplay/Cont/Cont/SeeTrough
@onready var max_effects_option: SettingsOption = $Settings_Menu/Video/Cont/Cont/MaxParticleEffects
@onready var mouse_visible_option: SettingsOption = $Settings_Menu/Video/Cont/Cont/MouseVisible


@onready var destruction_effects_option: SettingsOption = $Settings_Menu/Video/Cont/Cont/DestructionEffects

@onready var aim_assist_option: SettingsOption = $Settings_Menu/Gameplay/Cont/Cont/AimAssistType

@onready var enable_emmisions_option: SettingsOption = $Settings_Menu/Video/Cont/Cont/EnableEmmision

@onready var use_controller_option: SettingsOption = $Settings_Menu/Gameplay/Cont/Cont/UseController
@onready var use_controller_vibration_option: SettingsOption = $Settings_Menu/Gameplay/Cont/Cont/ControllerVibration

@onready var move_type_option: SettingsOption = $Settings_Menu/Gameplay/Cont/Cont/MovementType

@onready var enable_vsync_option: SettingsOption = $Settings_Menu/Video/Cont/Cont/EnableVsync

@onready var use_decals_option: SettingsOption = $Settings_Menu/Video/Cont/Cont/UseDecals

@onready var flamable_mode_option: SettingsOption = $Settings_Menu/Gameplay/Cont/Cont/FlamableMode
@onready var max_active_fire_option: SettingsOption = $Settings_Menu/Gameplay/Cont/Cont/MaxActiveFire
@onready var odds_fire_exp_option: SettingsOption = $Settings_Menu/Gameplay/Cont/Cont/OddsFireOnExplosion

@onready var folliage_density_option: SettingsOption = $Settings_Menu/Video/Cont/Cont/FolliageDensity
@onready var animated_shaders_option: SettingsOption = $Settings_Menu/Video/Cont/Cont/AnimatedShaders

@onready var save_settings_button: Button = $Settings_Menu/Buttons/Save
@onready var settings_back: Button = $Settings_Menu/Buttons/Back


var selected_mission: Mission_Data = null
var selected_tank: Tank_Data = null
var selected_attachment: Attachment = null

var tanks_preview_models: Array[Node3D] = []

@onready var tank_point: Node3D = $Tank_Preview/SubViewport/Point

var attachments: Array[Attachment] = []

@onready var settigns_panels: Array[Control] = [$Settings_Menu/Video,$Settings_Menu/Video_Advanced,$Settings_Menu/Gameplay]

@onready var video_settings_button: Button = $Settings_Menu/Buttons/VBoxContainer/Video
@onready var gameplay_settings_button: Button = $Settings_Menu/Buttons/VBoxContainer/Gameplay
@onready var video_advanced_settings_button: Button = $Settings_Menu/Buttons/VBoxContainer/Video_Advanced

var settings_manager: SettingsManager = null

@onready var main_title_label: RichTextLabel = $Main_menu_buttons/Title
@onready var mission_list_title_label: RichTextLabel = $Mission_list/Title
@onready var tank_selection_title_label: RichTextLabel = $Tank_selection_menu/Title
@onready var briefing_title_label: RichTextLabel = $Mission_Briefing/Briefing_title
@onready var settings_title_label: RichTextLabel = $Settings_Menu/Title
@onready var credits_title_label: RichTextLabel = $Credits/Title

@onready var directional_shadow_quality_option: SettingsOption = $Settings_Menu/Video_Advanced/Cont/Cont/Directional_Shadow_Quality
@onready var positional_shadow_quality_option: SettingsOption = $Settings_Menu/Video_Advanced/Cont/Cont/Positional_Shadow_Quality
@onready var ssao_quality_option: SettingsOption = $Settings_Menu/Video_Advanced/Cont/Cont/SSAO_quality
@onready var ssil_quality_option: SettingsOption = $Settings_Menu/Video_Advanced/Cont/Cont/SSIL_quality
@onready var ssr_quality_option: SettingsOption = $Settings_Menu/Video_Advanced/Cont/Cont/SSR_quality
@onready var glow_upscale_option: SettingsOption = $Settings_Menu/Video_Advanced/Cont/Cont/Glow_Upscale
@onready var decals_filter_option: SettingsOption = $Settings_Menu/Video_Advanced/Cont/Cont/Decals_filter
@onready var light_projection_filter_option: SettingsOption = $Settings_Menu/Video_Advanced/Cont/Cont/Light_projection_filter
@onready var msaa_3d_option: SettingsOption = $Settings_Menu/Video_Advanced/Cont/Cont/MSAA_3D
@onready var msaa_2d_option: SettingsOption = $Settings_Menu/Video_Advanced/Cont/Cont/MSAA_2D
@onready var screen_space_aa_option: SettingsOption = $Settings_Menu/Video_Advanced/Cont/Cont/Screen_Space_AA

@onready var language_option: SettingsOption = $Settings_Menu/Gameplay/Cont/Cont/Language

var mission_names: PackedStringArray = PackedStringArray()
var mission_buttons: Array[Button] = []

func _set_buttons() -> void:
	
	settings_manager = Settings_Manager.INSTANCE
	
	if not settings_manager:
		print("AAAAAAAAAAAAAAAH")
	
	#mission_list_button.button_down.connect(show_briefing)
	mission_list_button.button_down.connect(switch_active.bind(mission_list_window))
	settings_button.button_down.connect(switch_active.bind(settings_window))
	settings_button.button_down.connect(update_settings_window)
	quit_game_button.button_down.connect(get_tree().quit)
	
	credits_button.button_down.connect(switch_active.bind(credits_window))
	credits_back_button.button_down.connect(switch_active.bind(credits_window))
	
	#load_mission_button.button_down.connect(select_mission.bind("res://Scenes/test_mission.tscn"))

	back_to_main_menu.button_down.connect(switch_active.bind(mission_list_window))
	
	to_tank_selection.button_down.connect(switch_active.bind(tank_selection_window))
	to_tank_selection.button_down.connect(check_mission_can_start)
	back_to_mission_list.button_down.connect(switch_active.bind(briefing_window))
	back_to_mission_list.button_down.connect(briefing_text.break_typing)
	
	restart_tank_selection()
	tank_selection_back.button_down.connect(switch_active.bind(tank_selection_window))
	tank_selection_back.button_down.connect(restart_tank_selection)
	start_mission_button.button_down.connect(load_scene)
	
	update_settings_window()
	
	
	
	#fullscreen_option.button_down.connect(set_fullscreen)
	max_effects_option.option.value_changed.connect(update_max_effects_text)
	save_settings_button.button_down.connect(save_settings)
	settings_back.button_down.connect(switch_active.bind(settings_window))
	
	max_active_fire_option.option.value_changed.connect(update_max_active_fire_text)
	odds_fire_exp_option.option.value_changed.connect(update_odds_fire_exp_text)
	folliage_density_option.option.value_changed.connect(update_folliage_density_text)
	
	settings_button.button_down.connect(activate_settings_panel.bind(0))
	video_settings_button.button_down.connect(activate_settings_panel.bind(0))
	video_advanced_settings_button.button_down.connect(activate_settings_panel.bind(1))
	gameplay_settings_button.button_down.connect(activate_settings_panel.bind(2))
	
	
	mission_list_window.visible = false
	briefing_window.visible = false
	tank_selection_window.visible = false
	settings_window.visible = false
	credits_window.visible = false
	
	briefing_text.set_process(true)
	
	for i in 10:
		await get_tree().process_frame
		
	create_mission_selection_buttons()
	
	create_all_options()


func create_all_options() -> void:
	localize_mission_buttons()
	
	create_move_options()
	create_destruction_effects_options()
	create_aim_assist_options()
	
	
	create_tank_selection_buttons()
	create_attachments_options()
	
	create_generic_options(directional_shadow_quality_option,settings_manager.ShadowQuality,"SHADOW_QUALITY",settings_manager.directional_shadow_quality)
	create_generic_options(positional_shadow_quality_option,settings_manager.ShadowQuality,"SHADOW_QUALITY",settings_manager.positional_shadow_quality)
	create_generic_options(ssao_quality_option,settings_manager.EnvQuality,"ENV_QUALITY",settings_manager.SSAO_quality)
	create_generic_options(ssil_quality_option,settings_manager.EnvQuality,"ENV_QUALITY",settings_manager.SSIL_quality)
	create_generic_options(ssr_quality_option,settings_manager.SSRQuality,"SSR_QUALITY",settings_manager.SSR_quality)
	create_generic_options(decals_filter_option,settings_manager.TextureFilterMode,"TEXTURE_FILTER_MODE",settings_manager.decals_filter)
	create_generic_options(light_projection_filter_option,settings_manager.TextureFilterMode,"TEXTURE_FILTER_MODE",settings_manager.light_projectors_filter)
	create_generic_options(msaa_3d_option,settings_manager.MSAAMode,"MSAA_MODE",settings_manager.MSAA_3D)
	create_generic_options(msaa_2d_option,settings_manager.MSAAMode,"MSAA_MODE",settings_manager.MSAA_2D)
	create_generic_options(screen_space_aa_option,settings_manager.ScreenSpaceAAMode,"SS_AA_MODE",settings_manager.Screen_Space_AA)
	
	create_language_options()
	
	create_flamable_modes_options()


func activate_settings_panel(i: int) -> void:
	if i < 0 or i > settigns_panels.size():
		return
	for x in range(settigns_panels.size()):
		if x != i:
			settigns_panels[x].visible = false
			continue
		settigns_panels[x].visible = true


func load_scene() -> void:
	if selected_mission != null:
		settings_manager.current_tank_used_in_game = selected_tank
		Save_File_Manager.INSTANCE.current_mission = selected_mission
		Save_File_Manager.INSTANCE.current_attachment = selected_attachment
		get_tree().change_scene_to_file("res://Scenes/Missions/"+selected_mission.mission_file_path_name.to_lower()+".tscn")



func create_language_options() -> void:
	language_option.option.clear()
	var options: PackedStringArray = PackedStringArray()
	options = LocalizationManager.get_aviable_localizations()
	
	for o in options:
		language_option.option.add_item(o)
	language_option.set_option_selection_by_string(settings_manager.active_language)


func select_mission(mission: Mission_Data) -> void:
	selected_mission = mission

func switch_active(window: Control) -> void:
	window.visible = not window.visible

func create_move_options() -> void:
	move_type_option.option.clear()
	var skating: String = Tank_player_controller.Move_Types.keys()[Tank_player_controller.Move_Types.SKATING]
	
	for m in Tank_player_controller.Move_Types:
		if m == skating:
			continue
		move_type_option.option.add_item(LocalizationManager.get_text("MOVEMENT_TYPES."+m))
		
func create_destruction_effects_options() -> void:
	destruction_effects_option.option.clear()
	for m in settings_manager.Destruction_Effects_Mode:
		destruction_effects_option.option.add_item(LocalizationManager.get_text("DESTRUCTION_FX_MODES."+m))

func create_aim_assist_options() -> void:
	aim_assist_option.option.clear()
	for a in settings_manager.Aim_Assist_Type:
		aim_assist_option.option.add_item(LocalizationManager.get_text("AIM_ASSIST_TYPES."+a))


func update_settings_window() -> void:
	fullscreen_option.set_option_button_pressed(settings_manager.fullscreen)
	aim_3d_option.set_option_button_pressed(settings_manager.aim_3d)
	aim_guideline_option.set_option_button_pressed(settings_manager.aim_guideline)
	aim_limited_option.set_option_button_pressed(settings_manager.aim_limited)
	third_person_option.set_option_button_pressed(settings_manager.third_person)
	use_csg_option.set_option_button_pressed(settings_manager.use_csg)
	see_trough_option.set_option_button_pressed(settings_manager.see_trough_buildings)
	max_effects_option.set_option_slider_value(settings_manager.max_effects)
	update_max_effects_text(max_effects_option.get_option_slider_value())
	
	#enable_mouse_assist_button.button_pressed = settings_manager.enable_mouse_assist
	aim_assist_option.set_option_selection(settings_manager.aim_assist_type)
	
	enable_emmisions_option.set_option_button_pressed(settings_manager.enable_emmisions)
	
	destruction_effects_option.set_option_selection(settings_manager.destruction_effects_mode)
	
	mouse_visible_option.set_option_button_pressed(settings_manager.mouse_visible)
	
	use_controller_option.set_option_button_pressed(settings_manager.controller_aim)
	move_type_option.set_option_selection(settings_manager.move_type)
	use_controller_vibration_option.set_option_button_pressed(settings_manager.use_vibration)
	
	enable_vsync_option.set_option_button_pressed(settings_manager.vsync_enabled)
	
	use_decals_option.set_option_button_pressed(settings_manager.use_decals)
	
	flamable_mode_option.set_option_selection(settings_manager.flamable_mode)
	
	max_active_fire_option.set_option_slider_value(settings_manager.max_active_fire)
	update_max_active_fire_text(max_active_fire_option.get_option_slider_value())
	
	odds_fire_exp_option.set_option_slider_value(settings_manager.odds_start_fire_on_explosion)
	update_odds_fire_exp_text(odds_fire_exp_option.get_option_slider_value())
	
	folliage_density_option.set_option_slider_value(settings_manager.folliage_density)
	update_folliage_density_text(folliage_density_option.get_option_slider_value())
	
	animated_shaders_option.set_option_button_pressed(settings_manager.use_animated_shaders)
	
	
	directional_shadow_quality_option.set_option_selection(settings_manager.directional_shadow_quality)
	positional_shadow_quality_option.set_option_selection(settings_manager.positional_shadow_quality)
	ssao_quality_option.set_option_selection(settings_manager.SSAO_quality)
	ssil_quality_option.set_option_selection(settings_manager.SSIL_quality)
	ssr_quality_option.set_option_selection(settings_manager.SSR_quality)
	glow_upscale_option.set_option_button_pressed(settings_manager.glow_upscale)
	decals_filter_option.set_option_selection(settings_manager.decals_filter)
	light_projection_filter_option.set_option_selection(settings_manager.light_projectors_filter)
	msaa_3d_option.set_option_selection(settings_manager.MSAA_3D)
	msaa_2d_option.set_option_selection(settings_manager.MSAA_2D)
	screen_space_aa_option.set_option_selection(settings_manager.Screen_Space_AA)
	
	language_option.set_option_selection_by_string(settings_manager.active_language)

func check_mission_can_start() -> void:
	start_mission_button.visible = selected_mission != null and selected_tank

func show_briefing(text: String) -> void:
	briefing_window.visible = true
	briefing_text.set_text_to_type(LocalizationManager.get_text(text))
	briefing_text.show_skip_text(true)



func load_attachments() -> void:
	attachments.clear()
	var dir = DirAccess.open("res://Prefabs/Attachments")
	
	if dir:
		#print("ola Missione")
		dir.list_dir_begin()
		var file_name = dir.get_next()
		
		while file_name != "":
			if not dir.current_is_dir():
				if file_name.ends_with(".tscn") or file_name.ends_with(".remap"):
					var clean_name = file_name.trim_suffix(".remap")
					var path = "res://Prefabs/Attachments".path_join(clean_name)
					var attachment = load(path) as PackedScene
					attachment = attachment.instantiate() as Attachment
					if attachment:
						#print("olasi ",file_name)
						attachments.append(attachment)
			file_name = dir.get_next()
		dir.list_dir_end()
		#load_unlocked_missions()

func create_attachments_options() -> void:
	attachment_selection.clear()
	load_attachments()
	attachment_selection.add_item(LocalizationManager.get_text("ATTACHMENTS.NONE"))
	for a in attachments:
		attachment_selection.add_item(LocalizationManager.get_text("ATTACHMENTS."+a.attachment_name.to_upper()))
	if not attachment_selection.item_selected.is_connected(select_attachment):
		attachment_selection.item_selected.connect(select_attachment)

func select_attachment(i: int) -> void:
	if i > attachments.size():
		return
	if i == 0:
		selected_attachment = null
		print(null)
		return
	i -= 1
	selected_attachment = attachments[i]
	print(attachments[i])

func create_mission_selection_buttons() -> void:
	mission_names = PackedStringArray()
	mission_buttons = []
	#var missions: Array = get_missions("res://Scenes/Missions/")
	var missions: Array[Mission_Data] = Save_File_Manager.INSTANCE.all_missions
	
	missions.reverse()
	
	for t in missions:
		
		var mission_button = Button.new()
		#mission_button.text = LocalizationManager.get_text()
		mission_button.custom_minimum_size = Vector2(200,50)
		mission_buttons_grid.add_child(mission_button)
		mission_button.button_down.connect(select_mission.bind(t))
		mission_button.button_down.connect(show_briefing.bind(("MISSIONS."+t.mission_file_path_name+"."+t.briefing)))
		mission_names.append("MISSIONS."+t.mission_file_path_name+"."+t.mission_name)
		mission_buttons.append(mission_button)

func localize_mission_buttons() -> void:
	for i in range(mission_buttons.size()):
		mission_buttons[i].text = LocalizationManager.get_text(mission_names[i])

func get_missions(path: String) -> Array:
	var missions: Array = []
	var dir = DirAccess.open(path)
	
	if dir:
		dir.list_dir_begin()
		var mis = dir.get_next()
		
		while mis != "":
			if not dir.current_is_dir() or (mis != "." and mis != ".."):
				mis = mis.split(".tscn")[0]
				missions.append(mis)
			mis = dir.get_next()
			
		dir.list_dir_end()
		
	return missions


func create_tank_selection_buttons() -> void:
	var tanks: Array = Save_File_Manager.INSTANCE.tanks_unlocked
	
	for t in tanks:
		print(t.tank_Name)
		var tank_button = Button.new()
		tank_button.text = t.tank_Name
		tank_button.custom_minimum_size = Vector2(200,50)
		$Tank_selection_menu/Tank_selection_container/Tank_button_container.add_child(tank_button)
		tank_button.button_down.connect(select_tank.bind(t))
		
		var tank_p = null
		#print(t.filename)
		
		if ResourceLoader.exists("res://Prefabs/Player/"+t.filename+".tscn"):
			print("COÑO ",t.filename)
			tank_p = load("res://Prefabs/Player/"+t.filename+".tscn")
		
		if not tank_p:
			print("COÑO ",t.filename)
			tank_p = load("res://Prefabs/Player/tank.tscn")
		
		if tank_p:
			var tank_clone = tank_p.instantiate() as Tank_Rigid
			tank_clone.static_model = true
			tank_clone.set_process(false)
			tank_clone.set_physics_process(false)
			for tu in tank_clone.vehicle_turrets:
				tu.static_model = true
				tu.set_process(false)
				tu.set_physics_process(false)
				tu.rotation.y = 0
			tank_point.add_child(tank_clone)
			tanks_preview_models.append(tank_clone)
			tank_button.button_down.connect(show_tank.bind(tank_clone))
	
	show_tank(null)

func restart_tank_selection() -> void:
	selected_tank = null
	tank_info_text.text = ""
	tank_preview_rect.visible = false
	show_tank(null)
	attachment_selection.selected = 0
	attachment_selection.visible = false
	attachment_selection_text.visible = false

func select_tank(tank: Tank_Data) -> void:
	selected_tank = tank
	print(tank.tank_Name)
	show_tank_info()
	check_mission_can_start()
	attachment_selection.visible = true
	attachment_selection_text.visible = true

func show_tank(tank: Tank_Rigid) -> void:
	for t in tanks_preview_models:
		t.visible = false
	if tank:
		tank.visible = true

func show_tank_info() -> void:
	var info: String = "[font_size=20]" + LocalizationManager.get_text("VEHICLE_TERMS.TANK_DATA") + "[/font_size]\n\n"
	
	info += "> " + LocalizationManager.get_text("VEHICLE_TERMS.ARMOR_POINTS") + ": " + str(selected_tank.max_armor_points) + "\n\n"
	info += "> " + LocalizationManager.get_text("VEHICLE_TERMS.MAX_SPEED") + ": " + str(selected_tank.max_speed) + "\n\n"
	info += "> " + LocalizationManager.get_text("VEHICLE_TERMS.ACCELERATION") + ": " + str(selected_tank.acceleration) + "\n\n"
	info += "> " + LocalizationManager.get_text("VEHICLE_TERMS.STEERING_SPEED") + ": " + str(selected_tank.turn_speed) + "\n\n"
	info += "> " + LocalizationManager.get_text("VEHICLE_TERMS.STEERING_ACCEL") + ": " + str(selected_tank.turning_acceleration) + "\n\n"
	#info += "> Friction: " + str(selected_tank.friction) + "\n\n"
	info += "> " + LocalizationManager.get_text("VEHICLE_TERMS.TRACTION") + ": " + str(selected_tank.traction) + "\n\n"
	info += "> " + LocalizationManager.get_text("VEHICLE_TERMS.FIRE_RATE") + ": " + str(selected_tank.fire_rate_prim) + "\n\n"
	
	tank_info_text.text = info
	
	tank_preview_rect.visible = true

func update_max_effects_text(i: int) -> void:
	#max_effects_text.text = "Max particle effects ({0})".format([i])
#	max_effects_text.text = LocalizationManager.current_localization["SETTINGS"]["VIDEO"]["MAX_PARTICLES"].format({"value": i})
	max_effects_option.set_label_text(LocalizationManager.get_text("SETTINGS.VIDEO.MAX_PARTICLES", {"value": i}))

	
func update_max_active_fire_text(i: int) -> void:
	#max_active_fire_text.text = "Max concurrent fire ("+str(i)+")"
	max_active_fire_option.set_label_text(LocalizationManager.get_text("SETTINGS.GAMEPLAY.MAX_CON_FIRE", {"value": i}))
	
func update_odds_fire_exp_text(i: int) -> void:
	#odds_fire_exp_text.text = "Odds of start fire on explosion ("+str(i)+")%"
	odds_fire_exp_option.set_label_text(LocalizationManager.get_text("SETTINGS.GAMEPLAY.ODDS_START_FIRE", {"value": i}))
	
func update_folliage_density_text(i: int) -> void:
	#folliage_density_text.text = "Folliage density ("+str(i)+")%"
	folliage_density_option.set_label_text(LocalizationManager.get_text("SETTINGS.VIDEO.FOLLIAGE_DEN", {"value": i}))
	

func create_flamable_modes_options() -> void:
	flamable_mode_option.option.clear()
	for a in settings_manager.FlamableModes:
		flamable_mode_option.option.add_item(LocalizationManager.get_text("FLAMABLE_MODES."+a))

func create_generic_options(settings_option: SettingsOption, options: Dictionary, loc_prefix: String, value: int = 0) -> void:
	settings_option.option.clear()
	var aux: String = ""
	var option_button: OptionButton = settings_option.option
	#print("AHHHHH ",options)
	for key in options.keys():
		aux = LocalizationManager.get_text(loc_prefix + "."+key)
		option_button.add_item(aux, options[key])
	settings_option.set_option_selection(value)

func save_settings() -> void:
	settings_manager.fullscreen = fullscreen_option.get_option_button_pressed()
	settings_manager.aim_3d = aim_3d_option.get_option_button_pressed()
	settings_manager.aim_guideline = aim_guideline_option.get_option_button_pressed()
	settings_manager.aim_limited = aim_limited_option.get_option_button_pressed()
	settings_manager.third_person = third_person_option.get_option_button_pressed()
	settings_manager.use_csg = use_csg_option.get_option_button_pressed()
	settings_manager.see_trough_buildings = see_trough_option.get_option_button_pressed()
	settings_manager.max_effects = max_effects_option.get_option_slider_value()
	
	settings_manager.destruction_effects_mode = destruction_effects_option.get_option_selection()
	
	#settings_manager.enable_mouse_assist = enable_mouse_assist_button.button_pressed
	
	settings_manager.aim_assist_type = aim_assist_option.get_option_selection()
	
	settings_manager.enable_emmisions = enable_emmisions_option.get_option_button_pressed()
	
	settings_manager.mouse_visible = mouse_visible_option.get_option_button_pressed()
	
	settings_manager.controller_aim = use_controller_option.get_option_button_pressed()
	settings_manager.move_type = move_type_option.get_option_selection()
	settings_manager.use_vibration = use_controller_vibration_option.get_option_button_pressed()
	
	settings_manager.vsync_enabled = enable_vsync_option.get_option_button_pressed()
	settings_manager.use_decals = use_decals_option.get_option_button_pressed()
	
	settings_manager.flamable_mode = flamable_mode_option.get_option_selection()
	
	settings_manager.max_active_fire = max_active_fire_option.get_option_slider_value()
	settings_manager.odds_start_fire_on_explosion = odds_fire_exp_option.get_option_slider_value()
	settings_manager.folliage_density = folliage_density_option.get_option_slider_value()
	
	settings_manager.use_animated_shaders = animated_shaders_option.get_option_button_pressed()
	
	
	settings_manager.directional_shadow_quality = directional_shadow_quality_option.get_option_selection()
	settings_manager.positional_shadow_quality = positional_shadow_quality_option.get_option_selection()
	
	
	
	
	
	settings_manager.directional_shadow_quality = directional_shadow_quality_option.get_option_selection()
	settings_manager.positional_shadow_quality = positional_shadow_quality_option.get_option_selection()
	settings_manager.SSAO_quality = ssao_quality_option.get_option_selection()
	settings_manager.SSIL_quality = ssil_quality_option.get_option_selection()
	settings_manager.SSR_quality = ssr_quality_option.get_option_selection()
	settings_manager.glow_upscale = glow_upscale_option.get_option_button_pressed()
	settings_manager.decals_filter = decals_filter_option.get_option_selection()
	settings_manager.light_projectors_filter = light_projection_filter_option.get_option_selection()
	settings_manager.MSAA_3D = msaa_3d_option.get_option_selection()
	settings_manager.MSAA_2D = msaa_2d_option.get_option_selection()
	settings_manager.Screen_Space_AA = screen_space_aa_option.get_option_selection()
	
	settings_manager.active_language = language_option.get_option_selection_string()
	
	settings_manager.save_settings()


func update_localization_texts() -> void:
	#print("SEXOOOOOOOOOOOO")
	
	fullscreen_option.set_label_text(LocalizationManager.get_text("SETTINGS.VIDEO.FULLSCREEN"))
	aim_3d_option.set_label_text(LocalizationManager.get_text("SETTINGS.GAMEPLAY.AIM_3D"))
	aim_guideline_option.set_label_text(LocalizationManager.get_text("SETTINGS.GAMEPLAY.AIM_GUIDELINE"))
	aim_limited_option.set_label_text(LocalizationManager.get_text("SETTINGS.GAMEPLAY.AIM_LIMITED"))
	third_person_option.set_label_text(LocalizationManager.get_text("SETTINGS.GAMEPLAY.THIRD_PERSON"))
	use_csg_option.set_label_text(LocalizationManager.get_text("SETTINGS.VIDEO.USE_CSG"))
	see_trough_option.set_label_text(LocalizationManager.get_text("SETTINGS.GAMEPLAY.SEE_TROUGH"))
	mouse_visible_option.set_label_text(LocalizationManager.get_text("SETTINGS.VIDEO.MOUSE_VISIBLE"))
	destruction_effects_option.set_label_text(LocalizationManager.get_text("SETTINGS.VIDEO.DESTRUCTION_FX"))
	aim_assist_option.set_label_text(LocalizationManager.get_text("SETTINGS.GAMEPLAY.AIM_ASSIST_TYPE"))
	enable_emmisions_option.set_label_text(LocalizationManager.get_text("SETTINGS.VIDEO.USE_EMISSIONS"))
	use_controller_option.set_label_text(LocalizationManager.get_text("SETTINGS.GAMEPLAY.USE_CONTROLLER"))
	use_controller_vibration_option.set_label_text(LocalizationManager.get_text("SETTINGS.GAMEPLAY.ENABLE_VIBRATION"))
	enable_vsync_option.set_label_text(LocalizationManager.get_text("SETTINGS.VIDEO.ENABLE_VSYNC"))
	use_decals_option.set_label_text(LocalizationManager.get_text("SETTINGS.VIDEO.USE_DECALS"))
	flamable_mode_option.set_label_text(LocalizationManager.get_text("SETTINGS.GAMEPLAY.FLAMABLE_MODE"))
	animated_shaders_option.set_label_text(LocalizationManager.get_text("SETTINGS.VIDEO.ANIMATED_SHADERS"))
	move_type_option.set_label_text(LocalizationManager.get_text("SETTINGS.GAMEPLAY.MOVEMENT_TYPE"))
	language_option.set_label_text(LocalizationManager.get_text("COMMON_TERMS.LANGUAGE"))
	
	max_effects_option.set_label_text(LocalizationManager.get_text("SETTINGS.VIDEO.MAX_PARTICLES", {"value": max_effects_option.get_option_slider_value()}))
	max_active_fire_option.set_label_text(LocalizationManager.get_text("SETTINGS.GAMEPLAY.MAX_CON_FIRE", {"value": max_active_fire_option.get_option_slider_value()}))
	odds_fire_exp_option.set_label_text(LocalizationManager.get_text("SETTINGS.GAMEPLAY.ODDS_START_FIRE", {"value": odds_fire_exp_option.get_option_slider_value()}))
	folliage_density_option.set_label_text(LocalizationManager.get_text("SETTINGS.VIDEO.FOLLIAGE_DEN", {"value": folliage_density_option.get_option_slider_value()}))
	
	attachment_selection_text.text = LocalizationManager.get_text("MENU.SELECT_ATCH")
	start_mission_button.text = LocalizationManager.get_text("MENU.START_MISSION")
	
	mission_list_button.text = LocalizationManager.get_text("MENU.MISSION_LIST")
	settings_button.text = LocalizationManager.get_text("MENU.SETTINGS")
	credits_button.text = LocalizationManager.get_text("MENU.CREDITS")
	quit_game_button.text = LocalizationManager.get_text("MENU.QUIT_GAME")
	
	back_to_main_menu.text = LocalizationManager.get_text("MENU.BACK")
	back_to_mission_list.text = LocalizationManager.get_text("MENU.BACK")
	tank_selection_back.text = LocalizationManager.get_text("MENU.BACK")
	settings_back.text = LocalizationManager.get_text("MENU.BACK")
	credits_back_button.text = LocalizationManager.get_text("MENU.BACK")
	
	to_tank_selection.text = LocalizationManager.get_text("MENU.SELECT_TANK")
	video_settings_button.text = LocalizationManager.get_text("SETTINGS.VIDEO.TITLE")
	video_advanced_settings_button.text = LocalizationManager.get_text("SETTINGS.VIDEO_ADVANCED.TITLE")
	gameplay_settings_button.text = LocalizationManager.get_text("SETTINGS.GAMEPLAY.TITLE")
	save_settings_button.text = LocalizationManager.get_text("SETTINGS.SAVE_CHANGES")
	
	
	#"[font_size=28]"+ +"[/font_size]"
	main_title_label.text = "[font_size=28]"+ LocalizationManager.get_text("MENU.MAIN_TITLE")+"[/font_size]"
	mission_list_title_label.text = "[font_size=28]"+ LocalizationManager.get_text("MENU.MISSION_LIST")+"[/font_size]"
	tank_selection_title_label.text = "[font_size=28]"+ LocalizationManager.get_text("MENU.SELECT_TANK")+"[/font_size]"
	briefing_title_label.text = "[color=green][font_size=38]"+ LocalizationManager.get_text("COMMON_TERMS.BRIEFING").to_upper()+"[/font_size][/color]"
	settings_title_label.text = "[font_size=28]"+ LocalizationManager.get_text("MENU.SETTINGS")+"[/font_size]"
	credits_title_label.text = "[font_size=28]"+ LocalizationManager.get_text("MENU.CREDITS")+"[/font_size]"
	
	
	
	directional_shadow_quality_option.set_label_text(LocalizationManager.get_text("SETTINGS.VIDEO_ADVANCED.DIR_SHDW_QUAL"))
	positional_shadow_quality_option.set_label_text(LocalizationManager.get_text("SETTINGS.VIDEO_ADVANCED.POS_SHDW_QUAL"))
	ssao_quality_option.set_label_text(LocalizationManager.get_text("SETTINGS.VIDEO_ADVANCED.SSAO_QUAL"))
	ssil_quality_option.set_label_text(LocalizationManager.get_text("SETTINGS.VIDEO_ADVANCED.SSIL_QUAL"))
	ssr_quality_option.set_label_text(LocalizationManager.get_text("SETTINGS.VIDEO_ADVANCED.SSR_QUAL"))
	glow_upscale_option.set_label_text(LocalizationManager.get_text("SETTINGS.VIDEO_ADVANCED.GLOW_UPSCALE"))
	decals_filter_option.set_label_text(LocalizationManager.get_text("SETTINGS.VIDEO_ADVANCED.DECALS_FILTER"))
	light_projection_filter_option.set_label_text(LocalizationManager.get_text("SETTINGS.VIDEO_ADVANCED.LIGHT_PROJ_FILTER"))
	msaa_3d_option.set_label_text(LocalizationManager.get_text("SETTINGS.VIDEO_ADVANCED.MSAA_3D"))
	msaa_2d_option.set_label_text(LocalizationManager.get_text("SETTINGS.VIDEO_ADVANCED.MSAA_2D"))
	screen_space_aa_option.set_label_text(LocalizationManager.get_text("SETTINGS.VIDEO_ADVANCED.SS_AA"))
	
	create_all_options()
