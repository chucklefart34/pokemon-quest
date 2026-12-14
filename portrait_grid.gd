extends Control

const SpriteView = preload("res://toy_sprite.gd")
signal item_selected(index)
signal item_activated(index)
var ui
var ids = []
var selected = -1
var mode = ""
var tiles = []
var images = []
var captions = []
var prev
var following
var counter
var empty

func setup(owner_ui,kind,w,h):
	ui = owner_ui
	mode = kind
	var tw = floori((w-12)/3.0)
	var th = floori((h-62)/3.0)
	for i in range(9):
		var tile = ui.action(self,"",(i%3)*(tw+6),floori(i/3.0)*(th+6),tw,th,choose.bind(i))
		tiles.append(tile)
		images.append(ui.put(tile,SpriteView.new(),2,1,tw-4,th-19))
		captions.append(ui.label(tile,"",0,th-20,tw,19,13,ui.CREAM,true))
	var arrow = floori(w*0.27)
	prev = ui.action(self,"‹",0,h-44,arrow,44,turn.bind(-1))
	following = ui.action(self,"›",w-arrow,h-44,arrow,44,turn.bind(1))
	counter = ui.label(self,"",arrow,h-44,w-arrow*2,44,15,ui.MUTED,true)
	empty = ui.label(self,"No matches",0,0,w,h-50,17,ui.MUTED,true)
	visibility_changed.connect(redraw)

func replace_ids(values,keep=false):
	var prior = get_selected_id() if keep else -1
	ids = values
	selected = -1 if ids.is_empty() else maxi(0,ids.find(prior))
	redraw()

func get_item_index(id):
	return ids.find(id)

func get_selected_id():
	return ids[selected] if selected>=0 else -1

func select(index):
	if index<0 or index>=ids.size():
		return
	selected = index
	redraw()

func choose(cell):
	var index = floori(selected/9.0)*9+cell
	if index>=0 and index<ids.size():
		select(index)
		item_selected.emit(index)
		item_activated.emit(index)

func turn(step):
	if ids.size()<=9:
		return
	select(9*posmod(floori(selected/9.0)+step,ceili(ids.size()/9.0)))
	item_selected.emit(selected)

func redraw():
	if not is_visible_in_tree() or tiles.is_empty():
		return
	var page = maxi(0,floori(selected/9.0))
	empty.visible = ids.is_empty()
	prev.disabled = ids.size()<=9
	following.disabled = prev.disabled
	counter.text = "%d / %d" % [page+1,ceili(ids.size()/9.0)] if not ids.is_empty() else "0 / 0"
	var shown = []
	for i in range(9):
		var at = page*9+i
		var tile = tiles[i]
		tile.visible = at<ids.size()
		if not tile.visible:
			continue
		var id = ids[at]
		var rare = false
		var caption = "#%04d" % id
		if mode!="species":
			var p = ui.g.captures[id]
			shown.append(p)
			id = p.id
			rare = p.shiny
			caption = ("★ " if rare else "")+"Lv.%d" % p.get("level",1)
			if p.get("locked",false):
				caption += "  •"
		var border = ui.MINT if at==selected else (ui.GOLD if rare else ui.EDGE)
		tile.add_theme_stylebox_override("normal",ui.card(Color("#1d6a73") if at==selected else ui.NAVY,12,border,5 if at==selected else 4))
		captions[i].text = caption
		captions[i].add_theme_color_override("font_color",ui.tone(ui.GOLD) if rare else ui.CREAM)
		tile.tooltip_text = str(ui.g.dex.get_species(id).get("name","Visitor"))
		images[i].show_toy(ui.g,id,rare)
	if mode == "recruits" and not shown.is_empty():
		ui.g.mark_seen(shown)
