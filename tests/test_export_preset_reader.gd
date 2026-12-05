extends Object

func test() -> Error:
	var current_dir := DirAccess.open('.').get_current_dir()

	var reader := ExportPresetReader.new()

	var read_presets := reader.read_export_presets()

	print_debug("Read presets: " + str(read_presets))

	var expected_presets := [
		ExportPreset.new(
			"Web",
			"Web",
			"universal",
			current_dir.path_join("/.export/web/index.html"),
		),
		ExportPreset.new(
			"Windows Desktop",
			"Windows Desktop",
			"x86_64",
			current_dir.path_join("/.export/windows/dummy.exe"),
		),
		ExportPreset.new(
			"Linux",
			"Linux",
			"x86_64",
			current_dir.path_join("/.export/linux/dummy.x86_64"),
		),
		ExportPreset.new(
			"Linux Non-Runnable",
			"Linux",
			"x86_64",
			current_dir.path_join("/.export/linux/dummy.x86_64"),
		),
		ExportPreset.new(
			"macOS",
			"macOS",
			"universal",
			current_dir.path_join("/.export/macos/dummy.app"),
		),
	]

	print_debug("Expected presets: " + str(expected_presets))

	if read_presets.size() != expected_presets.size():
		push_error("Read and expected preset counts do not match")
		return FAILED

	for read_preset in read_presets:
		var found := false
		for expected_preset in expected_presets:
			if read_preset.key() == expected_preset.key():
				found = true
		if not found:
			push_error("Could not find export preset in expected list: " + str(read_preset))
			return FAILED

	return OK
