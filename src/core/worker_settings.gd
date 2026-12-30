class_name WorkerSettings
extends Resource
## How fast people work, and how far they go.

## How far from their building they work, in cells.
@export var reach: float = 8.0
@export var cells_per_second: float = 1.2
## For one tree, or one patch of grain.
@export var work_seconds: float = 4.0
@export var throw_seconds: float = 0.5
@export var rest_seconds: float = 1.5
