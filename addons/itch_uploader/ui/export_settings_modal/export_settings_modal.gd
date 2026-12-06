@tool
extends Window
class_name ExportSettingsModal

signal export_accepted(selected_export_presets: Array[ExportPreset])

var export_presets: Array[ExportPreset] = []
var butler_runner: ButlerRunner
var local_settings_storage: LocalSettingsStorage

@onready var _butler_path_picker := %"ButlerPathPicker"
@onready var _butler_error_dialog := %"ButlerErrorDialog"
@onready var _export_preset_container := %"ExportPresetsContainer"
@onready var _no_presets_dialog := %"NoPresetsDialog"
@onready var _export_preset_warning := %"ExportPathWarningContainer"
@onready var _channel_name_warning := %"ChannelNameWarningContainer"

var _export_preset_checkboxes: Dictionary[Variant, CheckBox] = {}

func _ready():
	if is_part_of_edited_scene():
		return

	_butler_path_picker.path = local_settings_storage.read_butler_executable()

	var selected_presets := local_settings_storage.read_selected_export_presets()

	for preset in export_presets:
		var checkbox := CheckBox.new()
		checkbox.text = "{name} ({channel})".format(preset)
		if preset.name in selected_presets:
			checkbox.button_pressed = selected_presets[preset.name]
		else:
			checkbox.button_pressed = true
		checkbox.toggled.connect(_on_preset_checkbox_changed)
		_export_preset_checkboxes[preset.key()] = checkbox
		_export_preset_container.add_child(checkbox)

	_check_export_preset_conflicts()

func _on_close_requested():
	queue_free()

func _on_upload_button_pressed():
	_save_selected_presets()

	var butler_path: String = _butler_path_picker.path

	if not ButlerRunner.is_butler_executable_valid(butler_path):
		_butler_error_dialog.show()
		return

	local_settings_storage.save_butler_executable(butler_path)

	var selected_export_presets: Array[ExportPreset] = []
	for preset in export_presets:
		if preset.key() not in _export_preset_checkboxes:
			continue

		var checkbox := _export_preset_checkboxes[preset.key()]
		if not checkbox.button_pressed:
			continue

		selected_export_presets.append(preset)

	if selected_export_presets.is_empty():
		_no_presets_dialog.show()
		return

	hide()
	emit_signal("export_accepted", selected_export_presets)
	queue_free()

func _on_preset_checkbox_changed(_toggled_on: bool):
	_check_export_preset_conflicts()

func _check_export_preset_conflicts():
	_export_preset_warning.visible = false
	_channel_name_warning.visible = false

	for index_1 in range(len(export_presets)):
		var export_preset_1 := export_presets[index_1]
		if export_preset_1.key() not in _export_preset_checkboxes:
			continue
		var checkbox_1 := _export_preset_checkboxes[export_preset_1.key()]
		var export_dir_1 := export_preset_1.path.get_base_dir() + "/"

		if not checkbox_1.button_pressed:
			continue

		for index_2 in range(index_1 + 1, len(export_presets)):
			var export_preset_2 := export_presets[index_2]
			if export_preset_2.key() not in _export_preset_checkboxes:
				continue
			var checkbox_2 := _export_preset_checkboxes[export_preset_2.key()]
			var export_dir_2 := export_preset_2.path.get_base_dir() + "/"

			if not checkbox_2.button_pressed:
				continue

			if export_preset_1.channel == export_preset_2.channel:
				_channel_name_warning.visible = true

			if export_dir_1.begins_with(export_dir_2) or export_dir_2.begins_with(export_dir_1):
				_export_preset_warning.visible = true

func _save_selected_presets():
	var selected_presets: Dictionary[String, bool] = {}

	for preset in export_presets:
		var checkbox := _export_preset_checkboxes[preset.key()]
		selected_presets[preset.name] = checkbox.button_pressed

	local_settings_storage.save_selected_export_presets(selected_presets)
