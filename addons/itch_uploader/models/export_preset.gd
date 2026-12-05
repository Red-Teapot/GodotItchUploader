@tool
extends RefCounted
class_name ExportPreset

var name: String
var platform: String
var architecture: String
var path: String
var channel: Variant

func _init(name: String, platform: String, architecture: String, path: String, channel: Variant = null):
	self.name = name
	self.platform = platform
	self.architecture = architecture
	self.path = path
	self.channel = channel

func _to_string() -> String:
	return "<ExportPreset name=\"{name}\" platform=\"{platform}\" architecture=\"{architecture}\" path=\"{path}\" channel=\"{channel}\">".format(self)

func key() -> Variant:
	return to_string()
