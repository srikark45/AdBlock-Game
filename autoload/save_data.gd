extends Node
## Stores best time and rank per level. Web exports keep user:// in the browser (IndexedDB).

const SAVE_PATH := "user://save.json"

var data := {"levels": {}}

func _ready() -> void:
	load_data()

func load_data() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var parsed = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary and parsed.has("levels"):
		data = parsed

func save_data() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(data))

func get_best_time(level: String) -> float:
	return data["levels"].get(level, {}).get("best_time", -1.0)

func get_best_rank(level: String) -> String:
	return data["levels"].get(level, {}).get("rank", "")

func get_setting(key: String, default):
	return data.get("settings", {}).get(key, default)

func set_setting(key: String, value) -> void:
	if not data.has("settings"):
		data["settings"] = {}
	data["settings"][key] = value
	save_data()

## Returns true if this run is a new best.
func record_result(level: String, time: float, rank: String) -> bool:
	var best := get_best_time(level)
	var is_record := best < 0.0 or time < best
	if is_record:
		data["levels"][level] = {"best_time": time, "rank": rank}
		save_data()
	return is_record
