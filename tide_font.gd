extends RefCounted

# Tidepool. Five-column glyphs, read from the bottom bit upward.
const GLYPHS = {
"A":"7e0909097e","B":"7f49494936","C":"3e41414122","D":"7f4141413e","E":"7f49494941","F":"7f09090901",
"G":"3e4149497a","H":"7f0808087f","I":"417f41","J":"2040413f01","K":"7f08142241","L":"7f40404040",
"M":"7f020c027f","N":"7f0408107f","O":"3e4141413e","P":"7f09090906","Q":"3e4151215e","R":"7f09192946",
"S":"2649494932","T":"01017f0101","U":"3f4040403f","V":"1f2040201f","W":"7f2018207f","X":"6314081463",
"Y":"0304780403","Z":"6151494543",
"a":"2054545478","b":"7f444438","c":"38444444","d":"3844447f","e":"3854545418","f":"087e0901",
"g":"18a4a4a47c","h":"7f040478","i":"7d","j":"80847d","k":"7f102844","l":"3f40","m":"7c04780478",
"n":"7c040478","o":"3844444438","p":"fc242418","q":"182424fc","r":"7c080404","s":"48545424",
"t":"043f4440","u":"3c40407c","v":"1c2040201c","w":"3c4038403c","x":"4428102844","y":"1ca0a07c","z":"64544c44",
"0":"3e4141413e","1":"04427f4040","2":"6249515146","3":"2241494936","4":"1814127f10","5":"2745454539",
"6":"3e49494932","7":"0161110907","8":"3649494936","9":"264949493e",
" ":"0000",".":"6060",",":"8060","!":"5f","?":"0201510906","-":"08080808","+":"08083e0808",
"/":"6010080403","%":"2313086462",":":"36","(":"3e41",")":"413e","#":"147f147f14","'":"03",
"•":"1c1c1c","‹":"081422","›":"221408","→":"08082a1c08","★":"0c386f380c","=":"14141414"
}

static func make():
	var font = FontFile.new()
	font.font_name = "Tidepool"
	font.fixed_size = 40
	font.fixed_size_scale_mode = TextServer.FIXED_SIZE_SCALE_ENABLED
	var size_key = Vector2i(40,0)
	var atlas = Image.create(512,512,false,Image.FORMAT_RGBA8)
	atlas.fill(Color(1,1,1,0))
	var index = 0
	for letter in GLYPHS:
		var data = GLYPHS[letter].hex_decode()
		var origin = Vector2i((index%12)*40,floori(index/12.0)*44)
		for x in range(data.size()):
			for y in range(8):
				if data[x] & (1<<y):
					var v = origin+Vector2i(x*4,y*4)
					atlas.fill_rect(Rect2i(v+Vector2i(1,0),Vector2i(3,5)),Color.WHITE)
					atlas.fill_rect(Rect2i(v+Vector2i(0,1),Vector2i(5,3)),Color.WHITE)
		var code = letter.unicode_at(0)
		var dims = Vector2(data.size()*4+1,34)
		font.set_glyph_advance(0,40,code,Vector2(dims.x+3,0))
		font.set_glyph_offset(0,size_key,code,Vector2(0,-28))
		font.set_glyph_size(0,size_key,code,dims)
		font.set_glyph_uv_rect(0,size_key,code,Rect2(Vector2(origin),dims))
		font.set_glyph_texture_idx(0,size_key,code,0)
		index += 1
	font.set_texture_image(0,size_key,0,atlas)
	font.set_cache_ascent(0,40,30)
	font.set_cache_descent(0,40,10)
	var fallback: Array[Font] = [ThemeDB.fallback_font]
	font.fallbacks = fallback
	return font
