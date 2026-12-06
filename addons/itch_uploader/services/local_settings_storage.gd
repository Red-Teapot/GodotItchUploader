@tool
extends RefCounted
class_name LocalSettingsStorage

var _file_path: String
var _file := ConfigFile.new()

func _init(file_path: String = "addons/itch_uploader/local_settings.cfg"):
	_file_path = file_path

func save_selected_export_presets(selected_presets: Dictionary[String, bool]):
	_file.clear()
	_file.load(_file_path)

	_file.set_value("export", "selected_presets", selected_presets)

	_file.save(_file_path)

const EMPTY_SELECTED_EXPORT_PRESETS: Dictionary[String, bool] = {}
func read_selected_export_presets() -> Dictionary[String, bool]:
	_file.clear()
	_file.load(_file_path)

	return _file.get_value("export", "selected_presets", EMPTY_SELECTED_EXPORT_PRESETS)

func save_butler_executable(butler_executable: String):
	_file.clear()
	_file.load(_file_path)

	_file.set_value("butler", "executable", butler_executable)

	_file.save(_file_path)

func read_butler_executable() -> String:
	_file.clear()
	_file.load(_file_path)

	return _file.get_value("butler", "executable", "")
