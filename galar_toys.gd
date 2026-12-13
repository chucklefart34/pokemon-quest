extends "res://alola_toys.gd"

const GALAR = {
	810:["#9fcb60","#e6c756","child","monkeyears"], # Grookey
	811:["#b4cc4c","#e7b633","runner","monkeyears"], # Thwackey
	812:["#504744","#827449","gorilla"], # Rillaboom
	813:["#f8f4ec","#f9f1d9","child"], # Scorbunny
	814:["#49474c","#454250","runner"], # Raboot
	815:["#fbf7ee","#e5d8b1","fighter"], # Cinderace
	816:["#86cbe6","#90bcf3","child"], # Sobble
	817:["#5296b7","#4b82b7","runner"], # Drizzile
	818:["#509dcb","#6599d2","custom"], # Inteleon
	819:["#8c7564","#c89081","cub","buckteeth"], # Skwovet
	820:["#a76849","#ca8584","bear","buckteeth"], # Greedent
	821:["#3a557a","#f9db61","chick","beak"], # Rookidee
	822:["#374767","#84807f","bird","beak"], # Corvisquire
	823:["#34354a","#8d8483","raptor","beak"], # Corviknight
	824:["#69608c","#765696","custom"], # Blipbug
	825:["#d9b242","#9accea","custom"], # Dottler
	826:["#4b4165","#8263aa","custom"], # Orbeetle
	827:["#aa4f30","#70768b","cub"], # Nickit
	828:["#97432a","#625e74","hound","moustache"], # Thievul
	829:["#e4c94b","#f1d7ce","custom"], # Gossifleur
	830:["#9ac553","#98b950","custom"], # Eldegoss
	831:["#574b4b","#c8b7a8","cub"], # Wooloo
	832:["#484348","#bcaea1","heavy"], # Dubwool
	833:["#5cb3b5","#7dbc85","squat"], # Chewtle
	834:["#449ba2","#78ad82","turtle"], # Drednaw
	835:["#f5d45a","#f5c68a","squat"], # Yamper
	836:["#edc94e","#eecc6a","hound"], # Boltund
	837:["#454249","#465b83","custom"], # Rolycoly
	838:["#413e42","#374879","custom"], # Carkol
	839:["#47434b","#434f6f","titan"], # Coalossal
	840:["#c74b4a","#99be55","custom"], # Applin
	841:["#c44542","#91bd42","custom"], # Flapple
	842:["#698756","#90bc51","squat"], # Appletun
	843:["#c2ae86","#d2c6a0","custom"], # Silicobra
	844:["#908062","#88827d","custom"], # Sandaconda
	# 845 keeps the side-facing eyes from quest_signature.
	846:["#b9a888","#8590b2","custom"], # Arrokuda
	847:["#877664","#637b99","custom"], # Barraskewda
	848:["#a47bc0","#df83a4","child"], # Toxel
	849:["#715491","#a85591","fighter"], # Toxtricity
	850:["#ae3f32","#d55a33","custom"], # Sizzlipede
	851:["#bb4034","#b64639","custom"], # Centiskorch
	852:["#f7ede3","#f7eddc","custom"], # Clobbopus
	853:["#344e92","#d84947","custom"], # Grapploct
	854:["#86c7c4","#e99dbb","custom"], # Sinistea
	855:["#71c3ca","#db93bd","custom"], # Polteageist
	856:["#eeaec6","#f4a7c3","tiny"], # Hatenna
	857:["#eca8c6","#e992c5","child"], # Hattrem
	858:["#e9a8c9","#f2a1c4","dancer"], # Hatterene
	859:["#dc609d","#81c9da","imp"], # Impidimp
	860:["#c23876","#52b5bf","runner"], # Morgrem
	861:["#333045","#ece5e9","gorilla"], # Grimmsnarl
	862:["#45444a","#d84251","fighter"], # Obstagoon
	863:["#858383","#bb8b48","upright"], # Perrserker
	864:["#f4eee9","#f9f9f7","custom"], # Cursola
	865:["#f4f2e9","#ebd44f","upright","beak"], # Sirfetchd
	866:["#374674","#514757","dancer"], # Mr-Rime
	867:["#79747d","#878188","custom"], # Runerigus
	868:["#f7edcd","#fcfbfd","custom"], # Milcery
	869:["#fce3ce","#686171","custom"], # Alcremie
	870:["#dcae39","#926347","custom"], # Falinks
	871:["#514961","#423f4b","custom"], # Pincurchin
	872:["#f5f6fa","#f7f6e1","custom"], # Snom
	873:["#e4eff8","#e2f1dd","moth","antenna"], # Frosmoth
	874:["#787478","#4c4950","custom"], # Stonjourner
	875:["#32313f","#414054","custom"], # Eiscue
	876:["#574664","#474a73","upright"], # Indeedee
	877:["#f3cc60","#f3efe6","tiny"], # Morpeko
	878:["#eb9848","#eecb53","cub"], # Cufant
	879:["#2e7167","#7d9a4c","heavy"], # Copperajah
	880:["#95bf53","#7a8082","custom"], # Dracozolt
	881:["#f4d948","#c7c7c7","custom"], # Arctozolt
	882:["#5196ae","#88858b","custom"], # Dracovish
	883:["#74b1d1","#99939c","custom"], # Arctovish
	884:["#d1d8e0","#b5bac3","custom"], # Duraludon
	885:["#65b4ad","#6bb6b7","custom"], # Dreepy
	886:["#479495","#5695b1","custom"], # Drakloak
	887:["#3f777c","#48728c","custom"], # Dragapult
	888:["#5398b1","#68c0cf","hound"], # Zacian
	889:["#af394b","#d9779c","hound"], # Zamazenta
	890:["#3e284e","#763e65","custom"], # Eternatus
	891:["#827f81","#8b8883","child"], # Kubfu
	892:["#3d4046","#423c49","fighter"], # Urshifu
	893:["#333d3c","#3f4342","gorilla"], # Zarude
	894:["#f5db43","#ffe561","custom"], # Regieleki
	895:["#9d3145","#ae314b","custom"], # Regidrago
	896:["#e8eef3","#e6edf6","hound"], # Glastrier
	897:["#343045","#3e354a","hound"], # Spectrier
	898:["#618785","#6a928f","custom"], # Calyrex
	899:["#e9e6db","#b8c27a","hound"], # Wyrdeer
	900:["#88613c","#7d9140","fighter"], # Kleavor
	901:["#5b3c2d","#964139","heavy"], # Ursaluna
	902:["#557863","#586551","fish"], # Basculegion
	903:["#77779b","#d5c886","fighter"], # Sneasler
	904:["#433d55","#575970","custom"], # Overqwil
	905:["#d75686","#e66a91","genie","cloudbase"], # Enamorus
}

