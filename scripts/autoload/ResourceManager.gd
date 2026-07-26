extends Node
## Async resource loader, memory caching coordinator, and resource lifecycle manager.
##
## Architectural role: Centralized asset loading and caching system.

## Signals
signal resource_loaded(path: String, resource: Resource)
signal resource_load_failed(path: String)

## Cache Storage
var _resource_cache: Dictionary = {}


func _ready() -> void:
	pass


## Initializes the ResourceManager foundation.
func initialize() -> void:
	print("[ResourceManager] Initialized successfully.")


## Synchronously retrieves or loads a resource from cache.
func get_resource(path: String) -> Resource:
	if _resource_cache.has(path):
		return _resource_cache[path]
	
	if not ResourceLoader.exists(path):
		push_error("[ResourceManager] Resource path does not exist: %s" % path)
		resource_load_failed.emit(path)
		return null
	
	var res: Resource = ResourceLoader.load(path)
	if res:
		_resource_cache[path] = res
		resource_loaded.emit(path, res)
	else:
		resource_load_failed.emit(path)
	
	return res


## Preloads a list of resource paths into memory cache.
func preload_resources(paths: Array[String]) -> void:
	for path in paths:
		get_resource(path)


## Clears unreferenced or all cached resources to free memory.
func clear_cache() -> void:
	_resource_cache.clear()
	print("[ResourceManager] Resource cache cleared.")
