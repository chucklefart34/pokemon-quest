extends ColorRect

const Portrait = preload("res://toy_sprite.gd")
const Grid = preload("res://portrait_grid.gd")
var ui
var g
var members = []
var flavors = []
var gems = []
var recruits = []
var foes = 0
var chests = 0
var drops = 0
var shiny_seen = 0
var boss = 0
var start_time = 0.0
var splits = []
var stage = 0
var area = ""
var best_before = 0.0
var personal_best = false
var unlock = ""
var tabs = []
var panel
const REWARDS = 4
const TAB_ORDER = [REWARDS,3,2,1,0]
const GemArt = preload("res://stone_tile.gd")
var choice = REWARDS
var prize_page = 0
var prize_grid
var gem_page = 0
var grid
var recruit_text
var recruit_view

func mount(owner_ui):
	ui = owner_ui
	g = ui.g
	color = Color("#032f39d9")
	mouse_filter = Control.MOUSE_FILTER_STOP
	hide()
	begin()

func begin():
	stage = g.wave
	area = g.biome_names[g.biome]
	best_before = float(g.book.best.get(str(stage),0))
	members = []
	for p in g.team:
		members.append({"level":p.level,"slots":g.stone_slots(p),"wins":p.get("wins",0),"damage":0.0,"taken":0.0,"kills":0,"hits":0,"biggest":0.0,"specials":0,"finishers":0,"dodges":0,"perfect":0,"hp":p.hp})
	flavors = [0,0,0,0,0]
	gems = []
	recruits = []
	foes = 0
	chests = 0
	drops = 0
	shiny_seen = 0
	boss = 0
	start_time = 0.0
	splits = []
	unlock = ""
	personal_best = false
	gem_page = 0
	prize_page = 0

func hit(slot,enemy,amount,tick=false):
	var actual = clampf(amount,0,maxf(0,enemy.hp))
	var row = members[slot]
	row.damage += actual
	if actual>0 and not tick:
		row.hits += 1
		row.biggest = maxf(row.biggest,actual)
	if enemy.hp>0 and amount>=enemy.hp:
		row.kills += 1
	enemy.hp -= amount

func split():
	splits.append(g.book.elapsed-start_time)
	for i in range(3):
		members[i].hp = g.team[i].hp

func clear_children(node):
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()

func present():
	clear_children(self)
	tabs = []
	show()
	ui.plate(self,46,31,1060,656,ui.INK)
	ui.label(self,"World Champion!" if stage==g.book.FINAL_STAGE else "Dungeon complete",78,46,650,49,33,ui.GOLD)
	ui.label(self,g.book.stage_name(stage)+"   /   "+area,79,96,600,26,17,ui.MUTED)
	ui.label(self,"%.2f s" % g.book.elapsed,796,45,271,48,33,ui.CREAM,false).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ui.label(self,"NEW BEST" if personal_best else "Best   %.2f s" % g.book.best[str(stage)],823,92,244,27,16,ui.MINT).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	for i in range(3):
		var p = g.team[i]
		var row = members[i]
		var top = 143+i*141
		ui.plate(self,78,top,398,129,ui.NAVY)
		ui.put(self,Portrait.new(),86,top+10,101,105).show_toy(g,p.id,p.shiny)
		ui.label(self,("★ " if p.shiny else "")+str(g.dex.get_species(p.id).name),195,top+8,269,28,19,ui.GOLD if p.shiny else ui.CREAM)
		ui.label(self,"Lv.%d → %d    %s" % [row.level,p.level,("+%d XP" % g.clear_xp()) if row.level<g.Training.CAP else "MAX"],195,top+40,269,22,15,ui.MINT)
		ui.label(self,"%d damage    %d KOs" % [roundi(row.damage),row.kills],195,top+67,269,22,15)
		ui.label(self,"+%d wins    Slots %d → %d" % [p.get("wins",0)-row.wins,row.slots,g.stone_slots(p)],195,top+94,269,22,15,ui.MUTED)
	for i in range(TAB_ORDER.size()):
		var caption = ["Stats","Combat","Loot","Recruits","Rewards"][i]
		tabs.append(ui.action(self,caption,498+TAB_ORDER.find(i)*116,143,110,45,switch_tab.bind(i)))
	panel = ui.put(self,Control.new(),498,202,574,356)
	ui.label(self,unlock if unlock!="" else "All rewards saved   •   Clear #%d" % g.book.clears[str(stage)],78,563,986,31,14 if unlock.length()>65 else 17,ui.MINT,true)
	ui.action(self,"Camp   "+g.bindings.title(KEY_ESCAPE,"menu"),78,609,292,53,leave.bind(0))
	ui.action(self,"Replay",386,609,306,53,leave.bind(stage),ui.SKY)
	if stage<g.book.RAID:
		ui.action(self,"Next dungeon   ›" if stage<g.book.FINAL_STAGE else "Legendary Raid   ›",708,609,363,53,leave.bind(stage+1),ui.GOLD)
	else:
		ui.action(self,"Kitchen",708,609,363,53,leave.bind(-1),ui.GOLD)
	switch_tab(REWARDS)

