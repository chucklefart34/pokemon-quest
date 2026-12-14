extends Control

# Each ingredient uses its own ten-pixel silhouette and a three-tone rind.
const SPRITES = [
	["...l..g...","..ggllgg..","...gllg...",".ddggggdd.","dwhmmmmhmd","dhmmhmmmmd","dmhmmmhmd.",".dmmhmmd..","..dmmmd...","...ddd...."],
	[".....gg...","......lg..",".....gllg.","....dmmmd.","....dhmmd.","...dwhmmd.","..dhmmmd..","ddmmmmd...","dmmddd....",".dd......."],
	["......ggg.",".....gll..","....ddddd.","..ddwhmmd.","..dwhmmmmd",".dhmmmmmd.",".dmmmmmd..",".dmmddd...","..dd......",".........."],
	["....lg....","..gllgg...","...ggg....","..ddddd...",".dwhmhmd..","dhmmmmmmd.","dmmmddmmd.","dmmmdmmmd.",".ddmmmmdd.","...dddd..."],
	["....gg....","..g..lg...",".glglllg..","..ggggg...",".ddmhdmdd.","dhmdhmdhmd","dmmmdmmmd.","dhmdhmdhmd",".ddmhmmdd.","...dddd..."],
	["....glg...","..ggllgg..","...gggg...",".ddmmmmdd.","dmhhwhhmmd","dmmhwhmmmd","dmwwwwwhmd","dmmhwhmmmd",".ddmhmmdd.","...dddd..."]
]
const BASE = ["#ff648b","#f65a34","#ffe04c","#539aff","#7ed669","#f9b643"]
const DEEP = ["#ac2859","#a12d30","#d8881a","#334bad","#297958","#c56520"]
var flavor = -1

func set_flavor(index):
	if flavor != index:
		flavor = index
		queue_redraw()

func _draw():
	if flavor<0:
		return
	var color = Color(BASE[flavor])
	var palette = {"m":color,"h":color.lightened(0.48),"w":Color("#fffde1"),"d":Color(DEEP[flavor]),"l":Color("#a6ed68"),"g":Color("#278e60")}
	var unit = maxf(1,floorf(minf(size.x,size.y)/10))
	var start = ((size-Vector2.ONE*10*unit)*0.5).floor()
	for y in range(10):
		for x in range(10):
			var pixel = SPRITES[flavor][y][x]
			if pixel!=".":
				draw_rect(Rect2(start+Vector2(x,y)*unit,Vector2.ONE*unit),palette[pixel])
