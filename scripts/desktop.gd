extends Node
## Desktop build (Windows / Linux download) settings, tuned for a mid-range
## discrete card (target: Radeon RX 5600 XT, 6 GB, 16 GB RAM) on the full
## Vulkan renderer. Does nothing in the browser or in headless tests.
##   * Starts in borderless fullscreen at the monitor's resolution, synced to
##     its refresh rate; F11 / Alt+Enter switches to a window (remembered).
##   * HIGH graphics on the full renderer: 4x MSAA, softer shadows, finer
##     ambient occlusion (the scene is simple boxes, so the card has room).

const SETTINGS_PATH := "user://settings.cfg"
const MSAA_HIGH := Viewport.MSAA_4X

var active := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS     # F11 works on pause screens too
	active = OS.has_feature("template") and not OS.has_feature("web") \
			and DisplayServer.get_name() != "headless"
	if not active:
		return
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)
	_set_fullscreen(bool(cfg.get_value("display", "fullscreen", true)))
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	Engine.max_fps = 0
	if is_full_renderer():
		RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM)
		RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM)
		RenderingServer.directional_shadow_atlas_set_size(4096, true)
		RenderingServer.environment_set_ssao_quality(RenderingServer.ENV_SSAO_QUALITY_HIGH, true, 0.5, 2, 50.0, 300.0)
		get_viewport().msaa_3d = MSAA_HIGH


## Forward+ (Vulkan / D3D12), not the LowEnd launcher's compatibility renderer.
static func is_full_renderer() -> bool:
	return RenderingServer.get_current_rendering_method() in ["forward_plus", "mobile"]


## MSAA for HIGH graphics: 4x on the desktop's full renderer, 2x elsewhere.
static func msaa_high() -> Viewport.MSAA:
	if OS.has_feature("template") and not OS.has_feature("web") and is_full_renderer():
		return MSAA_HIGH
	return Viewport.MSAA_2X


func _unhandled_input(event: InputEvent) -> void:
	if not active or not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var k := event as InputEventKey
	if k.keycode == KEY_F11 or (k.keycode == KEY_ENTER and k.alt_pressed):
		var full := DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_WINDOWED
		_set_fullscreen(not full)
		var cfg := ConfigFile.new()
		cfg.load(SETTINGS_PATH)     # keep everything else in it
		cfg.set_value("display", "fullscreen", not full)
		cfg.save(SETTINGS_PATH)
		get_viewport().set_input_as_handled()


func _set_fullscreen(on: bool) -> void:
	if on:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_size(Vector2i(1600, 900))
		var screen := DisplayServer.screen_get_size()
		DisplayServer.window_set_position((screen - Vector2i(1600, 900)) / 2)
