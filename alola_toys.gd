extends "res://kalos_toys.gd"

const ALOLA = {
	722:["#c88b60","#6dc9ae","round"], # Rowlet
	723:["#75513e","#578685","bird"], # Dartrix
	724:["#43775d","#245666","custom"], # Decidueye
	725:["#38343e","#f3eee8","cub"], # Litten
	726:["#39313b","#e7e2d8","hound"], # Torracat
	727:["#c63b35","#e0443f","titan"], # Incineroar
	728:["#3674b9","#415388","seal"], # Popplio
	729:["#68bfe3","#8899d5","seal"], # Brionne
	730:["#f5f4f4","#f4f1dc","custom"], # Primarina
	731:["#383840","#484047","bird"], # Pikipek
	732:["#37353a","#423752","bird"], # Trumbeak
	733:["#393844","#424259","bird"], # Toucannon
	734:["#a46846","#a76451","longbody"], # Yungoos
	735:["#906344","#8c594a","upright"], # Gumshoos
	736:["#e5dfc7","#d9d8cd","custom"], # Grubbin
	737:["#638e48","#b64547","custom"], # Charjabug
	738:["#304563","#cececb","custom"], # Vikavolt
	739:["#594874","#d05240","custom"], # Crabrawler
	740:["#f4f5f6","#eee8e5","custom"], # Crabominable
	741:["#cc3548","#403b43","bird"], # Oricorio
	742:["#edc55d","#f2a6bd","custom"], # Cutiefly
	743:["#f4cb59","#f299b2","pixie"], # Ribombee
	744:["#aa7960","#579fd4","cub"], # Rockruff
	745:["#b78056","#5379bd","hound"], # Lycanroc
	746:["#a3c5e6","#8abdc6","custom"], # Wishiwashi
	747:["#7ccade","#ed8b95","custom"], # Mareanie
	748:["#4b97b7","#d84c71","custom"], # Toxapex
	749:["#a26b43","#d69a3f","cub"], # Mudbray
	750:["#864c35","#c17e43","heavy"], # Mudsdale
	751:["#557066","#67568a","custom"], # Dewpider
	752:["#415461","#665381","custom"], # Araquanid
	753:["#ee9da9","#b3c95d","child"], # Fomantis
	754:["#e58091","#9ac752","dancer"], # Lurantis
	755:["#e7dfdc","#eddccc","custom"], # Morelull
	756:["#f7efe2","#e8d6a1","custom"], # Shiinotic
	757:["#444047","#e8e8e2","squat"], # Salandit
	758:["#423d50","#e3e5e7","runner"], # Salazzle
	759:["#e69ca8","#e8af54","cub"], # Stufful
	760:["#37313c","#38353a","bear"], # Bewear
	761:["#c84875","#b94999","tiny"], # Bounsweet
	762:["#f8eeee","#f5efed","child"], # Steenee
	763:["#b74b79","#9a4b83","dancer"], # Tsareena
	764:["#62ac71","#63a5ce","custom"], # Comfey
	765:["#e7e3d9","#e9a1b9","bear"], # Oranguru
	766:["#e7e8da","#f5e3ce","fighter"], # Passimian
	767:["#b4b3c6","#bbb8c6","custom"], # Wimpod
	768:["#c6cdd0","#e1dce0","custom"], # Golisopod
	769:["#dcc692","#4a4850","custom"], # Sandygast
	770:["#e2c184","#42414a","custom"], # Palossand
	771:["#423645","#708c44","custom"], # Pyukumuku
	772:["#595662","#7e7153","beast"], # Type-Null
	773:["#e9eaee","#ecdcac","hound"], # Silvally
	774:["#e36171","#403b49","custom"], # Minior
	775:["#8ba5b9","#98a5bb","child"], # Komala
	776:["#a23b2b","#47798c","custom"], # Turtonator
	777:["#d6d6db","#d4bfc0","round"], # Togedemaru
	778:["#e6d699","#b1adab","custom"], # Mimikyu
	779:["#df6095","#e05451","fish"], # Bruxish
	780:["#d5e9df","#f6efce","custom"], # Drampa
	781:["#3f6970","#84383e","custom"], # Dhelmise
	782:["#96949f","#bbb6a0","cub"], # Jangmo-o
	783:["#9b99a0","#b3be6b","runner"], # Hakamo-o
	784:["#858792","#b4bb5a","dragon"], # Kommo-o
	785:["#f2b332","#47434b","custom"], # Tapu-Koko
	786:["#ec8da2","#46404c","custom"], # Tapu-Lele
	787:["#ca4841","#47414a","custom"], # Tapu-Bulu
	788:["#8263a9","#373042","custom"], # Tapu-Fini
	789:["#6441a4","#634399","custom"], # Cosmog
	790:["#373961","#563677","custom"], # Cosmoem
	791:["#f5efe1","#d13f3a","beast"], # Solgaleo
	792:["#53498c","#a3374c","custom"], # Lunala
	793:["#f3f7fe","#fff7de","custom"], # Nihilego
	794:["#bd3d32","#d94b3d","custom"], # Buzzwole
	795:["#f3efe3","#f5efe1","custom"], # Pheromosa
	796:["#312f3b","#437dc0","custom"], # Xurkitree
	797:["#77a695","#d9e4de","custom"], # Celesteela
	798:["#f5eee1","#f3f1ed","custom"], # Kartana
	799:["#333941","#e9ede5","custom"], # Guzzlord
	800:["#2e2c3b","#343952","custom"], # Necrozma
	801:["#d3cfc7","#bbb7b1","custom"], # Magearna
	802:["#454857","#494953","child"], # Marshadow
	803:["#8751a8","#f4e8d0","pixie"], # Poipole
	804:["#795394","#f2c247","custom"], # Naganadel
	805:["#666b74","#c3a353","custom"], # Stakataka
	806:["#f4eaf3","#424868","custom"], # Blacephalon
	807:["#f2cf4a","#f6f5ed","fighter"], # Zeraora
	808:["#aeb6be","#b5bec4","custom"], # Meltan
	809:["#969ea6","#9da5ad","custom"], # Melmetal
}

