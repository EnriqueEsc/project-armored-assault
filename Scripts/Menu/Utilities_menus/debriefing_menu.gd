extends Menu

@onready var briefing_text: Typing_Text = $Mission_Briefing/Briefing_text
@onready var to_menu_button: Button = $Mission_Briefing/To_Main_Menu
@onready var debriefing_title_label: RichTextLabel = $Mission_Briefing/Briefing_title

var debriefing_finished: bool = false

var mission_data: Mission_Data = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#to_menu_button.pressed.connect(get_tree().change_scene_to_file.bind("res://Scenes/main_menu.tscn"))
	to_menu_button.pressed.connect(mission_transcition.bind(true))
	to_menu_button.visible = debriefing_finished
	
	to_menu_button.text = LocalizationManager.get_text("MENU.NEXT")
	
	briefing_text.finished_typing.connect(finish_debrief)
	briefing_text.set_process(true)
	
	debriefing_title_label.text = "[color=green][font_size=38]"+ LocalizationManager.get_text("COMMON_TERMS.DEBRIEFING").to_upper()+"[/font_size][/color]"
	
	
	briefing_text.min_clicks_to_skip = 0
	mission_data = Save_File_Manager.INSTANCE.current_mission
	
	var text_to_show = LocalizationManager.get_text("MISSIONS."+mission_data.mission_file_path_name+"."+mission_data.debriefing)+ "
	
	"+ LocalizationManager.get_text("COMMON_TERMS.STATS") +":
"
	var results: Dictionary = Save_File_Manager.INSTANCE.LAST_MISSION_RESULTS
	for v in results:
		text_to_show += "%s : %s\n\n" % [LocalizationManager.get_text("COMMON_TERMS." + v),results[v]]
	
	briefing_text.set_text_to_type(text_to_show)

func finish_debrief() -> void:
	debriefing_finished = true
	to_menu_button.visible = debriefing_finished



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
