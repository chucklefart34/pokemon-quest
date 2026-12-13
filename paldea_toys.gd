extends "res://galar_toys.gd"

const PALDEA = {
	906:["#a5dc89","#a1ddb0","cub","brushtail"], # Sprigatito
	907:["#78bd74","#72c3a2","runner","leafarms"], # Floragato
	908:["#305b46","#344962","fighter","leafskirt"], # Meowscarada
	909:["#e45139","#f48390","child"], # Fuecoco
	910:["#dd4731","#e5658b","bear"], # Crocalor
	911:["#c53b33","#d83d77","beast"], # Skeledirge
	912:["#f4faff","#f7f8fe","bird","bill"], # Quaxly
	913:["#277fc7","#54aaca","dancer","bill"], # Quaxwell
	914:["#1b569c","#4787b1","dancer","bill"], # Quaquaval
	915:["#413a46","#ed91ac","squat","pig"], # Lechonk
	916:["#423440","#f4a6b5","hound","pig"], # Oinkologne
	917:["#eade79","#a54748","crawler"], # Tarountula
	918:["#798d50","#9d4950","skater"], # Spidops
	919:["#434155","#d8ad47","crawler"], # Nymble
	920:["#303038","#959a41","fighter"], # Lokix
	921:["#f49a40","#ed7570","cub"], # Pawmi
	922:["#f7c772","#ef9c99","child"], # Pawmo
	923:["#ef922f","#e66049","upright"], # Pawmot
	924:["#faf8f4","#eee7dc","custom"], # Tandemaus
	925:["#fcf9f7","#efe4da","custom"], # Maushold
	926:["#f8e6ae","#d89852","cub"], # Fidough
	927:["#b46030","#794b36","hound"], # Dachsbun
	928:["#b9cf69","#a8c861","tiny"], # Smoliv
	929:["#b8d56a","#9cc46a","dancer","leafskirt"], # Dolliv
	930:["#4e8342","#456f4b","custom"], # Arboliva
	931:["#4eab62","#50b775","bird","beak"], # Squawkabilly
	932:["#b68671","#db9a56","custom"], # Nacli
	933:["#967161","#cc8d53","custom"], # Naclstack
	934:["#8a6656","#c5834a","golem"], # Garganacl
	935:["#df4231","#f04432","child"], # Charcadet
	936:["#e44332","#e74330","fighter"], # Armarouge
	937:["#352d64","#342a5c","fighter"], # Ceruledge
	938:["#60564e","#4d423d","custom"], # Tadbulb
	939:["#48b599","#edd84c","round"], # Bellibolt
	940:["#3d4051","#604051","bird","beak"], # Wattrel
	941:["#30313e","#56405d","raptor","beak"], # Kilowattrel
	942:["#a44638","#654369","cub","muzzle"], # Maschiff
	943:["#56504e","#514462","heavy","muzzle"], # Mabosstiff
	944:["#34333d","#584181","squat"], # Shroodle
	945:["#454051","#7e7781","imp"], # Grafaiai
	946:["#aa7547","#b29a63","custom"], # Bramblin
	947:["#805436","#958065","custom"], # Brambleghast
	948:["#edb2a4","#e9e7e2","custom"], # Toedscool
	949:["#37343c","#494451","custom"], # Toedscruel
	950:["#d16a44","#489dc5","crab"], # Klawf
	951:["#6eb679","#e8bb5a","child"], # Capsakid
	952:["#34654a","#405f83","custom"], # Scovillain
	953:["#755232","#5b4944","crawler"], # Rellor
	954:["#518e89","#d4a53c","custom"], # Rabsca
	955:["#f5e085","#f4ea95","custom"], # Flittle
	956:["#f4c754","#fae8cb","swan","beak"], # Espathra
	957:["#ed84ae","#ee92ad","imp"], # Tinkatink
	958:["#de6194","#ef719d","child"], # Tinkatuff
	959:["#f099bd","#f6a6c2","upright"], # Tinkaton
	960:["#faf8f4","#ead665","custom"], # Wiglett
	961:["#e34a53","#395bc1","custom"], # Wugtrio
	962:["#f2f1ef","#f5f2eb","swan"], # Bombirdier
	963:["#45b5c5","#9177c2","fish"], # Finizen
	964:["#287ab6","#443879","fighter"], # Palafin
	965:["#625c66","#b1954d","custom"], # Varoom
	966:["#595362","#b79b52","custom"], # Revavroom
	967:["#418168","#8d9490","lizard","longtail"], # Cyclizar
	968:["#d65d49","#659bd4","custom"], # Orthworm
	969:["#5a58a3","#40aac0","custom"], # Glimmet
	970:["#344884","#428982","custom"], # Glimmora
	971:["#a4a0a6","#e0bc70","cub"], # Greavard
	972:["#9791a1","#b8a26d","hound"], # Houndstone
	973:["#f182a0","#f4b6ca","custom"], # Flamigo
	974:["#f7f3ef","#777780","round"], # Cetoddle
	975:["#f5f1f2","#443f48","heavy"], # Cetitan
	976:["#9999ac","#8e929b","fish"], # Veluza
	977:["#296898","#f2d151","whale"], # Dondozo
	978:["#f88048","#914537","fish"], # Tatsugiri
	979:["#656170","#545a78","gorilla"], # Annihilape
	980:["#58454c","#574365","squat"], # Clodsire
	981:["#e8ad56","#e9b162","dinosaur"], # Farigiraf
	982:["#f2df77","#f4df86","custom"], # Dudunsparce
	983:["#9d292a","#333987","bear"], # Kingambit
	984:["#554159","#978845","beast"], # GreatTusk
	985:["#f5b8d2","#f49bbe","round"], # ScreamTail
	986:["#eae0c2","#e9deda","custom"], # BruteBonnet
	987:["#386070","#769d52","custom"], # FlutterMane
	988:["#ece4dc","#e4decb","custom"], # SlitherWing
	989:["#989ba5","#beac68","custom"], # SandyShocks
	990:["#73727e","#c0c0c4","custom"], # IronTreads
	991:["#cf373a","#b6bdc5","penguin"], # IronBundle
	992:["#444659","#a3a5ad","giant"], # IronHands
	993:["#383340","#c9c9ce","custom"], # IronJugulis
	994:["#333343","#b1b3bd","custom"], # IronMoth
	995:["#78a34f","#b5b9bc","dragon"], # IronThorns
	996:["#9b9eaa","#8d9fa9","child"], # Frigibax
	997:["#46617b","#45768a","lizard","longtail"], # Arctibax
	998:["#344b62","#3d697d","dragon"], # Baxcalibur
	999:["#9f4332","#984032","custom"], # Gimmighoul
	1000:["#e6b034","#e8bb4a","fighter"], # Gholdengo
	1001:["#6f604a","#80514e","custom"], # WoChien
	1002:["#e5f4fa","#55494a","longbody"], # ChienPao
	1003:["#605247","#68665f","heavy"], # TingLu
	1004:["#f17836","#3d7cb4","fish"], # ChiYu
	1005:["#294c63","#469d70","custom"], # RoaringMoon
	1006:["#eeedf0","#cfcfd1","fighter"], # IronValiant
	1007:["#c64237","#373239","dragon"], # Koraidon
	1008:["#483884","#c4c2cd","dragon"], # Miraidon
	1009:["#48a2ae","#6bb4c3","dragon"], # WalkingWake
	1010:["#5ca65b","#c1c5c8","deity"], # IronLeaves
	1011:["#d43e34","#e0b238","custom"], # Dipplin
	1012:["#373236","#435337","custom"], # Poltchageist
	1013:["#433539","#515a39","custom"], # Sinistcha
	1014:["#363439","#764232","gorilla"], # Okidogi
	1015:["#35323f","#38343e","runner"], # Munkidori
	1016:["#343139","#4d4b55","swan"], # Fezandipiti
	1017:["#4a9341","#53a135","runner"], # Ogerpon
	1018:["#d4d4e6","#c0e0e6","custom"], # Archaludon
	1019:["#ba3034","#e8b636","custom"], # Hydrapple
	1020:["#b37533","#9e6038","heavy"], # GougingFire
	1021:["#e3bb4d","#e38e4a","custom"], # RagingBolt
	1022:["#898589","#c5c7ce","heavy"], # IronBoulder
	1023:["#368f9f","#c4cbd3","deity"], # IronCrown
	1024:["#382f77","#333f94","turtle"], # Terapagos
	1025:["#542e60","#4d385f","custom"], # Pecharunt
}

