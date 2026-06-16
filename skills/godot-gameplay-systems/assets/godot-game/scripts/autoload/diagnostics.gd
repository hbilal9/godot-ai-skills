extends Node
## Diagnostics singleton (autoload). The Game publishes a per-frame snapshot here so
## QA tooling and debug overlays can read live state without reaching into the scene
## tree. Mirrors the original window.__GAME_DIAGNOSTICS__ channel.

var snapshot: Dictionary = {}

func write_json(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(snapshot, "\t"))
		file.close()
