class_name GridLine
extends RefCounted
## Straight lines on the grid, for rivers and for digging with a fast mouse.


## Every cell from one to the other, both included. Each one shares a side with the next.
static func between(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var size: Vector2i = (to - from).abs()
	var step: Vector2i = (to - from).sign()
	var done: Vector2i = Vector2i.ZERO
	var cells: Array[Vector2i] = [from]
	while done != size:
		if (1 + 2 * done.x) * size.y < (1 + 2 * done.y) * size.x:
			done.x += 1
		else:
			done.y += 1
		cells.append(from + done * step)
	return cells
