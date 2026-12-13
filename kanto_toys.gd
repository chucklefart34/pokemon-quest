extends RefCounted

# Dimensions in toy units. Negative Z faces the player in the viewer.
const COLORS = {
	27:["#e5bf5d","#a5d05b"],
	28:["#e6b951","#eac14b"],
	29:["#9ec5dc","#a786c7"],
	30:["#80b7d3","#a67dc7"],
	31:["#559cbd","#95b968"],
	32:["#b786ce","#8bbbd8"],
	33:["#a672b9","#6faccb"],
	34:["#9664b1","#528dcb"],
	35:["#f6afbc","#f4c2c1"],
	36:["#efacb4","#f5c3bf"],
	37:["#b96338","#e3bd56"],
	38:["#f7df98","#dce3ea"],
	40:["#eda5bc","#f5a4d4"],
	41:["#5c94cf","#7db659"],
	42:["#5794be","#75a34f"],
	43:["#5076a8","#7caf4a"],
	44:["#6279ad","#92a650"],
	45:["#6374aa","#79aa4d"],
	46:["#f69a56","#ffbd4b"],
	47:["#ea8748","#e8ae4e"],
	48:["#9273ad","#8885bf"],
	49:["#b79acb","#88b3e7"],
	53:["#e6cc92","#f2daac"],
	55:["#4396cb","#4778bc"],
	56:["#ead2ab","#b7c787"],
	57:["#ddc39b","#bfae86"],
	58:["#f28e42","#eaca59"],
	59:["#ed9346","#eac454"],
	60:["#608acb","#79c4ec"],
	61:["#578cd0","#729fe1"],
	62:["#416fb2","#58ac71"],
	63:["#e8bc54","#eed780"],
	64:["#f3cd5b","#f9dc86"],
	65:["#eaca51","#f7de7b"],
	66:["#98b3b9","#a7b766"],
	67:["#91a4b3","#8fb15a"],
	68:["#899bb3","#81ae66"],
	70:["#eaca4a","#b6cf53"],
	71:["#f2da53","#aed347"],
	72:["#83c9dc","#91addb"],
	73:["#58a5bb","#9588b2"],
	77:["#fbe4ae","#e8dab8"],
	78:["#fce7ae","#eae1cb"],
	79:["#e8959d","#f8b8c1"],
	80:["#e78c9f","#a887c7"],
	83:["#ae865a","#c89187"],
	84:["#bb8349","#aac05b"],
	85:["#b87842","#92ae4a"],
	86:["#e9f1f7","#f6edcd"],
	87:["#eaf3fa","#f3efd6"],
	88:["#9d71ae","#70ac77"],
	89:["#855399","#699e67"],
	90:["#9276bf","#f59747"],
	91:["#7565a0","#5789c0"],
	92:["#9870bc","#7997df"],
	93:["#765497","#705ca2"],
	95:["#97959c","#b7ad68"],
	96:["#eaca59","#e496b1"],
	97:["#e6c43e","#e899af"],
	98:["#e57845","#e4ba54"],
	99:["#e67442","#cbac41"],
	101:["#e34843","#4e8bd7"],
	102:["#eeadab","#e9c14d"],
	103:["#bb8553","#d69b51"],
	104:["#ba8759","#92ae59"],
	105:["#b88e5e","#9fb960"],
	106:["#b68b65","#95ad6b"],
	107:["#b78d70","#b99783"],
	108:["#e698ac","#e9c454"],
	109:["#9775ae","#61afab"],
	110:["#876ba3","#6ca6ad"],
	111:["#9593ab","#ab966e"],
	112:["#91929f","#b7ae94"],
	113:["#f4b2c0","#cde7a8"],
	114:["#4872a7","#71ac63"],
	115:["#a67d58","#99816f"],
	116:["#75c2dc","#56b8ab"],
	117:["#528ec1","#8467a6"],
	118:["#f5f2e5","#f3e7cc"],
	119:["#e88a50","#eaa563"],
	120:["#bb8b50","#d8dbbf"],
	121:["#8963b1","#4a83b8"],
	122:["#f3c7bf","#92cf87"],
	123:["#88c854","#a3ca71"],
	124:["#ce4557","#d874aa"],
	125:["#ebca49","#e89b47"],
	126:["#e06340","#e6719d"],
	127:["#a48367","#8a7cb7"],
	128:["#b6874e","#a0b24f"],
	131:["#6faecf","#9f84c9"],
	136:["#e9793b","#e8ae51"],
	137:["#e46375","#6699ca"],
	138:["#77bfe1","#d58bc5"],
	139:["#518ebc","#b368ad"],
	140:["#b78355","#84ac54"],
	141:["#b18357","#7db752"],
	142:["#9689af","#b988c4"],
	144:["#75bbee","#a5d5fb"],
	145:["#f1cc48","#f1b63f"],
	146:["#f6ce65","#f29d9d"],
	147:["#88b6e4","#e79fce"],
	148:["#759de0","#df84bc"],
	149:["#e6ab51","#78b468"],
	151:["#f3c0d5","#82c9ef"]
}
var g
var n
var c: Color
var dark: Color
var pale: Color
var rare: bool
const IVORY = Color("#fff0c6")
const BLACK = Color("#302c39")
const RED = Color("#e64c52")
const GOLD = Color("#ffcb4a")
const LEAF = Color("#529d54")
const PINK = Color("#f596aa")
const BLUE = Color("#64bfea")
const VIOLET = Color("#8264ac")
const SIDES = [-1,1]

func b(x,y,z,w,h,d,tint,rz=0.0,rx=0.0):
	var part = g.cube(n,Vector3(x,y,z),Vector3(w,h,d),tint)
	part.rotation = Vector3(rx,0,rz)
	return part

func eyes(y,z,gap=0.23,x=0.0,size=0.125):
	for s in SIDES:
		g.dot_eye(n,Vector3(x+s*gap,y,z-0.012),size)