func build_paldea(game,parent,id,shiny):
	g = game
	n = parent
	species_id = id
	rare = shiny
	var entry = PALDEA[id]
	c = Color(entry[1 if shiny else 0])
	dark = c.darkened(0.34)
	pale = c.lerp(IVORY,0.46)
	accent = PINK if rare else RED
	foliage = Color("#98cc50") if rare else LEAF
	if entry[2]!="custom":
		body(entry[2])
	for j in range(3,entry.size()):
		detail(entry[j])
	sculpt_paldea(id)
	if id not in [924,925,952,960,961,965,966,989,1011,1019]:
		eyes(y+0.04,z,width*0.49,0,clampf(width*0.25,0.076,0.137))

func mouse_toy(x,d,k):
	b(x,0.39*k,d,0.54*k,0.61*k,0.47*k,c)
	b(x,0.93*k,d,0.79*k,0.69*k,0.66*k,c)
	for s in SIDES:
		bead(x+s*0.33*k,1.24*k,d,0.36*k,c)
		bead(x+s*0.33*k,1.24*k,d-0.14*k,0.17*k,pale)
		bead(x+s*0.18*k,0.12*k,d-0.09*k,0.23*k,c)
		bead(x+s*0.34*k,0.49*k,d,0.21*k,c)
	eyes(0.96*k,d-0.33*k,0.18*k,x,0.1*k)
	bead(x,0.86*k,d-0.34*k,0.09*k,BLACK)

