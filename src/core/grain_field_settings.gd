class_name GrainFieldSettings
extends Resource
## How fast grain grows, and how its farmer works.

@export var seconds_to_ripen: float = 60.0
@export var farmer: WorkerSettings = WorkerSettings.new()
