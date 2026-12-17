extends Node
class_name Localization_Manager

static var INSTANCE: LocalizationManager = null

var CURRENT_LANG: String = "EN_US"
var CURRENT_PATH: String = "user://Localization/"+ CURRENT_LANG +".json"

const DEFAULT_LOCALIZATION_PATH: String = "res://Localization/EN_US.json"

const USER_LOC_DIR: String = "user://Localization/"
const RES_LOC_DIR: String = "res://Localization/"

var current_localization: Dictionary = {}

signal localization_changed()

var localization_list: PackedStringArray = PackedStringArray()

func _ready() -> void:
	singleton()
	
func singleton() -> void:
	if(LocalizationManager.INSTANCE != null):
		queue_free()
		return
	LocalizationManager.INSTANCE = self
	sync_internal_localizations()
	localization_list = get_aviable_localizations()
	#print("SEXOOOO ",localization_list)
	load_localization()
	


func load_localization(localization: String = CURRENT_LANG, force_overwite: bool = false) -> bool:
	CURRENT_LANG = localization
	CURRENT_PATH = USER_LOC_DIR + CURRENT_LANG + ".json"
	
	if not DirAccess.dir_exists_absolute(USER_LOC_DIR):
		DirAccess.make_dir_recursive_absolute(USER_LOC_DIR)
	if not FileAccess.file_exists(CURRENT_PATH):
		var path: String = RES_LOC_DIR + CURRENT_LANG + ".json"
		
		if not FileAccess.file_exists(path):
			path = DEFAULT_LOCALIZATION_PATH
		if FileAccess.file_exists(path):
			var source_file: FileAccess = FileAccess.open(path,FileAccess.READ)
			var content: String = source_file.get_as_text()
			var aux_file: FileAccess = FileAccess.open(CURRENT_PATH,FileAccess.WRITE)
			if aux_file:
				aux_file.store_string(content)
	
	#print(" CARGANDO LOCALIZATION ",CURRENT_LANG)
	if FileAccess.file_exists(CURRENT_PATH):
		var localization_file = FileAccess.open(CURRENT_PATH, FileAccess.READ)
		var json: JSON = JSON.new()
		
		if json.parse(localization_file.get_as_text()) == OK and typeof(json.get_data()) == TYPE_DICTIONARY:
			#var loaded_data = json.get_data()
			#current_localization.merge(loaded_data,true)
			current_localization = json.get_data()
			print("EXISTE LOCALIZATION EN LOCAL",current_localization)
			localization_changed.emit()
			return true
	'''
	else:
		var localization_file = FileAccess.open(DEFAULT_LOCALIZATION_PATH, FileAccess.READ)
		var json_tring = localization_file.get_as_text()
		
		var json = JSON.new()
		var result = json.parse(json_tring)
		if result == OK:
			var loaded_data = json.get_data()
			current_localization.merge(loaded_data,true)
			print("EXISTE LOCALIZATION EN FALLBACK ",current_localization)
			localization_changed.emit()
		else:
			print("NO EXISTE LOCALIZATION")
			return false
		return true
	'''
	print("NO EXISTE LOCALIZATION ",CURRENT_LANG)
	return false
	
func get_text(path: String, params: Dictionary = {},force_int: bool = false) -> String:
	var keys: Array = path.split(".")
	var current_value: Variant = current_localization
	
	for key in keys:
		if typeof(current_value) == TYPE_DICTIONARY and current_value.has(key):
			current_value = current_value[key]
		else:
			push_warning("Traducción no encontrada "+path)
			return path
	
	if typeof(current_value) == TYPE_ARRAY:
		#current_value = (current_value[randi_range(0,current_value.size()-1)])
		current_value = current_value.pick_random()
	elif typeof(current_value) == TYPE_DICTIONARY:
		var all_options: Array[String] = []
		_collect_all_strings(current_value,all_options)
		if all_options.is_empty():
			return path
		current_value = all_options.pick_random()
	
	var result: String = str(current_value)
	if not params.is_empty():
		var final_params: Dictionary = params
		if force_int:
			final_params = {}
			for key in params:
				var val = params[key]
				final_params[key] = int(val) if typeof(val) == TYPE_FLOAT else val
		#result = result.format(params)
		result = result.format(final_params)
	
	var regex: RegEx = RegEx.new()
	regex.compile("\\{[^\\}]+\\}")
	result = regex.sub(result, "", true)
	
	return result


