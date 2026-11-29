@tool
extends RefCounted
class_name ExportPreset

var name: String
var platform: String
var architecture: String
var path: String

func _init(name: String, platform: String, architecture: String, path: String):
	self.name = name
	self.platform = platform
	self.architecture = architecture
	self.path = path

func _to_string() -> String:
	return "<ExportPreset name=\"{name}\" platform=\"{platform}\" architecture=\"{architecture}\" path=\"{path}\">".format(self)

func equals(other: ExportPreset) -> bool:
	return self.name == other.name \
		and self.platform == other.platform \
		and self.architecture == other.architecture \
		and self.path == other.path
