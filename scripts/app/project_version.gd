class_name ProjectVersion
extends RefCounted
## Runtime presentation derives from the project configuration, including its title.
static func number() -> String:
	return str(ProjectSettings.get_setting("application/config/version", "")).trim_suffix("-dev")

static func display() -> String:
	return "v%s - %s" % [number(), ProjectSettings.get_setting("application/config/version_title", "Turbo Riot")]
