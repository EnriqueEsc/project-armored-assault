extends Node
class_name Settings_Manager

static var INSTANCE: Settings_Manager = null
var running_time: float = 0

static var Vehicle_Material_Override: StandardMaterial3D = null
static var Vehicle_Material_Overlay: StandardMaterial3D = null
static var Building_Shader_Material = preload("res://Shaders/see_tank.gdshader")
#static var Building_Shader_Material = preload("res://Shaders/see_tank_exp.gdshader")
static var Folliage_Shader_Material = preload("res://Shaders/tree_wind.gdshader")

const SETTINGS_PATH = "user://settings.cfg"
var settings_file: ConfigFile = ConfigFile.new()

var current_tank_used_in_game: Tank_Data = null

var fullscreen: bool = false

var aim_3d: bool = true
var aim_guideline: bool = true
var aim_limited: bool = false
var third_person: bool = false
var use_csg: bool = false

var see_trough_buildings: bool = true
var max_effects: int = 30
var max_shake_strength: float = 0.2
var mouse_visible: bool = false

var enable_emmisions: bool = true

#var enable_mouse_assist: bool = true

enum Destruction_Effects_Mode {DISABLED, ON_BLOCK_ONLY, ON_BUILDING_ONLY, ALWAYS}
var destruction_effects_mode: Destruction_Effects_Mode = Destruction_Effects_Mode.ALWAYS

var move_type: Tank_player_controller.Move_Types = Tank_player_controller.Move_Types.AXIAL
var controller_aim: bool = false
var use_vibration: bool = false

enum Aim_Assist_Type {NONE, TO_CENTER, BOX}
var aim_assist_type: Aim_Assist_Type = Aim_Assist_Type.NONE

var vsync_enabled: bool = true

var use_animated_shaders: bool = true

var current_save: String = "user://test.json"

enum FlamableModes {DISABLED, INVISIBLE, ON_DIRECT_FIRE, ALL}
var flamable_mode: FlamableModes = FlamableModes.ALL

var folliage_density: int = 100
var max_active_fire: int = 1

var odds_start_fire_on_explosion: int = 100

var use_decals: bool = true

enum ShadowQuality{
	HARD = RenderingServer.SHADOW_QUALITY_HARD,
	VERY_LOW = RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW,
	LOW = RenderingServer.SHADOW_QUALITY_SOFT_LOW,
	MEDIUM = RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM,
	HIGH = RenderingServer.SHADOW_QUALITY_SOFT_HIGH,
	ULTRA = RenderingServer.SHADOW_QUALITY_SOFT_ULTRA
}

enum EnvQuality{
	VERY_LOW = RenderingServer.ENV_SSAO_QUALITY_VERY_LOW,
	LOW = RenderingServer.ENV_SSAO_QUALITY_LOW,
	MEDIUM = RenderingServer.ENV_SSAO_QUALITY_MEDIUM,
	HIGH = RenderingServer.ENV_SSAO_QUALITY_HIGH,
	ULTRA = RenderingServer.ENV_SSAO_QUALITY_ULTRA
}

enum SSRQuality{
	DISABLED = 0,
	LOW = 1,
	MEDIUM = 2,
	HIGH = 3
}

enum TextureFilterMode{
	NEAREST = RenderingServer.DECAL_FILTER_NEAREST,
	LINEAR = RenderingServer.DECAL_FILTER_LINEAR,
	NEAREST_MIPMAPS = RenderingServer.DECAL_FILTER_NEAREST_MIPMAPS,
	LINEAR_MIPMAPS = RenderingServer.DECAL_FILTER_LINEAR_MIPMAPS,
	NEAREST_ANISOTROPIC = RenderingServer.DECAL_FILTER_NEAREST_MIPMAPS_ANISOTROPIC,
	LINEAR_ANISOTROPIC = RenderingServer.DECAL_FILTER_LINEAR_MIPMAPS_ANISOTROPIC
}

enum MSAAMode{
	DISABLED = Viewport.MSAA_DISABLED,
	MSAA_2X = Viewport.MSAA_2X,
	MSAA_4X = Viewport.MSAA_4X,
	MSAA_8X = Viewport.MSAA_8X
}

enum ScreenSpaceAAMode{
	DISABLED = Viewport.SCREEN_SPACE_AA_DISABLED,
	FXAA = Viewport.SCREEN_SPACE_AA_FXAA
}

