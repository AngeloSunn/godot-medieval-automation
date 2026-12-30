class_name MillSettings
extends Resource
## What a kind of mill makes, how fast, and what it needs.

@export var takes: FloatingItems.Kind = FloatingItems.Kind.LOG
@export var gives: FloatingItems.Kind = FloatingItems.Kind.PLANK
## The wheel turns while the water beside it stands at least this high.
@export var needed_level: WaterSettings.Level = WaterSettings.Level.MIDDLE
@export var seconds_per_item: float = 3.0
## How many it gives for each one that it takes.
@export var yield_per_item: int = 2

@export_group("Mill hand")
@export var cells_per_second: float = 1.0
## To pull an item out of the water.
@export var hook_seconds: float = 1.0
## To put something into the machine, to take it out, and to throw it into the water.
@export var handle_seconds: float = 0.5
## Where they stand at the bank and at the machine, in cells from the middle of the building:
## first towards the near end, then towards the water.
@export var bank_spot: Vector2 = Vector2(1.0, 0.66)
@export var machine_spot: Vector2 = Vector2(1.02, -0.35)
