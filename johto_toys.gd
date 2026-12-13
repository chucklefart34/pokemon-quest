extends "res://kanto_toys.gd"

# Share dimensions and face construction with Kanto. Each entry has two body colors.
const PALETTE = {
	152:["#b5df86","#e8c458"],
	153:["#c9cd62","#db974e"],
	154:["#8dc957","#edc85e"],
	155:["#f5d898","#fbd189"],
	156:["#efcf89","#f1c689"],
	157:["#f4d898","#edcb8d"],
	158:["#56bbd5","#4bbbaa"],
	159:["#55b8d2","#41ad95"],
	160:["#409ec7","#4aafae"],
	161:["#a87b62","#e8b961"],
	162:["#c59973","#ed91a3"],
	163:["#b28263","#edc252"],
	164:["#90664b","#bc9548"],
	165:["#e66443","#efa249"],
	166:["#d3394b","#e29f55"],
	167:["#94c957","#71c6ce"],
	168:["#b53251","#b24985"],
	169:["#8365ac","#e18daa"],
	170:["#5375bb","#599c99"],
	171:["#487cca","#8571cc"],
	172:["#f9df6a","#f6bf42"],
	173:["#f5bdb2","#f9c3cb"],
	174:["#f8c1d3","#f9d0d9"],
	175:["#f4de99","#f3c777"],
	176:["#f4f6ea","#f6e4b9"],
	177:["#89be4a","#b9c249"],
	178:["#5eaf6a","#83bc77"],
	179:["#537fa5","#648bab"],
	180:["#ed96ac","#eda5cd"],
	181:["#f2bf54","#df8dc2"],
	182:["#8fc46e","#b594cf"],
	183:["#56aed5","#79c967"],
	184:["#56b7e6","#eace4d"],
	185:["#996345","#a8a74e"],
	186:["#8bcb4e","#6cb8dc"],
	187:["#ef8198","#77cf75"],
	188:["#89c852","#e39fce"],
	189:["#6083c4","#e78db1"],
	190:["#9a71b3","#de8fc1"],
	191:["#f5ca45","#e4a53d"],
	192:["#fed555","#f3b538"],
	193:["#d45147","#5577bc"],
	194:["#8cc9e2","#e9afc5"],
	195:["#76bdcf","#b78aba"],
	196:["#c6a3d7","#8ec75c"],
	198:["#38445c","#9252a4"],
	199:["#e8909a","#ed8bba"],
	200:["#43617d","#9fa550"],
	201:["#383641","#395485"],
	202:["#52abca","#df82ac"],
	203:["#e4b44c","#d99e56"],
	204:["#416e69","#b9a144"],
	205:["#b5a4ac","#e1c073"],
	206:["#ebd675","#eeda83"],
	207:["#b985bd","#779ec7"],
	208:["#8492ac","#c5a254"],
	209:["#ea91ae","#b59ad0"],
	210:["#a976b2","#d5aa86"],
	211:["#67989c","#d292b4"],
	212:["#cf3e42","#9ec55d"],
	213:["#b43a3c","#4877cc"],
	214:["#3975a3","#ce69ac"],
	215:["#36637c","#f28ebd"],
	216:["#dc944b","#87c76b"],
	217:["#885636","#87ab46"],
	218:["#df5531","#909698"],
	219:["#cd4738","#ac539b"],
	220:["#b0805d","#b4c26f"],
	221:["#97654b","#e3c650"],
	222:["#ec94ad","#65bfe3"],
	223:["#8ec6bd","#ba88c4"],
	224:["#d04b3d","#bb9545"],
	225:["#c74143","#ce63ac"],
	226:["#586fa0","#4b85b4"],
	227:["#acbfd3","#adabc2"],
	228:["#484351","#466a93"],
	229:["#373344","#3b568a"],
	230:["#5594b7","#9f69a5"],
	231:["#76c6ce","#9ddde0"],
	232:["#88929d","#ab8866"],
	233:["#d95977","#6b92d7"],
	234:["#b88a62","#a6bc4c"],
	235:["#e6d8b5","#edce8a"],
	236:["#b99eb5","#b79ec3"],
	237:["#976c54","#98716a"],
	238:["#e98bac","#f4a4c5"],
	239:["#f7cf44","#f3bd45"],
	240:["#db594e","#f39343"],
	241:["#eaa2b7","#729ee1"],
	242:["#f3b0c2","#f9c3c9"],
	243:["#ebbe47","#e69b41"],
	244:["#935633","#a18565"],
	245:["#61c7cf","#5a95c8"],
	246:["#9fbb7f","#a3ca70"],
	247:["#91a4c2","#a178b9"],
	248:["#859c65","#b4a46c"],
	249:["#e4eaf6","#f6e6ee"],
	250:["#d54a32","#e9aa41"],
	251:["#b2db91","#f0a9bf"]
}
const FUR = Color("#a86d42")
const TEAL = Color("#276276")
const STEEL = Color("#a5b7cc")
const ORANGE = Color("#f18736")
const SNOW = Color("#f8f7f4")

func belly(y,z,w,h,tint=IVORY):
	b(0,y,z,w,h,0.025,tint)

func ring(x,y,z,r,tint):
	for i in range(10):
		var a = i*TAU/10
		b(x+r*sin(a),y+r*cos(a),z,r*0.74,r*0.29,0.04,tint,-a)

func stalk(x,y,z,dx,dy,dz,width,tint):
	var v = Vector3(dx,dy,dz)
	var stem = b(x+dx/2.0,y+dy/2.0,z+dz/2.0,width,v.length()+width*0.35,width,tint)
	stem.quaternion = Quaternion(Vector3.UP,v.normalized())

func bead(x,y,z,w,tint):
	b(x,y,z,w,w,w,tint)