func build_alola(game,parent,id,shiny):
	g = game
	n = parent
	species_id = id
	rare = shiny
	var entry = ALOLA[id]
	c = Color(entry[1 if shiny else 0])
	dark = c.darkened(0.34)
	pale = c.lerp(IVORY,0.49)
	accent = PINK if rare else RED
	foliage = Color("#92c846") if rare else LEAF
	if entry[2]!="custom":
		body(entry[2])
	sculpt_alola(id)
	if id in [781,805,808,809]:
		g.dot_eye(n,Vector3(0,y,z-0.022),0.18 if id!=805 else 0.22)
	elif id not in [793,796,798,806]:
		eyes(y+0.04,z,width*0.49,0,clampf(width*0.26,0.082,0.14))

func mask_patch(tint):
	belly(y,z+0.006,width*1.76,0.51,tint)

func feather_fan(h,d,tint,count):
	for j in range(count):
		pair(0.57+j*0.19,h+j*0.09,d+j*0.09,0.26,0.86-j*0.07,0.29,tint,-0.32-j*0.13)

func hoop(x,h,d,r,w,tint,sides=12):
	for j in range(sides):
		var a = TAU*j/sides
		b(x+r*sin(a),h+r*cos(a),d,2.05*(r+w*0.5)*tan(PI/sides),w,w,tint,-a)