func leave(destination):
	hide()
	prize_grid = null
	clear_children(self)
	grid = null
	if destination>0:
		g.book.selected = destination
		g.start_wave()
	elif destination<0:
		g.open_station(2)
	else:
		g.refresh()

func metric(index,title,value,tint):
	var x = (index%2)*290
	var y = floori(index/2.0)*71
	ui.plate(panel,x,y,282,62,ui.NAVY)
	ui.label(panel,title,x+13,y+3,256,22,13,ui.MUTED)
	ui.label(panel,str(value),x+13,y+24,256,33,20,tint)

func inspect_recruit(index):
	switch_tab(3)
	grid.select(index)
	show_recruit(index)

func turn_stones(step):
	prize_page = posmod(prize_page+step,ceili(gems.size()/9.0))
	var selected = prize_grid.selected if prize_grid else -1
	switch_tab(REWARDS)
	if prize_grid:
		prize_grid.select(selected)

func show_rewards():
	ui.label(panel,"Power Stones   +%d" % gems.size(),0,0,272,34,18,ui.SKY,true)
	ui.label(panel,"Recruits   +%d" % recruits.size(),290,0,284,34,18,ui.MINT,true)
	ui.plate(panel,0,40,272,246,ui.NAVY)
	if gems.is_empty():
		ui.label(panel,"No stones this run",0,121,272,58,16,ui.MUTED,true)
	else:
		for j in range(9):
			var index = prize_page*9+j
			if index>=gems.size():
				break
			var tile = ui.plate(panel,4+(j%3)*88,50+int(j/3)*76,86,70,ui.SLATE)
			var art = ui.put(tile,GemArt.new(),0,3,86,61)
			art.mouse_filter = Control.MOUSE_FILTER_IGNORE
			art.display(gems[index],"gem",false,0,ui.ui_font)
	if gems.size()>9:
		ui.action(panel,"‹",0,299,72,44,turn_stones.bind(-1))
		ui.action(panel,"›",200,299,72,44,turn_stones.bind(1))
		ui.label(panel,"%d / %d" % [prize_page+1,ceili(gems.size()/9.0)],72,299,128,44,15,ui.CREAM,true)
	else:
		ui.label(panel,"Food +%d   •   Raid fruit +%d" % [g.run_food,int(stage==g.book.RAID)],0,298,274,44,14,ui.GOLD,true)
	if recruits.is_empty():
		ui.plate(panel,290,40,284,246,ui.NAVY)
		ui.label(panel,"No recruits this run",290,121,284,58,16,ui.MUTED,true)
	else:
		prize_grid = ui.put(panel,Grid.new(),290,40,284,303)
		prize_grid.setup(ui,"recruits",284,303)
		prize_grid.replace_ids(recruits)
		prize_grid.item_activated.connect(inspect_recruit)