func face(y,z,w=0.96,h=0.78,d=0.8):
	b(0,y,z,w,h,d,c)
	eyes(y+h*0.09,z-d/2.0,w*0.255)

func ears(y,z,height=0.48,tint=null):
	for s in SIDES:
		b(s*0.34,y,z,0.27,height,0.26,c if tint==null else tint,-s*0.32)
		b(s*0.34,y,z-0.135,0.13,height*0.65,0.02,dark,-s*0.32)

func feet(x=0.26,tint=null):
	for s in SIDES:
		b(s*x,0.14,-0.1,0.34,0.28,0.44,c if tint==null else tint)

func arms(y=0.58,x=0.52,tint=null):
	for s in SIDES:
		b(s*x,y,0,0.25,0.52,0.32,c if tint==null else tint,s*0.45)

func torso(w=0.82,h=0.78):
	b(0,h*0.5+0.15,0.07,w,h,0.74,c)
	feet(w*0.31)

func upright(w=0.82):
	torso(w)
	face(1.17,-0.13)
	arms(0.61,w*0.58)

func quad(long_legs=false):
	var y = 0.85 if long_legs else 0.54
	b(0,y,0.14,0.87,0.71,1.25,c)
	for s in SIDES:
		for z in [-0.31,0.61]:
			b(s*0.28,y*0.46,z,0.28,y*0.92,0.33,c)
			b(s*0.28,0.09,z-0.04,0.31,0.18,0.41,dark)
	face(y+0.36,-0.65)

func spikes(y,z,count,tint):
	for j in range(count):
		b(0,y-j*0.08,z+j*0.29,0.18,0.46,0.2,tint,0,0.48)

func fan(count,y,z,r,tint,depth=0.2):
	for i in range(count):
		var angle = TAU*i/count
		b(sin(angle)*r,y+cos(angle)*r,z,0.32,r*1.12,depth,tint,-angle)

func wings(y,tint,edge):
	for s in SIDES:
		for j in range(3):
			b(s*(0.62+j*0.36),y+j*0.16,0.22,0.48,0.17,0.92-j*0.13,tint,s*0.38)
			b(s*(0.67+j*0.36),y+j*0.16-0.08,0.72-j*0.06,0.28,0.13,0.59,edge,s*0.38)

func tail(length,tint):
	b(0,0.54,0.72+length*0.38,0.23,0.24,length,tint,0,-0.33)
	b(0,0.69+length*0.17,0.71+length*0.81,0.22,0.52,0.21,tint)

func flame(x,y,z):
	b(x,y,z,0.39,0.54,0.32,BLUE if rare else RED,0,0.24)
	b(x,y+0.27,z+0.07,0.23,0.44,0.18,IVORY if rare else GOLD,0,0.39)
	b(x,y-0.06,z-0.14,0.21,0.36,0.12,GOLD)