var fps_limit: int = Engine.max_fps
var directional_shadow_quality: ShadowQuality = 2
var positional_shadow_quality: ShadowQuality = 2
var shadow_atlas_size: int = 2048
var SSAO_quality: EnvQuality = 2
var SSIL_quality: EnvQuality = 2
var SSR_quality: SSRQuality = 1
var glow_upscale: bool = true
var decals_filter: TextureFilterMode = 3
var light_projectors_filter: TextureFilterMode = 3
var MSAA_3D: MSAAMode = 0
var MSAA_2D: MSAAMode = 0
var Screen_Space_AA: ScreenSpaceAAMode = 0

var active_language: String = "EN_US"


# CALLed when the node enters the scene tree for the first time.
func _ready() -> void:
	singleton()
	vsync_enabled = DisplayServer.window_get_vsync_mode(0) == DisplayServer.VSYNC_ENABLED
	Settings_Manager.INSTANCE.load_settings()
	
	initialize_materials()
	
	await get_tree().process_frame
	
	Save_File_Manager.INSTANCE.CURRENT_PATH = current_save
	if Save_File_Manager.INSTANCE.load_game():
		return
	Save_File_Manager.INSTANCE.save_game()
	Save_File_Manager.INSTANCE.load_game()


func singleton() -> void:
	if(Settings_Manager.INSTANCE != null):
		queue_free()
		return
	Settings_Manager.INSTANCE = self




func initialize_materials() -> void:
	var shader = ShaderMaterial.new()
	shader.shader = Building_Shader_Material
	Building_Shader_Material = shader as ShaderMaterial
	
	shader = ShaderMaterial.new()
	shader.shader = Folliage_Shader_Material
	shader.set_shader_parameter("base_color",Color.WHITE)
	shader.set_shader_parameter("tip_color",Color.WHITE)
	shader.set_shader_parameter("max_height",0.0)
	Folliage_Shader_Material = shader as ShaderMaterial
	
	Vehicle_Material_Overlay = StandardMaterial3D.new()
	Vehicle_Material_Override = StandardMaterial3D.new()
	
	Vehicle_Material_Override.metallic_specular = 0.0
	Vehicle_Material_Override.metallic = 0.0
	Vehicle_Material_Override.roughness = 0.0
	Vehicle_Material_Override.render_priority = 0
	Vehicle_Material_Override.stencil_mode = BaseMaterial3D.STENCIL_MODE_OUTLINE
	Vehicle_Material_Override.stencil_color = Color.BLACK
	#Vehicle_Material_Override.stencil_reference = 2
	
	Vehicle_Material_Overlay.transparency =BaseMaterial3D.TRANSPARENCY_ALPHA
	Vehicle_Material_Overlay.render_priority = 1
	#Vehicle_Material_Overlay.stencil_outline_thickness = 0.3
	Vehicle_Material_Overlay.albedo_color.a = 0.0
	#Vehicle_Material_Overlay.stencil_reference = 2
	if Settings_Manager.INSTANCE.enable_emmisions:
		#Vehicle_Material_Overlay.emission_enabled = true
		Vehicle_Material_Overlay.emission = Color.ORANGE
		Vehicle_Material_Overlay.albedo_color = Color.BLACK
		#Vehicle_Material_Overlay.emission_energy_multiplier = 10.0
		var noise_texture = NoiseTexture2D.new()
		noise_texture.seamless = true
		noise_texture.noise = FastNoiseLite.new()
		var ramp = Gradient.new()
		ramp.add_point(0.0,Color.from_rgba8(0,0,0,0))
		ramp.add_point(0.5,Color.from_rgba8(0,0,0,255))
		ramp.add_point(1.0,Color.WHITE)
		noise_texture.color_ramp = ramp
		Vehicle_Material_Overlay.albedo_color = Color.from_rgba8(255,155,50,255)
		Vehicle_Material_Overlay.albedo_texture = noise_texture
		
		Vehicle_Material_Overlay.albedo_color.a = 0.0
				


