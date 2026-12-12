extends Control

var kind = 0
const PIXELS = [
	["...s.ll","...sl..",".rrrrr.","rwwrrrr","rrrrrrr","rdddddr",".ddddd."],
	["..bbb..",".bwwwb.","bbbbbbb",".wbbbd.",".wbbdd.","..bbd..","...d..."],
	[".l...l.","..lll..","..yyy..",".ywyyy.",".yyyyy.",".dyyyd.","..ddd.."],
	[".llllll",".l....l","ll.ww.l","ll....l","lllllll","d....d.","dddddd."]
]
const COLORS = {"s":Color("#b98550"),"l":Color("#79e2b6"),"r":Color("#ff796c"),"b":Color("#80d7ff"),"y":Color("#ffcd51"),"w":Color("#fff4ce")}
const SHADE = [Color("#d84f5b"),Color("#4295da"),Color("#e29234"),Color("#49b29e")]

func _draw():
	for y in range(7):
		for x in range(7):
			var key = PIXELS[kind][y][x]
			if key != ".":
				draw_rect(Rect2(x*4,y*4,4,4),COLORS.get(key,SHADE[kind]))
