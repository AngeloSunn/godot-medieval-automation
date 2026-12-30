class_name StorehouseSettings
extends Resource
## What storehouses take out of the water, how fast, and how many they hold.

@export var kinds: Array[FloatingItems.Kind] = [FloatingItems.Kind.PLANK, FloatingItems.Kind.FLOUR]
## For each kind.
@export var capacity: int = 40
@export var seconds_per_item: float = 1.25
