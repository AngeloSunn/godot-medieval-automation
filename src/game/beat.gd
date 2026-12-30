class_name Beat
extends RefCounted
## The clock for everything that moves on the map. Water, items, people and machines all change
## their picture and their place on the same beat, so that nothing looks smoother than the rest.
## How long a movement takes should be a whole number of beats for each of its pictures.

const PER_SECOND: int = 12
## Keeps rounding errors from showing a picture twice.
const EARLY: float = 0.1


## The number of beats in this time.
static func count(seconds: float) -> int:
	return floori(seconds * PER_SECOND + EARLY)


## Which picture to show when this much of a movement is done, from 0 to 1.
static func picture(progress: float, pictures: int) -> int:
	return mini(floori(progress * pictures + EARLY), pictures - 1)