func build_galar(game,parent,id,shiny):
	g = game
	n = parent
	species_id = id
	rare = shiny
	var entry = GALAR[id]
	c = Color(entry[1 if shiny else 0])
	dark = c.darkened(0.34)
	pale = c.lerp(IVORY,0.46)
	accent = PINK if rare else RED
	foliage = Color("#98cc50") if rare else LEAF
	if entry[2]!="custom":
		body(entry[2])
	for j in range(3,entry.size()):
		detail(entry[j])
	sculpt_galar(id)
	if id in [837,867]:
		g.dot_eye(n,Vector3(0,y,z-0.02),0.16)
	elif id not in [856,870,894,895]:
		eyes(y+0.04,z,width*0.49,0,clampf(width*0.25,0.076,0.137))

func bib_patch(tint):
	belly(y-0.21,z,1.48*width,0.17,tint)

func coal_pile(h,r):
	for j in range(7):
		var angle = j*TAU/7
		bead(r*sin(angle),h,r*cos(angle),0.39,BLACK if j%2 else dark)
	bead(0,h+0.19,0,0.53,dark)
	bead(0.09,h+0.53,0,0.27,BLACK)

func frost_block(h):
	b(0,h,0,1.16,1.19,1.23,Color("#a7def2") if not rare else Color("#f0a6c9"))
	b(0,h+0.57,0,1.18,0.13,1.25,SNOW)