func switch_tab(i):
	choice = i
	for j in range(tabs.size()):
		ui.paint(tabs[j],ui.MINT if i==j else ui.SLATE)
	clear_children(panel)
	grid = null
	prize_grid = null
	if i==REWARDS:
		show_rewards()
	elif i==0:
		metric(0,"Enemies defeated",foes,ui.CREAM)
		metric(1,"Boss",g.dex.get_species(boss).get("name","Boss") if boss else "—",ui.CORAL)
		metric(2,"Food","+%d" % g.run_food,ui.MINT)
		metric(3,"Power Stones","+%d" % gems.size(),ui.SKY)
		metric(4,"Legendary Fruit","+1" if stage==g.book.RAID else "0",ui.GOLD)
		metric(5,"Recruits   /   Shiny encounters","%d   /   %d" % [recruits.size(),shiny_seen],ui.CREAM)
		metric(6,"Treasure chests",chests,ui.GOLD)
		metric(7,"Rare stone drops",drops,ui.SKY)
		var times = PackedStringArray()
		for t in splits:
			times.append("%.1fs" % t)
		metric(8,"Room times","  /  ".join(times),ui.CREAM)
		metric(9,"Previous best","%.2fs" % best_before if best_before>0 else "First clear",ui.MINT)
	elif i==1:
		var total = 0.0
		var taken = 0.0
		for j in range(3):
			var row = members[j]
			total += row.damage
			taken += row.taken
			var y = j*97
			ui.plate(panel,0,y,574,90,ui.NAVY)
			ui.put(panel,Portrait.new(),5,y+5,77,77).show_toy(g,g.team[j].id,g.team[j].shiny)
			ui.label(panel,"%d hits   •   Peak %d   •   %d taken   •   %d HP left" % [row.hits,roundi(row.biggest),roundi(row.taken),ceili(row.hp)],94,y+7,471,23,15,ui.MINT)
			ui.label(panel,"%d specials   •   %d finishers   •   %.1f DPS" % [row.specials,row.finishers,row.damage/maxf(0.01,g.book.elapsed)],94,y+33,471,22,15)
			ui.label(panel,"%d dodges   •   %d perfect   •   %d KOs" % [row.dodges,row.perfect,row.kills],94,y+58,471,22,15,ui.MUTED)
		ui.label(panel,"Team   •   %d dealt    /    %d taken    /    %.1f DPS" % [roundi(total),roundi(taken),total/maxf(0.01,g.book.elapsed)],0,295,574,48,18,ui.GOLD,true)
	elif i==2:
		for j in range(5):
			var x = j*115
			ui.plate(panel,x,0,108,68,ui.NAVY)
			ui.fruit_sprite(panel,j,x+5,17,30)
			ui.label(panel,g.FLAVORS[j],x+36,4,70,25,14,ui.MUTED,true)
			ui.label(panel,"+%d" % flavors[j],x+36,28,70,32,19,[ui.CORAL,ui.GOLD,ui.MINT,ui.SKY,Color("#dfa8ff")][j],true)
		ui.label(panel,"Food  +%d    •    Legendary Fruit  +%d    •    Stones  +%d" % [g.run_food,int(stage==g.book.RAID),gems.size()],0,75,574,37,16,ui.GOLD,true)
		for j in range(6):
			var at = gem_page*6+j
			if at>=gems.size():
				break
			var x = (j%2)*290
			var y = 120+floori(j/2.0)*58
			ui.plate(panel,x,y,282,50,ui.NAVY)
			ui.label(panel,"◆  %02d    +%d HP    +%d ATK" % [at+1,gems[at][0],gems[at][1]],x,y,282,50,16,ui.SKY,true)
		if gems.size()>6:
			ui.action(panel,"‹",0,300,130,44,turn.bind(-1))
			ui.action(panel,"›",444,300,130,44,turn.bind(1))
			ui.label(panel,"%d / %d" % [gem_page+1,ceili(gems.size()/6.0)],130,300,314,44,16,ui.CREAM,true)
	else:
		if recruits.is_empty():
			ui.label(panel,"No recruits this run",0,130,574,49,23,ui.CREAM,true)
			ui.label(panel,"Shiny Pokémon always join when defeated.",0,183,574,32,16,ui.MUTED,true)
			return
		grid = ui.put(panel,Grid.new(),0,0,291,349)
		grid.setup(ui,"recruits",291,349)
		grid.replace_ids(recruits)
		recruit_view = ui.put(panel,Portrait.new(),334,5,190,160)
		recruit_text = ui.label(panel,"",299,166,272,124,16,ui.CREAM,true)
		grid.item_selected.connect(show_recruit)
		show_recruit(0)
		ui.action(panel,"Manage recruit",312,300,252,44,manage,ui.MINT)

func show_recruit(_index):
	var p = g.captures[grid.get_selected_id()]
	recruit_view.show_toy(g,p.id,p.shiny)
	recruit_text.text = "%s%s\nLv.%d   •   Potential %d%%\nHP %d    ATK %d    DEF %d\nSpA %d    SpD %d    SPD %d" % ["★ " if p.shiny else "",g.dex.get_species(p.id).name,p.level,p.potential,g.rating(p,"hp"),g.rating(p,"attack"),g.rating(p,"defense"),g.rating(p,"special_attack"),g.rating(p,"special_defense"),g.rating(p,"speed")]

func manage():
	var index = grid.get_selected_id()
	leave(0)
	g.shiny_filter.button_pressed = false
	g.toggle_collection()
	g.individual_picker.select(g.individual_picker.get_item_index(index))
	g.show_individual()

func turn(step):
	if grid:
		grid.turn(step)
	elif choice==2 and gems.size()>6:
		gem_page = posmod(gem_page+step,ceili(gems.size()/6.0))
		switch_tab(2)
	else:
		switch_tab(TAB_ORDER[posmod(TAB_ORDER.find(choice)+step,TAB_ORDER.size())])