func sculpt_paldea(id):
	match id:
		906,907,908:
			pointed_ears(c,dark,0.51)
			mask_patch(foliage if id==906 else BLACK)
			bib_patch(IVORY)
			bead(0,y-0.09,z-0.042,0.09,PINK)
			pair(0.35,y-0.39,-0.37,0.29,0.51,0.24,foliage,-0.89)
			if id==907:
				stalk(0.37,1.09,-0.29,0.51,0.51,0,0.046,LEAF)
				bead(0.88,1.6,-0.29,0.26,PINK)
			if id==908:
				pair(0.52,0.96,0.4,0.57,1.37,0.19,c,0.49)
				belly(1,-0.31,0.45,0.76,IVORY)
				bead(0,1.32,-0.52,0.24,PINK)
				pair(0.48,y+0.09,z,0.33,0.21,0.09,BLACK,0.52)
		909,910,911:
			mask_patch(IVORY)
			var reach = 0.67 if id==911 else 0.29
			b(0,y-0.12,z-reach/2,0.79,0.17,reach,IVORY)
			b(0,y-0.25,z-reach/2,0.75,0.13,reach,BLACK)
			b(0,y-0.35,z-reach/2,0.76,0.09,reach,c)
			pair(0.26,y-0.23,z-reach,0.09,0.15,0.1,SNOW)
			if id==909:
				pair(0.09,y+0.48,0,0.14,0.32,0.17,GOLD,-0.37)
				belly(0.48,-0.31,0.36,0.23,GOLD)
			elif id==910:
				b(0,y+0.42,-0.12,1.47,0.14,1.14,GOLD)
				b(0,y+0.57,-0.12,1.09,0.26,0.89,ORANGE)
				bead(0,y+0.82,-0.13,0.43,GOLD)
			else:
				for j in range(4):
					pair(0.53,y+0.16,-0.88+0.31*j,0.23,0.64,0.31,ORANGE if j%2 else GOLD,-0.49,0.42)
				b(0,1.09,0.29,0.91,0.17,1.21,IVORY)
				bead(0,y+0.39,z-0.18,0.26,GOLD)
				stalk(0,y,z-0.31,0,0.31,0.14,0.13,ORANGE)
		912,913,914:
			var crest = Color("#60c6dd") if id==912 else BLUE
			b(0,y+0.33,-0.14,0.99,0.37,0.86,crest)
			b(0,y+0.53,0.07,0.63,0.24,0.58,crest,0,-0.21)
			if id!=912:
				mask_patch(IVORY)
				belly(1.04,-0.31,0.46,0.69,SNOW)
				pair(0.19,0.22,0,0.18,0.44,0.21,ORANGE)
			if id==914:
				for j in range(-4,5):
					var a = j*0.55
					stalk(0,0.79,0.38,1.31*sin(a),1.31*cos(a),0.29,0.11,BLUE)
					b(1.31*sin(a),0.79+1.31*cos(a),0.69,0.28,0.56,0.14,TEAL,-a)
				b(0,y+0.22,z,0.71,0.11,0.13,RED)
		915,916:
			pair(0.41,y+0.19,-0.73,0.32,0.52,0.39,dark,-0.67)
			hoop(0,0.92,0.93,0.19,0.09,c,8)
			if id==916:
				pair(0.42,0.91,0.36,0.11,0.62,0.79,FUR)
				bead(0,1.18,0.95,0.23,PINK)
			else:
				pair(0.26,y-0.08,z,0.16,0.08,0.06,GOLD)
		917,918:
			if id==917:
				bead(0,0.97,0.21,1.18,SNOW if not rare else RED)
				for j in range(-2,3):
					b(j*0.22,1.03,0.19,0.11,1.19,1.27,IVORY if not rare else dark,0.09)
			else:
				mask_patch(dark)
				limbs(0.32,0.49,-0.31,0.78,0.71,-0.38,0.16,c)
				limbs(1.1,1.2,-0.69,-0.71,-0.42,-0.58,0.12,IVORY)
				b(0,0.62,0.59,0.71,0.72,0.73,IVORY)
		919,920:
			pair(0.13,y+0.42,z+0.28,0.08,0.47,0.1,BLACK,-0.42)
			pair(0.46,y+0.33,0.34,0.26,1.12,0.41,dark,-0.31,-0.35)
			pair(0.46,y+0.49,0.25,0.27,0.16,0.47,STEEL,-0.31)
			if id==920:
				mask_patch(BLACK)
				pair(0.22,0.32,0,0.27,0.54,0.37,BLACK)
				belly(1.06,-0.31,0.36,0.29,STEEL)
		921,922,923:
			pair(0.39,y+0.39,z+0.44,0.32,0.51,0.24,c,-0.62)
			pair(0.39,y+0.39,z+0.3,0.17,0.31,0.06,TEAL,-0.62)
			pair(0.31,y-0.11,z,0.21,0.17,0.09,GOLD)
			bib_patch(IVORY)
			if id!=921:
				belly(0.49,-0.31,0.54,0.52,IVORY)
				pair(0.52,0.52,-0.24,0.39,0.43,0.48,GOLD)
			if id==923:
				crown(y+0.48,0,3,c)
				pair(0.47,y-0.4,0,0.39,0.38,0.52,IVORY)
		924,925:
			for s in SIDES:
				mouse_toy(s*0.51,0,1.0)
				if id==925:
					mouse_toy(s*0.26,-0.58,0.52)
		926,927:
			var crust = GOLD if id==926 else FUR
			pair(0.52,y+0.07,-0.69,0.38,0.54,0.45,crust)
			for s in SIDES:
				hoop(s*0.49,y+0.06,-0.9,0.19,0.11,pale,8)
			bib_patch(IVORY)
			bead(0,y-0.08,z-0.06,0.12,BLACK)
			if id==927:
				for j in range(4):
					b(0,1.23,-0.21+j*0.29,0.87,0.31,0.21,crust,0,0.43)
				pair(0.27,0.74,-0.48,0.21,0.55,0.34,GOLD,0.61)
			bead(0,y+0.11,0.91,0.36,crust)
		928,929,930:
			if id==930:
				b(0,0.78,0,0.29,1.56,0.31,FUR)
				head(1.61,-0.26,0.51,0.61,0.48)
				limbs(0,0.97,0,1.28,0.3,0,0.18,FUR)
				for j in range(4):
					pair(0.49+j*0.28,1.23+j*0.12,0,0.36,0.72,0.51,c,-0.57)
					pair(0.49+j*0.28,0.94+j*0.12,-0.23,0.26,0.32,0.24,VIOLET)
			pair(0.18,y+0.35,0,0.56,0.17,0.37,foliage,0.42)
			if id==929:
				pair(0.38,y+0.47,0,0.43,0.49,0.43,GOLD if not rare else BLACK)
			else:
				bead(0,y+0.59,0,0.33,GOLD if not rare else BLACK)
		931:
			b(0,y+0.39,-0.39,0.51,0.36,0.86,BLACK if not rare else PINK,0,0.35)
			bib_patch(IVORY)
			pair(0.27,0.62,0.76,0.24,0.16,0.96,c,0,0.38)
		932,933,934:
			if id!=934:
				head(0.51 if id==932 else 0.75,-0.58,0.96,0.58,0.92)
				if id==932:
					feet(0.31)
				else:
					b(0,0.73,0.32,1.23,0.59,1.31,c)
					legs(0.47,0.51,0.77,IVORY)
			for j in range(id-931):
				var size = 0.97-0.23*j
				b(0,y+0.41+0.23*j,0,size,0.27,size,SNOW)
			if id==934:
				pair(0.86,1.29,0,0.69,0.56,0.91,IVORY)
				pair(0.96,0.39,-0.31,0.59,0.68,0.67,SNOW)
			pair(0.21,y-0.15,z,0.12,0.24,0.1,IVORY)
		935,936,937:
			var glow = VIOLET if id==937 else ORANGE
			mask_patch(BLACK)
			b(0,y+0.49,0,0.25,0.69,0.34,glow,0,0.37)
			bead(0,y+0.86,0.22,0.18,BLUE if rare else glow)
			pair(0.19,y+0.23,z,0.29,0.13,0.11,c,0.47)
			if id==936:
				pair(0.63,1.32,0,0.61,0.67,0.69,GOLD,-0.28)
				belly(1.04,-0.32,0.55,0.58,GOLD)
				pair(0.61,0.76,-0.23,0.37,0.52,0.42,BLACK)
			if id==937:
				limbs(0.46,1.13,0,0.83,-0.91,-0.46,0.21,VIOLET)
				limbs(1.28,0.22,-0.46,0.23,-0.08,-0.21,0.1,pale)
				pair(0.49,1.23,0,0.41,0.28,0.54,dark,-0.44)
		938:
			head(0.86,-0.36,0.76,0.59,0.72)
			b(0,1.21,0,0.84,0.38,0.79,GOLD)
			stalk(0,0.62,0,0,-0.41,0.32,0.14,dark)
			bead(0,0.21,0.32,0.23,accent)
		939:
			pair(0.57,y+0.21,0,0.32,0.36,0.41,IVORY)
			pair(0.59,y+0.21,-0.22,0.1,0.13,0.04,dark)
			b(0,y-0.18,z,0.64,0.49,0.11,STEEL)
			bead(0,y-0.18,z-0.07,0.26,GOLD)
			pair(0.57,0.36,-0.14,0.26,0.57,0.46,c,0.49)
		940,941:
			belly(0.69,-0.38,0.73,0.49,GOLD)
			pair(0.43,0.86,0.11,0.26,0.43,0.54,GOLD)
			if id==941:
				limbs(0.71,0.86,0,1.14,0.69,0.17,0.31,c)
				limbs(0.72,0.89,-0.19,0.85,0.51,0.14,0.17,GOLD)
		942,943:
			mask_patch(dark)
			pair(0.46,y+0.07,-0.68,0.31,0.64,0.47,dark,-0.39)
			var fringe = GOLD if id==942 else STEEL
			for j in range(-2,3):
				b(j*0.19,y+0.34,-0.76,0.21,0.31,0.84,fringe,-0.23,0.11*j)
			if id==943:
				pair(0.46,0.61,-0.54,0.43,0.98,0.74,STEEL,0.34)
				b(0,0.39,-0.9,0.73,0.51,0.41,dark)
		944,945:
			mask_patch(TEAL)
			pair(0.21,y+0.31,z+0.37,0.29,0.28,0.41,STEEL)
			if id==944:
				bead(0,y-0.11,z-0.13,0.29,dark)
				pair(0.09,y-0.26,z-0.26,0.08,0.17,0.11,VIOLET)
			else:
				pair(0.62,y+0.13,0,0.51,0.58,0.37,dark,-0.54)
				limbs(0.42,0.56,-0.1,0.15,-0.17,-0.59,0.09,PINK)
				crown(y+0.53,0,3,STEEL)
		946,947:
			var r = 0.56 if id==946 else 0.82
			head(r,-0.19,0.45,0.39,0.42)
			limbs(0.13,r,0,r*0.81,-0.22,0,0.083,dark)
			hoop(0,r,0,r,0.11,c)
			for j in range(12):
				var a = j*TAU/12
				for s in SIDES:
					b(s*r*0.59*sin(a),r+r*0.92*cos(a),r*0.64*sin(a),0.14,0.13,r*0.51,dark if s<0 else pale,0,-a)
				if id==947 or j%2==0:
					b(r*sin(a),r+r*cos(a),0,0.09,0.41,0.11,c,-a+0.41)
		948,949:
			var high = id==949
			var h = 1.63 if high else 1.13
			head(h,-0.43,1.07,0.54,0.92)
			b(0,h+0.26,0,0.78,0.34,0.73,c)
			b(0,h-0.15,0,1.29,0.13,1.03,IVORY)
			pair(0.32,h+0.25,-0.38,0.14,0.16,0.09,PINK if high else GOLD)
			for j in range(5 if high else 1):
				var x = 0.19+j*0.17
				var d = -0.31+j*0.19
				var tint = GOLD if high else IVORY
				limbs(0.21,h-0.18,d,x-0.21,-0.59,0,0.11,tint)
				limbs(x,h-0.77,d,0.09,0.86-h,-0.13,0.11,tint)
				pair(x+0.09,0.09,d-0.24,0.14,0.14,0.36,tint)
		950:
			bib_patch(IVORY)
			pair(0.34,y+0.36,-0.61,0.23,0.29,0.26,BLACK)
			pair(0.73,0.69,-0.67,0.56,0.38,0.31,dark)
			pair(0.78,0.88,-0.86,0.27,0.51,0.19,c,0.45)
		951:
			cap(foliage)
			b(0,y+0.5,0,0.14,0.29,0.19,dark,0.39)
			bib_patch(IVORY)
			pair(0.15,y-0.16,z-0.05,0.1,0.17,0.09,SNOW)
		952:
			b(0,0.59,0,0.83,0.76,0.71,c)
			pair(0.31,0.29,0,0.32,0.59,0.51,c)
			for s in SIDES:
				var x = s*0.54
				stalk(0,0.79,0,x,0.71,0,0.24,c)
				bead(x,1.51,0,0.77,RED if s<0 else LEAF)
				b(x,1.99,0,0.15,0.33,0.19,dark,s*0.47)
				b(x,1.36,-0.39,0.49,0.14,0.06,BLACK)
				eyes(1.58,-0.39,0.19,x,0.11)
		953:
			bead(0,0.76,1.03,1.37,FUR if not rare else GOLD)
			for j in range(3):
				b(0,0.76,1.03,1.41,0.13,1.41,dark,0,0.44+j)
			pair(0.32,y+0.26,-0.54,0.09,0.47,0.11,BLACK,-0.39)
		954:
			head(0.67,-0.32,0.64,0.54,0.63)
			limbs(0.26,0.72,0,0.28,0.73,0,0.13,c)
			limbs(0.13,0.54,0,0.31,-0.39,-0.11,0.13,c)
			bead(0,1.69,0,1.08,VIOLET if not rare else GOLD)
			hoop(0,1.69,0,0.61,0.14,PINK)
			pair(0.13,0.49,-0.34,0.26,0.11,0.14,IVORY,0.29)
		955:
			head(0.88,-0.34,0.71,0.71,0.68)
			pair(0.27,1.29,0,0.16,0.36,0.24,SNOW,-0.48)
			b(0,0.59,0,1.09,0.17,0.86,PINK if not rare else LEAF)
			pair(0.11,0.44,0,0.1,0.26,0.13,dark)
		956:
			cap(IVORY)
			pair(0.53,0.81,0.13,0.53,0.66,0.91,pale,0.37)
			for j in range(3):
				pair(0.61,0.63+j*0.19,0.13,0.51,0.11,0.97,IVORY,0.35)
			pair(0.19,0.31,0,0.17,0.61,0.19,VIOLET)
		957,958,959:
			var rank = id-957
			var r = 0.31+rank*0.27
			var metal = FUR if rare else Color("#6e587d")
			pair(0.24,y+0.36,0,0.45,0.43,0.61,pale,-0.58)
			b(0,y+0.13,0.51,0.56+0.29*rank,0.64+0.27*rank,0.51,pale)
			bib_patch(pale)
			stalk(0.29,0.51,-0.31,0.54+r,0.42+r*0.48,0,0.13,dark)
			var x = 0.83+r
			var h = 0.93+r*0.48
			b(x,h,-0.31,r,r,1.71*r,metal)
			for s in SIDES:
				b(x,h,-0.31+s*r*0.72,r*1.21,r*1.22,r*0.34,metal.lightened(0.21))
			bead(x,h+r*0.53,-0.31,0.21,STEEL)
		960,961:
			b(0,0.23,0,1.39,0.46,0.87,STEEL if id==961 else FUR)
			for j in range(3 if id==961 else 1):
				var s = [0,-1,1][j]
				var h = 1.62-j*0.29
				stalk(s*0.33,0.32,0,s*0.41,h-0.32,-0.16,0.36,c)
				bead(s*0.74,h,-0.16,0.41,c)
				bead(s*0.74,h-0.05,-0.42,0.14,PINK if not rare else GOLD)
				eyes(h+0.06,-0.37,0.11,s*0.74,0.063)
		962:
			feather_fan(0.88,0,BLACK,5)
			b(0,y-0.11,z-0.24,0.24,0.17,0.56,RED)
			stalk(0,y-0.16,z-0.43,0,-1.01,0.54,0.14,IVORY)
			b(0,0.48,-0.67,0.72,0.45,0.69,IVORY)
		963,964:
			b(0,y-0.14,z-0.22,0.51,0.21,0.51,pale)
			b(0,y+0.48,0,0.14,0.41,0.43,c,0,0.47)
			if id==964:
				pair(0.62,1.19,0,0.59,0.51,0.73,c)
				limbs(0.71,1.08,0,0.26,-0.61,-0.29,0.37,c)
				pair(0.96,0.47,-0.29,0.44,0.41,0.48,TEAL)
				belly(1,-0.31,0.55,0.66,SNOW)
				pair(0.09,1.05,-0.35,0.15,0.27,0.07,PINK,0.61)
			else:
				pair(0.46,0.88,0,0.06,0.13,1.11,IVORY)
		965,966:
			var big = id==966
			head(0.67,-0.63,1.13 if big else 0.81,0.61,1.32)
			b(0,0.47,0,1.48 if big else 1.06,0.32,1.47,dark)
			for j in range(3):
				b(0,1+j*0.11,0.19,0.71,0.13,0.53,STEEL if j%2 else BLACK)
			for j in range(2 if big else 1):
				pair(0.67,0.36,-0.41+j*0.89,0.41,0.59,0.56,BLACK)
				limbs(0.38,0.76,j*0.39,0.53,0.41,0.33,0.19,STEEL)
			bead(0,y,z-0.04,0.29,GOLD)
			g.dot_eye(n,Vector3(0,y,z-0.2),0.13)
		967,1007,1008:
			var future = id==1008
			var tire = VIOLET if future else BLACK
			hoop(0,0.74,-0.53,0.41,0.24,tire)
			b(0,y-0.11,z-0.18,0.59,0.24,0.41,c)
			b(0,y-0.23,z-0.19,0.57,0.09,0.39,IVORY)
			if id==967:
				cap(BLACK)
				pair(0.51,0.59,0,0.22,0.28,0.36,ORANGE)
			else:
				pair(0.83,0.61,0,0.51,0.66,0.77,c)
				limbs(0.63,1.06,0,0.56,-0.63,-0.42,0.26,c)
				for j in range(4):
					pair(0.22+j*0.13,y+0.43-j*0.14,0.16,0.19,0.89,0.34,IVORY if j%2 else (GOLD if future else BLUE),-0.39-j*0.22,0.42)
				if future:
					limbs(0.21,y+0.22,0,0.74,0.84,0.36,0.12,TEAL)
					limbs(0.95,y+1.06,0.36,-0.16,0.34,0.11,0.1,GOLD)
					pair(0.89,0.59,-0.41,0.29,0.49,0.14,GOLD)
				else:
					for j in range(9):
						pair(0.31+0.44*sin(j*0.35),y+0.29+0.91*sin(j*0.48),j*0.27,0.09,0.14,0.39,IVORY,0,0.96*cos(j*0.48))
					crown(y+0.58,0,3,RED)
		968:
			head(1.48,-1.09,0.83,0.69,0.76)
			b(0,1.23,-0.69,0.91,0.23,0.81,STEEL)
			for j in range(7):
				var h = maxf(0.34,1.01-j*0.27)
				var d = -0.57+j*0.33
				b(0,h,d,0.76,h*0.11+0.59,0.42,c if j%2 else dark,0,minf(0.94,j*0.41))
				pair(0.39,h,d,0.09,0.16,0.16,BLUE)
		969,970:
			head(1,-0.37,0.67,0.58,0.71)
			mask_patch(BLACK)
			if id==969:
				b(0,0.59,0,0.47,0.69,0.51,VIOLET,0.32)
				pair(0.34,1.22,0,0.31,0.61,0.36,TEAL,-0.94)
			else:
				for j in range(6):
					var a = j*TAU/6
					b(0.68*sin(a),1+0.68*cos(a),0,0.52,0.92,0.46,c,-a)
					b(0.91*sin(a),1+0.91*cos(a),-0.19,0.19,0.43,0.13,TEAL,-a)
		971,972:
			for j in range(-2,3):
				b(0.19*j,y+0.33,-0.81,0.21,0.47,0.69,pale,0.13*j)
			pair(0.48,y,-0.6,0.29,0.79,0.44,dark,-0.19)
			b(0,y-0.19,z,0.62,0.23,0.14,BLACK)
			for j in range(4):
				bead(0.14*j-0.21,y-0.13,z-0.08,0.11,IVORY)
			if id==971:
				b(0,y+0.69,-0.57,0.19,0.44,0.24,IVORY)
				bead(0,y+1,-0.57,0.19,VIOLET)
			else:
				b(0,y+0.72,-0.56,0.52,0.67,0.27,STEEL)
				b(0,y+0.81,-0.71,0.37,0.09,0.04,dark)
				pair(0.47,0.76,0.13,0.32,0.93,1.13,pale)
		973:
			head(1.94,-0.91,0.61,0.52,0.58)
			stalk(0,1.09,-0.13,0,0.81,-0.49,0.21,c)
			b(0,1,0.14,0.84,0.68,1.01,c)
			pair(0.19,0.41,0,0.09,0.84,0.11,dark)
			feet(0.19,dark)
			hoop(0,1.37,-0.41,0.18,0.12,c)
			b(0,y-0.06,z-0.11,0.21,0.16,0.31,IVORY)
			bead(0,y-0.19,z-0.23,0.19,BLACK)
		974,975:
			pair(0.51,y+0.01,z,0.13,0.31,0.13,PINK,-0.41)
			b(0,y-0.17,z,0.69,0.11,0.08,dark)
			stalk(0,y+0.24,z+0.21,0,0.34,-0.49,0.21,pale)
			pair(0.68,y-0.09,z+0.58,0.61,0.22,0.59,c,0.49)
			if id==975:
				limbs(0.36,y+0.26,-0.51,0.36,0.51,-0.31,0.26,c)
				pair(0.34,1.21,0.37,0.34,0.73,0.37,c,-0.41,0.42)
				pair(0.24,0.89,1.09,0.73,0.19,0.54,c,0.48)
		976:
			for j in range(3):
				pair(0.51,0.91,-0.36+j*0.46,0.36,0.24,0.39,STEEL,0.63)
				b(0,1.39,-0.36+j*0.46,0.13,0.49,0.32,PINK if not rare else LEAF,0,0.53)
		977:
			b(0,0.59,0,1.39,0.42,1.34,IVORY)
			limbs(0.31,0.77,z,0.94,0.14,-0.31,0.12,IVORY)
			limbs(1.25,0.91,z-0.31,0.22,-0.44,0,0.1,IVORY)
			b(0,1.37,0,0.43,0.27,1.01,dark)
			pair(0.36,1.34,-0.41,0.14,0.39,0.14,IVORY,-0.57)
		978:
			b(0,0.51,0,0.94,0.29,1.34,IVORY)
			stalk(0,0.91,0.51,0,0.57,0.67,0.34,c)
			pair(0.16,1.53,1.22,0.29,0.39,0.16,c,-0.61)
			b(0,1.36,0,0.11,0.29,0.46,c,0,0.56)
		979:
			mask_patch(BLACK)
			b(0,y-0.13,z-0.07,0.39,0.21,0.17,PINK)
			for j in range(-3,4):
				b(j*0.21,y+0.47-abs(j)*0.07,0,0.33,0.87,0.71,pale,-j*0.29,0.52)
			pair(0.91,0.61,-0.19,0.61,0.23,0.67,BLACK,0.44)
		980:
			b(0,0.43,0.17,1.27,0.81,1.62,c)
			b(0,0.49,z,0.67,0.06,0.07,dark)
			for j in range(3):
				pair(0.51,0.81,-0.19+j*0.36,0.23,0.11,0.19,pale)
			stalk(0,0.39,0.74,0,0.12,0.98,0.41,c)
		981:
			b(0,y+0.27,-0.69,1.01,0.49,1.07,BLACK)
			pair(0.46,y,-0.71,0.15,0.74,0.94,BLACK)
			pair(0.31,y+0.63,-0.71,0.14,0.51,0.14,dark,-0.31)
			pair(0.39,y+0.89,-0.71,0.21,0.22,0.24,GOLD)
			pair(0.42,0.96,0.21,0.07,0.32,0.34,FUR)
			bib_patch(IVORY)
		982:
			head(0.69,-1.31,1.03,0.91,0.92)
			var stripe = PINK if rare else TEAL
			for j in range(2):
				var d = j*0.91
				bead(0,0.51,d,0.94,c)
				b(0,0.51,d,0.97,0.97,0.26,stripe)
				pair(0.46,1.03,d,0.39,0.27,0.44,SNOW,-0.56)
			for j in range(3):
				bead(0,0.54,1.43+0.21*j,0.51-0.13*j,stripe)
			bib_patch(stripe)
			pair(0.26,y+0.39,-0.91,0.17,0.39,0.16,IVORY,-0.33)
		983:
			mask_patch(BLACK)
			b(0,y+0.71,0,0.14,1.23,0.34,GOLD)
			pair(0.48,y+0.39,0,1.04,0.14,0.29,BLACK,0.41)
			pair(0.31,y-0.14,z,0.65,0.13,0.14,GOLD,0.39)
			b(0,0.39,0.34,1.59,0.63,1.36,BLACK)
			pair(0.51,0.44,-0.56,0.47,0.41,0.71,dark)
		984:
			for j in range(4):
				b(0,1.29,-0.61+0.41*j,0.36,0.58,0.39,RED,0,0.51)
			pair(0.63,y,-0.51,0.57,0.84,0.39,dark,-0.37)
			b(0,y-0.31,z-0.23,0.37,0.94,0.48,c)
			for j in range(7):
				var a = j*0.49
				pair(0.36+0.51*sin(a),y+0.03-0.59*cos(a),z-0.34,0.29,0.32,0.32,IVORY,a)
		985:
			pointed_ears(c,BLACK,0.39)
			b(0,y+0.56,0.29,0.46,0.42,1.37,PINK)
			b(0,y+0.27,1.04,0.46,0.73,0.39,PINK)
			pair(0.17,y-0.16,z,0.11,0.19,0.11,SNOW)
		986:
			head(0.91,-0.53,1.09,1.11,1.06)
			feet(0.34,LEAF)
			b(0,1.43,0,1.81,0.37,1.44,VIOLET if rare else RED)
			b(0,1.67,0,1.23,0.19,1.01,dark)
			pair(0.84,0.67,-0.19,0.54,0.64,0.51,LEAF)
			pair(0.84,0.78,-0.46,0.56,0.29,0.12,RED)
			bead(0,0.81,z-0.08,0.21,PINK)
			pair(0.57,1.71,0,0.16,0.44,0.19,IVORY,-0.39)
		987:
			head(1.09,-0.43,1.04,0.89,0.91)
			for j in range(4):
				limbs(0.38,0.91+j*0.13,0,0.49+j*0.17,0.73-j*0.18,0.43,0.23,c)
				pair(0.87+j*0.17,1.64-j*0.05,0.43,0.17,0.47,0.27,PINK,-0.53)
			pair(0.27,1.62,0,0.16,0.51,0.23,RED,-0.41)
			b(0,0.67,0,0.71,0.41,0.49,c)
			for j in range(-2,3):
				bead(j*0.16,0.54+abs(j)*0.07,-0.29,0.17,RED)
		988,994:
			var mech = id==994
			head(1.21,-0.62,0.76,0.64,0.67)
			b(0,0.87,0,0.78,0.91,0.77,dark)
			pair(0.31,1.48,-0.34,0.16,0.61,0.19,RED,-0.47)
			for j in range(3):
				var a = (j-1)*0.89
				pair(1.21*cos(a),1.18+1.09*sin(a),0.19,0.91,0.39,0.17,ORANGE if mech else RED,a)
				pair(1.19*cos(a),1.18+1.09*sin(a),0.09,0.14,0.14,0.06,BLACK)
			if not mech:
				pair(0.39,0.46,0,0.26,0.83,0.27,BLACK)
				pair(0.51,1,0,0.49,0.69,0.74,c)
		989:
			head(1.36,-0.46,0.96,0.77,0.89)
			crown(1.91,0,5,BLACK)
			for s in SIDES:
				bead(0.68*s,0.86,0,0.61,c)
				stalk(0.68*s,0.71,0,0.21*s,-0.56,0,0.18,BLACK)
				bead(0.89*s,0.16,0,0.31,dark)
				bead(0.68*s,0.86,-0.33,0.31,GOLD)
				g.dot_eye(n,Vector3(0.68*s,0.86,-0.51),0.13)
			bead(0,y,z,0.41,GOLD)
			g.dot_eye(n,Vector3(0,y,z-0.23),0.16)
		990:
			head(0.69,-0.67,1.24,0.91,1.31)
			for j in range(14):
				var a = j*TAU/14
				b(0,0.89+0.77*cos(a),0.77*sin(a),0.37,0.17,0.36,BLACK,0,-a)
				b(0,0.89+0.86*cos(a),0.86*sin(a),0.27,0.06,0.29,RED,0,-a)
			pair(0.52,0.41,z-0.16,0.22,0.34,0.61,STEEL)
		991:
			mask_patch(SNOW)
			b(0,y-0.12,z-0.08,0.31,0.16,0.21,GOLD)
			pair(0.39,y+0.31,0,0.31,0.49,0.29,SNOW,-0.49)
			stalk(0,0.46,0.23,0.78,0.23,0.41,0.13,BLACK)
			bead(0.93,0.69,0.57,0.81,BLUE)
			b(0.93,0.69,0.57,0.83,0.11,0.83,TEAL)
		992:
			cap(STEEL)
			belly(0.74,-0.31,0.97,0.49,GOLD)
			pair(1.21,1.07,-0.43,0.71,0.72,0.32,GOLD)
			for j in range(3):
				pair(0.97+j*0.24,1.57,-0.41,0.19,0.46,0.26,GOLD,-0.16)
			pair(0.79,1.21,-0.39,0.26,0.34,0.26,GOLD,0.62)
		993:
			head(1.43,-0.69,0.83,0.68,0.73)
			b(0,0.89,0,0.81,0.83,0.78,c)
			mask_patch(PINK)
			for s in SIDES:
				stalk(0,0.99,0,s*0.93,-0.16,-0.2,0.26,c)
				bead(s*0.99,0.89,-0.31,0.59,c)
				bead(s*0.99,0.89,-0.59,0.34,PINK)
				eyes(0.94,-0.77,0.11,s*0.99,0.081)
			for j in range(3):
				limbs(0.31,1.11,0.23,0.39+j*0.31,1.13-j*0.28,0.42,0.14,BLACK)
				pair(0.71+j*0.31,2.23-j*0.28,0.64,0.21,0.2,0.24,PINK)
		995:
			belly(0.84,-0.32,0.91,0.69,STEEL)
			for j in range(4):
				b(0,1.89-j*0.29,0.16+j*0.36,0.27,0.62,0.31,TEAL,0,0.63)
			pair(0.36,y+0.33,0,0.29,0.51,0.39,dark,-0.44)
			pair(0.61,0.54,0,0.53,0.86,0.78,c)
		996,997,998:
			var rank = id-996
			b(0,y+0.14,0.44,0.17+rank*0.06,0.76+0.47*rank,0.39+0.19*rank,dark,0,0.34)
			pair(width,y-0.01,z+0.29,0.23+0.11*rank,0.17,0.32,IVORY,0.44)
			belly(0.54+rank*0.11,-0.32,0.47+0.17*rank,0.54+0.12*rank,pale)
			if rank:
				pair(0.43+rank*0.16,0.68,-0.13,0.21,0.46,0.24,RED,-0.42)
				detail("claws")
			else:
				bead(0,y-0.11,z-0.03,0.16,GOLD)
		999:
			b(0,0.38,0,1.39,0.72,0.89,c)
			b(0,0.73,0,1.47,0.13,0.97,GOLD)
			b(0,1.11,0.49,1.41,0.91,0.23,c,0,0.19)
			b(0,0.49,-0.49,0.34,0.39,0.13,GOLD)
			bead(0,0.49,-0.57,0.13,BLACK)
			y = 1.12
			z = -0.34
			width = 0.33
			b(0,y,-0.03,0.66,0.59,0.62,STEEL)
			pair(0.14,1.56,0,0.09,0.43,0.11,STEEL,-0.47)
			bead(0.24,1.78,0,0.21,GOLD)
		1000:
			for j in range(-2,3):
				b(0.17*j,y+0.53-abs(j)*0.08,0,0.16,0.79,0.21,c,-j*0.37,0.32)
			b(0,y-0.14,z,0.49,0.11,0.09,SNOW)
			for j in range(4):
				b(0,0.71+j*0.16,0.07,0.58,0.04,0.76,pale)
			b(0,0.59,0,0.64,0.13,0.79,FUR)
			bead(0,0.59,-0.41,0.19,STEEL)
		1001:
			head(0.91,-1.09,0.79,0.89,0.61)
			b(0,0.32,0.11,1.16,0.54,2.01,dark)
			limbs(0.21,1.21,-0.81,0.26,0.56,0,0.13,LEAF)
			pair(0.47,1.77,-0.81,0.24,0.26,0.23,foliage)
			for j in range(12):
				var a = j*TAU/12
				b(0,0.94+0.63*cos(a),0.31+0.63*sin(a),1.13,0.21,0.33,FUR if j%2 else c,0,-a)
			for j in range(4):
				pair(0.61,0.51,-0.81+0.41*j,0.34,0.64,0.46,foliage if j%2 else LEAF,0.43)
		1002:
			pointed_ears(c,TEAL,0.24)
			pair(0.24,y-0.19,z-0.09,0.13,0.81,0.19,STEEL,0.09)
			pair(0.24,y+0.14,z-0.06,0.32,0.07,0.11,dark)
			for j in range(7):
				bead(0.39*sin(j*0.65),0.53+0.14*j,1.16+0.17*j,0.31,c)
			pair(0.41,0.47,0.34,0.07,0.23,0.37,TEAL)
		1003:
			b(0,y+0.44,-0.64,1.63,0.23,0.98,dark)
			b(0,y+0.72,-0.64,1.97,0.41,1.16,STEEL)
			b(0,y+0.92,-0.64,1.71,0.09,0.91,BLACK)
			pair(0.81,y+1.13,-0.67,0.19,0.66,0.19,dark,-0.31)
			b(0,1.07,0.31,1.53,0.59,1.16,FUR)
			pair(0.54,0.41,0.31,0.53,0.81,0.91,c)
		1004:
			for s in SIDES:
				hoop(s*0.24,y+0.04,z-0.06,0.18,0.09,TEAL,8)
			for j in range(3):
				stalk(0,1.17,0.13+j*0.26,0,0.69-j*0.21,0.59,0.24,accent if not rare else BLUE)
				pair(0.21+j*0.13,1.11,1.03+j*0.21,0.21,0.61,0.26,c,-0.51,0.73)
		1005:
			head(1.13,-0.91,0.89,0.59,0.81)
			b(0,0.91,0,1.03,0.71,1.21,c)
			legs(0.39,0.59,0.43,c)
			bib_patch(RED)
			for j in range(9):
				var a = 0.33+j*0.27
				pair(1.54*sin(a),1.86-1.19*cos(a),0.43,0.63-0.043*j,0.59,0.27,RED,a)
				pair(1.83*sin(a),1.86-1.39*cos(a),0.47,0.26,0.57,0.32,c,a)
			chain(5,0.41,c)
		1006:
			cap(TEAL if not rare else STEEL)
			pair(0.33,y+0.36,0,0.21,0.58,0.23,PINK,-0.52)
			pair(0.39,0.81,0.13,0.26,0.91,0.42,c,0.41)
			pair(0.54,0.99,0,0.23,0.69,0.29,TEAL,0.29)
			bead(0,1.17,-0.39,0.27,PINK)
			stalk(-1.49,1.29,-0.63,2.98,-0.86,0,0.09,STEEL)
			for s in SIDES:
				b(1.31*s,0.86-0.39*s,-0.63,0.91,0.19,0.13,PINK,-0.29)
		1009:
			var mane = VIOLET if not rare else Color("#5b62b5")
			for j in range(5):
				var h = 1.58-j*0.11
				b(0,h,0.19+0.31*j,1.51-j*0.17,1.29-0.14*j,0.51,mane,0,-0.32)
				b(0,h+0.67-j*0.07,0.19+0.31*j,0.14,0.52,0.24,ORANGE,0,0.52)
			pair(0.26,y+0.68,-0.44,0.17,0.99,0.21,dark,-0.29)
			pair(0.25,y+1.19,-0.44,0.13,0.61,0.19,TEAL,0.74)
			bib_patch(IVORY)
			limbs(0.29,0.76,0.61,0.49,0.19,1.09,0.09,SNOW)
			limbs(0.78,0.95,1.7,0.29,-0.41,0.41,0.08,SNOW)
			detail("claws")
		1010,1023:
			var leaves = id==1010
			var trim = RED if leaves else GOLD
			pair(0.33,0.19,-0.27,0.31,0.41,0.34,BLACK)
			pair(0.33,0.19,0.64,0.31,0.41,0.34,BLACK)
			for d in [-0.27,0.64]:
				pair(0.34,0.53,d,0.32,0.17,0.34,trim if leaves else TEAL)
			pair(0.44,1.17,-0.31,0.19,0.72,0.31,c if leaves else GOLD,-0.64)
			if leaves:
				pair(0.61,y+0.42,-0.73,1.13,0.17,0.31,c,0.31)
				b(0,y+0.31,-0.91,0.46,0.19,0.74,RED,0,0.28)
				limbs(0.31,1.09,0.37,0.26,0.43,0.61,0.21,c)
			else:
				mask_patch(STEEL)
				limbs(0.14,y+0.26,-0.73,0.31,0.47,-0.27,0.14,GOLD)
				limbs(0.45,y+0.73,-1,0.34,0.11,-0.61,0.13,TEAL)
				limbs(0.79,y+0.84,-1.61,0.19,0.31,-0.11,0.12,TEAL)
		1011,1019:
			b(0,0.58,0,1.16,0.95,1.11,c)
			b(0,0.12,0,1.34,0.21,1.23,dark)
			b(0,0.93,0,1.22,0.32,1.18,c.lightened(0.12))
			for j in range(-2,3):
				b(j*0.23,0.81,-0.59,0.18,0.31+0.21*cos(j*3),0.08,c.lightened(0.12))
			stalk(0.49,0.31,0.19,0.61,-0.16,0.19,0.19,foliage)
			bead(1.09,0.21,0.39,0.24,LEAF)
			if id==1011:
				pair(0.16,1.26,0,0.26,0.49,0.26,GOLD,-0.31)
				stalk(0,1.04,0,0.13,1.14,0.13,0.08,foliage)
				eyes(1.26,-0.14,0.16,0,0.09)
			else:
				for j in range(9):
					bead(0.34*sin(j*0.82),1.09+j*0.17,0,0.29,foliage)
				b(0,2.51,-0.09,0.66,0.39,0.51,foliage)
				pair(0.27,2.73,0,0.19,0.39,0.21,GOLD,-0.59)
				b(0,2.41,-0.41,0.37,0.14,0.24,RED)
				eyes(2.54,-0.36,0.16,0,0.09)
		1012,1013:
			var cup = id==1013
			head(0.71,-0.51,1.29 if cup else 0.97,1.03,1.03)
			mask_patch(IVORY)
			b(0,0.19,0,0.81,0.19,0.79,pale)
			b(0,1.21,0,1.39 if cup else 0.68,0.14,1.09 if cup else 0.69,FUR)
			pair(0.18,0.11,0,0.19,0.21,0.29,LEAF)
			for s in SIDES:
				hoop(s*width*0.49,y+0.04,z-0.021,0.17,0.041,dark)
			if cup:
				b(0,1.29,0,1.31,0.08,1.03,foliage)
				bead(-0.16,1.51,0,0.54,LEAF)
				for j in range(-2,3):
					b(-0.21+0.13*j,1.69,0,0.07,0.47,0.49,FUR,j*0.19)
				stalk(-0.21,1.78,0,-0.16,0.49,0,0.19,IVORY)
			else:
				bead(0,1.38,0,0.37,IVORY)
				stalk(0.49,1.04,0,0.26,0.61,0,0.08,foliage)
				stalk(0.61,2.04,0,0.54,-1.03,-0.13,0.09,FUR)
				bead(0.81,1.68,0,0.21,LEAF)
				bead(-0.43,0.97,-0.53,0.16,LEAF)
		1014,1015,1016:
			var chain_color = Color("#ae4392")
			if id==1014:
				pointed_ears(c,dark,0.38)
				mask_patch(foliage)
				pair(0.93,0.34,-0.34,0.54,0.54,0.57,foliage)
				belly(0.79,-0.32,0.57,0.51,foliage)
				pair(0.69,1.19,0,0.61,0.57,0.76,c)
				for j in range(5):
					hoop(0.37+0.29*j,1.27+0.19*j,0.21,0.17,0.09,chain_color,8)
			elif id==1015:
				mask_patch(BLUE if not rare else GOLD)
				b(0,y-0.11,z-0.12,0.36,0.19,0.29,BLUE if not rare else GOLD)
				pair(0.51,1.09,0,0.29,0.79,0.43,dark,0.49)
				for j in range(-2,3):
					hoop(j*0.24,y+0.31,z,0.14,0.08,chain_color,8)
				crown(y+0.49,0,3,BLACK)
			else:
				b(0,1.24,-0.47,0.34,0.73,0.29,SNOW)
				b(0,y-0.09,z-0.11,0.29,0.16,0.34,FUR)
				pair(0.31,y+0.27,-0.41,0.14,0.39,0.17,GOLD,-0.51)
				pair(0.76,0.81,0,0.53,1.21,0.59,c,0.63)
				pair(1.13,0.36,0,0.39,0.58,0.51,FUR,0.63)
				for s in SIDES:
					for j in range(3):
						hoop(s*(0.11+j*0.13),0.94-j*0.19,-0.49,0.12,0.07,chain_color,8)
		1017:
			mask_patch(GOLD)
			pair(0.49,y+0.27,0,0.19,0.59,0.31,BLACK,-0.29)
			b(0,1.09,0.43,1.26,1.34,0.64,foliage,0,0.47)
			pair(0.51,1.09,0,0.46,0.68,0.53,c,0.43)
			pair(0.19,0.36,0,0.22,0.71,0.29,BLACK)
			b(-0.86,1.27,-0.61,0.82,0.91,0.31,TEAL,-0.19)
			for j in range(-2,3):
				b(-0.86+j*0.21,1.47-abs(j)*0.18,-0.81,0.19,0.48,0.13,LEAF,-j*0.71)
			b(-0.86,1.19,-0.91,0.37,0.23,0.11,FUR)
		1018:
			legs(0.54,0.79,0.69,c)
			b(0,0.94,0.16,1.31,0.57,1.57,STEEL)
			b(0,1.36,0.09,0.76,1.29,1.14,c,0,-0.31)
			b(0,1.49,-0.53,0.41,1.67,0.31,dark,0,-0.21)
			head(2.14,-1,0.56,0.47,0.56)
			mask_patch(BLACK)
			pair(0.19,2.51,-0.67,0.11,0.51,0.16,STEEL,-0.19)
			pair(0.71,1.43,-0.26,0.32,1.91,0.41,c,-0.26,0.39)
			pair(0.13,1.12,-0.71,0.06,0.74,0.09,ORANGE,0,-0.21)
			for j in range(3):
				b(0,1.57+j*0.19,-0.73-j*0.04,0.47,0.07,0.08,STEEL,0.53 if j%2 else -0.53)
		1020:
			mask_patch(RED)
			b(0,y-0.16,z-0.13,0.47,0.31,0.33,FUR)
			b(0,1.18,0.31,1.39,0.44,1.06,GOLD)
			for j in range(5):
				pair(0.38+j*0.14,2.47-j*0.31,-0.61,0.26,1.07,0.22,GOLD if j%2 else FUR,-0.41-j*0.23)
				b(0,1.33+j*0.31,-0.59+j*0.12,0.21,0.46,0.24,LEAF if j%2 else RED)
			pair(0.51,1.39,0.57,0.22,0.96,0.39,STEEL,-0.36,0.53)
			for j in range(4):
				bead(0,0.79+j*0.13,0.99+j*0.31,0.51-0.07*j,IVORY)
			detail("claws")
		1021:
			legs(0.41,0.98,0.71,c)
			b(0,1.07,0.19,1.09,0.78,1.31,c)
			stalk(0,1.21,-0.21,0,1.93,-0.51,0.41,c)
			for j in range(5):
				pair(0.21,1.41+j*0.31,-0.27-j*0.08,0.09,0.14,0.46,BLACK,0,0.61)
			head(3.44,-1.14,0.76,0.61,0.71)
			mask_patch(STEEL)
			for j in range(12):
				var a = j*TAU/12
				bead(0.87*sin(a),3.03+0.075*sin(3*a),-0.67+0.81*cos(a),0.53,VIOLET)
			crown(3.81,-0.67,3,IVORY)
			stalk(0,1.11,0.71,0,0.69,0.63,0.14,TEAL)
			stalk(0,1.8,1.34,0,-0.31,0.71,0.14,TEAL)
			bead(0,1.49,2.05,0.23,TEAL)
		1022:
			b(0,1.06,0.14,1.44,0.87,1.34,dark)
			pair(0.61,1.11,-0.31,0.51,0.94,0.73,BLACK)
			for d in [-0.31,0.64]:
				pair(0.54,0.49,d,0.44,0.91,0.47,c)
				pair(0.54,0.19,d,0.59,0.37,0.64,ORANGE)
			limbs(0.37,y+0.27,-0.69,0.47,0.51,-0.41,0.19,BLACK)
			limbs(0.84,y+0.78,-1.1,-0.41,-0.49,-0.39,0.17,ORANGE)
		1024:
			b(0,0.93,0.21,1.19,0.43,1.37,TEAL)
			b(0,1.17,0.21,0.78,0.19,0.89,Color("#b9f3dd"))
			for d in [-0.29,0.64]:
				pair(0.42,0.34,d,0.39,0.14,0.41,TEAL)
			b(0,y+0.39,-0.73,0.41,0.24,0.39,TEAL)
			stalk(0,y+0.46,-0.73,-0.41,0.23,0.31,0.16,TEAL)
			bead(-0.43,y+0.71,-0.41,0.19,VIOLET)
			stalk(0,0.71,0.76,0,0.29,0.63,0.11,TEAL)
			bead(0,1.01,1.39,0.21,TEAL)
		1025:
			head(0.87,-0.36,0.73,0.67,0.74)
			mask_patch(Color("#982556"))
			pair(0.81,1.24,0,0.79,1.16,0.49,BLACK,-0.51)
			pair(0.81,1.24,-0.26,0.57,0.79,0.11,PINK,-0.51)
			pair(1.11,1.79,0,0.29,0.51,0.41,dark,-0.46)
			pair(0.87,0.71,0.11,0.48,0.54,0.31,VIOLET,-0.59)
			hoop(0,1.23,-0.11,0.19,0.09,c,8)
			stalk(0,0.74,0.29,0.21,-0.44,0.11,0.16,VIOLET)
