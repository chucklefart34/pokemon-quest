extends Control

# Draw once per tile, leaving the entire underlying button available for touch.
var gem = []
var state = ""
var threshold = 0
var selected = false
var face_font: Font

func display(value,mode,mark,goal,font):
	gem = value
	state = mode
	selected = mark
	threshold = goal
	face_font = font
	queue_redraw()

func polygon(coords,tint):
	draw_colored_polygon(PackedVector2Array(coords),tint)

func caption(value,x,y,w,tint,points=13):
	draw_string(face_font,Vector2(x,y),value,HORIZONTAL_ALIGNMENT_CENTER,w,points,tint)

func _draw():
	var ink = Color("#103e49")
	var cream = Color("#fff8dc")
	var mint = ink if selected else Color("#80ead5")
	var muted = Color("#92c4cb")
	if state=="locked":
		draw_arc(Vector2(16,27),6,PI,TAU,10,muted,3,true)
		draw_rect(Rect2(7,27,18,13),muted)
		draw_rect(Rect2(15,31,3,6),ink)
		caption(str(threshold),29,29,52,muted,15)
		caption("wins",29,44,52,muted,11)
		return
	if state=="open":
		draw_rect(Rect2(32,26,24,6),mint)
		draw_rect(Rect2(41,17,6,24),mint)
		return
	if state!="gem":
		return
	var hp = int(gem[0])
	var atk = int(gem[1])
	var dual = hp>0 and atk>0
	var tint = Color("#a884ef") if dual else (Color("#46baf1") if hp>0 else Color("#ff785b"))
	var edge = [Vector2(6,19),Vector2(14,11),Vector2(32,11),Vector2(40,19),Vector2(40,40),Vector2(32,48),Vector2(14,48),Vector2(6,40)]
	polygon(edge,tint.darkened(0.39))
	polygon([edge[0],edge[1],edge[2],edge[3],Vector2(34,24),Vector2(12,24)],tint.lightened(0.52))
	polygon([Vector2(12,18),Vector2(34,18),Vector2(34,40),Vector2(12,40)],tint)
	polygon([edge[0],Vector2(12,18),Vector2(12,40),edge[7]],tint.lightened(0.19))
	if dual:
		polygon([Vector2(23,20),Vector2(26,26),Vector2(32,29),Vector2(26,32),Vector2(23,38),Vector2(20,32),Vector2(14,29),Vector2(20,26)],cream)
	elif hp>0:
		polygon([Vector2(15,24),Vector2(20,24),Vector2(23,27),Vector2(26,24),Vector2(31,24),Vector2(31,29),Vector2(23,37),Vector2(15,29)],cream)
	else:
		polygon([Vector2(23,20),Vector2(32,30),Vector2(26,30),Vector2(26,37),Vector2(20,37),Vector2(20,30),Vector2(14,30)],cream)
	var text_color = ink if selected else cream
	if dual:
		caption("HP+%d" % hp,40,25,46,text_color,10)
		caption("ATK+%d" % atk,40,43,46,text_color,10)
	else:
		caption("HP" if hp else "ATK",40,25,46,text_color,11)
		caption("+%d" % (hp if hp else atk),40,43,46,text_color,14)