func _collect_all_strings(node: Variant, out_list: Array[String]) -> void:
	match typeof(node):
		TYPE_STRING:
			out_list.append(node)
		TYPE_ARRAY:
			for aux in node:
				_collect_all_strings(aux,out_list)
		TYPE_DICTIONARY:
			for aux in node.values():
				_collect_all_strings(aux,out_list)


func _get_node_at_path(path: String) -> Variant:
	var keys: Array = path.split(".")
	var current: Variant = current_localization
	for key in keys:
		if typeof(current) == TYPE_DICTIONARY and current.has(key):
			current = current[key]
		else:
			return null
	return current

func get_dict(path: String, params: Dictionary = {}) -> Dictionary:
	var raw_node: Variant = _get_node_at_path(path)
	if typeof(raw_node) != TYPE_DICTIONARY:
		return {}
	return _resolve_dict_values(raw_node.duplicate(true),params)

func _resolve_dict_values(dict: Dictionary, params: Dictionary) -> Dictionary:
	var ref_regex: RegEx = RegEx.new()
	ref_regex.compile("^([^\\{]+)(?:\\{([^\\}]*)\\})?$")
	
	var clean_regex: RegEx = RegEx.new()
	clean_regex.compile("\\{[^\\}]+\\}")
	
	for k in dict.keys():
		var val: Variant = dict[k]
		if typeof(val) == TYPE_STRING:
			var resolved_str: String = val
			var match_res: RegExMatch = ref_regex.search(val)
			
			if match_res:
				var ref_path: String = match_res.get_string(1)
				var extra_text: String = match_res.get_string(2)
				if _get_node_at_path(ref_path) != null:
					resolved_str = get_text(ref_path,params) + extra_text
			if not params.is_empty():
				resolved_str = resolved_str.format(params)
			dict[k] = clean_regex.sub(resolved_str,"",true)
		elif typeof(val) == TYPE_DICTIONARY:
			dict[k] = _resolve_dict_values(val,params)
	return dict


func get_dialog_keys(path: String, prefix: String = "D") -> PackedStringArray:
	var target_node: Variant = _get_node_at_path(path)
	var result: PackedStringArray = PackedStringArray()
	
	if typeof(target_node) == TYPE_DICTIONARY:
		for key in target_node.keys():
			if key.begins_with(prefix) and typeof(target_node[key]) == TYPE_DICTIONARY:
				result.append(key)
	
	return result


func get_aviable_localizations() -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	var dir: DirAccess = DirAccess.open(USER_LOC_DIR)
	
	if dir:
		dir.list_dir_begin()
		var file_name: String = dir.get_next()
		while file_name != "":
			if not dir.current_is_dir() and file_name.ends_with(".json"):
				result.append(file_name.get_basename())
			file_name = dir.get_next()
	
	
	return result


func sync_internal_localizations() -> void:
	if not DirAccess.dir_exists_absolute(USER_LOC_DIR):
		DirAccess.make_dir_recursive_absolute(USER_LOC_DIR)
		
	var res_dir: DirAccess = DirAccess.open(RES_LOC_DIR)
	if not res_dir:
		print("NO HAY CARPETA DE LOCALIZATION "+RES_LOC_DIR)
		return
	
	res_dir.list_dir_begin()
	var file_name: String = res_dir.get_next()
	
	while file_name != "":
		if not res_dir.current_is_dir() and file_name.ends_with(".json"):
			var src_path: String = RES_LOC_DIR + file_name
			var dst_path: String = USER_LOC_DIR + file_name
			
			var src_file: FileAccess = FileAccess.open(src_path,FileAccess.READ)
			if src_file:
				var content: String = src_file.get_as_text()
				var dst_file: FileAccess = FileAccess.open(dst_path,FileAccess.WRITE)
				if dst_file:
					dst_file.store_string(content)
		file_name = res_dir.get_next()
