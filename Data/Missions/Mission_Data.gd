extends Resource
class_name Mission_Data

enum AfterSection {NONE,MAIN_MENU,DEBRIEFING,CUTSCENE}

var current_section: int = 0

@export var mission_name: String = "MISSION_NAME"
@export var mission_file_path_name: String = "mission_default"
@export var operation_name: String = "OPERATION_NAME"
@export var operation_date: String = "OPERATION_DATE"

@export var after_sections: Array[AfterSection] = [AfterSection.DEBRIEFING,AfterSection.MAIN_MENU]

@export_multiline var briefing: String = "BRIEFING"
@export_multiline var debriefing: String = "DEBRIEFING"