func sculpt_alola(id):
	match id:
		722,723,724:
			var leaves = Color("#24958e") if rare else LEAF
			if id==724:
				head(1.68,-0.57,0.93,0.83,0.87)
				b(0,0.93,0,0.73,1.08,0.61,IVORY)
				legs_owl()
				feather_fan(1.06,0.19,FUR,4)
				pair(0.49,1.21,-0.16,0.53,0.72,0.26,c,0.21)
				plume(0.13,2.16,0,ORANGE)
				limbs(0.04,1.29,-0.45,0.46,-0.36,0,0.075,ORANGE)
			elif id==723:
				cap(leaves)
				b(0.19,y+0.27,z-0.04,0.47,0.23,0.16,leaves,0.36)
				pair(0.42,0.74,0.19,0.23,0.53,0.77,IVORY)
			else:
				pair(0.51,0.59,0,0.19,0.54,0.56,c,0.21)
				belly(0.37,z+0.008,0.62,0.26,IVORY)
			mask_patch(IVORY)
			bead(0,y-0.06,z-0.06,0.16,ORANGE)
			pair(0.13,y-0.29,z-0.02,0.24,0.18,0.11,leaves,0.43)
		725,726,727:
			var ink = IVORY if rare else BLACK
			if id==727:
				cap(ink)
				b(0,0.49,0,1.26,0.28,0.84,BLACK)
				limbs(0.49,1.09,0,0.62,-0.49,-0.31,0.37,c)
				pair(1.11,0.61,-0.31,0.47,0.49,0.51,ink)
				for j in [-1,0,1]:
					b(j*0.31,0.54,-0.46,0.21,0.32,0.11,ORANGE,0.78)
				belly(0.94,-0.31,0.63,0.46,STEEL)
			else:
				pair(0.29,0.23,-0.29,0.32,0.11,0.36,RED)
				pair(0.29,0.23,0.64,0.32,0.11,0.36,RED)
				if id==726:
					collar(0.87,-0.37,0.51,RED)
					bead(0,0.76,-0.91,0.31,ORANGE)
			pointed_ears(ink,RED,0.51)
			belly(y+0.18,z-0.01,0.13,0.49,RED)
			pair(0.19,y+0.19,z-0.03,0.36,0.08,0.07,RED,0.33)
			pair(width,y-0.16,z+0.06,0.31,0.11,0.19,ink,0.36)
			stalk(0,0.63,0.52,0.43,0.59,0.62,0.13,ink)
			bead(0.43,1.22,1.14,0.22,RED)
		728,729,730:
			if id==730:
				head(1.63,-0.83,0.84,0.69,0.74)
				b(0,1.03,-0.11,0.62,0.92,0.61,c,0,-0.31)
				limbs(0.17,1.26,-0.21,0.69,-0.56,-0.21,0.16,c)
				for j in range(5):
					bead(0,0.47+0.035*j*j,0.19+0.31*j,0.81-0.09*j,BLUE)
					bead(0.47,1.77-j*0.17,-0.19+j*0.27,0.52,GOLD if rare else TEAL)
				pair(0.23,1.19,1.57,0.31,0.67,0.18,TEAL,-0.74)
				stalk(0,1.91,-0.63,0,0.49,-0.31,0.12,IVORY)
				collar(1.29,-0.27,0.52,SNOW)
			else:
				pair(0.51,y+0.19,z+0.43,0.31,0.19,0.38,c,-0.45)
				collar(0.47,-0.21,0.61,PINK if rare else TEAL)
				if id==729:
					pair(0.49,y+0.47,z+0.49,0.38,0.41,0.39,SNOW)
					skirt_at(0.42,0.63,SNOW)
			b(0,y-0.15,z-0.08,0.51,0.22,0.27,IVORY)
			bead(0,y-0.04,z-0.23,0.16,PINK)
		731,732,733:
			belly(0.69,-0.38,0.55,0.54,IVORY)
			var length = [0.41,0.76,1.31][id-731]
			var h = 0.41 if id==733 else 0.21
			for j in range(4):
				var col = [GOLD,ORANGE,RED,BLACK][j] if id!=731 else STEEL
				if rare and id==733:
					col = [TEAL,VIOLET,PINK,BLACK][j]
				b(0,y-0.09-j*j*0.012,z-length*(j+0.5)/4,0.33-j*0.032,h,length*0.28,col)
			if id!=733:
				plume(0,y+0.37,z+0.29,RED if id==731 else BLACK)
			pair(0.18,0.67,0.71,0.34,0.17,0.95,c,0,-0.43)
		734,735:
			var stripe = PINK if rare else GOLD
			b(0,y+0.34,z+0.29,0.69,0.19,0.89,stripe)
			b(0,y-0.18,z-0.13,0.62,0.23,0.34,pale)
			for i in range(4):
				bead(0.13*(i-1.5),y-0.24,z-0.31,0.085,IVORY)
			if id==734:
				b(0,0.74,0.51,0.38,0.11,1.59,stripe)
				stalk(0,0.44,1.03,0,0.49,0.97,0.21,c)
			else:
				belly(0.61,-0.31,0.51,0.73,stripe)
				b(0,y+0.24,z-0.07,0.91,0.19,0.34,stripe,0.17)
		736:
			head(0.44,-0.74,0.81,0.52,0.56)
			for j in range(3):
				b(0,0.41,0.01+0.33*j,0.91,0.73,0.38,c if j%2==0 else pale)
			cap(ORANGE if not rare else RED)
			pair(0.21,0.32,-0.99,0.22,0.18,0.61,ORANGE)
		737:
			head(0.43,-0.91,1.14,0.76,1.82)
			belly(y,z+0.005,0.83,0.44,TEAL)
			pair(0.23,0.19,z-0.07,0.34,0.17,0.21,GOLD)
			for j in range(3):
				b(0,0.46,-0.49+0.54*j,1.16,0.78,0.05,dark)
		738:
			head(1.22,-0.92,0.84,0.57,0.78)
			b(0,1.19,0.19,0.62,0.51,1.19,c)
			pair(0.36,1.61,-0.41,0.18,0.63,0.32,c,-0.37)
			pair(0.32,1.09,-1.45,0.16,0.18,1.26,BLACK)
			pair(0.23,1.089,-1.74,0.11,0.15,0.65,GOLD)
			pair(0.81,1.42,0.36,1.24,0.09,0.64,TEAL,0.18)
		739,740:
			var large = id==740
			head(0.93,-0.61,1.21 if large else 0.81,0.76,0.91)
			var fist = (RED if rare else BLUE) if not large else c
			for j in range(3):
				limbs(0.21,0.67,-0.22+0.31*j,0.49,-0.57,0.11,0.17,dark)
			limbs(0.32,0.92,0,0.89,0.11,-0.36,0.21,c)
			pair(1.22,1.09,-0.41,0.92 if large else 0.64,0.79,0.71,fist,0.29)
			if large:
				pair(1.22,1,-0.78,0.46,0.35,0.09,BLUE if not rare else RED)
				crown(1.42,0,5,GOLD)
				collar(0.69,0,0.69,SNOW)
			else:
				pair(1.01,0.87,-0.59,0.31,0.31,0.29,fist)
				b(-0.12,1.49,-0.29,0.29,0.67,0.21,VIOLET,-0.48)
		741:
			plume(0,y+0.41,z+0.31,c)
			detail("beak")
			feather_fan(0.83,0,c,3)
			skirt_at(0.51,0.53,RED if rare else BLACK)
			pair(0.92,1.01,-0.15,0.37,0.11,0.17,BLACK if not rare else RED)
		742,743:
			if id==742:
				head(1.03,-0.33,0.67,0.58,0.66)
				limbs(0.13,0.89,0,0.09,-0.51,0,0.06,BLACK)
				b(0,0.97,z-0.11,0.09,0.09,0.29,FUR)
			else:
				collar(0.83,0,0.49,FUR)
				limbs(0.19,0.59,0,0.21,-0.46,0,0.08,BLACK)
				detail("antenna")
			pair(0.56,y+0.19,0.29,0.39,0.79,0.14,SNOW,-0.71)
			pair(0.47,y-0.14,0.31,0.34,0.44,0.11,IVORY,0.83)
		744,745:
			pointed_ears(c,FUR,0.54)
			b(0,y-0.13,z-0.09,0.37,0.21,0.31,IVORY)
			bead(0,y-0.07,z-0.26,0.11,BLACK)
			collar(y-0.26,z+0.57,0.57,IVORY)
			for i in range(5):
				var a = TAU*i/5
				bead(0.59*sin(a),y-0.26,z+0.57+0.59*cos(a),0.18,FUR)
			b(0,0.94,0.94,0.41,0.91,0.44,IVORY,0,0.63)
			if id==745:
				spikes(1.39,0.19,4,IVORY)
				pair(0.28,0.34,-0.23,0.34,0.51,0.39,SNOW)
		746:
			head(0.96,-0.67,0.71,0.59,1.26)
			b(0,1.21,-0.09,0.73,0.17,1.06,BLUE)
			pair(0.52,0.89,0,0.47,0.13,0.37,IVORY,0.39)
			for j in SIDES:
				b(0,0.94+0.18*j,0.73,0.16,0.59,0.38,BLUE,0,0.52*j)
			pair(0.19,0.89,z-0.01,0.07,0.12,0.05,TEAL)
		747,748:
			var wide = id==748
			head(0.71,-0.52,0.71,0.72,0.71)
			b(0,1.16,0,1.13,0.41,1.11,c)
			for i in range(1,10):
				var a = i*TAU/10
				var x = sin(a)
				var d = -cos(a)
				var r = 1.21 if wide else 0.81
				stalk(0.44*x,1.21,0.44*d,(r-0.44)*x,-1,(r-0.44)*d,0.31,c)
				bead(r*x,0.26,r*d,0.29,STEEL if wide else VIOLET)
				stalk(0.67*x,0.83,0.67*d,0.28*x,0.26,0.28*d,0.12,PINK if not rare else TEAL)
			crown(1.48,0,3,dark)
		749,750:
			pointed_ears(c,BLACK,0.43)
			b(0,y-0.19,z-0.12,0.56,0.31,0.39,IVORY if id==749 else dark)
			for d in [-0.27,0.64]:
				pair(0.42 if id==750 else 0.28,0.23,d,0.51,0.47,0.49,FUR if id==749 else ORANGE)
			b(0,y+0.31,z+0.53,0.29,0.37,0.79,BLACK)
			b(0,0.67,0.89,0.29,0.81,0.29,BLACK,0,-0.26)
			if id==750:
				for j in range(4):
					pair(0.51,y-0.14*j,z+0.37+0.21*j,0.26,0.36,0.29,BLACK)
		751,752:
			var r = 0.82 if id==751 else 1.56
			head(0.76+r*0.34,-0.69,0.81,0.74,0.78)
			hoop(0,y,-0.29,0.61,0.17,TEAL if not rare else VIOLET)
			hoop(0,y,-0.42,0.57,0.06,SNOW)
			b(0,y-0.14,0.37,0.54,0.61,0.88,c)
			for j in range(3):
				var d = j*0.49-0.29
				limbs(0.17,y,0.31,0.53*r,0.37,d,0.11,c)
				limbs(0.17+0.53*r,y+0.37,0.31+d,0.32*r,-y-0.29,d*0.83,0.11,c)
				pair(0.17+0.53*r,y+0.37,0.31+d,0.24,0.29,0.24,TEAL)
		753,754:
			cap(foliage if id==753 else IVORY)
			pair(0.21,y+0.57,z+0.42,0.27,0.48,0.24,foliage,-0.47)
			pair(0.54,y-0.36,0,0.28,0.79,0.27,c,0.71)
			if id==754:
				pair(0.86,1.19,0,0.16,1.09,0.31,SNOW,-0.4)
				for j in range(3):
					pair(0.18,0.14+j*0.21,0,0.22,0.11,0.26,SNOW)
				pair(0.41,0.72,0.34,0.39,0.93,0.17,c,0.41)
		755,756:
			head(0.88,-0.32,0.51,0.56,0.57)
			b(0,0.47,0,0.21,0.49,0.19,IVORY)
			pair(0.11,0.23,0,0.17,0.34,0.27,PINK,0.42)
			if id==755:
				for j in [-1,0,1]:
					var h = 1.67-0.26*abs(j)
					stalk(0,1.11,0,0.38*j,h-1.11,0,0.09,c)
					b(0.38*j,h,0,0.39,0.34,0.37,VIOLET if j!=0 else PINK)
			else:
				var hat = GOLD if rare else PINK
				b(0,1.26,0,1.71,0.21,1.62,IVORY)
				b(0,1.49,0,1.48,0.37,1.41,hat)
				b(0,1.71,0,0.91,0.17,0.91,hat)
				pair(0.39,1.51,-0.72,0.14,0.13,0.04,SNOW)
				limbs(0.08,0.69,0,0.53,-0.37,0,0.09,IVORY)
		757,758:
			b(0,y-0.16,z-0.13,0.59,0.21,0.37,c)
			chain(6,0.36,c)
			for j in range(4):
				b(0,0.76,0.41+0.31*j,0.13,0.15,0.31,RED,0.63*j)
			if id==758:
				belly(1.01,-0.31,0.38,0.44,PINK)
				limbs(0.21,0.79,0.24,0.56,-0.29,1.34,0.12,VIOLET)
				pair(0.43,y+0.19,z+0.74,0.16,0.19,0.83,c)
		759,760:
			var trim = c if id==759 else (GOLD if rare else PINK)
			cap(trim)
			pair(width,y+0.41,z+0.39,0.39,0.47,0.34,SNOW,-0.33)
			pair(width,y+0.41,z+0.19,0.21,0.28,0.11,BLACK,-0.33)
			mask_patch(trim)
			b(0,y-0.12,z-0.09,0.39,0.23,0.21,IVORY)
			bead(0,y-0.07,z-0.21,0.11,BLACK)
			if id==759:
				for d in [-0.27,0.64]:
					pair(0.28,0.22,d,0.31,0.43,0.34,FUR)
			else:
				limbs(0.49,1.03,0,0.52,0.53,0,0.39,c)
				pair(1.01,1.56,-0.19,0.21,0.23,0.08,PINK)
		761,762,763:
			var leaves = VIOLET if rare else LEAF
			for j in range(4):
				var a = TAU*j/4
				b(0.37*sin(a),y+0.42,z+0.39+0.37*cos(a),0.43,0.21,0.83,leaves,0,0.29).rotation.y = a
			bead(0,y+0.59,z+0.39,0.31,c)
			if id==761:
				b(0,0.23,0,0.68,0.21,0.63,IVORY)
			else:
				var h = 1.41 if id==763 else 0.77
				pair(0.61,y+0.41-h/2,0.39,0.39,h,0.44,leaves,0.21)
				skirt_at(y-0.56,0.38,IVORY)
				if id==763:
					crown(y+0.67,z+0.41,3,GOLD)
					pair(0.21,0.51,0,0.31,0.84,0.37,c)
		764:
			head(1.64,-0.31,0.59,0.52,0.61)
			hoop(0,1.03,0.09,0.79,0.09,c)
			for i in range(1,10):
				var a = TAU*i/10
				petals_at(0.79*sin(a),1.03+0.79*cos(a),0,[RED,GOLD,IVORY,PINK][i%4])
			b(0.34,1.91,0,0.45,0.16,0.24,c,0.31)
		765,766:
			mask_patch(Color("#67566e"))
			pair(width,y+0.05,0,0.29,0.34,0.36,c)
			if id==765:
				b(0,1.13,0,1.32,0.26,1.21,VIOLET)
				collar(1.13,0,0.63,VIOLET)
				stalk(0.63,0.53,-0.33,0.46,0.93,0,0.09,FUR)
				for j in [-1,0,1]:
					b(1.09+j*0.23,1.51,-0.34,0.24,0.57,0.13,LEAF,-0.63*j)
			else:
				cap(foliage)
				pair(0.19,0.37,0,0.24,0.62,0.25,BLACK)
				bead(0.57,0.81,-0.41,0.49,foliage)
				stalk(0,0.76,0.34,0.67,0.62,0.81,0.11,BLACK)
		767,768:
			var big = id==768
			head(1.43 if big else 0.36,-0.79,0.78,0.41,0.61)
			for j in range(5):
				b(0,y+0.17-j*0.03,z+0.29+0.31*j,1.21-j*0.08,0.29,0.43,c if j%2==0 else dark,0,0.31)
			limbs(0.19,y+0.14,z,0.39,0.39,-0.41,0.07,VIOLET)
			if big:
				b(0,0.91,0,0.91,1.09,0.66,VIOLET)
				pair(0.31,0.29,0,0.36,0.53,0.51,c)
				for j in range(3):
					limbs(0.39,0.71+0.34*j,0,0.58+0.17*j,-0.29,-0.54,0.19+j*0.07,c)
					pair(0.99+j*0.17,0.36+0.34*j,-0.61,0.19,0.39,0.21,BLACK)
			else:
				for j in range(3):
					pair(0.51,0.14,0.31*j,0.29,0.13,0.21,VIOLET)
		769,770:
			head(0.74,-0.59,1.29,1.05,1.19)
			b(0,0.19,0,2.19,0.37,1.53,c)
			b(0,y-0.19,z,0.41,0.44,0.09,BLACK)
			b(0,1.46,0,0.12,0.44,0.11,RED,0.21)
			hoop(-0.06,1.73,0,0.16,0.07,RED)
			if id==770:
				pair(0.99,0.63,0,0.57,1.09,0.69,c)
				for j in range(3):
					pair(0.81+j*0.18,1.23,0,0.11,0.19,0.69,c)
				pair(0.97,0.76,-0.36,0.13,0.31,0.06,dark)
		771:
			head(0.42,-0.74,0.96,0.61,1.51)
			for j in range(3):
				pair(0.25,0.81,-0.38+j*0.42,0.19,0.43,0.23,PINK,-0.29)
			bead(0,0.41,z-0.09,0.23,PINK)
			bead(0,0.42,0.89,0.43,IVORY)
		772,773:
			var armor = STEEL if id==772 else IVORY
			collar(y-0.31,z+0.52,0.63,BLACK)
			pair(0.41,y+0.39,z+0.49,0.23,0.86,0.36,armor,-0.48)
			b(0,y-0.14,z-0.19,0.44,0.24,0.49,armor)
			if id==772:
				cap(STEEL)
				pair(0.51,y,z+0.11,0.17,0.77,0.61,STEEL)
				b(0,y,z,0.12,0.78,0.15,STEEL)
			else:
				plume(0,y+0.51,z+0.41,BLACK)
				feet(0.34,TEAL)
			b(0,1.04,1.12,0.24,0.99,0.59,TEAL,0,0.46)
		774:
			head(1.09,-0.45,0.94,0.89,0.89)
			fan(5,1.09,0,0.67,c,0.53)
			pair(0.36,1.31,-0.46,0.13,0.14,0.04,SNOW,0.78)
		775:
			pair(0.46,y+0.28,0,0.47,0.47,0.31,c)
			pair(0.46,y+0.28,-0.17,0.28,0.28,0.07,IVORY)
			b(0,y-0.07,z,0.16,0.21,0.13,BLACK)
			b(0,0.41,-0.49,1.09,0.51,0.49,PINK if rare else FUR)
			pair(0.37,0.54,-0.59,0.19,0.39,0.31,c,0.34)
		776:
			head(1.31,-0.91,0.79,0.59,0.74)
			b(0,0.74,0,1.11,0.91,0.88,GOLD)
			feet(0.39,c)
			b(0,1.13,0.51,1.47,1.47,0.49,dark)
			fan(9,1.13,0.51,0.97,c,0.63)
			for j in range(6):
				bead(0.61*sin(j*PI/3),1.13+0.61*cos(j*PI/3),0.89,0.29,GOLD)
			b(0,y-0.14,z-0.21,0.29,0.21,0.53,c)
			cap(GOLD)
		777:
			pointed_ears(c,IVORY,0.29)
			pair(0.38,y-0.11,z,0.17,0.19,0.09,GOLD)
			belly(y-0.26,z,0.61,0.29,SNOW)
			stalk(0,0.54,0.39,0.57,0.88,0.37,0.13,STEEL)
			for j in range(3):
				pair(0.52,y-0.08,0.31*j-0.21,0.21,0.21,0.21,[GOLD,STEEL,IVORY][j],0.78)
		778:
			head(1.26,-0.47,0.89,0.74,0.71)
			b(0,0.53,0,0.93,0.84,0.79,c)
			skirt_at(0.36,0.51,c)
			limbs(0.23,1.54,-0.07,0.26,0.51,0,0.16,c)
			pair(0.51,2.13,-0.07,0.16,0.23,0.16,BLACK,-0.49)
			pair(0.32,y-0.09,z,0.16,0.13,0.07,ORANGE)
			pair(0.07,y-0.16,z-0.03,0.17,0.04,0.04,FUR,0.38)
			stalk(0.37,0.49,0.29,0.52,0.46,0.07,0.14,FUR)
			b(0.79,1.11,0.39,0.31,0.48,0.12,FUR,0.53)
		779:
			pair(0.11,y-0.09,z-0.07,0.19,0.17,0.18,PINK,0.48)
			pair(0.47,y,0.11,0.08,0.66,0.71,TEAL,0,0.74)
			plume(0,y+0.49,0,VIOLET)
			b(0,y+0.44,0.31,0.19,0.28,0.64,GOLD)
		780:
			head(1.59,-1.06,0.83,0.71,0.73)
			stalk(0,0.51,0,0,1.01,-0.61,0.47,c)
			chain(7,0.76,c)
			cap(SNOW)
			collar(1.21,-0.54,0.51,SNOW)
			limbs(0.31,y-0.07,z,0.64,0.41,-0.09,0.07,GOLD)
			pair(0.53,0.61,0.33,0.49,0.47,0.83,SNOW)
			bead(0,0.81,2.22,0.67,SNOW)
		781:
			y = 1.61
			z = -0.33
			hoop(0,y,0,0.61,0.17,FUR)
			for j in range(4):
				b(0,y,0,0.09,1.61,0.09,FUR,PI*j/4)
			bead(0,y,-0.14,0.37,GOLD)
			b(0,0.87,0,0.24,1.51,0.19,c)
			limbs(0,0.21,0,0.91,0.26,0,0.19,c)
			pair(0.89,0.62,0,0.23,0.61,0.24,c,0.32)
			stalk(0.67,1.86,0,-0.93,-1.47,0.11,0.17,LEAF)
		782,783,784:
			var scale_color = PINK if rare else GOLD
			b(0,y+0.34,z+0.04,0.49,0.48,0.12,scale_color,0.79)
			pair(0.33,y+0.33,z+0.07,0.27,0.29,0.13,scale_color)
			if id!=782:
				collar(y-0.31,0,0.54,IVORY)
				for j in range(3):
					pair(0.49+j*0.09,1.16-j*0.21,0,0.36,0.34,0.47,scale_color if j%2==0 else STEEL,0.73)
			if id==784:
				fan(9,y,0.29,0.81,scale_color)
				for j in range(4):
					bead(0,0.89,0.61+j*0.31,0.34,scale_color if j%2 else RED)
		785,786,787,788:
			head(1.41,-0.41,0.68,0.59,0.61)
			mask_patch(Color("#393543"))
			b(0,0.91,0,0.51,0.61,0.51,BLACK)
			limbs(0.11,1.07,0,0.56,-0.37,-0.16,0.11,BLACK)
			var trim = [ORANGE,PINK,RED,VIOLET][id-785]
			if id==785:
				pair(0.91,1.17,0,0.67,1.57,0.71,c,-0.28)
				pair(0.91,1.17,-0.37,0.43,0.47,0.11,BLACK,0.78)
				pair(0.91,1.17,-0.44,0.19,0.19,0.06,IVORY,0.78)
				crown(1.87,0,3,trim)
				pair(0.14,0.41,0,0.16,0.59,0.14,trim,0.31)
			elif id==787:
				b(0,1.93,0,1.51,0.59,0.91,c)
				limbs(0.57,1.97,0,0.39,0.51,0,0.17,BLACK)
				pair(0.77,0.83,0,0.41,0.54,0.46,trim)
				hoop(0,0.46,0,0.34,0.17,GOLD)
			else:
				for j in SIDES:
					b(0,1.29+j*0.84,0.13,1.13,0.53,0.97,c)
					b(0,1.29+j*0.87,-0.39,0.34,0.34,0.07,SNOW,0.78)
				if id==786:
					for s in SIDES:
						hoop(s*0.51,1.41,0,0.27,0.16,trim)
				else:
					stalk(0,2.22,0,0.87,0.33,0,0.17,BLACK)
					pair(0.41,0.93,0.28,0.26,0.94,0.49,TEAL,0.38)
		789,790:
			head(1.17,-0.39,0.81,0.69,0.81)
			if id==789:
				for j in range(3):
					pair(0.36+0.19*j,1.29+0.19*j,0.14,0.59,0.53,0.56,BLUE if j!=1 else VIOLET,0.56)
				pair(0.69,1.74,-0.16,0.12,0.12,0.07,SNOW,0.71)
				pair(0.21,0.88,-0.16,0.47,0.18,0.44,GOLD,0.45)
			else:
				fan(10,y,0.16,0.84,GOLD,0.44)
				hoop(0,y,-0.09,0.61,0.21,dark)
				hoop(0,y,-0.22,0.79,0.09,GOLD)
		791:
			fan(12,y+0.11,z+0.39,0.86,c,0.61)
			fan(8,y+0.08,z+0.23,0.68,GOLD)
			mask_patch(Color("#47495b"))
			b(0,y-0.14,z-0.11,0.47,0.19,0.29,IVORY)
			pair(0.27,y+0.31,z,0.46,0.13,0.17,ORANGE,0.43)
			for d in [-0.27,0.64]:
				pair(0.41,0.24,d,0.49,0.37,0.54,c)
				pair(0.41,0.36,d,0.52,0.11,0.55,BLACK)
		792:
			head(1.41,-0.44,0.61,0.61,0.63)
			b(0,0.91,0,0.49,0.79,0.43,c)
			for j in range(7):
				var a = 0.21+0.37*j
				pair(1.67*sin(a),1.41-1.29*cos(a),0,0.58,0.23,0.24,GOLD,-a)
				limbs(0.23,1.17,0,1.67*sin(a)-0.23,0.24-1.29*cos(a),0.08,0.29,c)
			for j in range(3):
				limbs(0.18,1.17,-0.19,0.86+j*0.29,0.79-j*0.67,0,0.09,SNOW)
			crown(1.81,0,3,IVORY)
		793:
			head(1.76,-0.67,1.31,0.81,1.34)
			b(0,1.41,0,1.79,0.23,1.71,TEAL if not rare else GOLD)
			for j in range(8):
				var a = j*PI/4
				stalk(0.32*sin(a),1.41,0.32*cos(a),0.39*sin(a),-1.03-0.21*(j%2),0.39*cos(a),0.13,c)
				bead(0.71*sin(a),0.38-0.21*(j%2),0.71*cos(a),0.16,BLACK)
			fan(5,1.83,-0.68,0.18,SNOW)
		794:
			head(1.78,-0.51,0.59,0.49,0.51)
			var muscle = LEAF if rare else c
			b(0,1.06,0,0.49,0.91,0.49,BLACK)
			for j in range(3):
				pair(0.29,1.49-j*0.29,-0.18,0.59-0.13*j,0.34,0.47,c,0.17)
			limbs(0.47,1.49,0,0.73,-0.49,0,0.36,BLACK)
			pair(0.89,1.27,0,0.59,0.61,0.59,muscle)
			pair(1.21,0.84,-0.23,0.54,0.58,0.64,c)
			limbs(0.21,0.81,0,0.43,-0.71,0,0.16,BLACK)
			pair(0.42,0.53,0,0.39,0.47,0.39,muscle)
			stalk(0,y,z,0,-0.31,-0.81,0.09,BLACK)
			insect_wings(IVORY,STEEL)
		795:
			head(2.07,-0.37,0.71,0.47,0.61)
			b(0,1.43,0,0.31,0.96,0.31,c)
			limbs(0.13,1.09,0,0.26,-0.99,0,0.13,BLACK if rare else c)
			limbs(0.11,1.79,0,0.57,-0.86,-0.17,0.09,c)
			limbs(0.13,2.21,0,0.91,0.64,0,0.046,c)
			pair(0.41,1.19,0.34,0.61,1.81,0.17,BLACK if rare else pale,0.21)
			collar(1.11,0,0.29,GOLD)
		796:
			b(0,1.34,0,0.36,1.01,0.36,c)
			fan(11,2.04,0,0.39,SNOW,0.39)
			bead(0,2.04,0,0.51,SNOW)
			for j in range(4):
				pair(0.34+j*0.23,1.68-0.29*j,0,0.23,0.48,0.24,c,-0.67)
				pair(0.41+j*0.23,1.58-0.29*j,0,0.24,0.08,0.26,SNOW,-0.67)
			limbs(0.09,1.01,0,0.41,-0.94,0,0.19,c)
			pair(0.49,0.19,0,0.24,0.11,0.33,SNOW)
		797:
			head(2.27,-0.23,0.51,0.41,0.41)
			b(0,1.77,0,0.27,1.69,0.29,dark)
			for j in range(5):
				b(0,0.36+j*0.23,0,1.67-j*0.26,0.24,1.31-j*0.19,c)
			pair(1.09,1.03,0,0.63,1.91,0.66,c,0.21)
			pair(0.71,1.58,0,0.59,0.21,0.26,STEEL)
			for j in range(3):
				pair(1.23-j*0.12,0.41+j*0.61,0,0.71,0.13,0.71,dark,0.21)
			crown(2.61,0,3,c)
		798:
			bead(0,1.23,0,0.51,c)
			b(0,1.26,-0.26,0.24,0.24,0.07,ORANGE,0.78)
			limbs(0.12,1.06,0,1.36,0.59,0,0.17,c)
			pair(0.54,1.26,-0.07,0.12,0.61,0.19,GOLD,-0.41)
			limbs(0.13,1.03,0,0.61,-0.79,0,0.19,c)
			pair(0.43,0.71,0,0.31,0.36,0.26,ORANGE,0.74)
		799:
			head(1.84,-0.51,0.69,0.41,0.71)
			b(0,0.98,0,1.91,1.54,1.41,c)
			hoop(0,0.98,-0.74,0.69,0.19,ORANGE if rare else GOLD)
			b(0,0.98,-0.75,0.97,0.94,0.05,BLACK)
			for j in range(5):
				for s in SIDES:
					b(0.23*(j-2),0.98+s*0.46,-0.81,0.14,0.23,0.12,IVORY,0.26*s)
			limbs(0.69,1.41,0,0.81,0.71,-0.36,0.34,c)
			pair(1.53,2.13,-0.37,0.56,0.41,0.61,c)
			pair(0.71,0.21,0,0.61,0.36,0.71,c)
		800:
			head(1.87,-0.43,0.73,0.56,0.69)
			b(0,1.24,0,0.66,0.91,0.48,c,0.71)
			pair(0.31,2.29,0,0.24,0.79,0.34,dark,-0.33)
			limbs(0.23,1.61,0,1.07,-0.26,0,0.27,c)
			pair(1.21,0.91,0,0.38,1.23,0.41,dark,-0.29)
			limbs(0.21,1.14,0,0.31,-0.97,0.16,0.18,c)
			for j in range(3):
				b(0.13*(j-1),1.73,-0.44,0.11,0.09,0.06,[TEAL,RED,GOLD][j])
				pair(0.93+0.17*j,0.29,0,0.11,0.37,0.18,c,0.36*(1-j))
		801:
			head(1.83,-0.41,0.71,0.61,0.81)
			pair(0.34,2.19,0,0.19,0.51,0.29,c,-0.58)
			b(0,1.23,0,0.59,0.61,0.44,GOLD)
			hoop(0,1.26,-0.31,0.23,0.07,c)
			bead(0,1.26,-0.23,0.29,RED)
			for j in range(3):
				b(0,0.26+0.31*j,0,1.36-0.29*abs(j-1),0.32,1.13,c if j!=1 else STEEL)
			limbs(0.23,1.49,0,0.51,-0.47,0,0.17,c)
			pair(0.77,0.97,0,0.31,0.37,0.31,GOLD)
		802:
			var smoke_color = VIOLET if rare else TEAL
			pair(0.27,y+0.43,0,0.29,0.47,0.36,dark,-0.39)
			collar(0.71,0,0.42,dark)
			pair(0.24,y+0.17,z,0.17,0.07,0.05,smoke_color,0.24)
			plume(0,y+0.31,0,dark)
		803,804:
			var trim = PINK if not rare else IVORY
			if id==804:
				head(1.74,-0.81,0.74,0.58,0.72)
				b(0,1.24,0,0.51,0.81,0.63,c)
				b(0,0.81,0.39,0.94,0.91,1.41,c,0,-0.27)
				stalk(0,0.67,0.86,0,-0.39,1.24,0.21,BLACK)
				pair(0.94,1.54,0.34,1.51,0.24,0.49,trim,-0.54)
				limbs(0.18,1.31,0,0.47,-0.36,-0.49,0.14,c)
			else:
				stalk(0,0.66,0.21,0.49,-0.32,0.51,0.23,c)
				bead(0.53,0.29,0.74,0.31,trim)
			crown(y+0.44,z+0.34,3,trim)
			bead(0,y+0.23,z,0.16,trim)
		805:
			for d in [-0.48,0.48]:
				limbs(0.57,1.09,d,0.33,-0.97,0,0.31,c)
				pair(0.87,0.14,d,0.48,0.23,0.44,dark)
			for j in range(4):
				for i in range(3):
					b(0.54*(i-1),1.19+j*0.39,0,0.52,0.38,1.39,c if (j+i)%2 else dark)
			y = 1.97
			z = -0.77
			b(0,y,-0.71,0.39,0.33,0.12,TEAL if not rare else RED)
		806:
			bead(0,2.19,0,0.99,c)
			for j in range(12):
				var a = TAU*j/12
				bead(0.51*sin(a),2.19+0.51*cos(a),-0.31,0.13,[PINK,BLUE,GOLD][j%3])
			b(0,1.27,0,0.28,0.91,0.29,VIOLET)
			collar(1.63,0,0.56,IVORY)
			limbs(0.11,1.41,0,0.91,0.34,0,0.11,BLUE)
			pair(1.01,1.76,0,0.26,0.23,0.21,PINK)
			limbs(0.09,0.91,0,0.36,-0.84,0,0.12,PINK)
		807:
			pointed_ears(c,BLACK,0.59)
			collar(1.29,0,0.47,BLACK)
			pair(0.56,0.71,-0.18,0.46,0.77,0.43,c,0.43)
			pair(0.71,0.43,-0.31,0.39,0.34,0.41,BLACK)
			pair(0.21,0.93,-0.31,0.19,0.41,0.07,TEAL,-0.38)
			stalk(0,1.29,0.29,0.91,0.87,0.51,0.31,c)
			b(1.13,2.07,0.81,0.29,0.69,0.29,c,-0.71)
		808,809:
			var big = id==809
			var nut = Color("#c77d51") if rare else GOLD
			y = 1.96 if big else 0.99
			z = -0.19
			hoop(0,y,0,0.52 if big else 0.43,0.26 if big else 0.21,nut,6)
			bead(0,y,0,0.37,STEEL)
			if big:
				b(0,1.09,0,1.23,0.94,0.87,c)
				hoop(0,1.09,-0.49,0.31,0.14,nut,6)
				limbs(0.47,1.21,0,0.87,-0.53,0,0.53,c)
				for s in SIDES:
					hoop(s*1.37,0.63,0,0.41,0.31,STEEL,6)
				pair(0.41,0.33,0,0.51,0.66,0.61,dark)
			else:
				b(0,0.29,0,0.52,0.54,0.51,c)
				b(0,0.13,0,0.83,0.26,0.71,c)
				stalk(0,0.19,0.16,0.61,0.41,0.23,0.09,RED)

func legs_owl():
	pair(0.21,0.29,0,0.13,0.58,0.19,ORANGE)
	feet(0.21,ORANGE)
