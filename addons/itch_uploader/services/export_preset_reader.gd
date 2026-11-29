@tool
extends RefCounted
class_name ExportPresetReader

var _dir_access := DirAccess.open('.')

func read_export_presets() -> Array[ExportPreset]:
	var export_presets := ConfigFile.new()
	var error := export_presets.load("res://export_presets.cfg")
	if error != OK:
		push_error("Could not load export_presets.cfg: " + error_string(error))
		return []
	
	var godot_version := Engine.get_version_info()
	var godot_version_number: int = godot_version.hex
	
	if godot_version_number < 0x040400:
		push_error("Unsupported Godot version: " + godot_version.string)
		return []
	else:
		return _parse_export_presets(export_presets)

func _parse_export_presets(export_presets: ConfigFile) -> Array[ExportPreset]:
	var project_dir := _dir_access.get_current_dir()
	
	var presets: Array[ExportPreset] = []
	
	for section in export_presets.get_sections():
		if not section.begins_with("preset."):
			continue
		if section.ends_with(".options"):
			continue
		
		var platform = export_presets.get_value(section, "platform")
		if not platform:
			continue
		
		var name = export_presets.get_value(section, "name")
		var architecture = export_presets.get_value(section + ".options", "binary_format/architecture", "universal")
		var export_path = project_dir.path_join(export_presets.get_value(section, "export_path"))
		
		presets.append(ExportPreset.new(
			name,
			platform,
			architecture,
			export_path,
		))
	
	return presets
