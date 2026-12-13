extends "res://regional_toys.gd"

const KALOS = {
	650:["#b88050","#a95e43","child"], # Chespin
	651:["#8bb944","#874d37","round"], # Quilladin
	652:["#e4dfbe","#648c5a","gorilla"], # Chesnaught
	653:["#f8dd88","#b9b6b0","cub"], # Fennekin
	654:["#f6d76d","#9976ae","runner"], # Braixen
	655:["#b34236","#574965","dancer"], # Delphox
	656:["#74cae9","#b4e8ed","squat"], # Froakie
	657:["#448ccc","#4862a0","runner"], # Frogadier
	658:["#36518d","#33333c","fighter"], # Greninja
	659:["#96908a","#c7c3ba","child"], # Bunnelby
	660:["#918578","#c7c2b8","bear"], # Diggersby
	661:["#ef8055","#f9ba68","chick"], # Fletchling
	662:["#e76a3d","#d95233","bird"], # Fletchinder
	663:["#d95037","#b7353f","raptor"], # Talonflame
	664:["#5a5554","#e6e6da","crawler"], # Scatterbug
	665:["#595556","#ece9e5","cocoon"], # Spewpa
	666:["#4b4251","#e7e7ee","moth"], # Vivillon
	667:["#584641","#b28764","cub"], # Litleo
	668:["#55403c","#9f7147","hound"], # Pyroar
	669:["#f7f6dc","#e9dcfd","custom"], # Flabebe
	670:["#f2f5e5","#ddbaf1","custom"], # Floette
	671:["#f0eee2","#dec2f4","custom"], # Florges
	672:["#735745","#c09a62","cub"], # Skiddo
	673:["#967452","#d3b978","hound"], # Gogoat
	674:["#eae6de","#f3e4c3","child"], # Pancham
	675:["#414149","#734e45","gorilla"], # Pangoro
	676:["#efeee4","#333443","hound"], # Furfrou
	677:["#b7afbd","#efc6c9","child"], # Espurr
	678:["#434e86","#e2a843","upright"], # Meowstic
	679:["#628cad","#c44950","custom"], # Honedge
	680:["#c96794","#c84940","custom"], # Doublade
	681:["#deb962","#d3a342","custom"], # Aegislash
	682:["#f49ab2","#b588d7","orb"], # Spritzee
	683:["#c9598c","#8b549e","upright"], # Aromatisse
	684:["#fcebe9","#ebc492","orb"], # Swirlix
	685:["#f8e8ec","#edcbad","round"], # Slurpuff
	686:["#88b5da","#e9be65","orb"], # Inkay
	687:["#645683","#659670","ghost"], # Malamar
	688:["#99543c","#72925e","custom"], # Binacle
	689:["#61575a","#518276","golem"], # Barbaracle
	690:["#80564f","#795375","custom"], # Skrelp
	691:["#694743","#67714e","custom"], # Dragalge
	692:["#65b9db","#e65147","custom"], # Clauncher
	693:["#256696","#cf3936","custom"], # Clawitzer
	694:["#f6de67","#e75649","cub"], # Helioptile
	695:["#f7cd37","#e76546","runner"], # Heliolisk
	696:["#856050","#4a83c7","upright"], # Tyrunt
	697:["#b43e31","#4475b7","titan"], # Tyrantrum
	698:["#87cdeb","#f2f7f9","dinosaur"], # Amaura
	699:["#709cce","#e7f7fa","dinosaur"], # Aurorus
	# 700 uses the existing ribbon fox.
	701:["#f6f4e8","#67427e","fighter"], # Hawlucha
	702:["#f3ad43","#764431","round"], # Dedenne
	703:["#8593a7","#465874","custom"], # Carbink
	704:["#dac2de","#d7a669","blob"], # Goomy
	705:["#c6abcb","#d8a062","slug"], # Sliggoo
	706:["#d5bbdc","#f1c87f","dragon"], # Goodra
	707:["#c5c8cf","#e6cd72","custom"], # Klefki
	708:["#49434a","#655d6e","ghost"], # Phantump
	709:["#826153","#d8d6cc","custom"], # Trevenant
	710:["#d8885e","#9559be","round"], # Pumpkaboo
	711:["#573d3d","#543b57","custom"], # Gourgeist
	712:["#bcdff4","#c1e4ea","rock"], # Bergmite
	713:["#b9deef","#bde7eb","heavy"], # Avalugg
	714:["#9664ac","#48b998","bat"], # Noibat
	715:["#383443","#405b62","custom"], # Noivern
	716:["#344d89","#68c6d4","custom"], # Xerneas
	717:["#af3440","#cc3638","custom"], # Yveltal
	718:["#484c43","#dce6e8","custom"], # Zygarde
	719:["#f7b9cf","#ec7499","custom"], # Diancie
	720:["#c65a91","#f4be52","pixie"], # Hoopa
	721:["#993537","#e8af3d","heavy"], # Volcanion
}