func build(game,parent,id,shiny):
	g = game
	n = parent
	rare = shiny
	var palette = COLORS[id]
	c = Color(palette[1 if rare else 0])
	pale = c.lerp(IVORY,0.52)
	dark = c.darkened(0.31)
	match id:
		27,28:
			torso(0.98)
			face(1.08,-0.21)
			arms()
			b(0,0.56,-0.31,0.6,0.59,0.04,IVORY)
			for s in SIDES:
				b(s*0.32,1.5,-0.16,0.25,0.25,0.26,c,-s*0.32)
				for j in range(3):
					b(s*(0.45+j*0.1),0.36,-0.21,0.08,0.25 if id==28 else 0.13,0.19,IVORY)
			if id==27:
				for j in range(3):
					b(0,0.58+j*0.26,0.49,1.02,0.22,0.26,c.darkened(0.06*j))
					b(0,1.46,-0.46+j*0.27,1.01,0.05,0.035,dark)
			else:
				for j in range(4):
					for s in SIDES:
						b(s*0.35,1.42-j*0.23,0.41+j*0.16,0.36,0.77,0.42,RED if rare else Color("#965b36"),-s*0.35,0.42+j*0.21)
		29,30,31,32,33,34:
			var tier = (id-29)%3
			if tier==2:
				torso(1.17,1.02)
				face(1.4,-0.29,1.16,0.92)
				arms(0.89,0.69)
				b(0,0.67,-0.32,0.84,0.77,0.08,IVORY)
				tail(1.02,c)
				spikes(1.55,0.11,5,dark)
			else:
				quad()
				spikes(0.96,0.04,2+tier,dark)
			var y = 1.4 if tier==2 else 0.9
			var z = -0.69 if tier==2 else -1.05
			for s in SIDES:
				var h = (0.87 if id>=32 else 0.61)+tier*0.07
				b(s*0.51,y+0.53,z+0.5,0.39,h,0.23,c,-s*0.56)
				b(s*0.51,y+0.53,z+0.375,0.24,h*0.72,0.025,Color("#377d82") if id>=32 else VIOLET,-s*0.56)
				b(s*0.44,0.61,0.21,0.05,0.23,0.22,dark)
				b(s*0.21,y-0.25,z-0.06,0.09,0.17,0.1,IVORY)
			var horn = (0.19 if id<32 else 0.45)+tier*0.15
			b(0,y+0.32,z-0.03,0.16,horn,0.19,IVORY if tier==2 else c,0,-0.75)
			if id>=32:
				for s in SIDES:
					b(s*0.5,y+0.1,z+0.19,0.27,0.19,0.25,c,-s*0.66)
					b(s*0.47,y-0.23,z+0.38,0.16,0.12,0.12,dark)
			if id==34:
				b(0,1.02,-0.04,1.54,0.32,0.61,c)
				for s in SIDES:
					b(s*0.72,1.24,0,0.22,0.46,0.22,IVORY,-s*0.41)
		35,36,40:
			b(0,0.73,0,1.21,1.19 if id!=40 else 1.42,0.98,c)
			eyes(0.88,-0.49,0.31)
			feet(0.35)
			arms(0.66,0.69)
			if id==40:
				ears(1.72,0,0.96)
				b(0,0.46,-0.5,0.72,0.65,0.04,IVORY)
			else:
				ears(1.37,0,0.46,LEAF if rare else BLACK)
				for s in SIDES:
					b(s*0.6,0.91,0.53,0.45,0.55 if id==36 else 0.32,0.19,pale,-s*0.5)
					b(s*0.4,0.7,-0.5,0.21,0.09,0.02,RED.lightened(0.45))
				b(0,0.83,0.81,0.52,0.49,0.56,c)
			b(0,1.41,-0.29,0.36,0.34,0.35,c,0.5)
			b(0.15,1.55,-0.32,0.25,0.22,0.3,pale,-0.31)
		37,38,58,59,136:
			quad()
			ears(1.39,-0.57,0.65)
			b(0,0.76,-1.09,0.45,0.27,0.24,IVORY)
			b(0,0.85,-1.22,0.15,0.1,0.05,BLACK)
			var mane = IVORY if id!=37 else Color("#d86135")
			if id==38 and rare:
				mane = BLUE
			var count = 9 if id==38 else (6 if id==37 else 1)
			for j in range(count):
				var a = (j-(count-1)*0.5)*0.255
				var x = sin(a)
				var y = cos(a)
				b(x*0.54,0.59+y*0.34,1.04,0.31 if count>1 else 0.65,0.79,0.61,mane if count==1 else c,-a,0.59)
				b(x*0.96,0.76+y*0.65,1.28,0.29 if count>1 else 0.56,0.48,0.39,mane,-a,0.24)
			if id in [58,59,136]:
				b(0,0.8,-0.17,1.09,0.76,0.49,mane)
				b(0,1.39,-0.58,0.41,0.42,0.5,mane,0,0.38)
				for s in SIDES:
					b(s*0.49,0.74,-0.54,0.29,0.48,0.46,mane,s*0.34)
					if id!=136:
						for j in range(3):
							b(s*0.44,0.64,0.09+j*0.25,0.04,0.46,0.11,BLACK,0,0.43)
					if id==59:
						b(s*0.51,1.09,-0.49,0.39,0.44,0.49,mane,-s*0.34)
			elif id==37:
				for j in range(3):
					b((j-1)*0.23,1.31,-0.85,0.22,0.22,0.35,mane)
		41,42:
			b(0,1,0,0.84,1,0.71,c)
			b(0,0.89,-0.37,0.74 if id==42 else 0.52,0.69 if id==42 else 0.37,0.04,BLACK)
			if id==42:
				eyes(1.37,-0.36)
			ears(1.61,0)
			for s in SIDES:
				b(s*0.19,1.1 if id==42 else 1.02,-0.41,0.1,0.19,0.06,IVORY)
				b(s*0.18,0.34,0,0.1,0.57,0.12,c,s*0.29)
				for j in range(3):
					b(s*(0.58+j*0.34),1.16+j*0.11,0.06,0.37,0.46+j*0.12,0.14,PINK if rare else VIOLET)
					b(s*(0.58+j*0.34),1.42+j*0.17,0,0.43,0.12,0.19,c,s*0.44)
		43,44,45:
			face(0.55,0,0.93,0.81,0.87)
			feet()
			if id==43:
				for i in range(-2,3):
					b(i*0.21,1.25,0.1*abs(i),0.28,1.03-abs(i)*0.14,0.25,LEAF.lightened(0.06*(i+2)),-i*0.45)
			else:
				arms(0.5)
				for j in range(5):
					var a = TAU*j/5.0
					var petal = b(sin(a)*0.53,1.14,cos(a)*0.53,0.71,0.35,1.05 if id==45 else 0.67,GOLD if rare else (RED if id==45 else Color("#995241")))
					petal.rotation.y = a
					petal.rotation.x = 0.16
					b(sin(a)*0.68,1.34,cos(a)*0.68,0.19,0.04,0.19,IVORY)
				b(0,1.39,0,0.64,0.24,0.65,Color("#f59642"))
				if id==44:
					b(0.17,0.34,-0.46,0.09,0.29,0.05,IVORY)
		46,47,98,99:
			b(0,0.46,0,1.04,0.52,0.88,c)
			eyes(0.6,-0.44,0.32)
			for s in SIDES:
				for j in range(3):
					b(s*0.57,0.21,j*0.29-0.23,0.16,0.49,0.17,dark,s*0.73)
				var w = 0.81 if id==99 and s==1 else (0.56 if id>=98 else 0.38)
				b(s*0.67,0.48,-0.46,0.23,0.19,0.8,c)
				for j in [-1,1]:
					b(s*(0.91 if id==99 else 0.73)+j*w*0.28,0.61,-0.86,w*0.46,w*0.85,w,c,-j*0.26)
			if id<48:
				for x in ([0.0] if id==47 else [-0.3,0.3]):
					var w = 1.64 if id==47 else 0.61
					b(x,0.79,0.14,0.18,0.47,0.24,IVORY)
					b(x,1.03,0.14,w,0.34,w*0.86,GOLD if rare else RED)
					b(x,1.24,0.14,w*0.61,0.16,w*0.56,GOLD if rare else RED)
					for s in SIDES:
						b(x+s*w*0.29,1.16,0.14-w*0.43,w*0.16,0.14,0.03,IVORY)
			else:
				b(0,0.35,-0.45,0.72,0.24,0.04,IVORY)
				for j in range(-2,3):
					b(j*0.21,0.76,0,0.14,0.25,0.22,c)
		48,49,123:
			torso(0.67)
			if id==48:
				b(0,1.02,-0.09,0.91,0.78,0.8,c)
			else:
				face(1.02,-0.09,0.73)
			for s in SIDES:
				b(s*0.21,1.56,0,0.09,0.58,0.09,IVORY,-s*0.47)
				if id==48:
					b(s*0.29,1.1,-0.48,0.38,0.41,0.12,BLUE if rare else RED)
					g.dot_eye(n,Vector3(s*0.25,1.1,-0.56),0.125)
					b(s*0.44,0.77,0,0.26,0.56,0.62,c,s*0.39)
				else:
					b(s*0.75,1.22,0.46,0.62,1.22,0.13,pale,-s*0.74)
					b(s*0.68,0.55,0.43,0.55,0.69,0.14,pale,s*0.82)
					if id==123:
						b(s*0.54,0.85,-0.04,0.61,0.28,0.39,c,s*0.41)
						b(s*0.78,0.61,-0.46,0.15,0.28,1.09,IVORY,0,-0.48)
			if id==123:
				spikes(1.41,0.07,3,c)
		53:
			quad(true)
			ears(1.69,-0.63)
			tail(0.84,c)
			b(0,1.44,-1.07,0.16,0.22,0.06,RED)
			for s in SIDES:
				for j in [-1,1]:
					b(s*0.52,1.09+j*0.09,-1.06,0.59,0.034,0.04,BLACK,s*j*0.21)
		55:
			upright()
			tail(0.88,c)
			b(0,1.02,-0.69,0.56,0.19,0.43,IVORY)
			b(0,1.42,-0.55,0.15,0.16,0.06,RED)
			for j in range(-1,2):
				b(j*0.24,1.66,0,0.18,0.61,0.24,c,-j*0.46,0.42)
		56,57:
			face(0.91,0,1.12,1.08,1.04)
			ears(1.39,0,0.32)
			b(0,0.83,-0.55,0.45,0.24,0.14,PINK)
			for s in SIDES:
				b(s*0.1,0.83,-0.63,0.06,0.12,0.02,BLACK)
				b(s*0.32,0.23,0,0.28,0.49,0.28,dark)
				b(s*0.71,0.81,0,0.44,0.21,0.24,dark)
				b(s*0.88,0.99,-0.12,0.42,0.46,0.41,Color("#9a5c38"))
				b(s*0.53,1.09,0,0.31,0.37,0.68,c,s*0.77)
				if id==57:
					b(s*0.72,0.8,0,0.15,0.34,0.36,BLACK)
					b(s*0.32,0.25,0,0.32,0.14,0.32,BLACK)
			if id==56:
				tail(0.62,dark)
		60,61,62:
			var w = 1.04+(id-60)*0.13
			b(0,0.82,0,w,w,0.91,c)
			eyes(0.82+w*0.36,-0.455,0.29)
			feet()
			b(0,0.68,-0.46,0.8,0.78,0.03,IVORY)
			var pos = Vector2(-0.06,0.06)
			for i in range(9):
				var v = [Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT,Vector2.UP][i%4]*(1+int(i/2))*0.13
				b(pos.x+v.x*0.5,0.68+pos.y+v.y*0.5,-0.49,absf(v.x)+0.063,absf(v.y)+0.063,0.02,BLACK)
				pos += v
			if id==60:
				b(0.36,0.74,0.81,0.93,0.17,0.18,c).rotation.y = -0.7
				b(0.94,0.78,1.13,0.71,0.53,0.14,IVORY)
			else:
				arms(0.86,w*0.58)
				for s in SIDES:
					b(s*w*0.68,0.69,-0.21,0.49 if id==62 else 0.34,0.46,0.48,IVORY)
					if id==62:
						b(s*0.29,1.39,-0.48,0.41,0.11,0.09,dark,s*0.29)
		63,64,65:
			upright()
			ears(1.62,0,0.64)
			b(0,1.01,-0.62,0.41,0.23,0.36,c)
			b(0,0.69,0,0.93,0.38,0.86,Color("#985b42") if not rare else PINK)
			if id!=65:
				tail(0.8,c)
			for s in SIDES:
				if id!=63:
					b(s*0.32,0.92,-0.67,0.64,0.12,0.13,IVORY if id==65 else c,-s*0.41)
				if id==65 or (id==64 and s==1):
					b(s*0.71,0.74,-0.35,0.07,0.73,0.07,Color.SILVER)
					b(s*0.71,1.12,-0.35,0.19,0.28,0.09,Color.SILVER)
		66,67,68:
			torso(0.78+(id-66)*0.18,1.01)
			face(1.43,-0.09,0.82)
			for j in range(-1,2):
				b(j*0.2,1.87,0,0.12,0.29,0.56,IVORY)
			for s in SIDES:
				for j in range(2 if id==68 else 1):
					b(s*0.72,0.99-j*0.39,0,0.68,0.33,0.37,c,s*(0.49-j*0.91))
					b(s*1.02,1.31-j*1.0,-0.04,0.36,0.56,0.41,c)
					b(s*1.02,1.58-j*1.45,-0.09,0.44,0.38,0.45,c)
			if id!=66:
				b(0,0.42,0,1.02,0.29,0.93,BLACK)
				b(0,0.53,-0.48,0.35,0.22,0.06,GOLD)
		70,71:
			b(0,0.87,0,0.92,1.27,0.82,c)
			var y = 0.37 if id==70 else 1.43
			eyes(1.09,-0.41)
			b(0,y,-0.29,1.04,0.25,0.73,PINK)
			b(0,y+0.04,-0.67,0.74,0.16,0.03,BLACK)
			for s in SIDES:
				b(s*0.61,0.72,0,0.71,0.19,0.49,LEAF,s*0.6)
				b(s*0.23,0.75,-0.418,0.16,0.13,0.02,LEAF)
			if id==71:
				b(0,1.71,0.05,1.08,0.18,1.04,LEAF,0,0.38)
				b(0,1.56,0.7,0.1,0.12,1.12,Color.SADDLE_BROWN)
			else:
				b(0,1.57,0,0.26,0.3,0.24,Color.SADDLE_BROWN)
		72,73:
			var big = id==73
			b(0,1.18,0,1.29 if big else 0.91,0.68,0.94,c)
			b(0,0.89,-0.09,1.07,0.37,0.84,Color("#45415b") if big else pale)
			eyes(0.92,-0.51,0.31)
			for s in SIDES:
				b(s*0.35,1.46,-0.24,0.41,0.44,0.51,LEAF if rare else RED)
				for j in range(5 if big else 1):
					b(s*(0.32+j*0.116),0.51,j*0.14-0.21,0.13,0.97,0.15,dark if big else IVORY,s*(0.22+j*0.087))
			b(0,1.19,-0.48,0.19,0.19,0.08,RED)
		77,78:
			quad(true)
			ears(1.67,-0.54,0.41)
			for j in range(4):
				flame(0,1.63-j*0.16,-0.38+j*0.3)
			for s in SIDES:
				for z in [-0.28,0.62]:
					flame(s*0.29,0.4,z+0.15)
			flame(0,0.71,1.05)
			if id==78:
				for j in range(3):
					flame(0,1.28-j*0.14,0.61+j*0.3)
				b(0,1.77,-1,0.12,0.72,0.14,dark,0,-0.49)
		79,80:
			if id==79:
				quad()
			else:
				upright(1.05)
			var y = 0.76 if id==79 else 1.03
			var z = -1.09 if id==79 else -0.58
			b(0,y,z,0.74,0.29,0.34,IVORY)
			for s in SIDES:
				b(s*0.34,y+0.58,z+0.51,0.26,0.23,0.27,c)
			tail(0.82,c)
			if id==80:
				for i in range(3):
					b(0,0.78+i*0.26,1.43,0.81-i*0.18,0.29,0.77-i*0.17,VIOLET.lightened(i*0.12))
				for s in SIDES:
					g.dot_eye(n,Vector3(s*0.21,0.77,1.83),0.125)
			else:
				b(0,1.12,1.38,0.26,0.32,0.26,IVORY)
		83,84,85:
			torso()
			feet(0.29,GOLD)
			var count = id-82
			for j in range(count):
				var x = (j-(count-1)*0.5)*0.78
				var y = 1.43+0.25*(j%2)
				b(x*0.51,1,0,0.16,0.94,0.17,BLACK,-x)
				b(x,y,-0.16,0.68,0.62,0.66,c)
				eyes(y+0.06,-0.49,0.17,x,0.103)
				b(x,y-0.07,-0.63,0.24,0.16,0.52,GOLD)
				if id==85:
					b(x,y+0.4,-0.07,0.11,0.41,0.14,BLACK,0,0.6)
			if id==83:
				arms()
				b(0.69,0.75,-0.35,0.16,1.34,0.17,IVORY,-0.32)
				b(0.93,1.54,-0.35,0.32,0.62,0.29,LEAF,-0.32)
		86,87,131:
			b(0,0.48,0.19,1.09,0.71,1.57,c)
			var y = 1.54 if id==131 else 0.97
			b(0,y*0.55,-0.51,0.53,y*0.91,0.53,c)
			face(y,-0.65,0.86,0.66,0.78)
			b(0,y+0.4,-0.82,0.17,0.32,0.19,IVORY)
			for s in SIDES:
				b(s*0.73,0.26,-0.25,0.73,0.21,0.48,c,s*0.27)
				b(s*0.24,0.57,1.14,0.58,0.18,0.49,c,s*0.42)
				if id==131:
					b(s*0.42,1.86,-0.52,0.23,0.28,0.34,c,-s*0.52)
					for j in range(2):
						b(s*0.34,1.17,0.1+j*0.58,0.21,0.39,0.22,Color.LIGHT_GRAY)
				else:
					b(s*0.13,y-0.13,-1.06,0.31,0.19,0.17,IVORY)
			if id==131:
				b(0,0.9,0.39,1.27,0.39,1.21,Color.SLATE_GRAY)
			elif id==86:
				b(0,y-0.26,-1.07,0.21,0.19,0.1,PINK)
		88,89:
			for j in range(4):
				var w = 1.58-j*0.23
				b(0,0.16+j*0.26,0,w,0.33,w*0.86,c.darkened(j*0.034))
			eyes(0.99,-0.39)
			b(0,0.69,-0.496,0.62,0.22 if id==89 else 0.09,0.03,BLACK)
			for s in SIDES:
				b(s*0.68,0.58,0,0.35,0.88 if id==89 else 0.51,0.43,c,-s*0.55)
		90,91:
			if id==91:
				fan(8,1.04,0.13,0.82,dark,0.56)
			b(0,1,0,1.29,1.18,0.97,c)
			b(0,0.94,-0.51,0.88,0.64,0.19,Color("#51485c"))
			eyes(1.01,-0.61)
			if id==90:
				b(0,0.49,-0.69,0.38,0.19,0.65,PINK,0,-0.55)
			else:
				b(0,1.45,-0.62,0.21,0.69,0.23,dark,0,-0.58)
		92,93,109,110:
			b(0,1,0,1.06,1.02,1.03,Color("#45395b") if id==92 else c)
			eyes(1.11,-0.52)
			b(0,0.86,-0.53,0.6,0.09,0.035,PINK)
			if id in [92,93]:
				for s in SIDES:
					b(s*0.24,1.13,-0.517,0.35,0.2,0.013,IVORY,s*0.28)
			for s in SIDES:
				b(s*0.21,0.8,-0.55,0.095,0.17,0.05,IVORY)
				if id==93:
					b(s*0.55,1.48,0.07,0.41,0.56,0.44,c,-s*0.73)
					b(s*0.89,0.73,-0.44,0.36,0.31,0.36,c)
					for j in range(3):
						b(s*(0.71+j*0.16),0.68,-0.66,0.12,0.16,0.41,c)
				else:
					for j in range(4):
						var t = 0.29 if id==92 else 0.18
						b(s*(0.66 if id==92 else 0.51),0.48+j*0.32,0.29-j*0.13,t,t,t,c.lightened(j*0.1) if id==92 else dark)
			if id>=109:
				b(0,0.66,-0.538,0.17,0.15,0.035,IVORY)
				for s in SIDES:
					b(0,0.56,-0.54,0.32,0.04,0.04,IVORY,0.32*s)
			if id==110:
				b(0.72,0.61,0,0.73,0.72,0.72,c)
				eyes(0.71,-0.36,0.15,0.76,0.09)
				b(-0.49,1.55,0.19,0.42,0.41,0.42,c)
		95,147,148:
			var stone = id==95
			for j in range(9):
				var w = (0.79-j*0.046) if stone else (0.54-j*0.033)
				b(sin(j*0.69)*0.42,maxf(w*0.51,1.47-j*0.31),j*0.276-0.5,w,w,maxf(w,0.34),c.darkened(0.08*(j%2)),j*0.24)
			face(1.76,-0.59,0.99 if stone else 0.76,0.73,0.74)
			b(0,2.23,-0.61,0.19,0.61 if stone else 0.27,0.17,c if stone else IVORY,0,0.21)
			if not stone:
				b(0,1.63,-0.98,0.54,0.24,0.19,IVORY)
				for s in SIDES:
					b(s*0.46,1.89,-0.53,0.24,0.55 if id==148 else 0.32,0.23,IVORY,-s*0.67)
				if id==148:
					b(0,1.34,-0.76,0.31,0.32,0.26,Color.MIDNIGHT_BLUE)
					b(-0.32,0.24,1.65,0.34,0.34,0.34,Color.MIDNIGHT_BLUE)
		96,97,108:
			upright(1.05)
			if id==96:
				b(0,0.41,0,1.09,0.42,0.87,Color.SADDLE_BROWN)
				b(0,0.97,-0.61,0.22,0.51,0.27,c)
			elif id==97:
				ears(1.65,0)
				b(0,1.11,-0.72,0.23,0.23,0.52,c)
				b(0,0.86,0,1.16,0.24,0.99,IVORY)
				b(0.67,0.52,-0.27,0.03,0.56,0.03,BLACK)
				for s in SIDES:
					b(0.67+s*0.13,0.24,-0.28,0.07,0.31,0.09,Color.SILVER)
					b(0.67,0.24+s*0.13,-0.28,0.29,0.07,0.09,Color.SILVER)
			else:
				b(0,0.81,-1.04,0.52,0.16,1.36,PINK,0,0.34)
				b(0,0.89,-1.04,0.034,0.019,1.03,RED,0,0.34)
				b(0,0.54,-1.65,0.49,0.19,0.26,PINK)
				tail(0.88,c)
		101:
			b(0,1.04,0,1.34,0.66,1.34,IVORY)
			b(0,0.37,0,1.34,0.68,1.34,c)
			eyes(0.97,-0.67,0.33)
			b(0,0.58,-0.68,0.77,0.19,0.03,IVORY)
			for s in SIDES:
				b(s*0.31,1.16,-0.69,0.36,0.08,0.05,BLACK,s*0.16)
		102,103:
			if id==102:
				for j in range(6):
					var x = (j%3-1)*0.58
					var row = int(j/3)
					b(x,0.33+row*0.43,row*0.55-0.22,0.55,0.67,0.54,c)
					eyes(0.38+row*0.43,row*0.55-0.49,0.12,x,0.073)
					b(x,0.63+row*0.43,row*0.55-0.45,0.14,0.12,0.1,GOLD if j==5 else dark,0.65)
			else:
				feet(0.3)
				for j in range(4):
					b(0,0.42+j*0.31,0,0.68,0.3,0.69,c.darkened(0.09*(j%2)))
				for j in range(-1,2):
					b(j*0.56,1.54,-0.48+abs(j)*0.22,0.57,0.62,0.59,GOLD)
					eyes(1.6,-0.78+abs(j)*0.22,0.13,j*0.56,0.081)
				for j in range(7):
					var a = TAU*j/7
					b(sin(a)*0.64,1.99,cos(a)*0.64,0.41,0.18,1.42,GOLD if rare else LEAF,0,-0.19).rotation.y = a
		104,105:
			torso()
			arms()
			b(0,1.14,-0.16,1.03,0.87,0.92,IVORY)
			b(0,1.03,-0.74,0.49,0.36,0.39,IVORY)
			eyes(1.19,-0.625,0.32)
			for s in SIDES:
				b(s*0.39,1.61,0,0.21,0.43,0.29,IVORY,-s*0.38)
				b(s*0.11,1.09,-0.94,0.07,0.1,0.02,BLACK)
			var h = 1.32 if id==105 else 0.87
			b(0.68,0.78,-0.35,0.16,h,0.16,IVORY,-0.18)
			for s in SIDES:
				for j in SIDES:
					b(0.68+s*h*0.09+j*0.09,0.78+s*h*0.48,-0.35,0.2,0.24,0.22,IVORY)
			tail(0.51,c)
		106,107,124:
			if id==106:
				b(0,1.31,0,0.91,0.94,0.77,c)
				eyes(1.47,-0.39)
				for s in SIDES:
					for j in range(5):
						b(s*0.27,0.29+j*0.123,0,0.27,0.109,0.28,pale)
					b(s*0.27,0.14,-0.17,0.32,0.27,0.58,dark)
				arms(1.14)
			elif id==107:
				upright()
				for s in SIDES:
					b(s*0.59,0.91,-0.37,0.44,0.48,0.48,BLUE if rare else RED)
				b(0,0.56,0,0.96,0.39,0.91,VIOLET)
				spikes(1.61,-0.23,3,c)
			else:
				b(0,0.47,0,1.33,0.92,1.12,c)
				b(0,1.26,-0.21,0.81,0.7,0.73,VIOLET)
				eyes(1.33,-0.58)
				b(0,1.14,-0.59,0.38,0.12,0.06,PINK)
				b(0,1.67,0,1.19,0.27,1.02,GOLD)
				for s in SIDES:
					b(s*0.51,1.27,0,0.3,0.86,0.94,GOLD)
					b(s*0.76,0.93,0,0.26,0.57,0.3,VIOLET,-s*0.67)
		111,112,115,149:
			if id==111:
				quad()
				spikes(1.01,-0.04,4,dark)
				b(0,1.21,-1.09,0.22,0.51,0.21,IVORY,0,-0.48)
			else:
				torso(1.19,1.18)
				face(1.65,-0.29,1.1,0.91)
				arms(0.95,0.71)
				tail(1.09,c)
				b(0,0.79,-0.32,0.89,0.96,0.11,IVORY)
				b(0,1.48,-0.74,0.64,0.31,0.35,pale)
				if id==112:
					b(0,1.72,-0.94,0.29,0.29,0.65,IVORY,0,0.41)
					spikes(1.66,0.16,5,dark)
				elif id==115:
					b(0,0.59,-0.49,0.86,0.45,0.34,pale)
					b(0,0.91,-0.52,0.48,0.43,0.41,VIOLET.lightened(0.3))
					eyes(0.96,-0.73,0.11,0,0.08)
					for s in SIDES:
						b(s*0.19,1.16,-0.51,0.12,0.21,0.19,VIOLET.lightened(0.3),-s*0.38)
				else:
					for s in SIDES:
						b(s*0.84,1.31,0.51,0.79,0.89,0.16,Color.TEAL,-s*0.46)
						b(s*0.28,2.17,-0.16,0.09,0.58,0.11,IVORY,-s*0.33)
						b(s*0.88,1.69,0.48,1.02,0.13,0.24,c,s*0.45)
			if id!=149:
				ears(1.39 if id==111 else 2.09,-0.34,0.48,dark)
		113,114:
			b(0,0.81,0,1.29,1.21,1.19,c)
			feet(0.39,RED if id==114 else c)
			if id==113:
				eyes(1.09,-0.6)
				b(0,0.64,-0.57,0.54,0.59,0.43,IVORY)
				b(0,0.41,-0.65,0.75,0.31,0.36,pale)
				for s in SIDES:
					for j in range(3):
						b(s*0.72,1.25-j*0.18,0,0.49,0.12,0.23,c,-s*0.54)
			else:
				for j in range(6):
					b(0,0.33+j*0.19,0,1.47,0.13,1.32,pale if j%2 else dark,0.13).rotation.y = j*0.26
				b(0,0.86,-0.78,0.67,0.33,0.14,BLACK)
				eyes(0.87,-0.86,0.17)
				for s in SIDES:
					for j in range(3):
						b(s*(0.49+0.054*j),0.92+j*0.18,-0.61,0.16,0.53,0.17,c.lightened(0.12),s*(0.93-j*0.44))
				for s in SIDES:
					b(s*0.17,0.87,-0.854,0.21,0.22,0.01,IVORY)
		116,117,118,119:
			if id<118:
				face(1.36,-0.13)
				b(0,0.72,0.11,0.64,0.72,0.57,pale)
				b(0,1.26,-0.83,0.28,0.28,0.69,c)
				b(0,1.26,-1.18,0.14,0.14,0.02,BLACK)
				b(0,0.27,0.23,0.28,0.26,0.69,c)
				b(0,0.39,0.58,0.26,0.46,0.24,c)
				for s in SIDES:
					for j in range(3):
						b(s*0.51,1.17+j*0.27,0,0.47 if id==117 else 0.25,0.17,0.32,c,s*(j-1)*0.52)
				if id==117:
					spikes(1.81,-0.19,4,dark)
			else:
				b(0,0.85,0,0.97,0.92,1.29,c)
				b(0,0.89,-0.61,0.91,0.74,0.31,IVORY if id==119 else (GOLD if rare else RED))
				eyes(0.96,-0.77)
				b(0,1.31,-0.62,0.17,0.56,0.19,IVORY,0,-0.58)
				for s in SIDES:
					b(s*0.59,0.8,0,0.5,0.14,0.61,IVORY,s*0.5)
					b(s*0.21,0.91,0.85,0.39,0.82,0.29,IVORY,s*0.46)
					if id==119:
						b(s*0.49,0.99,0.16,0.05,0.26,0.34,BLACK)
		120,121:
			if id==121:
				fan(10,1.05,0.21,0.59,dark,0.32)
			fan(5,1.05,0,0.66,c,0.39)
			b(0,1.05,-0.19,0.75,0.75,0.31,GOLD,0.78)
			b(0,1.05,-0.39,0.43,0.43,0.18,BLUE if rare else RED,0.78)
		122,125,126,127:
			upright()
			for s in SIDES:
				if id==122:
					b(s*0.49,1.51,-0.03,0.39,0.28,0.42,Color.MIDNIGHT_BLUE,-s*0.49)
					b(s*0.61,0.89,0,0.39,0.36,0.4,RED)
					b(s*0.79,0.62,-0.27,0.41,0.39,0.16,IVORY)
					b(s*0.31,1.07,-0.54,0.18,0.14,0.04,RED)
				elif id==125:
					b(s*0.26,1.72,0,0.19,0.54,0.18,c)
					b(s*0.26,2,0,0.27,0.19,0.27,BLACK)
					for j in range(3):
						b(s*0.21,0.39+j*0.22,-0.31,0.47,0.09,0.04,BLACK,s*0.45)
				elif id==126:
					flame(s*0.22,1.63,0)
					b(s*0.59,0.75,0,0.43,0.43,0.41,GOLD)
				else:
					b(s*0.49,1.75,0,0.21,0.82,0.28,IVORY,-s*0.28)
					b(s*0.47,2.19,0,0.39,0.19,0.28,IVORY,s*0.49)
					for j in range(3):
						b(s*0.42,1.63+j*0.19,0,0.33,0.08,0.18,IVORY)
			if id==122:
				b(0,0.58,-0.31,0.41,0.43,0.08,RED)
			if id==126:
				b(0,1.06,-0.68,0.47,0.22,0.42,GOLD)
				tail(0.83,c)
				flame(0,1.17,1.35)
			if id==127:
				b(0,1.02,-0.55,0.37,0.31,0.05,BLACK)
				for j in range(-1,2):
					b(j*0.12,1.02,-0.58,0.052,0.29,0.03,IVORY)
		128:
			quad(true)
			b(0,0.98,-0.29,1.27,1.18,0.63,Color("#684c39"))
			b(0,1.05,-1.12,0.56,0.26,0.22,pale)
			for s in SIDES:
				b(s*0.61,1.52,-0.65,0.51,0.17,0.2,IVORY,s*0.31)
				b(s*0.84,1.69,-0.66,0.15,0.36,0.17,IVORY)
			for j in range(-1,2):
				b(j*0.26,1.06,1.14,0.09,0.1,1.13,dark,0,-0.41).rotation.y = j*0.49
				b(j*0.53,1.33,1.56,0.23,0.32,0.28,BLACK)
				b(0,1.48+j*0.11,-1.06,0.11,0.09,0.03,dark)
		137:
			b(0,0.57,0.21,0.87,0.69,0.93,c,0.0,-0.15)
			face(1.14,-0.38,0.76,0.71,0.81)
			var trim = PINK if rare else Color("#53b4bd")
			b(0,1,-0.94,0.38,0.21,0.58,trim,0,-0.15)
			b(0,0.96,0.87,0.26,0.31,0.88,trim,0,-0.73)
			for s in SIDES:
				b(s*0.41,0.22,0.1,0.41,0.37,0.78,trim,0.28*s)
		138,139:
			b(0,0.53,-0.38,0.91,0.61,0.66,c)
			eyes(0.63,-0.72)
			for j in range(-2,3):
				b(j*0.23,0.23,-0.61,0.16,0.22,0.71,c,0,-0.18).rotation.y = -j*0.24
			b(0,1,0.12,1.05,1.11,1.15,IVORY)
			for s in SIDES:
				b(s*0.54,1,0.12,0.04,0.72,0.72,Color("#cfa664"))
				b(s*0.57,1,0.12,0.04,0.51,0.51,IVORY)
				b(s*0.59,1,0.06,0.03,0.24,0.24,Color("#bf905b"))
			if id==139:
				spikes(1.65,-0.34,4,IVORY)
				b(0,0.48,-0.75,0.24,0.21,0.16,BLACK)
		140,141:
			var y = 1.4 if id==141 else 0.46
			b(0,y,0,1.23,0.39,1.17,c)
			b(0,y+0.24,0,0.87,0.22,0.83,c)
			b(0,y-0.21,-0.11,0.86,0.33,0.86,Color("#695343"))
			eyes(y-0.25,-0.55)
			if id==141:
				torso()
				tail(0.87,c)
				for s in SIDES:
					b(s*0.54,0.88,-0.12,0.41,0.38,0.37,c)
					b(s*0.69,0.69,-0.65,0.17,0.27,1.04,IVORY,0,-0.42)
			else:
				for s in SIDES:
					for j in range(3):
						b(s*0.46,0.16,j*0.35-0.34,0.16,0.31,0.13,IVORY,s*0.63)
		142,144,145,146:
			torso()
			b(0,0.95,-0.19,0.51,0.76,0.57,c)
			face(1.38,-0.45,0.77,0.64,0.74)
			b(0,1.29,-1.01,0.47 if id==142 else 0.21,0.19,0.66 if id==145 else 0.49,c if id==142 else GOLD)
			wings(0.93,c,BLACK if id==145 else dark)
			if id==142:
				ears(1.81,-0.31)
				tail(1.19,c)
				for s in SIDES:
					b(s*0.16,1.17,-1.11,0.07,0.16,0.09,IVORY)
					b(s*0.84,0.91,0.31,0.87,0.12,0.91,VIOLET,s*0.41)
			elif id==144:
				for j in range(-1,2):
					b(j*0.22,1.79,-0.33,0.19,0.52,0.17,dark,-j*0.46,0.47)
				for j in range(7):
					b(sin(j*0.81)*0.33,0.51+j*0.12,0.58+j*0.27,0.42,0.13,0.39,dark)
			elif id==145:
				for j in range(-2,3):
					b(j*0.22,1.72,-0.21,0.16,0.65,0.21,c,-j*0.61,0.58)
					b(j*0.23,0.63,0.91,0.21,0.18,1.24,c).rotation.y = j*0.29
			else:
				flame(0,1.84,-0.37)
				flame(0,0.79,0.79)
				for s in SIDES:
					for j in range(3):
						flame(s*(0.68+j*0.33),1.03+j*0.19,0.58)
		151:
			torso(0.56,0.62)
			face(1.09,-0.17,1.03,0.81)
			ears(1.49,-0.12,0.31)
			arms(0.69,0.35)
			for s in SIDES:
				b(s*0.28,0.18,-0.19,0.31,0.31,0.67,c)
			for j in range(13):
				var a = -1.98+j*0.26
				b(0.36+cos(a)*0.81,1.22+sin(a)*0.81,0.52,0.096,0.24,0.096,c,a)
			b(0.69,1.98,0.52,0.39,0.18,0.2,c,0.45)