func sculpt_galar(id):
	match id:
		810,811,812:
			var hair = foliage if id!=812 else (Color("#aab73f") if rare else Color("#21684e"))
			mask_patch(Color("#b88852") if id!=810 else IVORY)
			bead(0,y-0.08,z-0.06,0.17,ORANGE)
			if id==812:
				for j in range(7):
					var a = (j-3)*0.68
					b(0.71*sin(a),y+0.71*cos(a),0.13,0.67,0.78,0.86,hair,-a)
				b(0,0.49,-1,1.29,0.91,0.79,FUR)
				b(0,0.96,-1,1.34,0.11,0.83,IVORY)
				limbs(0.89,0.56,-0.43,-0.41,0.61,-0.54,0.11,FUR)
			else:
				pair(0.17,y+0.51,0,0.24,0.53,0.29,hair,-0.48)
				b(0,y+0.51,0,0.97,0.09,0.11,FUR,0.19)
				if id==811:
					limbs(0.39,0.78,0,0.51,0.43,-0.28,0.09,FUR)
					collar(y-0.33,0,0.42,LEAF)
				else:
					stalk(0,0.36,0.21,0.51,0.39,0.49,0.09,FUR)
		813,814,815:
			var trim = GOLD if rare else ORANGE
			var tilt = -0.18 if id!=814 else -1.12
			var ear_y = y+0.72 if id!=814 else y+0.33
			pair(0.31 if id!=814 else 0.61,ear_y,0,0.28,0.98,0.26,IVORY,tilt)
			pair(0.31 if id!=814 else 0.61,ear_y,-0.14,0.13,0.71,0.05,trim,tilt)
			pair(0.21,0.13,-0.11,0.33,0.21,0.56,trim)
			if id==813:
				belly(y+0.21,z,0.26,0.11,GOLD)
				pair(width,y-0.19,z+0.23,0.23,0.18,0.31,trim,-0.47)
			if id==814:
				cap(SNOW)
				belly(y-0.17,z-0.019,0.81,0.21,trim)
				b(0,0.67,0,0.66,0.39,0.81,RED)
			if id==815:
				pair(0.21,y+0.27,z+0.04,0.21,0.54,0.19,trim,-0.58)
				b(0,0.65,0,0.74,0.38,0.86,RED)
				pair(0.19,0.32,0,0.24,0.24,0.27,BLACK)
				collar(1.27,0,0.39,BLUE)
		816,817,818:
			if id==818:
				head(2.14,-0.51,0.67,0.53,0.63)
				b(0,1.47,0,0.28,0.94,0.34,BLACK)
				limbs(0.08,1.04,0,0.21,-0.94,0,0.14,BLACK)
				pair(0.29,0.13,-0.11,0.17,0.19,0.43,c)
				limbs(0.11,1.79,0,0.51,-0.69,0,0.11,c)
				pair(0.63,1.04,0,0.17,0.24,0.19,BLACK)
				b(0,1.31,0.51,0.63,1.26,0.09,BLUE,0,-0.46)
				stalk(0,1.03,0,0,-0.69,1.49,0.17,c)
				b(0,0.39,1.84,0.13,0.41,1.08,c,0,0.31)
			else:
				hoop(0.47,0.53,0.69,0.41,0.16,c)
				belly(y-0.54,-0.31,0.43,0.39,pale)
			b(0,y+0.49,z+0.51,0.19,0.57,0.46,PINK if rare else GOLD,0,0.43)
			pair(width*0.76,y-0.09,z,0.13,0.13,0.05,TEAL)
			if id==817:
				b(-0.17,y+0.26,z,0.64,0.26,0.23,BLUE,0.37)
				pair(0.37,0.71,-0.21,0.22,0.26,0.23,foliage)
		819,820:
			var r = 1.09 if id==820 else 0.71
			pair(width,y+0.21,z+0.34,0.24,0.28,0.26,dark)
			pair(width*0.86,y-0.17,z+0.14,0.33,0.31,0.37,pale)
			b(0,0.61,0.68,r,0.62,0.81,dark)
			b(0.23,1.11,0.93,r,1.23,r,dark,0.27)
			bead(0.47,1.67,0.81,r,pale)
			if id==820:
				belly(0.71,-0.31,0.89,0.79,pale)
				pair(0.37,y+0.36,z+0.21,0.17,0.31,0.23,dark,-0.56)
		821,822,823:
			pair(0.21,y+0.36,z+0.23,0.21,0.42,0.23,c,-0.61)
			belly(y+0.16,z,0.71,0.09,BLACK)
			if id==821:
				bib_patch(GOLD)
				pair(0.41,0.41,0.14,0.21,0.39,0.61,dark)
			else:
				feather_fan(0.69,0.23,dark,2 if id==822 else 5)
				b(0,0.67,0.76,0.52,0.16,0.93,c,0,-0.24)
				if id==823:
					for j in range(3):
						b(0,0.57+j*0.19,-0.39,0.51+j*0.14,0.18,0.11,pale.darkened(0.37))
					crown(y+0.39,z+0.39,3,dark)
		824:
			head(1.19,-0.39,0.76,1.06,0.73)
			bead(0,0.49,0,0.49,IVORY)
			bead(0,0.22,0.16,0.37,dark)
			pair(0.23,1.86,0,0.12,0.58,0.13,BLACK,-0.41)
			pair(0.16,0.69,-0.29,0.24,0.16,0.11,GOLD,0.39)
		825,826:
			var high = id==826
			head(1.03 if high else 0.29,-0.68,0.71,0.43,0.61)
			var shell = (VIOLET if rare else RED) if high else c
			var h = y+0.48
			b(0,h,0,1.49,0.64,1.41,shell)
			b(0,h+0.41,0,1.07,0.29,1.04,shell)
			for j in range(3):
				pair(0.71,h+0.09,0.47*(j-1),0.17,0.31,0.27,BLACK if high else BLUE,0.78)
			pair(0.39,h,-0.71,0.31,0.31,0.09,BLACK,0.78)
			if high:
				limbs(0.19,y,0,0.61,-0.32,-0.17,0.09,BLACK)
				limbs(0.13,y,0,0.27,-0.76,0.13,0.11,BLACK)
			else:
				pair(0.47,0.16,0.16,0.21,0.23,0.92,FUR)
		827,828:
			pointed_ears(BLACK,c,0.73)
			b(0,y-0.16,z-0.11,0.44,0.21,0.36,IVORY)
			bead(0,y-0.09,z-0.31,0.11,BLACK)
			b(0,0.81,1,0.51,0.94,0.51,c,0,0.61)
			b(0,1.23,1.32,0.67,0.44,0.61,BLACK,0,0.61)
			if id==828:
				collar(0.91,-0.31,0.54,BLACK)
				pair(0.29,0.28,-0.27,0.31,0.51,0.35,BLACK)
		829,830:
			head(0.69,-0.37,0.69,0.61,0.71)
			b(0,0.27,0,0.42,0.46,0.41,LEAF)
			if id==829:
				blossom(0,0.93,0,0.49,RED if not rare else PINK)
				blossom(0,1.09,0,0.31,c)
				mask_patch(TEAL)
			else:
				bead(0,1.57,0,1.23,IVORY)
				for j in range(7):
					var a = j*TAU/7
					bead(0.61*sin(a),1.58,0.61*cos(a),0.59,SNOW)
					bead(0.77*sin(a),1.77,0.77*cos(a),0.14,FUR)
				crown(1.04,z,3,GOLD)
		831,832:
			var wool = BLACK if rare else IVORY
			b(0,0.86,0.19,1.39,1.03,1.39,wool)
			for i in range(8):
				var a = TAU*i/8
				bead(0.57*sin(a),1.09,0.17+0.61*cos(a),0.54,wool if id==831 or i%2 else c)
			pair(width,y+0.17,z+0.34,0.34,0.16,0.29,dark,0.26)
			if id==831:
				pair(width,0.63,z+0.14,0.14,0.56,0.15,FUR)
			else:
				for s in SIDES:
					hoop(s*0.56,y+0.19,z+0.21,0.31,0.16,FUR)
				limbs(0.18,y+0.26,z+0.49,0.32,0.61,0.33,0.13,BLACK)
		833,834:
			b(0,y-0.17,z-0.13,width*1.81,0.24,0.41,ORANGE)
			b(0,y-0.26,z-0.32,0.17,0.21,0.13,IVORY)
			b(0,y+0.39,z+0.24,0.19,0.36,0.31,GOLD,0,0.31)
			if id==834:
				b(0,1.01,0.27,1.51,0.59,1.27,FUR)
				b(0,0.77,0.27,1.61,0.14,1.41,GOLD)
				pair(0.37,1.33,0.31,0.33,0.29,0.79,dark)
				pair(0.41,0.31,-0.31,0.47,0.56,0.39,c)
		835,836:
			pointed_ears(c,IVORY,0.46)
			bib_patch(IVORY)
			collar(y-0.27,z+0.41,0.56,GOLD)
			if id==835:
				pair(0.14,0.61,0.81,0.24,0.39,0.17,IVORY,-0.57)
				b(0,0.67,0.19,0.89,0.23,0.83,FUR)
			else:
				b(0,1.06,0.27,0.86,0.39,1.03,BLACK)
				stalk(0,1,0.67,0.24,0.56,0.71,0.14,BLACK)
				pair(0.29,0.39,-0.27,0.31,0.56,0.37,IVORY)
		837,838,839:
			if id==837:
				head(0.71,-0.49,0.93,0.64,0.91)
				hoop(0,y,z,0.21,0.11,RED)
				b(0,0.28,0,0.26,0.51,0.62,BLACK,0,0.63)
				bead(0.13,1.06,0,0.44,dark)
			elif id==838:
				head(0.74,-0.93,0.81,0.46,0.54)
				b(0,0.71,0,1.23,0.63,1.32,c)
				for d in [-0.41,0.41]:
					pair(0.54,0.29,d,0.26,0.51,0.51,BLACK,0,0.68)
				coal_pile(1.13,0.48)
			else:
				b(0,1.74,0.14,1.16,0.39,1.21,dark)
				coal_pile(1.96,0.58)
				pair(0.74,0.71,-0.11,0.53,0.71,0.63,dark)
				belly(0.94,-0.32,0.74,0.24,RED)
		840,841,842:
			var apple = foliage if rare else RED
			if id==840:
				bead(0,0.53,0,0.94,c)
				head(1.13,-0.19,0.54,0.36,0.39)
				mask_patch(LEAF)
				pair(0.19,1.39,0,0.19,0.39,0.14,LEAF,-0.49)
				stalk(0,0.24,0.29,0.51,0.11,0.47,0.16,LEAF)
			elif id==841:
				head(1.39,-0.61,0.57,0.45,0.64)
				mask_patch(LEAF)
				b(0,0.94,0,0.31,0.79,0.41,IVORY)
				b(0,0.51,0,0.81,0.36,0.71,apple)
				pair(0.71,1.19,0,0.84,0.23,0.71,apple,-0.46)
				pair(0.71,1.13,-0.11,0.78,0.19,0.59,IVORY,-0.46)
				cap(apple)
			else:
				b(0,0.83,0.13,1.31,0.73,1.36,FUR)
				for j in range(3):
					b(0,1.21,0.45*j-0.31,1.27,0.12,0.13,GOLD)
					b(0.44*(j-1),1.24,0.13,0.13,0.11,1.29,GOLD)
				cap(apple)
				b(0,y-0.19,z-0.14,0.56,0.21,0.44,c)
		843,844:
			head(1.21,-0.91,0.96,0.64,0.71)
			b(0,1.08,z-0.19,0.57,0.31,0.44,pale)
			pair(0.14,1.11,z-0.42,0.11,0.09,0.05,BLACK)
			if id==843:
				hoop(0,0.97,-0.21,0.54,0.36,FUR)
				b(0,0.56,0,0.47,0.81,0.41,c)
				chain(5,0.46,c)
			else:
				for i in range(3):
					hoop(0,0.84,-0.24+i*0.49,0.67-i*0.11,0.46,c if i%2==0 else dark)
				stalk(0,1.31,0.71,0.41,0.38,0.46,0.21,c)
		846,847:
			var length = 1.63 if id==846 else 2.27
			head(0.94,-length/2,0.56,0.52,length)
			b(0,y-0.06,z-0.24,0.24,0.19,0.69,c)
			b(0,y-0.16,0,0.58,0.16,length,IVORY)
			pair(0.33,y,0,0.34,0.09,0.41,FUR,0.31)
			for j in range(2 if id==846 else 4):
				pair(0.29,y+0.06,-0.19+j*0.27,0.04,0.26,0.09,dark,0,0.47)
			for j in range(3):
				b(0,y,length/2+0.11,0.11,0.94,0.29,dark,j*PI/3)
			if id==847:
				pair(0.13,y+0.33,-0.19,0.09,0.21,0.73,FUR,0,0.53)
		848,849:
			var spark = GOLD if not rare else PINK
			pair(width,y+0.19,z+0.36,0.21,0.44,0.21,dark,-0.57)
			if id==848:
				bead(0,y+0.41,0,0.23,IVORY)
				b(0,0.29,0,0.71,0.32,0.81,IVORY)
				belly(0.51,-0.31,0.33,0.14,spark)
			else:
				for i in range(4):
					b(0,y+0.51,0.23*i-0.29,0.14,0.84-0.13*i,0.21,spark,0,0.36)
					bead(0,0.69+i*0.16,-0.34,0.16,spark)
				pair(0.29,1.14,0,0.14,0.63,0.83,BLACK,0.31)
		850,851:
			var big = id==851
			head(1.74 if big else 0.57,-0.86,0.81,0.57,0.73)
			for j in range(10 if big else 5):
				var h = maxf(0.29,y-0.32-j*0.29)
				var d = -0.22+j*0.32
				b(0,h,d,0.64,0.43,0.39,dark)
				b(0,h+0.21,d,0.56,0.13,0.27,ORANGE)
				pair(0.41,h,d,0.31,0.13,0.13,c,-0.49)
			if big:
				for j in SIDES:
					limbs(0.21,y,z,0.74,j*0.48,-0.06,0.13,GOLD)
					pair(0.99,y+j*0.49,z,0.36,0.19,0.19,ORANGE,-j*0.51)
			else:
				pair(0.26,y+0.31,z+0.29,0.13,0.33,0.14,GOLD,-0.31)
		852,853:
			var big = id==853
			head(1.31 if big else 0.81,-0.51,0.99,0.89,0.93)
			var trim = GOLD if big else ORANGE
			mask_patch(trim)
			for j in range(6):
				var a = j*TAU/6
				stalk(0,y-0.26,0,0.61*sin(a),0.44-y,0.61*cos(a),0.23,c)
				bead(0.61*sin(a),0.16,0.61*cos(a),0.24,trim)
			limbs(0.21,y-0.29,0,0.64,0.21,-0.37,0.21,c)
			pair(0.84,y-0.09,-0.39,0.48,0.47,0.48,c)
			pair(0.84,y-0.09,-0.63,0.31,0.31,0.11,trim)
			if big:
				collar(0.72,0,0.49,GOLD)
				b(0,0.71,0,0.47,0.64,0.49,c)
		854,855:
			head(1.09,-0.51,1.01,0.61,1.01)
			b(0,1.43,0,1.09,0.11,1.09,GOLD)
			b(0,1.51,0,0.97,0.09,0.97,VIOLET)
			b(0,0.74,0,0.76,0.13,0.71,IVORY)
			hoop(0.71,1.14,0,0.31,0.09,c)
			if id==855:
				stalk(-0.41,1.03,0,-0.59,0.64,0,0.26,c)
				b(-1.03,1.69,0,0.37,0.09,0.41,GOLD)
				bead(0,1.73,0,0.41,VIOLET)
				b(0.09,1.96,0,0.74,0.14,0.71,c,0.31)
			else:
				stalk(-0.43,1.53,-0.41,0,-0.47,-0.13,0.12,VIOLET)
		856,857,858:
			var hat = PINK if rare else Color("#91c7db")
			var h = y+0.04 if id==856 else y+0.29
			b(0,h,0,1.13,0.34,1.17,hat)
			b(0,h+0.23,0,0.81,0.27,0.91,hat)
			if id==856:
				b(0,h+0.56,0,0.39,0.51,0.41,c,0.32)
			elif id==857:
				limbs(0.46,h,0,0.35,-0.73,0,0.33,hat)
				pair(0.83,h-0.73,0,0.47,0.47,0.51,hat)
			else:
				b(0,h+0.67,0,0.43,0.73,0.49,hat)
				stalk(0,h+0.97,0,0.71,-0.33,0,0.21,hat)
				stalk(0.71,h+0.64,0,0.21,-1.09,0,0.19,hat)
				skirt_at(0.41,0.51,IVORY)
				pair(0.47,1.01,0.26,0.34,1.59,0.49,hat)
		859,860,861:
			pair(width+0.11,y+0.21,z+0.36,0.48,0.23,0.21,c,-0.61)
			b(0,y-0.03,z-0.16,0.14,0.14,0.41,c)
			if id==859:
				b(0,y-0.21,z,0.12,0.31,0.09,PINK,0.31)
				stalk(0,0.41,0.31,0.43,0.46,0.47,0.11,c)
			elif id==860:
				cap(BLACK)
				b(0,y+0.17,z+0.83,0.43,0.39,1.33,BLACK,0,0.27)
				belly(0.91,-0.31,0.51,0.43,LEAF)
			else:
				mask_patch(LEAF)
				pair(0.79,1.13,0.11,0.61,0.67,0.81,dark,0.37)
				pair(0.41,1.61,0.43,0.26,1.08,0.49,c,-0.39)
				pair(0.96,0.39,-0.54,0.36,0.23,0.19,LEAF)
				pair(0.23,0.76,-0.33,0.13,0.71,0.14,LEAF,0.47)
		862:
			pointed_ears(c,IVORY,0.43)
			bib_patch(SNOW)
			collar(1.21,0,0.56,STEEL)
			pair(0.23,0.99,-0.41,0.19,0.94,0.21,IVORY,0.81)
			pair(0.27,y+0.19,z,0.17,0.36,0.09,BLACK,-0.54)
			b(0,y-0.29,z-0.18,0.17,0.24,0.21,PINK)
		863:
			cap(dark)
			limbs(0.31,y+0.29,0,0.27,0.44,0,0.16,BLACK)
			b(0,y+0.31,z-0.11,0.17,0.29,0.11,GOLD)
			pair(0.31,y-0.39,z+0.11,0.39,0.51,0.46,dark,0.48)
			detail("claws")
		864:
			head(1.08,-0.43,0.89,0.71,0.86)
			b(0,0.39,0,0.53,0.41,0.54,BLACK if rare else STEEL)
			b(0,0.69,0,0.69,0.34,0.71,c)
			limbs(0.16,1.31,0,0.31,0.81,0,0.19,c)
			limbs(0.27,1.16,0,0.67,0.21,0,0.21,c)
			limbs(0.87,1.31,0,0.09,0.43,0,0.16,c)
			limbs(0.39,1.81,0,0.34,0.23,0,0.14,c)
		865:
			pair(0.24,y+0.19,z,0.36,0.08,0.09,FUR,0.29)
			b(-0.83,0.69,-0.11,0.16,1.23,0.16,IVORY)
			b(-0.83,1.87,-0.11,0.24,1.53,0.21,LEAF)
			for i in range(5):
				b(0.79,0.74,-0.31,0.24,1.14,0.19,foliage,i*PI/5)
			bead(0.79,0.74,-0.47,0.29,IVORY)
		866:
			cap(BLACK)
			b(0,y+0.67,0,0.63,0.49,0.67,BLACK)
			mask_patch(IVORY)
			detail("moustache")
			belly(0.94,-0.31,0.54,0.61,SNOW)
			pair(0.16,0.93,-0.36,0.21,0.21,0.13,RED)
			b(0.61,0.51,-0.21,0.09,1.01,0.11,TEAL)
			pair(0.29,0.16,-0.11,0.41,0.21,0.54,IVORY)
		867:
			head(1.29,-0.31,1.07,1.04,0.61)
			hoop(0,y,z-0.06,0.19,0.07,RED)
			z-=0.06
			limbs(0.31,1.13,0,0.89,-0.23,0,0.14,BLACK)
			pair(1.04,0.97,0,0.57,0.69,0.41,c,0.31)
			pair(0.29,0.52,0,0.41,0.43,0.41,c,0.19)
			pair(0.33,1.06,z,0.12,0.41,0.09,accent,0.51)
			b(0.21,1.99,0,0.41,0.56,0.31,c,-0.43)
		868,869:
			head(0.86,-0.41,0.88,0.69,0.81)
			pair(0.51,0.73,0,0.31,0.24,0.34,c,-0.61)
			if id==868:
				bead(0,0.61,0.41,0.49,c)
				plume(0.11,1.16,0,c)
			else:
				skirt_at(0.37,0.37,c)
				for i in range(3):
					b(0,1.19+0.17*i,0,0.84-0.18*i,0.26,0.87-0.19*i,c,0.21)
				pair(0.39,1.17,-0.23,0.25,0.26,0.24,RED,0.49)
				pair(0.41,1.32,-0.21,0.13,0.09,0.13,LEAF)
		870:
			for j in range(6):
				var size = 0.74 if j==0 else 0.53
				var d = -1.61 if j==0 else -0.87+(j-1)*0.62
				var h = size*0.5+0.11
				bead(0,h,d,size,BLACK)
				b(0,h+size*0.34,d,size+0.06,size*0.49,size+0.07,c)
				b(0,h+size*0.74,d,0.16,size*0.47,size*0.71,RED)
				pair(size*0.51,h,d,0.16,size*0.91,size*0.79,c)
				pair(size*0.61,h,d,0.12,0.21,0.23,RED)
				eyes(h-0.026,d-size/2,size*0.23,0,0.102 if j==0 else 0.079)
				pair(0.14,0.09,d,0.17,0.18,0.27,GOLD)
		871,904:
			var big = id==904
			head(0.93 if big else 0.46,-0.56,1.19 if big else 0.91,0.73,1.09)
			for j in range(12):
				var a = TAU*j/12
				if big or cos(a)>-0.21:
					var r = (1.33 if cos(a)>-0.4 else 0.83) if big else 0.87
					stalk(0.31*sin(a),y+0.21*cos(a),0,(r-0.31)*sin(a),(r-0.21)*cos(a),0,0.16,c)
			if big:
				bib_patch(IVORY)
				b(0,y-0.19,z-0.11,0.24,0.13,0.19,PINK)
				stalk(0,y,0.41,0,0,0.41,0.18,dark)
				b(0,y,0.81,0.31,0.71,0.17,IVORY,0.78)
			else:
				pair(0.083,y-0.09,z-0.09,0.17,0.21,0.19,GOLD,0.41)
		872:
			head(0.33,-0.63,0.77,0.44,0.66)
			b(0,0.39,0.31,0.83,0.66,1.04,c)
			for j in range(3):
				pair(0.24,0.73,j*0.39-0.11,0.29,0.49,0.34,Color("#c3e2f7"),-0.39,0.38)
		873:
			insect_wings(SNOW,Color("#b3cada"))
			collar(y-0.21,0,0.44,pale)
			pair(0.91,0.76,0.41,0.69,0.88,0.17,c,0.67)
		874:
			head(1.87,-0.46,1.66,0.57,0.87)
			pair(0.51,0.86,0,0.66,1.66,0.81,dark,-0.11)
			limbs(0.61,1.83,0,0.69,0.21,0,0.23,c)
			pair(1.26,2.13,0,0.46,0.53,0.49,c,0.47)
			pair(0.51,0.68,-0.41,0.21,0.73,0.07,pale,0.17)
		875:
			b(0,0.61,0,0.71,0.89,0.63,c)
			feet(0.21,c)
			belly(0.59,-0.32,0.56,0.73,IVORY)
			pair(0.44,0.61,0,0.21,0.76,0.34,c,0.43)
			y = 1.51
			z = -0.62
			width = 0.58
			frost_block(y)
			b(0,y-0.09,z-0.06,0.17,0.09,0.16,BLACK)
			stalk(0,2.09,0,0.14,0.47,0,0.06,BLACK)
		876:
			mask_patch(IVORY)
			belly(0.58,-0.37,0.6,0.54,IVORY)
			for s in SIDES:
				hoop(s*0.55,y+0.24,-0.18,0.21,0.14,dark,8)
				bead(s*0.55,y+0.24,-0.18,0.16,pale)
			pair(0.19,y+0.44,0,0.21,0.26,0.25,IVORY,0.5)
		877:
			for s in SIDES:
				var fur = FUR if s<0 else BLACK
				b(s*width*0.85,y,-0.07,width*0.42,0.76,0.79,fur)
				b(s*0.32,y+0.53,0,0.24,0.43,0.28,fur,-s*0.31)
			pair(width*0.69,y-0.1,z-0.03,0.18,0.15,0.09,PINK)
			belly(y-0.32,z,0.46,0.22,IVORY)
		878,879:
			var trim = TEAL if id==878 else ORANGE
			pair(width,y+0.06,-0.49,0.49,0.79,0.27,trim,0.23)
			pair(width,y+0.06,-0.65,0.31,0.49,0.08,c,0.23)
			b(0,y+0.29,z,0.37,0.19,0.1,trim)
			b(0,y-0.33,z-0.17,0.32,0.81,0.38,c)
			b(0,y-0.68,z-0.39,0.41,0.26,0.46,trim)
			if id==879:
				b(0,y-0.53,z-0.63,0.7,0.38,0.22,c)
				limbs(0.32,y-0.19,z,0.19,0.01,-0.67,0.18,IVORY)
				pair(0.62,0.86,0.28,0.12,0.54,0.59,trim)
		880,881,882,883:
			var ice = id in [881,883]
			var base = (BLUE if ice else LEAF) if not rare else STEEL
			b(0,0.74,0.21,1.24,0.98,1.15,base)
			stalk(0,0.68,0.59,0,0.42,1.03,0.47,base)
			if ice:
				b(0,1.19,0.2,1.32,0.26,1.24,SNOW)
				pair(0.73,0.42,0.26,0.34,0.92,0.57,base,0.48)
				pair(0.19,1.22,1.65,0.28,0.69,0.22,BLUE,-0.69)
			else:
				pair(0.51,0.36,0.19,0.54,0.71,0.77,base)
				pair(0.51,0.13,-0.19,0.54,0.25,0.47,RED)
				for j in range(4):
					b(0,1.22+j*0.05,0.51+j*0.33,0.17,0.49,0.33,RED,0,0.46)
			if id<=881:
				b(0,1.52,-0.14,0.42,1.09,0.44,c)
				head(2,-0.72,0.62,0.52,0.71)
				limbs(0.16,1.48,-0.15,0.39,-0.18,-0.31,0.13,c)
				pair(0.24,2.32,-0.18,0.14,0.45,0.23,ORANGE,-0.47)
				b(0,1.87,z-0.12,0.36,0.16,0.29,c)
				if ice:
					bead(0,1.7,z-0.24,0.16,TEAL)
			else:
				head(1.56,-0.94,1.39,1.03,1.09)
				pair(0.74,1.58,-0.34,0.23,0.76,0.49,dark,0.37)
				b(0,1.34,z,1.11,0.33,0.11,BLACK)
				for j in range(5):
					bead((j-2)*0.21,1.44 if j%2 else 1.24,z-0.07,0.14,IVORY)
				b(0,1.99,-0.44,1.43,0.26,1.1,SNOW if ice else RED)
		884:
			b(0,0.84,0,1.13,1.22,1.05,c,0,-0.22)
			pair(0.47,0.29,0,0.47,0.58,0.91,dark)
			pair(0.75,0.89,-0.15,0.43,0.94,0.51,STEEL,0.31,-0.48)
			b(0,1.72,0,0.69,1.03,0.68,c,0,-0.23)
			head(2.13,-0.79,0.69,0.51,0.94)
			pair(0.48,1.36,0.31,0.18,0.83,0.36,dark,-0.25,0.31)
			mask_patch(STEEL)
			b(0,2.48,0.02,0.32,0.26,0.27,RED)
			for j in range(3):
				b(0,0.62+j*0.26,-0.61+j*0.06,0.76,0.09,0.11,dark)
		885,886,887:
			var rank = id-885
			var h = 0.96+0.37*rank
			var tip = GOLD if rare else RED
			b(0,h-0.41,0,0.46+rank*0.17,0.61+rank*0.21,0.61,c)
			for j in range(6):
				bead(0.39*sin(j*0.74),h-0.58-0.09*rank+0.016*j*j,0.26+0.22*j,0.43-0.046*j,pale)
			head(h,-0.56,1.09+0.26*rank,0.43,0.81)
			b(0,h+0.09,-0.09,width*2.1,0.31,0.83,dark)
			pair(width+0.13,h+0.12,-0.01,0.52,0.27,0.63,tip,0.17)
			bib_patch(GOLD)
			if rank:
				limbs(0.24,h-0.43,0,0.29,-0.2,-0.29,0.17,c)
				belly(h-0.54,-0.31,0.43,0.54,GOLD)
				for j in range(rank):
					var x = (j-0.5*(rank-1))*0.97
					b(x,h+0.36,-0.09,0.53,0.26,0.49,TEAL)
					b(x,h+0.43,-0.09,0.69,0.09,0.32,tip)
					eyes(h+0.36,-0.34,0.13,x,0.067)
		888,889:
			pointed_ears(dark,GOLD,0.48)
			b(0,y-0.16,z-0.13,0.49,0.29,0.34,IVORY)
			bead(0,y-0.11,z-0.32,0.14,BLACK)
			if id==888:
				limbs(0.31,y+0.27,-0.38,0.77,0.62,0.71,0.26,GOLD)
				limbs(0.42,y,-0.46,0.42,-0.14,1.66,0.21,PINK)
				b(0,y-0.28,z-0.36,2.41,0.13,0.13,GOLD)
				b(0.71,y-0.28,z-0.36,0.13,0.61,0.17,BLUE)
			else:
				for j in range(10):
					var a = j*TAU/10
					b(0.81*sin(a),y+0.81*cos(a),-0.57,0.51,0.67,0.32,GOLD,-a)
					b(0.74*sin(a),y+0.74*cos(a),-0.76,0.36,0.46,0.13,c,-a)
				b(0,y-0.67,-0.93,0.48,0.82,0.22,BLUE)
		890:
			for j in range(11):
				var a = j*0.38
				var h = 1.09+0.66*cos(a)
				var d = 0.51+0.79*sin(a)
				bead(0,h,d,0.51-j*0.025,c)
				pair(0.21,h,d,0.17,0.62,0.14,accent,0.81)
			head(1.85,-0.78,0.73,0.54,1.09)
			pair(0.36,2.12,0,0.18,0.67,0.39,dark,-0.43)
			bead(0,1.16,0.18,0.58,accent)
			for j in range(3):
				limbs(0.21,1.39,0.41,0.94+j*0.14,0.9-j*0.52,0.33,0.19,c)
				limbs(1.15+j*0.14,2.29-j*0.52,0.74,0.22,-0.22,-0.56,0.11,accent)
		891,892:
			pair(0.43,y+0.31,-0.13,0.31,0.34,0.36,dark)
			b(0,y+0.23,z,0.99,0.13,0.09,IVORY)
			b(0,y-0.14,z-0.05,0.42,0.23,0.17,IVORY)
			bead(0,y-0.09,z-0.16,0.13,BLACK)
			limbs(0.07,y+0.23,0.19,0.28,0.51,0.39,0.15,IVORY)
			pair(0.27,y-0.51,-0.34,0.28,0.56,0.23,SNOW,0.61)
			if id==892:
				pair(0.59,1.16,0,0.51,0.52,0.64,c,0.53)
				pair(0.71,0.72,-0.19,0.39,0.46,0.41,dark)
				pair(0.32,y+0.39,-0.34,0.24,0.47,0.22,BLACK,-0.51)
		893:
			mask_patch(STEEL)
			pointed_ears(c,dark,0.48)
			b(0,y-0.17,z-0.04,0.56,0.14,0.12,RED)
			pair(0.18,y-0.18,z-0.11,0.11,0.19,0.08,IVORY)
			for j in range(3):
				pair(0.83,0.34+0.19*j,-0.19,0.53,0.13,0.54,foliage,0.21)
			stalk(0,0.59,0.35,0,0.62,0.98,0.19,dark)
			stalk(0,1.21,1.33,0,0.64,-0.21,0.21,LEAF)
		894,895:
			head(1.09,-0.54,1.24,1.23,1.13)
			pair(0.31,0.27,0,0.34,0.55,0.43,c)
			if id==894:
				for j in range(7):
					bead(0.135*(j-3),y,z-0.04,0.104,RED)
				for j in range(3):
					limbs(0.46,1.18,0,0.53,0.43-j*0.32,0,0.13,c)
					limbs(0.99,1.61-j*0.32,0,0.27,-0.23,0,0.13,c)
					limbs(1.26,1.38-j*0.32,0,0.41,0.41-j*0.21,0,0.12,c)
				pair(0.64,1.24,0,0.21,0.82,0.67,BLUE)
				crown(1.74,0,5,c)
			else:
				for p in [[0,0],[0,1],[0,-1],[-1,2],[1,2],[-1,-2],[1,-2]]:
					bead(p[0]*0.17,y+p[1]*0.185,z-0.04,0.13,TEAL)
				pair(0.81,1.15,0,0.45,1.39,0.93,BLACK,-0.23)
				b(0.83,1.37,-0.65,0.49,0.61,1.02,BLACK)
				b(-0.82,0.7,-0.64,0.37,0.31,1.06,BLACK)
				for j in range(3):
					bead(0.84,1.03,-0.61-j*0.23,0.19,IVORY)
				limbs(0.93,1.63,0,0.37,0.53,0.19,0.22,BLACK)
		896,897,899:
			var mane = {896:Color("#99c6eb"),897:VIOLET,899:IVORY}[id]
			b(0,y-0.16,z-0.16,0.54,0.37,0.41,pale)
			pair(0.31,y+0.48,-0.51,0.19,0.44,0.21,c,-0.28)
			for j in range(4):
				b(0,y+0.29-j*0.13,-0.22+j*0.26,0.48,0.77,0.39,mane,0,0.41)
			stalk(0,0.91,0.69,0,-0.55,0.74,0.34,mane)
			if id==899:
				b(0,y-0.59,-0.91,0.61,0.62,0.39,IVORY)
				pair(0.52,y+0.56,-0.47,0.21,0.23,0.22,BLACK)
				limbs(0.21,y+0.33,-0.47,0.72,0.49,0,0.11,GOLD)
				for j in range(3):
					pair(0.46+j*0.23,y+0.77+j*0.14,-0.47,0.11,0.54,0.11,GOLD)
			elif id==896:
				cap(mane)
				stalk(0,y+0.24,z,0,0.74,-0.49,0.21,mane)
			else:
				b(-0.22,y+0.16,z-0.03,0.43,0.63,0.13,mane,-0.21)
				limbs(0.43,y,-0.44,0.36,-0.61,0.79,0.21,mane)
		898:
			b(0,0.69,0,0.49,0.94,0.51,c)
			limbs(0.19,0.96,0,0.33,-0.64,0,0.16,c)
			pair(0.13,0.23,0,0.16,0.47,0.18,IVORY)
			head(1.34,-0.39,0.68,0.54,0.66)
			mask_patch(IVORY)
			for j in range(7):
				bead(0.41*sin(j*TAU/7),1.03,0.41*cos(j*TAU/7),0.24,TEAL)
			b(0,2.09,0,1.21,1.08,1.11,dark)
			b(0,2.16,-0.08,1.02,0.91,1.04,TEAL)
			limbs(0.21,1.47,0,0.54,0.68,0,0.18,IVORY)
			pair(0.73,2.29,0,0.16,0.46,0.19,IVORY,0.11)
		900:
			pair(0.35,y+0.31,-0.16,0.34,0.56,0.59,dark,-0.63)
			pair(0.31,y-0.31,-0.43,0.33,0.53,0.32,FUR,0.48)
			limbs(0.39,1.18,0,0.63,-0.31,-0.29,0.26,FUR)
			pair(1.09,0.81,-0.39,0.42,1.29,0.41,BLACK,-0.61)
			pair(1.34,0.96,-0.38,0.24,1.04,0.43,dark,-0.61)
		901:
			pair(0.44,y+0.39,-0.58,0.32,0.32,0.28,dark)
			bead(0,y+0.28,z-0.06,0.26,GOLD)
			b(0,y-0.17,z-0.09,0.57,0.28,0.31,FUR)
			bead(0,y-0.12,z-0.27,0.19,BLACK)
			b(0,1.22,0.29,1.54,0.55,1.37,dark)
			for j in range(3):
				pair(0.66,1.11,-0.17+0.41*j,0.49,0.62,0.46,STEEL,0.36)
			detail("claws")
		902:
			var foam = VIOLET if rare else RED
			b(0,y+0.24,0,0.93,0.14,1.39,foam)
			b(0,y-0.19,z,0.69,0.21,0.19,BLACK)
			limbs(0.27,y-0.11,z,0.48,-0.21,-0.19,0.14,foam)
			for j in range(6):
				bead(0,y+0.19*sin(j),0.56+0.23*j,0.51-0.054*j,foam)
				b(0,y+0.49,0.04+0.19*j,0.13,0.43,0.22,dark,0,0.54)
		903:
			b(-0.31,y+0.74,0,0.26,1.16,0.24,dark,0.23,0.51)
			b(0.32,y+0.43,0,0.19,0.36,0.24,dark,-0.35)
			bead(0,y+0.22,z-0.06,0.16,GOLD)
			b(0,1.22,0,0.95,0.29,0.77,dark)
			limbs(0.44,1.07,0,0.39,-0.61,-0.19,0.24,dark)
			for j in range(3):
				pair(0.72+j*0.13,0.29,-0.32,0.09,0.52,0.13,accent,0.16,-0.47)
		905:
			b(0,y+0.41,0,0.96,0.24,0.73,SNOW)
			pair(0.19,y+0.62,0,0.34,0.33,0.33,SNOW,0.66)
			pair(0.21,y-0.46,-0.38,0.31,0.53,0.23,PINK,0.62)
			for j in range(14):
				var a = j*0.37
				bead(0.97*cos(a),1.34+0.95*sin(a),0.42,0.31,dark if j%3 else PINK)
			pair(0.14,2.54,0.42,0.28,0.47,0.28,RED,0.64)