func save_settings() -> void:
	settings_file.set_value("Video","fullscreen",fullscreen)
	settings_file.set_value("Game","aim_3d",aim_3d)
	settings_file.set_value("Game","aim_guideline",aim_guideline)
	settings_file.set_value("Game","aim_limited",aim_limited)
	settings_file.set_value("Game","third_person",third_person)
	settings_file.set_value("Game","use_csg",use_csg)
	settings_file.set_value("Game","see_trough_buildings",see_trough_buildings)
	settings_file.set_value("Game","max_shake_strength",max_shake_strength)
	settings_file.set_value("Game","max_effects",max_effects)
	settings_file.set_value("Game","mouse_visible",mouse_visible)
	settings_file.set_value("Controls","controller_aim",controller_aim)
	settings_file.set_value("Controls","move_type",move_type)
	settings_file.set_value("Video","enable_emmisions",enable_emmisions)
	#settings_file.set_value("Game","enable_mouse_assist",enable_mouse_assist)
	settings_file.set_value("Game","aim_assist_type",aim_assist_type)
	settings_file.set_value("Game","destruction_effects_mode",destruction_effects_mode)
	settings_file.set_value("Controls","use_vibration",use_vibration)
	settings_file.set_value("Video","vsync_enabled",vsync_enabled)
	
	settings_file.set_value("Game","flamable_mode",flamable_mode)
	settings_file.set_value("Video","folliage_density",folliage_density)
	settings_file.set_value("Video","use_animated_shaders",use_animated_shaders)
	settings_file.set_value("Video","use_decals",use_decals)
	settings_file.set_value("Game","max_active_fire",max_active_fire)
	settings_file.set_value("Game","odds_start_fire_on_explosion",odds_start_fire_on_explosion)
	
	
	settings_file.set_value("Game","active_language",active_language)
	
	
	settings_file.set_value("Video_Advanced","fps_limit",fps_limit)
	settings_file.set_value("Video_Advanced","directional_shadow_quality",directional_shadow_quality)
	settings_file.set_value("Video_Advanced","positional_shadow_quality",positional_shadow_quality)
	settings_file.set_value("Video_Advanced","shadow_atlas_size",shadow_atlas_size)
	settings_file.set_value("Video_Advanced","SSAO_quality",SSAO_quality)
	settings_file.set_value("Video_Advanced","SSIL_quality",SSIL_quality)
	settings_file.set_value("Video_Advanced","SSR_quality",SSR_quality)
	settings_file.set_value("Video_Advanced","glow_upscale",glow_upscale)
	settings_file.set_value("Video_Advanced","decals_filter",decals_filter)
	settings_file.set_value("Video_Advanced","light_projectors_filter",light_projectors_filter)
	settings_file.set_value("Video_Advanced","MSAA_3D",MSAA_3D)
	settings_file.set_value("Video_Advanced","MSAA_2D",MSAA_2D)
	settings_file.set_value("Video_Advanced","Screen_Space_AA",Screen_Space_AA)
	
	settings_file.save(SETTINGS_PATH)
	print("SETTINGS GUARDADOS")
	print(settings_file,settings_file.get_value("Video","fullscreen",fullscreen))
	apply_settings()
	
