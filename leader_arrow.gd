extends Control

# Draw in HUD space so the arrow keeps its silhouette at any camera distance.
func _draw():
	var border = PackedVector2Array([Vector2(-9,-31),Vector2(9,-31),Vector2(9,-20),Vector2(19,-20),Vector2(0,1),Vector2(-19,-20),Vector2(-9,-20)])
	var fill = PackedVector2Array([Vector2(-5,-27),Vector2(5,-27),Vector2(5,-16),Vector2(11,-16),Vector2(0,-4),Vector2(-11,-16),Vector2(-5,-16)])
	draw_colored_polygon(border,Color("#06323b"))
	draw_colored_polygon(fill,Color("#ffcc43"))
	draw_rect(Rect2(-5,-27,10,4),Color("#fff5ad"))
