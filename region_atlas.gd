extends Control

# Route coordinates are in a 700 x 375 canvas. Breaks form sea crossings.
const ROUTES = [
	[[67,295],[126,270],[103,211],[49,176],[68,111],[131,91],[188,61],[248,88],[303,65],[363,92],[431,70],[498,64],[562,93],[628,76],[652,139],[591,177],[612,237],[563,295],[488,305],[423,273],[356,302],[291,270],[243,206],[307,171],[380,186]],
	[[633,295],[569,315],[509,283],[456,237],[521,198],[587,215],[634,163],[605,98],[546,63],[489,95],[425,77],[362,104],[304,72],[241,53],[177,87],[104,63],[51,115],[90,171],[159,157],[215,200],[165,257],[105,309],[198,319],[303,271],[369,222]],
	[[59,253],[126,290],[187,263],[222,199],[161,160],[95,183],[65,107],[134,69],[211,86],[283,65],[348,87],[412,60],[478,91],[532,137],[609,109],[650,174],[590,219],[523,201],[467,164],[406,197],[338,173],[313,243],[372,288],[455,275],[565,310]],
	[[366,310],[296,286],[233,313],[164,273],[92,298],[50,236],[116,199],[84,135],[143,94],[213,65],[276,108],[231,171],[291,211],[353,168],[414,213],[474,174],[534,211],[490,271],[560,305],[628,266],[650,195],[614,130],[549,83],[480,62],[409,88]],
	[[70,309],[131,277],[90,219],[57,148],[110,91],[181,64],[235,112],[224,182],[197,247],[258,293],[331,315],[405,287],[474,312],[533,262],[599,300],[651,242],[591,195],[640,128],[575,77],[506,62],[446,107],[480,175],[410,218],[348,175],[344,101]],
	[[350,306],[280,280],[225,233],[151,255],[78,291],[51,215],[113,173],[178,153],[132,88],[210,62],[273,104],[351,64],[428,103],[500,63],[571,87],[649,132],[582,168],[637,221],[580,285],[514,257],[456,297],[432,230],[490,172],[412,160],[349,189]],
	[[54,246],[113,292],[170,254],[116,201],[57,164],[78,92],[147,64],[216,91],[264,143],[196,165],[253,237],[290,303],[361,282],[401,222],[345,180],[333,105],[394,54],[460,90],[495,155],[554,112],[621,81],[650,159],[598,216],[635,287],[542,302]],
	[[264,317],[195,293],[120,315],[64,262],[126,217],[193,225],[252,183],[314,228],[371,278],[437,314],[513,287],[582,309],[644,260],[584,215],[514,196],[457,233],[404,175],[470,119],[551,130],[608,78],[493,54],[410,80],[329,124],[257,98],[323,49]],
	[[352,315],[279,296],[206,313],[138,278],[70,296],[53,221],[117,188],[67,125],[130,76],[199,111],[253,60],[322,82],[391,50],[454,94],[521,62],[594,93],[648,146],[584,182],[634,249],[578,303],[508,270],[452,312],[419,245],[352,217],[290,172]]
]
const REGIONS = ["Kanto","Johto","Hoenn","Sinnoh","Unova","Kalos","Alola","Galar","Paldea"]
# Sea, lowland, upland, canopy, island breaks
const STYLES = [
	["#298ca8","#a1d878","#66b96c","#277e5d",[]],
	["#477f9a","#e4c873","#d99252","#a74738",[22]],
	["#1178ac","#81d9a4","#42ad83","#146c61",[13,16,22,24]],
	["#547f9d","#d5e9e3","#8dbcb6","#396e76",[]],
	["#365f81","#a6bec2","#709c96","#345168",[6,10,16,21]],
	["#678fc6","#d6d986","#9cbe71","#95588e",[]],
	["#139db1","#b4e67c","#73c76f","#16755a",[5,10,15,19,23]],
	["#476e8a","#aabb79","#709765","#464964",[13,20]],
	["#287c91","#efc077","#d98552","#94473b",[]]
]
var region = 1
var cleared = 0

func point(index):
	var pair = ROUTES[region-1][index]
	return Vector2(pair[0],pair[1])

func ridge(at: Vector2, width: float, shade: Color):
	var peak = at+Vector2(0,-width*1.24)
	var left = at-Vector2(width,0)
	var right = at+Vector2(width,0)
	draw_colored_polygon(PackedVector2Array([left,peak,right]),shade)
	draw_colored_polygon(PackedVector2Array([at,peak,right]),shade.darkened(0.28))
	draw_colored_polygon(PackedVector2Array([peak.lerp(left,0.4),peak,peak.lerp(right,0.4)]),Color("#fffae1"))

func _draw():
	var style = STYLES[region-1]
	var sea = Color(style[0])
	var forest = Color(style[3])
	draw_rect(Rect2(Vector2.ZERO,size),sea)
	for i in range(90):
		var ripple = Vector2((i*103+region*31)%700,(i*47)%375)
		draw_line(ripple,ripple+Vector2(8+i%12,0),sea.lightened(0.18),2)
	# Concentric shores, sand, grass and high ground.
	for layer in [[69,sea.lightened(0.25)],[60,Color("#ffe3a0")],[54,Color(style[1])],[37,Color(style[2])]]:
		for i in range(25):
			var p = point(i)
			var radius = layer[0]+sin(i*4.1+region)*7
			if i>0 and not style[4].has(i):
				draw_line(point(i-1),p,layer[1],layer[0]*1.52,true)
			draw_circle(p,radius,layer[1],true,-1,true)
	for i in range(25):
		var p = point(i)+Vector2.from_angle(i*2.4+region)*41
		if i%4==0 or region==4:
			ridge(p+Vector2(11,5),12,forest)
			ridge(p,16,forest)
		elif region in [5,8]:
			for j in range(3):
				draw_rect(Rect2(p+Vector2(j*8,-j*3),Vector2(7,10+j*3)),forest)
				draw_rect(Rect2(p+Vector2(j*8+2,3),Vector2(3,3)),Color("#ffdb83"))
		else:
			for j in range(3):
				var crown = p+Vector2(j*9,abs(j-1)*7)
				draw_circle(crown,8,forest.darkened(0.24))
				draw_circle(crown-Vector2(0,3),7,forest.lightened(0.07*j))
	if region==9:
		for ring in [[52,"#8f573e"],[42,"#f3ce86"],[35,"#554476"],[26,"#9169ad"],[15,"#d6b9ef"]]:
			draw_circle(Vector2(359,158),ring[0],Color(ring[1]))
	elif region==4:
		ridge(Vector2(349,125),43,Color("#57779a"))
	elif region==3:
		ridge(Vector2(304,152),34,Color("#865745"))
	for i in range(1,25):
		var a = point(i-1)
		var b = point(i)
		var tint = Color("#fff6c4") if i<=cleared else Color("#e5f6ef")
		if style[4].has(i) or i>cleared:
			for j in range(1,8):
				draw_circle(a.lerp(b,j/8.0),2.4,tint)
		else:
			draw_line(a,b,Color("#38645d"),9,true)
			draw_line(a,b,tint,5,true)