func load_settings() -> void:
	if settings_file.load(SETTINGS_PATH) == OK:
		print("existe")
		fullscreen = settings_file.get_value("Video","fullscreen",fullscreen)
		aim_3d = settings_file.get_value("Game","aim_3d",aim_3d)
		aim_guideline = settings_file.get_value("Game","aim_guideline",aim_guideline)
		aim_limited = settings_file.get_value("Game","aim_limited",aim_limited)
		third_person = settings_file.get_value("Game","third_person",third_person)
		use_csg = settings_file.get_value("Game","use_csg",use_csg)
		see_trough_buildings = settings_file.get_value("Game","see_trough_buildings",see_trough_buildings)
		max_shake_strength = settings_file.get_value("Game","max_shake_strength",max_shake_strength)
		max_effects = settings_file.get_value("Game","max_effects",max_effects)
		
		destruction_effects_mode = settings_file.get_value("Game","destruction_effects_mode",destruction_effects_mode)
		
		
		#enable_mouse_assist = settings_file.get_value("Game","enable_mouse_assist",enable_mouse_assist)
		
		aim_assist_type = settings_file.get_value("Game","aim_assist_type",aim_assist_type)
		
		enable_emmisions = settings_file.get_value("Video","enable_emmisions",enable_emmisions)
		
		mouse_visible = settings_file.get_value("Game","mouse_visible",mouse_visible)
		
		controller_aim = settings_file.get_value("Controls","controller_aim",controller_aim)
		move_type = settings_file.get_value("Controls","move_type",move_type)
		use_vibration = settings_file.get_value("Controls","use_vibration",use_vibration)
		
		vsync_enabled = settings_file.get_value("Video","vsync_enabled",vsync_enabled)
		
	
		flamable_mode = settings_file.get_value("Game","flamable_mode",flamable_mode)
		folliage_density = settings_file.get_value("Video","folliage_density",folliage_density)
		use_animated_shaders = settings_file.get_value("Video","use_animated_shaders",use_animated_shaders)
		use_decals = settings_file.get_value("Video","use_decals",use_decals)
		max_active_fire = settings_file.get_value("Game","max_active_fire",max_active_fire)
		
		odds_start_fire_on_explosion = settings_file.get_value("Game","odds_start_fire_on_explosion",odds_start_fire_on_explosion)
		
		
		
		
		
		
		active_language = settings_file.get_value("Game","active_language",active_language)
		
		
		fps_limit = settings_file.get_value("Video_Advanced","fps_limit",fps_limit)
		directional_shadow_quality = settings_file.get_value("Video_Advanced","directional_shadow_quality",directional_shadow_quality)
		positional_shadow_quality = settings_file.get_value("Video_Advanced","positional_shadow_quality",positional_shadow_quality)
		shadow_atlas_size = settings_file.get_value("Video_Advanced","shadow_atlas_size",shadow_atlas_size)
		SSAO_quality = settings_file.get_value("Video_Advanced","SSAO_quality",SSAO_quality)
		SSIL_quality = settings_file.get_value("Video_Advanced","SSIL_quality",SSIL_quality)
		SSR_quality = settings_file.get_value("Video_Advanced","SSR_quality",SSR_quality)
		glow_upscale = settings_file.get_value("Video_Advanced","glow_upscale",glow_upscale)
		decals_filter = settings_file.get_value("Video_Advanced","decals_filter",decals_filter)
		light_projectors_filter = settings_file.get_value("Video_Advanced","light_projectors_filter",light_projectors_filter)
		MSAA_3D = settings_file.get_value("Video_Advanced","MSAA_3D",MSAA_3D)
		MSAA_2D = settings_file.get_value("Video_Advanced","MSAA_2D",MSAA_2D)
		Screen_Space_AA = settings_file.get_value("Video_Advanced","Screen_Space_AA",Screen_Space_AA)
		
		
		
		
		apply_settings()
	else:
		print("no existe")
		save_settings()


func apply_settings() -> void:
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	
	if vsync_enabled:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	
	RenderingServer.global_shader_parameter_set("animated_shaders", use_animated_shaders)
	Engine.max_fps = fps_limit
	
	RenderingServer.directional_soft_shadow_filter_set_quality(int(directional_shadow_quality))
	RenderingServer.positional_soft_shadow_filter_set_quality(int(positional_shadow_quality))
	RenderingServer.directional_shadow_atlas_set_size(shadow_atlas_size, true)
	RenderingServer.environment_set_ssao_quality(int(SSAO_quality), true, 0.5, 2, 50.0, 300.0)
	RenderingServer.environment_set_ssil_quality(int(SSIL_quality), true, 0.5, 4, 50.0, 300.0)
	RenderingServer.environment_glow_set_use_bicubic_upscale(glow_upscale)
	RenderingServer.decals_set_filter(int(decals_filter))
	RenderingServer.light_projectors_set_filter(int(light_projectors_filter))
	
	LocalizationManager.load_localization(active_language)
	
	apply_SSR()
	
	var vp: Viewport = get_viewport()
	if not vp:
		return
	vp.msaa_3d = int(MSAA_3D)
	vp.msaa_2d = int(MSAA_2D)
	vp.screen_space_aa = int(Screen_Space_AA)


func apply_SSR() -> void:
	RenderingServer.environment_set_ssr_half_size(SSR_quality == SSRQuality.LOW or SSR_quality == SSRQuality.MEDIUM)
	
	var world_env: WorldEnvironment = get_tree().get_first_node_in_group("world_env")
	if world_env and world_env.environment:
		var env: Environment = world_env.environment
		match SSR_quality:
			SSRQuality.DISABLED:
				env.ssr_enabled = false
			SSRQuality.LOW:
				env.ssr_enabled= true
				env.ssr_max_steps = 16
			SSRQuality.MEDIUM:
				env.ssr_enabled= true
				env.ssr_max_steps = 32
			SSRQuality.LOW:
				env.ssr_enabled= true
				env.ssr_max_steps = 65