func crown(y,z,count,tint):
	for i in range(count):
		var j = i-(count-1)*0.5
		b(j*0.21,y-abs(j)*0.04,z,0.16,0.48,0.25,tint,-j*0.41,0.17)

func ball(w=1.07):
	face(w*0.5+0.17,0,w,w*0.95,w*0.85)
	feet(w*0.28)

func collar(y,z,r,tint):
	for j in range(8):
		var a = TAU*j/8
		bead(sin(a)*r,y,cos(a)*r+z,0.22,tint)

func build_johto(game,parent,id,shiny):
	g = game
	n = parent
	rare = shiny
	c = Color(PALETTE[id][1 if rare else 0])
	pale = c.lerp(IVORY,0.55)
	dark = c.darkened(0.32)
	var leaf = ORANGE if rare else LEAF
	var ruby = BLUE if rare else RED
	match id:
		152,153,154:
			var h = 0.86+(id-152)*0.43
			b(0,0.57,0.16,0.96,0.73,1.31,c)
			for s in SIDES:
				for z in [-0.31,0.61]:
					b(s*0.31,0.22,z,0.29,0.44,0.32,c)
			b(0,h*0.5+0.27,-0.42,0.53,h-0.15,0.48,c)
			face(h,-0.63,0.88,0.73,0.77)
			if id==154:
				for j in range(8):
					var a = j*TAU/8
					b(sin(a)*0.58,1.08,-0.41+cos(a)*0.58,0.49,0.17,0.73,ORANGE if rare else PINK,0,0.26).rotation.y = a
				for s in SIDES:
					stalk(s*0.21,2,-0.65,s*0.12,0.47,-0.18,0.07,GOLD)
					bead(s*0.33,2.47,-0.83,0.13,GOLD)
			else:
				collar(h-0.29,-0.51,0.43,leaf)
				b(0,h+0.56,-0.44,0.32,0.13,0.86,leaf,0,-0.74)
				b(0,h+0.84,0.06,0.21,0.11,0.45,leaf,0,-0.22)
				if id==153:
					for s in SIDES:
						for j in range(3):
							b(s*0.49,0.95,-0.71+j*0.29,0.38,0.12,0.26,leaf,-s*0.56)
		155,156,157:
			var big = id==157
			var h = 1.52 if big else (1.03 if id==156 else 0.8)
			var z = -0.28 if big else -0.67
			var back = Color("#733942") if rare else TEAL
			torso(0.91,h-0.12)
			b(0,h*0.58+0.14,0.43,0.93,h*0.73,0.62,back)
			face(h,z,0.86,0.64,0.86)
			b(0,h+0.27,z,0.89,0.22,0.9,back)
			b(0,h-0.08,z-0.58,0.42,0.23,0.57,c)
			bead(0,h-0.05,z-0.87,0.11,BLACK)
			arms(h*0.55)
			for i in range(5 if big else 3):
				var x = (i-(2 if big else 1))*0.27
				flame(x,h+0.14-abs(x)*0.28,0.34 if big else 0.73)
			if id==156:
				flame(0,1.47,-0.48)
				tail(0.6,back)
		158,159,160:
			var w = 0.79+(id-158)*0.19
			torso(w,w)
			face(w+0.31,-0.19,w+0.12,0.75)
			arms(w*0.69,w*0.59)
			b(0,w+0.11,-0.76,w,0.25,0.68,c)
			b(0,w-0.08,-0.72,w*0.97,0.13,0.66,IVORY)
			belly(w*0.52,-0.31,w*0.73,0.44,IVORY)
			tail(0.61,c)
			for s in SIDES:
				bead(s*w*0.32,w,-1.07,0.11,SNOW)
				if id==159:
					b(s*0.22,0.55,-0.33,0.14,0.14,0.04,RED,0.77)
				if id==160:
					bead(s*0.63,1,-0.02,0.42,dark)
			spikes(w+0.76,-0.27,3,RED)
			spikes(w+0.15,0.4,3,RED)
		161,162:
			var tall = id==161
			var h = 1.47 if tall else 1.03
			for j in range(6):
				var y = 0.17+j*0.18 if tall else 0.29+j*0.11
				b(0,y,0.5-j*0.12 if tall else 1.61-j*0.33,0.44+j*0.06,0.34 if tall else 0.56,0.5,dark if j%2==0 else pale)
			if tall:
				b(0,1.06,0,0.96,0.84,0.83,c)
				ring(0,1.01,-0.43,0.26,IVORY)
			else:
				feet()
				arms(0.66)
			face(h,-0.31,0.94,0.65)
			ears(h+0.42,-0.29,0.48 if tall else 0.25)
			bead(0,h-0.04,-0.72,0.1,BLACK)
		163,164:
			var h = 1.07 if id==163 else 1.48
			b(0,h*0.61,0,1.03,h*0.87,0.86,c)
			belly(h*0.51,-0.44,0.76,0.49,pale)
			b(0,h,-0.07,1.04,0.71,0.83,c)
			eyes(h,-0.49,0.25)
			b(0,h-0.17,-0.54,0.19,0.2,0.23,GOLD)
			for s in SIDES:
				ring(s*0.25,h,-0.49,0.16,RED if id==163 else IVORY)
				b(s*0.24,h+0.34,-0.46,0.13,0.68,0.13,BLACK if id==163 else pale,-s*0.68)
				b(s*0.56,h*0.65,0,0.27,0.72,0.69,dark,s*0.28)
				b(s*(0.24 if id==164 else 0.03),0.12,0,0.28,0.24,0.39,PINK)
		165,166:
			var w = 1.0 if id==165 else 0.72
			b(0,0.83,0.15,w,0.94,0.83,c)
			belly(0.81,-0.28,w*0.8,0.74,IVORY)
			face(1.42,-0.16,w,0.66)
			feet(0.2,BLACK)
			for s in SIDES:
				stalk(s*0.17,1.69,-0.2,s*0.17,0.43,0,0.08,BLACK)
				for j in range(2):
					b(s*w*0.56,1-j*0.37,0,0.39,0.13,0.16,BLACK)
					bead(s*w*0.76,1-j*0.37,-0.1,0.28,SNOW)
					bead(s*0.21,1-j*0.37,0.57,0.21,BLACK)
				if id==166:
					b(s*0.54,1.11,0.39,0.43,0.84,0.16,pale,-s*0.95)
		167,168:
			b(0,0.67,0.35,1,0.81,0.99,c)
			face(0.53,-0.49,0.78,0.58)
			b(0,0.91,-0.69,0.11,0.42,0.12,IVORY,0,-0.48)
			for s in SIDES:
				bead(s*0.18,0.31,-0.92,0.16,RED)
				for j in range(3):
					var z = j*0.38-0.31
					stalk(s*0.36,0.54,z,s*0.48,0.23,0,0.14,VIOLET if id==168 else dark)
					stalk(s*0.84,0.77,z,s*0.29,-0.69,0,0.14,GOLD)
					bead(s*0.99,0.42,z,0.17,BLACK)
				if id==168:
					b(s*0.26,1.24,0.61,0.15,0.59,0.19,VIOLET,-s*0.46)
		169:
			face(1.1,0)
			ears(1.57,0)
			for s in SIDES:
				for j in SIDES:
					b(s*0.83,1.02+j*0.43,0.03,1.08,0.43,0.13,c,s*j*0.48)
					b(s*1.02,1.02+j*0.47,-0.04,0.71,0.29,0.04,TEAL,s*j*0.48)
				bead(s*0.14,0.91,-0.43,0.11,IVORY)
		170,171:
			face(0.87,0,1.14,0.78,1.22)
			for s in SIDES:
				b(s*0.59,0.76,0.02,0.47,0.13,0.44,pale,s*0.44)
				b(s*0.21,0.94,0.81,0.43,0.53,0.19,c,s*0.65)
				if id==170:
					stalk(s*0.17,1.21,0,s*0.58,0.47,0,0.05,TEAL)
					stalk(s*0.75,1.68,0,s*0.28,-0.5,-0.28,0.05,TEAL)
					bead(s*1.03,1.18,-0.28,0.29,GOLD)
			if id==171:
				belly(0.73,-0.62,0.74,0.24,IVORY)
				stalk(0,1.22,0,0,0.39,-0.52,0.07,TEAL)
				bead(0,1.61,-0.52,0.36,GOLD)
				bead(0,1.39,-0.78,0.21,GOLD)
		172,173,174,175,176:
			if id==176:
				torso()
				b(0,1.13,0,0.39,0.93,0.39,c)
				face(1.65,-0.14,0.67,0.59,0.63)
				wings(0.87,SNOW,IVORY)
			else:
				ball(1.02)
				arms(0.61,0.55)
			if id==172:
				for s in SIDES:
					b(s*0.54,1.53,0,0.42,0.89,0.22,BLACK,-s*0.66)
					b(s*0.47,1.42,-0.12,0.24,0.44,0.04,c,-s*0.66)
					bead(s*0.37,0.61,-0.44,0.15,PINK)
				stalk(0,0.39,0.19,0.19,0.04,0.49,0.13,BLACK)
				b(0.38,0.52,0.67,0.63,0.26,0.16,BLACK,0.6)
			elif id==173:
				ears(1.21,0,0.49,FUR)
				bead(0.09,1.29,-0.27,0.26,pale)
			elif id==174:
				for j in range(-1,2):
					bead(j*0.22,1.23-abs(j)*0.08,0,0.31,c)
				ring(0,1,-0.45,0.09,dark)
			else:
				crown(2.02 if id==176 else 1.28,0,5,c)
				var z = -0.32 if id==176 else -0.46
				belly(0.46,z,0.76,0.49,SNOW)
				for s in SIDES:
					b(s*0.19,0.47,z-0.024,0.16,0.17,0.03,BLUE if s==1 else RED,0.77)
		177,178,198,225:
			var h = 0.79 if id==177 else (1.59 if id==178 else 1.24)
			b(0,h*0.52,0,0.88,h*0.85,0.76,SNOW if id==178 else c)
			face(h,-0.12,0.91,0.72)
			b(0,h-0.09,-0.66,0.29,0.16,0.47,GOLD)
			feet(0.23,GOLD)
			for s in SIDES:
				b(s*0.5,h*0.6,0.06,0.21,h*0.72,0.79,SNOW if id==178 else dark,s*0.24)
				if id in [177,178]:
					b(s*0.52,h*0.47,-0.35,0.21,0.21,0.06,RED)
					b(s*0.21,h*0.61,-0.41,0.41,0.12,0.06,BLACK,s*0.51)
			if id==198:
				b(0,1.59,0,1.29,0.12,0.98,c)
				crown(1.83,0,3,c)
				b(0,0.86,0.69,0.71,0.87,0.51,c,0,0.67)
			elif id==225:
				collar(0.97,0,0.51,SNOW)
				crown(1.63,0,5,SNOW)
				bead(0.46,0.51,0.59,0.89,SNOW)
				belly(h,-0.524,0.79,0.52,SNOW)
			else:
				b(0,h+0.34,0.27,0.23,0.17,0.83,RED,0,-0.37)
		179,180,181:
			if id==179:
				quad()
				for s in SIDES:
					for j in range(3):
						bead(s*0.27,0.79,j*0.39-0.17,0.57,IVORY if not rare else PINK)
			else:
				upright()
				belly(0.54,-0.316,0.59,0.6,IVORY)
			var y = 0.9 if id==179 else 1.17
			var z = -0.65 if id==179 else -0.13
			for s in SIDES:
				for j in range(3):
					b(s*(0.51+j*0.14),y+j*0.09,z,0.16,0.19,0.2,GOLD if j==1 else BLACK,-s*0.49)
			if id!=181:
				collar(y+0.36,z,0.28,IVORY if id==179 else SNOW)
			else:
				bead(0,1.41,-0.54,0.18,RED)
			for j in range(5):
				bead(0,0.59+j*0.13,0.5+j*0.18,0.22,BLACK if j%2 else GOLD)
			bead(0,1.26,1.43,0.38,[ORANGE,BLUE,RED][id-179])
		182,188,192:
			torso(0.6)
			face(1.19,-0.13,0.89,0.71)
			arms(0.66,0.49,leaf)
			if id==182:
				for j in range(8):
					var a = TAU*j/8
					b(sin(a)*0.42,0.43,cos(a)*0.42,0.39,0.73,0.23,GOLD if j%2 else leaf,0,0.5).rotation.y = a
				for s in SIDES:
					for j in range(5):
						bead(s*0.31+sin(j*TAU/5)*0.17,1.56+cos(j*TAU/5)*0.17,-0.23,0.24,RED)
					bead(s*0.31,1.56,-0.36,0.19,GOLD)
			elif id==188:
				for j in range(8):
					b(sin(j*PI/4)*0.41,1.59,cos(j*PI/4)*0.41,0.34,0.16,0.61,GOLD).rotation.y = j*PI/4
				bead(0,1.66,0,0.49,IVORY)
			else:
				fan(11,1.19,-0.14,0.59,GOLD)
				belly(1.18,-0.54,0.84,0.68,Color("#ffdf76"))
		183,184,187,189:
			ball()
			arms()
			if id in [183,184]:
				belly(0.48,-0.46,0.78,0.47,IVORY)
				for s in SIDES:
					var h = 0.46 if id==183 else 0.89
					b(s*0.41,1.21+h*0.31,0,0.37,h,0.24,c,-s*0.34)
					b(s*0.41,1.21+h*0.31,-0.13,0.2,h*0.68,0.04,RED,-s*0.34)
					if id==184:
						bead(s*0.33,0.77,-0.46,0.11,SNOW)
				for j in range(3):
					stalk(0.43+j*0.23,0.51+(j%2)*0.33,0.29,0.23,0.33 if j%2==0 else -0.33,0,0.07,BLACK)
				bead(1.17,0.87,0.29,0.36,c)
			elif id==187:
				ears(1.24,0,0.33)
				for s in SIDES:
					for j in range(3):
						b(s*(0.21+j*0.27),1.38+j*0.14,0,0.46,0.14,0.32,leaf,s*0.51)
			else:
				for s in SIDES:
					bead(s*0.79,0.77,0,0.66,IVORY)
				bead(0,1.54,0,0.77,IVORY)
		185:
			b(0,0.94,0,0.57,1.61,0.56,c)
			feet(0.29)
			eyes(1.44,-0.29,0.15)
			for s in SIDES:
				stalk(0,1.68,0,s*0.24,0.36,0,0.14,c)
				stalk(s*0.21,0.79,0,s*0.65,0.37,0,0.17,c)
				for j in range(-1,2):
					bead(s*0.89+j*0.21,1.38-abs(j)*0.17,0,0.27,leaf)
			for j in range(3):
				bead(0.11 if j%2 else -0.11,0.57+j*0.22,-0.28,0.13,GOLD)
		186,194,195,202:
			torso(1.03)
			face(1.14,-0.07,1.22,0.74)
			belly(1.04,-0.48,0.51,0.047,BLACK)
			if id!=194:
				arms(0.8,0.66)
			if id==186:
				belly(0.59,-0.316,0.72,0.66,GOLD)
				ring(0,0.59,-0.34,0.22,dark)
				bead(0,0.59,-0.34,0.12,dark)
				stalk(0,1.5,0,0.11,0.32,0,0.07,BLACK)
				ring(0.01,1.85,0,0.13,BLACK)
			elif id==194:
				for s in SIDES:
					b(s*0.78,1.14,0,0.52,0.09,0.12,VIOLET)
					for j in range(2):
						b(s*(0.77+j*0.23),1.14,0,0.09,0.46+j*0.18,0.11,VIOLET)
				for j in range(3):
					belly(0.41+j*0.16,-0.31,0.36,0.067,TEAL)
			elif id==202:
				stalk(0.53,0.68,0,0.46,0.92,0,0.26,c)
				b(0.59,0.51,0.52,0.34,0.87,0.27,BLACK,-0.77)
				bead(0.86,0.81,0.39,0.15,SNOW)
			else:
				tail(0.92,dark)
				spikes(1.07,0.39,3,TEAL)
		190,196,209,210,215,216,217:
			if id==196:
				quad()
				ears(1.47,-0.65,0.76)
				bead(0,1.09,-1.06,0.16,RED)
				stalk(0,0.57,0.63,0,0.51,0.63,0.1,c)
				for s in SIDES:
					stalk(0,1.08,1.26,s*0.32,0.56,0.12,0.09,c)
					b(s*0.55,0.83,-0.64,0.39,0.13,0.24,c,-s*0.41)
			else:
				upright(1.1 if id in [217,210] else 0.81)
				if id==190:
					belly(1.16,-0.535,0.83,0.55,IVORY)
					stalk(0,0.46,0.27,1.07,0.94,0.34,0.14,c)
					bead(1.06,1.42,0.61,0.39,IVORY)
					for j in range(-1,2):
						bead(1.06+j*0.24,1.72-abs(j)*0.13,0.61,0.23,IVORY)
				if id in [209,210]:
					b(0,0.98,-0.56,0.79,0.32,0.24,dark)
					for s in SIDES:
						b(s*0.31,1.06,-0.71,0.13,0.36 if id==210 else 0.19,0.11,IVORY)
					if id==209:
						b(0,0.43,0,1.08,0.27,0.97,c)
						collar(0.8,0,0.47,BLUE)
					else:
						collar(0.81,0,0.46,BLACK)
				if id==215:
					bead(0,1.41,-0.55,0.14,GOLD)
					b(0.36,1.72,0,0.24,0.89,0.21,ruby,-0.52)
					crown(0.73,0.69,3,ruby)
				if id==216:
					ring(0,1.41,-0.54,0.126,IVORY)
					bead(0.042,1.45,-0.578,0.17,c)
				if id==217:
					ring(0,0.56,-0.32,0.28,GOLD)
				for s in SIDES:
					bead(s*0.43,1.48,0,0.36,BLACK if id in [209,210] else c)
					if id in [215,217]:
						for j in range(3):
							b(s*(0.48+j*0.089),0.36,-0.23,0.06,0.21,0.24,IVORY,0,0.52)
		191:
			face(0.56,0,0.88,1.01,0.8)
			for s in SIDES:
				b(s*0.31,0.37,-0.41,0.13,0.64,0.03,FUR,-s*0.31)
				b(s*0.21,1.19,0,0.58,0.13,0.28,leaf,s*0.52)
			crown(1.01,0,3,c)
		193:
			face(0.96,-0.51,0.79,0.56,0.55)
			belly(0.96,-0.788,0.68,0.44,LEAF)
			for s in SIDES:
				b(s*0.39,0.96,-0.53,0.19,0.51,0.41,LEAF)
			for j in range(6):
				bead(0,0.96,-0.15+j*0.26,0.28,c if j%2 else dark)
			for s in SIDES:
				for j in range(2):
					b(s*0.72,1.01,j*0.41,1.41,0.09,0.32,SNOW,s*0.14).rotation.y = -s*0.18
					b(s*1.21,1.09,j*0.41+0.21,0.14,0.12,0.33,BLACK)
				stalk(0,0.91,0,s*0.38,-0.41,0,0.06,BLACK)
		199:
			upright(1.05)
			b(0,1.03,-0.64,0.69,0.23,0.34,IVORY)
			collar(0.81,0,0.55,IVORY)
			for j in range(3):
				b(0,1.67+j*0.22,0,1.06-j*0.27,0.29,0.94-j*0.18,STEEL)
			bead(0,1.64,-0.49,0.21,RED)
			tail(0.71,c)
		200:
			face(1.16,0)
			collar(0.72,0,0.47,RED)
			for j in range(-2,3):
				b(j*0.26,0.58,0.14,0.28,0.56,0.49,c,-j*0.34)
				b(j*0.27,1.56-abs(j)*0.11,0.12,0.31,0.47,0.32,c,-j*0.53)
				bead(j*0.35,1.76-abs(j)*0.16,0.12,0.19,PINK)
		201:
			ring(0,1.23,0,0.39,c)
			b(0,1.23,0,0.69,0.69,0.1,SNOW)
			g.dot_eye(n,Vector3(0,1.23,-0.065),0.24)
			b(0,0.54,0,0.14,0.76,0.15,c)
			for s in SIDES:
				stalk(0,0.25,0,s*0.28,-0.16,0,0.13,c)
				stalk(0.33,1.22+s*0.22,0,0.54,-s*0.22,0,0.12,c)
		203,234:
			quad(true)
			ears(1.64,-0.63,0.41)
			b(0,1.09,-1.11,0.51,0.23,0.23,FUR)
			for s in SIDES:
				if id==234:
					stalk(s*0.21,1.48,-0.57,s*0.32,0.91,0,0.11,GOLD)
					ring(s*0.52,2.08,-0.58,0.21,GOLD)
					bead(s*0.52,2.08,-0.58,0.16,BLACK)
				else:
					bead(s*0.43,0.86,0.14,0.21,FUR)
					bead(s*0.17,1.72,-0.69,0.14,FUR)
			if id==203:
				b(0,0.82,0.57,0.91,0.79,0.53,BLACK)
				stalk(0,0.91,0.74,0.54,0.59,0.38,0.12,BLACK)
				bead(0.63,1.55,1.1,0.48,BLACK)
				eyes(1.61,0.85,0.1,0.63,0.078)
				b(0.63,1.48,0.85,0.31,0.09,0.02,IVORY)
		204,205:
			if id==204:
				for j in range(5):
					var w = 1.33-abs(j-2)*0.21
					b(0,0.38+j*0.24,0,w,0.21,w,c if j%2 else dark,0.09).rotation.y = j*0.64
				crown(1.47,0,3,c)
				belly(1.11,-0.71,0.64,0.23,RED)
				eyes(1.1,-0.73)
			else:
				b(0,0.86,0,1.21,0.51,1.13,RED)
				eyes(0.86,-0.58)
				for s in SIDES:
					b(0,0.86+s*0.41,0,1.44,0.39,1.29,c)
					b(0,0.86+s*0.64,0,1.02,0.17,0.95,pale)
					b(s*0.76,0.86,0,0.67,0.26,0.32,RED)
					ring(s*0.24,0.86,-0.57,0.16,SNOW)
		206,211,223:
			face(0.84,0,1.12,0.94,1.18)
			for s in SIDES:
				b(s*0.67,0.82,0.18,0.55,0.14,0.5,IVORY,s*0.39)
			if id==206:
				belly(0.67,-0.6,0.62,0.41,TEAL)
				for j in range(4):
					bead(0,0.83+j*0.09,0.64+j*0.24,0.53-j*0.1,c if j%2 else dark)
			elif id==211:
				fan(8,0.84,0,0.63,c,0.23)
				bead(0,0.72,-0.62,0.19,PINK)
				b(0,0.88,0.89,0.19,0.74,0.62,pale)
			else:
				for s in SIDES:
					for j in range(2):
						b(s*0.56,0.95,j*0.38,0.04,0.49,0.12,dark,0,0.56)
					b(0,0.83+s*0.25,0.79,0.19,0.71,0.27,IVORY,0,s*0.59)
		207,212,214:
			upright()
			if id==207:
				ears(1.63,0,0.68)
				wings(0.83,VIOLET,c)
				tail(0.86,c)
				bead(0,1.19,1.44,0.37,c)
			elif id==212:
				crown(1.63,0,3,c)
				wings(1.05,SNOW,STEEL)
			else:
				b(0,1.83,-0.39,0.19,0.86,0.21,c)
				for s in SIDES:
					stalk(0,2.19,-0.39,s*0.29,0.27,0,0.13,c)
					stalk(s*0.48,0.89,0,s*0.52,-0.41,0,0.28,c)
					bead(s*1.02,0.42,-0.09,0.25,IVORY)
			if id!=214:
				for s in SIDES:
					stalk(s*0.39,0.82,0,s*0.48,0.18,-0.26,0.17,c)
					bead(s*0.97,1,-0.34,0.46,c)
					for j in SIDES:
						b(s*0.97,1+j*0.19,-0.64,0.33,0.16,0.47,c,0,j*0.41)
					if id==212:
						bead(s*0.97,1.23,-0.36,0.16,GOLD)
		208:
			for j in range(9):
				var w = 0.86-j*0.063
				b(sin(j*0.62)*0.54,maxf(0.29,1.74-j*0.34),j*0.41-0.61,w,w,0.57,c if j%2 else dark,0.24*j)
				if j in [2,4,6]:
					b(sin(j*0.62)*0.54,maxf(0.29,1.74-j*0.34),j*0.41-0.61,w+0.89,0.19,0.21,STEEL)
			face(1.91,-0.79,1.39,0.91,0.97)
			b(0,1.66,-1.27,1.43,0.28,0.33,dark)
			for j in range(-2,3):
				bead(j*0.23,1.76,-1.44,0.21,IVORY)
			spikes(2.39,-0.84,3,c)
		213:
			b(0,0.47,0,1.19,0.71,1.17,c)
			for s in SIDES:
				for z in [-0.39,0.39]:
					stalk(s*0.38,0.38,z,s*0.53,-0.22,0,0.23,GOLD)
					bead(s*0.54,0.46,z,0.28,IVORY)
			stalk(0,0.7,-0.32,0,0.84,-0.11,0.23,GOLD)
			bead(0,1.56,-0.46,0.48,GOLD)
			eyes(1.58,-0.71,0.13,0,0.09)
			ring(0,0.46,-0.6,0.19,IVORY)
		218,219:
			b(0,0.19,0.14,1.16,0.36,1.72,c)
			b(0,0.66,-0.51,0.69,0.92,0.64,c)
			for s in SIDES:
				bead(s*0.23,1.11,-0.69,0.29,GOLD)
				b(s*0.27,1.34,-0.52,0.19,0.41,0.21,c,-s*0.44)
			eyes(1.12,-0.84)
			if id==219:
				bead(0,0.84,0.47,1.06,Color("#514856"))
				for s in SIDES:
					ring(s*0.29,0.94,-0.07,0.18,ORANGE)
					b(s*0.536,0.81,0.46,0.03,0.89,0.09,ORANGE,0,0.63)
				flame(0,1.49,0.58)
		220,221:
			var h = 0.74 if id==220 else 1.31
			b(0,h/2+0.12,0,1.21,h,1.44,c)
			feet(0.36,dark)
			eyes(0.57,-0.73,0.29)
			b(0,0.42,-0.79,0.42,0.23,0.19,PINK)
			for s in SIDES:
				bead(s*0.096,0.43,-0.89,0.06,BLACK)
				if id==221:
					b(s*0.39,0.33,-0.91,0.15,0.51,0.17,IVORY,-s*0.34)
					b(s*0.29,1.09,-0.75,0.49,0.77,0.19,c,s*0.09)
					b(s*0.53,1.41,-0.32,0.27,0.29,0.34,dark,-s*0.53)
			if id==220:
				for j in range(3):
					b(0,0.87,j*0.42-0.41,1.19,0.04,0.14,dark)
		222:
			ball()
			belly(0.46,-0.46,0.96,0.31,SNOW)
			for j in range(-2,3):
				var x = j*0.24
				stalk(x,0.94,0,x*0.84,0.86-abs(x),0,0.15,c)
				stalk(x*1.6,1.29,0,0.22,0.19,0,0.11,c)
		224:
			face(0.89,0,1.03,0.94,0.96)
			b(0,0.79,-0.61,0.34,0.31,0.43,dark)
			for j in range(8):
				var a = j*PI/4
				b(sin(a)*0.55,0.28,cos(a)*0.55,0.23,0.26,0.98,c).rotation.y = a
				bead(sin(a)*0.94,0.41,cos(a)*0.94,0.19,GOLD)
		226,227:
			if id==226:
				face(0.89,0,1.26,0.48,1.39)
				b(0,0.69,0,1.21,0.14,1.41,IVORY)
				for s in SIDES:
					stalk(s*0.36,1,-0.52,s*0.13,0.34,-0.43,0.14,dark)
					for j in range(3):
						b(s*(0.78+j*0.38),0.92+j*0.09,0.03,0.48,0.18,1.21-j*0.34,c,s*0.24)
				b(0,0.86,1.31,0.09,0.09,1.42,dark)
			else:
				torso()
				face(1.19,-0.21,0.65,0.62,0.81)
				b(0,1.11,-0.86,0.31,0.19,0.61,STEEL)
				crown(1.57,0,3,c)
				wings(1.09,c,RED if not rare else LEAF)
				tail(0.74,dark)
		228,229:
			quad(id==229)
			var h = 0.9 if id==228 else 1.21
			b(0,h-0.14,-1.12,0.51,0.29,0.31,ORANGE)
			for j in range(3):
				b(0,h-0.01,0.01+j*0.31,0.98,0.16,0.13,IVORY)
			for s in SIDES:
				for z in [-0.31,0.61]:
					b(s*0.28,0.24,z,0.32,0.12,0.38,IVORY)
				if id==229:
					stalk(s*0.36,1.47,-0.54,s*0.29,0.51,0.11,0.16,IVORY)
					stalk(s*0.65,1.98,-0.43,-s*0.27,0.09,0.22,0.13,IVORY)
				else:
					bead(s*0.42,1.31,-0.47,0.32,c)
			if id==229:
				tail(0.87,c)
				bead(0,1.21,1.42,0.26,c)
			else:
				belly(1.16,-1.06,0.26,0.14,IVORY)
		230:
			face(1.47,-0.19,0.81,0.71,0.82)
			b(0,1.39,-0.96,0.24,0.25,0.86,c)
			b(0,0.86,0,0.64,0.81,0.66,c)
			belly(0.82,-0.34,0.51,0.57,GOLD)
			crown(1.92,0,3,dark)
			ring(0,0.39,0,0.33,c)
			for s in SIDES:
				b(s*0.36,1.04,0.46,0.19,0.93,0.59,IVORY,-s*0.44)
		231,232:
			quad()
			var band = ORANGE if id==231 else BLACK
			for s in SIDES:
				b(s*0.59,0.93,-0.49,0.39,0.74,0.27,c,-s*0.34)
				b(s*0.61,1.03,-0.64,0.19,0.48,0.05,band,-s*0.34)
				if id==232:
					stalk(s*0.31,0.76,-0.99,s*0.42,0.19,-0.53,0.17,IVORY)
			b(0,0.69,-1.16,0.29,0.76,0.27,band if id==232 else c)
			b(0,0.41,-1.35,0.31,0.25,0.43,c)
			if id==232:
				for j in range(6):
					b(0,1.31-maxi(j-2,0)*0.13,-0.88+j*0.31,0.57,0.21,0.29,BLACK)
		233:
			b(0,0.48,0.09,1.02,0.71,1.16,c)
			face(1.13,-0.37,0.79,0.77,0.81)
			var shade = VIOLET if rare else BLUE
			b(0,1.01,-0.96,0.42,0.23,0.47,shade)
			feet(0.43,shade)
			b(0,0.89,0.74,0.28,0.93,0.29,shade,0,0.43)
		235:
			upright()
			b(0,1.55,-0.07,1.13,0.21,1.01,c)
			bead(0,1.72,0,0.28,c)
			for s in SIDES:
				b(s*0.51,1.11,-0.14,0.24,0.54,0.32,FUR)
			stalk(0,0.42,0.29,0.96,0.66,0.22,0.13,c)
			b(1.02,1.29,0.51,0.28,0.51,0.28,RED if rare else LEAF,-0.21)
		236,237,238,239,240,241,242:
			upright(1.14 if id>=241 else 0.82)
			match id:
				236:
					crown(1.69,0,3,c)
					b(0,0.43,0,0.89,0.31,0.83,FUR)
					feet(0.29,FUR)
				237:
					b(0,1.73,-0.09,0.23,0.48,0.26,c)
					for s in SIDES:
						bead(s*0.56,0.48,-0.04,0.31,BLUE)
						stalk(0,0.53,0.23,s*0.81,0.61,0.35,0.14,FUR)
						bead(s*0.81,1.14,0.58,0.29,BLUE)
				238:
					b(0,1.53,0,1.08,0.37,0.98,GOLD)
					b(0,1.05,-0.56,0.38,0.16,0.14,RED)
					for s in SIDES:
						bead(s*0.41,1.33,-0.16,0.34,GOLD)
				239:
					for s in SIDES:
						b(s*0.26,1.77,0,0.26,0.59,0.31,c)
						b(s*0.26,1.93,-0.16,0.08,0.1,0.03,BLACK)
						b(s*0.69,0.71,0,0.74,0.27,0.39,c)
						b(s*0.83,0.71,0,0.14,0.29,0.41,BLACK)
					belly(0.61,-0.31,0.11,0.46,BLACK)
				240:
					crown(1.58,-0.11,4,c)
					b(0,1.05,-0.66,0.48,0.24,0.34,GOLD)
					belly(0.55,-0.31,0.49,0.51,GOLD)
					tail(0.56,c)
				241:
					b(0,1.49,0,1,0.24,0.84,BLACK)
					b(0,1.07,-0.61,0.51,0.26,0.28,PINK)
					belly(0.56,-0.32,0.84,0.62,IVORY)
					for s in SIDES:
						b(s*0.47,1.58,0,0.15,0.43,0.16,IVORY,-s*0.67)
						bead(s*0.21,0.49,-0.35,0.13,PINK)
				242:
					bead(0,0.54,-0.31,0.41,IVORY)
					b(0,0.34,-0.39,0.71,0.31,0.37,pale)
					for s in SIDES:
						bead(s*0.47,1.36,0,0.39,c)
						for j in range(3):
							b(s*0.69,0.44+j*0.15,0,0.52,0.11,0.48,SNOW,s*0.39)
		243,244,245:
			quad(true)
			var mane = [VIOLET,STEEL,VIOLET][id-243]
			for j in range(5):
				b(0,1.57-j*0.07,j*0.33-0.41,1.17-j*0.13,0.49-j*0.051,0.55,mane if not rare else STEEL,0.16*sin(j*1.7))
			for s in SIDES:
				b(s*0.52,1.17,-0.71,0.29,0.63,0.44,IVORY,-s*0.41)
				if id==243:
					b(s*0.24,1.47,-1.07,0.61,0.15,0.12,BLACK,s*0.45)
					b(s*0.21,0.94,-1.12,0.12,0.43,0.16,SNOW)
					for j in range(3):
						b(s*0.44,0.94,j*0.27,0.04,0.45,0.14,BLACK,0,0.44)
				elif id==244:
					b(s*0.38,1.42,-1.08,0.19,0.64,0.11,RED,-s*0.72)
					b(s*0.29,1.11,-1.09,0.73,0.17,0.17,IVORY,s*0.44)
					for j in range(3):
						b(s*0.54,1.36-j*0.12,j*0.32,0.19,0.71,0.34,STEEL,-s*0.61,0.56)
				else:
					stalk(0,1.48,-0.78,s*0.42,0.52,0,0.17,TEAL)
					stalk(s*0.42,2,-0.78,-s*0.42,0.42,0.21,0.17,TEAL)
					for j in range(9):
						b(s*(0.71+0.15*sin(j)),1.32+0.31*cos(j*0.78),j*0.27-0.46,0.09,0.09,0.39,SNOW,0,0.73*sin(j*0.78))
					b(s*0.44,0.89,0.13,0.04,0.33,0.33,SNOW,0,0.79)
			if id==244:
				b(0,1.58,-1.08,0.31,0.51,0.21,GOLD)
			if id==243:
				stalk(0,0.89,0.68,0.34,0.54,0.61,0.085,BLUE)
				stalk(0.34,1.43,1.29,-0.51,0.42,0.34,0.085,BLUE)
		246,247,248:
			if id==247:
				face(1,0,1.09,1.35,0.91)
				crown(1.75,0,4,c)
				for s in SIDES:
					for j in range(3):
						b(s*0.57,0.54+j*0.32,0,0.41,0.17,0.43,dark,s*0.52)
				b(0,0.26,0,0.53,0.34,0.53,c)
			elif id==246:
				upright()
				b(0,1.79,-0.03,0.24,0.71,0.31,c,0,0.41)
				b(0,0.57,-0.31,0.41,0.41,0.03,RED,0.79)
				tail(0.52,c)
			else:
				torso(1.29,1.29)
				face(1.76,-0.39,1.02,0.82,0.94)
				b(0,1.58,-0.92,0.69,0.31,0.41,c)
				belly(0.81,-0.32,0.81,0.93,BLUE if not rare else VIOLET)
				tail(1.22,c)
				crown(2.24,-0.19,3,c)
				for s in SIDES:
					b(s*0.73,1.09,-0.16,0.37,0.77,0.41,c,s*0.41)
					for j in range(4):
						b(s*0.56,1.91-j*0.26,j*0.33+0.21,0.28,0.79,0.23,dark,-s*0.71,0.69)
						b(s*0.48,0.61+j*0.2,-0.32,0.13,0.12,0.04,BLACK,0.71)
		249,250:
			var sea = id==249
			var trim = (PINK if rare else TEAL) if sea else GOLD
			b(0,1,0,1.08,1.07,1.33,c)
			belly(0.96,-0.68,0.79,0.86,BLUE if sea else IVORY)
			stalk(0,1.14,-0.32,0,0.78,-0.43,0.49,c)
			face(2,-0.77,0.71,0.64,0.74)
			b(0,1.93,-1.29,0.44,0.21,0.57,c if sea else GOLD)
			for s in SIDES:
				b(s*0.35,2.11,-0.91,0.17,0.24,0.71,trim,0,0.42)
				b(s*0.32,0.42,0,0.36,0.33,0.56,STEEL)
				stalk(s*0.36,1.23,0,s*0.91,0.59,0.07,0.44,c)
				for j in range(5):
					var x = s*(0.86+j*0.29)
					var y = 1.42+j*0.21
					b(x,y,0.13,0.37,0.81,0.63,c,-s*0.41,0.36)
					b(x+s*0.19,y+0.42,0,0.31,0.57,0.48,c if sea else GOLD,-s*0.51)
					if not sea:
						b(x+s*0.34,y+0.69,0,0.28,0.32,0.45,LEAF,-s*0.51)
			if sea:
				spikes(1.58,0.34,5,trim)
				b(0,0.96,1.31,0.41,0.39,1.71,c)
				b(0,0.96,2,0.81,0.14,0.29,trim)
			else:
				crown(2.43,-0.64,4,GOLD)
				for j in range(-3,4):
					b(j*0.21,0.73,1.18,0.29,0.18,1.64,GOLD,0,0.31).rotation.y = j*0.21
		251:
			b(0,0.8,0,0.46,0.59,0.43,leaf)
			face(1.39,-0.14,1.04,0.94,0.94)
			b(0,1.89,0.12,0.61,0.29,0.61,c,0,0.46)
			b(0,2.08,0.41,0.31,0.24,0.48,c,0,0.56)
			for s in SIDES:
				stalk(s*0.27,1.71,-0.51,s*0.19,0.53,-0.12,0.07,leaf)
				bead(s*0.46,2.24,-0.63,0.095,BLUE)
				b(s*0.41,0.86,0,0.57,0.14,0.19,c,s*0.16)
				b(s*0.16,0.49,0.12,0.19,0.41,0.24,leaf,s*0.33)
				b(s*0.42,1.07,0.39,0.39,0.83,0.13,SNOW,-s*0.81)