func build_kalos(game,parent,id,shiny):
	g = game
	n = parent
	species_id = id
	rare = shiny
	var entry = KALOS[id]
	c = Color(entry[1 if shiny else 0])
	dark = c.darkened(0.33)
	pale = c.lerp(IVORY,0.48)
	accent = PINK if rare else RED
	foliage = Color("#c79a47") if rare else LEAF
	if entry[2]!="custom":
		body(entry[2])
	sculpt_kalos(id)
	if id not in [679,680,681,688,707]:
		eyes(y+0.03,z,width*0.49,0,clampf(width*0.25,0.085,0.14))

func cap(tint):
	b(0,y+0.34,z+0.39,width*2.16,0.24,0.91,tint)
	pair(width,y+0.05,z+0.42,0.14,0.56,0.79,tint)

func pointed_ears(outer,inside,h):
	pair(width,y+0.34+h*0.31,z+0.42,0.36,h,0.32,outer,-0.46)
	pair(width+0.03,y+0.36+h*0.31,z+0.24,0.22,h*0.71,0.07,inside,-0.46)

func blossom(x,h,d,r,tint):
	for i in range(6):
		var a = i*TAU/6
		b(x+r*sin(a),h,d+r*cos(a),r*1.31,0.14,r*1.31,tint)
	bead(x,h+0.07,d,r*1.42,GOLD)

func blade(x,h,d,angle):
	var metal = Color("#423c46") if rare else STEEL
	var pivot = Vector3(x,h,d)
	var axis = Vector3.UP.rotated(Vector3.FORWARD,-angle)
	var guard = Vector3.RIGHT.rotated(Vector3.FORWARD,-angle)
	var p = pivot-axis*0.73
	b(p.x,p.y,d,0.33,1.37,0.18,metal,angle)
	b(p.x,p.y,d-0.1,0.09,1.29,0.03,BLACK,angle)
	p = pivot-axis*1.42
	b(p.x,p.y,d,0.21,0.21,0.16,metal,angle+PI/4)
	b(x,h,d,0.89,0.16,0.26,GOLD,angle)
	p = pivot+axis*0.23
	b(p.x,p.y,d,0.14,0.57,0.17,FUR,angle)
	bead(x,h,d-0.12,0.33,GOLD)
	g.dot_eye(n,Vector3(x,h,d-0.301),0.145)
	for s in SIDES:
		p = pivot+guard*s*0.36
		ring(p.x,p.y,d-0.14,0.12,FUR)

func sculpt_kalos(id):
	match id:
		650,651,652:
			if id==652:
				b(0,1.14,0.56,1.81,1.29,0.91,foliage)
				pair(0.91,1.59,0.43,0.33,0.91,0.38,IVORY,-0.72)
				pair(0.98,0.58,-0.23,0.55,0.46,0.57,foliage)
				collar(1.01,0,0.67,IVORY)
			else:
				cap(foliage)
				belly(y,z+0.005,width*1.65,0.54,Color("#e5b678"))
				pair(width+0.09,y+0.41,z+0.41,0.18,0.55,0.18,foliage,-0.83)
				if id==651:
					pair(0.61,0.66,0,0.39,0.32,0.51,FUR,-0.41)
				else:
					belly(0.41,-0.31,0.41,0.45,IVORY)
			crown(y+0.54,z+0.42,3,foliage)
			bead(0,y-0.09,z-0.06,0.11,FUR)
		653,654,655:
			var fur = Color("#aa79ab") if rare else ORANGE
			pointed_ears(c,fur,0.83)
			pair(width+0.14,y+0.61,z+0.23,0.32,0.61,0.18,fur,-1.03)
			b(0,y-0.18,z-0.09,0.43,0.21,0.25,IVORY)
			pair(width,y-0.21,z+0.24,0.31,0.24,0.47,IVORY,0.51)
			if id!=655:
				b(0,0.94,0.85,0.59,0.91,0.58,c,0,0.54)
				b(0,1.39,1.1,0.41,0.29,0.42,fur,0,0.54)
			if id!=653:
				skirt_at(0.59,0.47,c)
				stalk(0.46,0.74,0,0.43,1.04,0,0.09,FUR)
				if id==655:
					flame(0.89,1.83,0)
					collar(1.29,0,0.46,GOLD)
					b(0,0.28,0,1.21,0.56,1.01,c)
				else:
					pair(0.18,0.21,0,0.22,0.42,0.29,BLACK)
		656,657,658:
			pair(0.25,y+0.27,z+0.21,0.33,0.47,0.47,c,-0.18)
			pair(0.46,0.14,-0.33,0.42,0.16,0.45,c)
			if id==658:
				limbs(0.24,y+0.21,z+0.31,0.55,0.49,0.39,0.18,c)
				collar(1.29,0,0.55,PINK)
				stalk(-0.41,1.3,0,-0.95,0.37,0.39,0.2,PINK)
				b(0,y+0.25,z+0.05,0.17,0.52,0.31,IVORY,0,0.39)
				pair(0.49,0.89,-0.11,0.26,0.23,0.35,SNOW)
			else:
				for j in range(9):
					var a = TAU*j/9
					bead(0.51*sin(a),y-0.29,z+0.43+0.49*cos(a),0.28,SNOW)
				if id==657:
					limbs(0.36,0.84,0,0.53,-0.73,-0.31,0.15,c)
		659,660:
			var big = id==660
			var dx = 0.89 if big else 0.31
			limbs(0.18,y+0.29,0,dx,0.79,0,0.31,c)
			pair(0.18+dx,y+1.08,0,0.51 if big else 0.36,0.41,0.36,FUR,-0.36)
			if big:
				limbs(1.07,y+1.04,0,0.35,-0.47,0,0.38,c)
				pair(1.43,y+0.57,0,0.49,0.42,0.51,FUR)
				b(0,0.61,0,1.17,0.28,1.13,GOLD)
				collar(0.61,0,0.59,GOLD)
			else:
				pair(0.31,y+0.69,-0.17,0.14,0.49,0.04,PINK,-0.37)
			detail("buckteeth")
		661,662,663:
			detail("beak")
			belly(y-0.22,z+0.004,width*1.71,0.21,IVORY)
			pair(0.18,0.72,0.74,0.27,0.17,1.17,BLACK,0,-0.43)
			pair(0.18,0.87,1.08,0.28,0.19,0.14,SNOW,0,-0.43)
			if id==661:
				pair(0.39,0.41,0.14,0.21,0.33,0.61,STEEL)
			else:
				detail("longcrest")
				pair(0.51,0.72,0.19,0.24,0.56,0.81,BLACK)
				if id==663:
					for j in range(4):
						pair(0.77+j*0.21,0.93+j*0.08,0.27,0.19,0.16,0.81,BLACK)
		664,665,666:
			detail("antenna")
			if id==664:
				pair(0.31,0.51,0.51,0.34,0.36,0.47,dark)
			elif id==665:
				b(0,0.52,0,1.12,0.74,1.12,SNOW if not rare else BLACK)
				for j in range(3):
					bead(0.31*(j-1),0.48+0.14*(j%2),-0.57,0.13,[GOLD,RED,BLUE][j])
			else:
				insect_wings(PINK,BLACK)
				for j in range(3):
					pair(0.71+j*0.12,1.36+j*0.11,0.07,0.16,0.18,0.09,[TEAL,IVORY,RED][j],0.72)
				b(0,0.61,0.21,0.31,0.32,0.68,c)
		667,668:
			detail("roundears")
			detail("muzzle")
			stalk(0,0.59,0.69,0.34,0.55,0.42,0.11,c)
			bead(0.34,1.14,1.11,0.22,FUR)
			if id==667:
				plume(0,y+0.34,z+0.35,RED)
			else:
				fan(12,y,z+0.34,0.75,RED,0.46)
				fan(8,y,z+0.21,0.61,GOLD)
		669,670,671:
			var flower = RED if not rare else VIOLET
			if id==669:
				head(1.34,-0.34,0.59,0.51,0.57)
				blossom(0,0.74,0,0.44,flower)
				crown(1.63,0,3,GOLD)
				pair(0.49,1.34,0,0.49,0.15,0.24,SNOW,0.29)
				b(0,0.42,0,0.14,0.54,0.13,LEAF)
			elif id==670:
				head(1.07,-0.33,0.67,0.57,0.61)
				stalk(0.46,0.42,0,-0.26,1.28,0,0.09,LEAF)
				blossom(0.2,1.72,0,0.34,flower)
				limbs(0.17,0.92,0,0.31,-0.27,0,0.12,c)
				b(0,0.59,0,0.31,0.54,0.31,TEAL)
			else:
				head(1.75,-0.39,0.76,0.65,0.67)
				for j in range(7):
					var a = (j-3)*0.66
					petals_at(0.61*sin(a),1.79+0.58*cos(a),0,flower if j%2 else PINK)
				b(0,0.99,0,0.28,1.09,0.34,TEAL)
				limbs(0,0.37,0,0.76,0.67,0,0.29,TEAL)
				limbs(0.12,1.48,0,0.59,-0.49,0,0.14,c)
		672,673:
			collar(y-0.31,z+0.46,0.61,foliage)
			b(0,y-0.07,0.36,0.91,0.31,0.91,foliage)
			belly(y,z+0.004,0.51,0.49,IVORY)
			var h = 0.66 if id==673 else 0.33
			limbs(0.21,y+0.27,z+0.29,0.21,h,0.29,0.14,BLACK)
			if id==673:
				limbs(0.42,y+0.93,z+0.58,0,-0.23,0.49,0.14,BLACK)
				bead(0,y+0.09,0.83,0.45,LEAF)
		674,675:
			var cloth = BLACK if not rare else FUR
			pair(width,y+0.31,z+0.43,0.34,0.34,0.31,cloth,0.59)
			belly(y,z+0.005,width*1.94,0.63,IVORY)
			pair(width*0.49,y+0.03,z-0.017,0.27,0.21,0.026,Color("#504753"),0.35)
			b(0.31,y-0.21,z-0.14,0.38,0.083,0.15,LEAF,0.42)
			if id==675:
				b(0,0.89,0.53,1.59,1.23,0.32,cloth)
				belly(0.73,-0.31,0.77,0.71,IVORY)
				collar(1.18,0,0.71,STEEL)
			else:
				pair(0.34,0.51,-0.04,0.26,0.45,0.44,cloth,0.28)
		676:
			detail("flufftail")
			cap(c)
			pair(0.52,y-0.13,z+0.43,0.29,0.81,0.56,c,0.23)
			b(0,y-0.13,z-0.12,0.36,0.25,0.39,STEEL)
			collar(0.96,-0.31,0.51,c)
		677,678:
			if id==677:
				pair(width,y+0.28,z+0.34,0.32,0.43,0.46,pale,-0.57)
				pair(0.28,y-0.26,z+0.28,0.47,0.23,0.38,pale,0.52)
			else:
				pointed_ears(c,SNOW,0.67)
				collar(0.86,0,0.49,SNOW)
				limbs(0.14,0.37,0.36,0.61,0.74,0.37,0.29,c)
				pair(0.74,1.13,0.76,0.34,0.29,0.37,SNOW)
		679,680,681:
			if id==680:
				for s in SIDES:
					blade(s*0.41,1.71,s*0.13,-s*0.58)
					limbs_for_ribbon(s)
			else:
				blade(0,1.78,0,0)
				if id==679:
					limbs_for_ribbon(1)
				else:
					ring(0,0.83,-0.39,0.59,GOLD)
					b(0,0.83,-0.23,0.94,0.94,0.3,dark,0.79)
					bead(0,0.83,-0.46,0.28,VIOLET)
					limbs(0.32,1.71,0,0.64,-0.72,0,0.17,VIOLET)
		682,683:
			if id==682:
				plume(0,y+0.31,0,c)
				pair(0.53,y-0.12,0,0.31,0.31,0.49,pale,0.39)
			else:
				pointed_ears(c,VIOLET,0.57)
				skirt_at(0.51,0.55,PINK)
				cap(VIOLET)
			b(0,y-0.11,z-0.21,0.32,0.44,0.49,IVORY,0,-0.41)
		684,685:
			pair(width,y+0.11,z+0.39,0.37,0.48,0.51,pale)
			bead(0,y-0.17,z-0.08,0.19,PINK)
			if id==684:
				b(0,y-0.49,0,0.67,0.34,0.67,c)
				b(0,y-0.77,0,0.34,0.29,0.34,PINK,0.56)
			else:
				cap(PINK if not rare else FUR)
				bead(0,y+0.64,0,0.39,RED)
				b(0,y-0.29,z-0.06,0.25,0.21,0.13,PINK)
		686,687:
			var invert = id==687
			if invert:
				for j in range(5):
					b(0.18*(j-2),y+0.56,0,0.18,0.62,0.31,dark,0.23*(2-j))
				pair(0.51,0.83,0,0.23,1.21,0.27,IVORY,0.31)
				belly(y-0.18,z,0.49,0.081,GOLD)
			else:
				b(0,y+0.36,0,1.23,0.41,1.19,PINK)
				b(0,y+0.64,0,0.79,0.31,0.81,SNOW)
				pair(0.24,y+0.33,-0.61,0.14,0.17,0.07,GOLD)
				for j in range(5):
					b(0.16*(j-2),y-0.51,0,0.13,0.46,0.17,pale,0.22*(j-2))
		688:
			b(0,0.34,0,1.38,0.59,0.88,STEEL)
			for s in SIDES:
				var h = 1.21+s*0.13
				stalk(0.29*s,0.56,0,0.13*s,h-0.56,0,0.23,c)
				bead(0.42*s,h,0,0.46,c)
				for j in range(3):
					b(0.42*s+0.13*(j-1),h+0.34,0,0.11,0.33,0.16,IVORY,0.32*(1-j))
				eyes(h,-0.23,0.12,0.42*s,0.08)
		689:
			limbs(0.41,1.11,0,0.81,0.62,0,0.23,ORANGE)
			pair(1.21,1.74,0,0.53,0.46,0.49,c)
			for j in range(3):
				pair(1.12+j*0.12,2.06,0,0.13,0.31,0.15,IVORY,0.28*(1-j))
			crown(y+0.41,z+0.37,4,IVORY)
			b(0,0.69,0,1.37,0.29,0.92,STEEL)
		690,691:
			head(1.47,-0.67,0.79,0.63,0.72)
			b(0,0.89,0,0.41,0.87,0.47,c)
			b(0,y-0.09,z-0.23,0.29,0.22,0.59,VIOLET)
			ring(0,0.48,0,0.31,c)
			pair(0.33,0.81,0.17,0.34,0.23,0.19,TEAL,-0.46)
			if id==691:
				pair(0.69,1.17,0.33,1.06,0.23,0.36,c,0.53)
				pair(1.14,0.99,0.34,0.54,0.21,0.29,c,-0.61)
				crown(y+0.39,z+0.36,5,RED)
				chain(4,0.39,c)
			else:
				b(0.15,1.96,-0.21,0.47,0.16,0.25,TEAL,0.51)
		692,693:
			head(0.79,-0.62,0.69,0.59,0.87)
			chain(3,0.43,c)
			limbs(0.16,1.01,-0.48,0.32,0.53,-0.51,0.06,GOLD)
			for s in SIDES:
				var r = (1.24 if id==693 else 0.71) if s==1 else 0.37
				stalk(s*0.18,0.71,0,s*0.59,0,-0.33,0.22,c)
				var x = s*(0.42+r*0.48)
				b(x,0.79,-0.47,r,r*0.83,r*1.57,c)
				for j in SIDES:
					b(x,0.79+j*r*0.21,-0.51-r*0.97,r*0.74,r*0.29,r*0.61,c,0,0.23*j)
				if id==693 and s==1:
					b(x,0.79,-0.51-r*0.8,r*0.32,0.19,0.57,GOLD)
		694,695:
			cap(BLACK)
			pair(width+0.08,y-0.18,z+0.33,0.23,0.91,0.31,BLACK,0.31)
			stalk(0,0.59,0.41,0,0.19,1.05,0.16,c)
			if id==695:
				fan(12,1.34,0.29,0.89,BLACK)
				fan(12,1.34,0.16,0.73,ORANGE)
				belly(0.89,-0.31,0.44,0.61,GOLD)
		696,697:
			b(0,y-0.19,z-0.22,width*1.73,0.28,0.59,c)
			b(0,y-0.39,z-0.18,width*1.61,0.14,0.47,IVORY)
			pair(0.26,y-0.34,z-0.49,0.12,0.18,0.09,SNOW)
			pair(0.29,y+0.41,z+0.34,0.21,0.37,0.25,ORANGE,-0.29)
			chain(5,0.54,c)
			if id==697:
				crown(y+0.43,z+0.31,4,IVORY)
				collar(1.03,0,0.71,SNOW)
				b(0,0.62,-0.31,0.71,0.48,0.06,STEEL)
		698,699:
			var large = id==699
			var h = 1.31 if large else 0.48
			pair(0.38,y+0.32,z+0.53,0.19,h,0.61,GOLD,-0.36,0.43)
			pair(0.48,y+0.39,z+0.71,0.17,h,0.63,PINK,-0.36,0.43)
			if large:
				pair(0.41,y-0.09,z+0.99,0.24,1.37,0.67,IVORY,0,0.59)
			pair(0.43,0.91,0.21,0.13,0.29,0.29,TEAL,0,0.78)
		701:
			cap(TEAL)
			bead(0,y-0.13,z-0.09,0.22,GOLD)
			for j in range(4):
				pair(0.58+0.27*j,0.83+j*0.14,0.17,0.33,0.81,0.23,RED if not rare else VIOLET,-0.47)
				pair(0.69+0.27*j,0.56+j*0.14,0,0.29,0.27,0.16,TEAL,-0.47)
			pair(0.27,y+0.06,z+0.01,0.31,0.19,0.027,TEAL,0.23)
		702:
			pair(0.49,y+0.49,0,0.46,0.47,0.31,BLACK,0.42)
			pair(0.49,y+0.49,-0.16,0.29,0.28,0.07,GOLD,0.42)
			pair(0.39,y-0.14,z,0.18,0.18,0.09,ORANGE)
			for j in SIDES:
				limbs(0.41,y-0.14,z,0.37,0.18*j,0,0.043,BLACK)
			stalk(0,0.31,0.39,0.94,0.22,0.38,0.09,BLACK)
			bead(0.94,0.53,0.77,0.28,BLACK)
		703,719:
			head(1.26,-0.41,0.77,0.56,0.79)
			b(0,0.72,0,0.94,0.64,0.94,STEEL,0.26)
			bead(0,0.39,0,0.47,dark)
			collar(1.01,0,0.46,SNOW)
			var gem = TEAL if id==703 else c
			pair(0.31,0.68,-0.46,0.23,0.23,0.19,gem,0.79)
			if id==703:
				pair(0.46,1.56,0,0.67,0.21,0.29,STEEL,0.29)
				bead(0,1.51,-0.41,0.21,gem)
			else:
				fan(8,1.64,0.11,0.47,c)
				b(0,1.77,-0.29,0.56,0.56,0.41,c,0.78)
				limbs(0.24,1.09,0,0.54,-0.27,0.19,0.16,SNOW)
		704,705,706:
			var slime = Color("#82c981") if not rare else PINK
			pair(width*0.81,y-0.16,z,0.19,0.19,0.08,slime)
			limbs(0.19,y+0.27,z+0.41,0.12,0.52,0.21,0.13,c)
			if id!=704:
				limbs(0.31,y+0.79,z+0.62,0.28,-0.18,0.56,0.13,c)
				b(0,y-0.19,0.51,0.83,0.91,0.88,dark)
				ring(0,0.67,0.98,0.36,pale)
			if id==706:
				pair(0.57,0.59,-0.14,0.19,0.37,0.23,slime)
				belly(0.69,-0.31,0.66,0.81,IVORY)
		707:
			ring(0,1.03,0,0.67,c)
			bead(0,1.54,-0.09,0.54,c)
			eyes(1.57,-0.36,0.13,0,0.084)
			bead(0,1.91,-0.11,0.21,c)
			for j in range(3):
				var x = 0.42*(j-1)
				var metal = [GOLD,STEEL,BLACK][j]
				var h = 0.42+absf(x)*0.51
				ring(x,h,-0.08,0.12,metal)
				b(x,h-0.23,-0.08,0.079,0.39,0.09,metal)
				b(x+0.07,h-0.37,-0.08,0.17,0.08,0.09,metal)
		708,709:
			if id==709:
				head(1.89,-0.48,0.81,0.68,0.91)
				b(0,1.08,0,0.69,1.24,0.71,c)
				for j in range(6):
					var a = TAU*j/6
					stalk(0,0.71,0,0.87*sin(a),-0.59,0.87*cos(a),0.23,c)
				limbs(0.31,1.34,0,1.09,-0.34,0.07,0.28,c)
				pair(1.23,1.09,0,0.61,0.63,0.59,foliage)
				bead(0,2.38,0,0.78,foliage)
				for j in range(3):
					b(0,0.71+0.29*j,-0.37,0.56,0.11,0.08,BLACK)
			else:
				cap(FUR)
				pair(0.54,y-0.33,0,0.29,0.24,0.38,BLACK)
			limbs(width*0.69,y+0.14,0,0.48,0.41,0,0.14,FUR)
			pair(width*0.69+0.47,y+0.62,0,0.34,0.18,0.24,foliage,-0.47)
		710,711:
			if id==711:
				head(1.76,-0.31,0.56,0.53,0.53)
				b(0,1.18,0,0.32,0.91,0.41,c)
				b(0,0.54,0,1.04,0.97,1.01,dark)
				limbs(0.17,1.99,0,0.78,-1.23,-0.08,0.26,PINK if rare else ORANGE)
				pair(0.24,0.61,-0.51,0.23,0.23,0.06,GOLD,0.76)
				b(0,0.29,-0.51,0.48,0.11,0.05,GOLD)
			else:
				b(0,0.44,0,1.11,0.79,1.01,c)
				head(1.08,-0.43,0.81,0.61,0.84)
				pair(0.51,1.19,0,0.29,0.47,0.39,BLACK,-0.81)
				pair(0.26,0.44,-0.51,0.21,0.21,0.07,GOLD)
			plume(0,y+0.31,0,FUR)
		712,713:
			if id==713:
				b(0,1.11,0.11,2.24,0.46,2.15,c)
				for j in range(3):
					b(0,1.34,-0.51+0.61*j,2.05,0.073,0.54,pale)
				pair(0.73,0.36,0.51,0.49,0.67,0.49,c)
			else:
				b(-0.17,y+0.67,0,0.39,0.81,0.42,c,0.37)
				pair(0.41,y+0.23,0,0.27,0.71,0.36,pale,-0.41)
		714,715:
			if id==715:
				head(1.21,-0.71,0.77,0.64,0.76)
				b(0,0.77,0,0.69,0.97,0.71,c)
				feet()
				collar(0.96,0,0.51,IVORY)
				for j in range(4):
					pair(0.68+j*0.33,0.91+0.14*j,0.17,0.37,0.94-j*0.12,0.23,VIOLET,-0.27)
				chain(5,0.32,c)
			for s in SIDES:
				var x = 0.49*s
				ring(x,y+0.58,z+0.29,0.37,c)
				ring(x,y+0.58,z+0.26,0.24,VIOLET)
				bead(x,y+0.58,z+0.41,0.41,BLACK)
		716:
			var legs_tint = SNOW if rare else BLACK
			b(0,1.06,0.14,0.86,0.67,1.74,legs_tint)
			for d in [-0.43,0.69]:
				limbs(0.27,1.03,d,0.16,-0.91,0.12,0.19,legs_tint)
				pair(0.43,0.13,d+0.12,0.21,0.17,0.24,GOLD)
			stalk(0,1.11,-0.39,0,1.07,-0.44,0.47,c)
			head(2.21,-1.27,0.78,0.63,0.78)
			limbs(0.14,1.27,-0.77,0.26,0.45,-0.14,0.1,GOLD)
			for j in range(4):
				var dx = 0.26+0.36*j
				var dy = 1.27-j*0.13
				limbs(0.21,2.41,-0.71,dx,dy,0.09*j,0.095,GOLD)
				pair(0.21+dx,2.46+dy,-0.71+0.09*j,0.15,0.41,0.16,[BLUE,TEAL,RED,VIOLET][j],-0.19*j)
				limbs(0.21+dx*0.67,2.41+dy*0.67,-0.71+0.06*j,0.22,0.22,0,0.07,GOLD)
		717:
			var trim = IVORY if rare else BLACK
			head(1.54,-0.87,0.74,0.61,0.73)
			b(0,1.16,0,0.76,0.64,1.34,c)
			collar(1.31,-0.23,0.49,STEEL)
			limbs(0.21,1.71,-0.51,0.4,0.37,0.14,0.11,trim)
			limbs(0.17,1.22,0,1.58,0.86,0,0.44,c)
			limbs(0.21,1.44,0,1.61,0.87,0,0.14,trim)
			stalk(0,1.18,0,0,-0.77,1.79,0.44,c)
			for j in range(5):
				var offset = (j-2)*0.21
				limbs(1.68,2.09,0,0.62,offset,offset,0.17,trim)
				stalk(0,0.41,1.74,offset,0,0.56,0.15,trim)
		718:
			var cells = TEAL if rare else Color("#9ccd46")
			head(1.68,-0.48,0.88,0.65,0.74)
			for i in range(9):
				var h = maxf(0.29,1.34-i*0.25)
				var x = 0.42*sin(i*0.69)
				bead(x,h,0.26*i,0.76-0.043*i,cells if i>=4 else c)
				bead(x+0.33-i*0.019,h,0.26*i,0.14,cells)
			for j in range(5):
				var a = (j-2)*0.6
				stalk(0,1.49,0.26,sin(a)*1.22,cos(a)*1.22,0.17,0.24,c)
				bead(sin(a)*1.15,1.49+cos(a)*1.15,0.27,0.18,cells)
			b(0,1.94,-0.48,0.24,0.24,0.09,cells,0.78)
		720:
			cap(c)
			pair(width,y+0.41,0,0.21,0.47,0.24,STEEL,-0.52)
			belly(y,z+0.005,0.71,0.49,STEEL)
			for s in SIDES:
				ring(s*0.79,0.78,0,0.27,GOLD)
				bead(s*0.78,0.78,-0.12,0.27,c)
			ring(-0.76,1.68,0.18,0.51,GOLD)
			ring(0,0.63,-0.39,0.21,GOLD)
		721:
			for j in range(14):
				var a = TAU*j/14
				b(0.89*sin(a),1.56+0.89*cos(a),0.41,0.43,0.37,0.43,c,-a)
				if j%2==0:
					bead(0.89*sin(a),1.56+0.89*cos(a),0.19,0.14,BLUE)
			pair(0.51,1.18,-0.34,0.47,0.41,0.83,BLACK)
			pair(0.37,0.62,-0.37,0.49,0.46,0.54,c)
			pair(0.36,0.17,-0.51,0.51,0.21,0.34,GOLD)
			b(0,y-0.16,z-0.09,0.41,0.18,0.25,GOLD)

func limbs_for_ribbon(s):
	var start = 0.41*s if species_id==680 else 0.0
	stalk(start,1.93,0,s*0.58,0.33,0,0.11,c)
	stalk(start+s*0.58,2.26,0,s*0.32,-1.09,0,0.14,c)
	b(start+s*0.91,1.06,0,0.41,0.39,0.15,c,0.38*s)
