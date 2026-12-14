extends Control

var ui
var keys
var page = 0
var command = 0
var proposed = 0
var state = ""
var rows = []
var heading
var message
var list
var dialog
var question
var explanation
var accept

func setup(owner_ui,bindings):
	ui = owner_ui
	keys = bindings
	list = ui.put(self,Control.new(),0,0,596,375)
	ui.action(list,"‹",0,0,60,46,turn.bind(-1))
	ui.action(list,"›",536,0,60,46,turn.bind(1))
	heading = ui.label(list,"",64,0,468,45,18,ui.MINT,true)
	for i in range(8):
		var x = (i%2)*302
		var y = 56+int(i/2)*56
		var row = ui.put(list,Control.new(),x,y,294,50)
		ui.plate(row,0,0,294,50,ui.NAVY)
		var label = ui.label(row,"",8,0,139,46,14,ui.CREAM,true)
		var key = ui.action(row,"",148,1,145,48,capture.bind(i))
		rows.append([row,label,key])
	message = ui.label(list,"",0,278,596,38,14,ui.MUTED,true)
	ui.action(list,"Back to Settings",0,323,290,50,close,ui.MINT)
	ui.action(list,"Restore all defaults",304,323,292,50,confirm_defaults,ui.GOLD)
	dialog = ui.put(self,Control.new(),0,0,596,375)
	ui.plate(dialog,0,20,596,328,ui.NAVY)
	question = ui.label(dialog,"",10,60,576,70,22,ui.GOLD,true)
	explanation = ui.label(dialog,"",12,130,572,85,16,ui.CREAM,true)
	explanation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ui.action(dialog,"Cancel",21,250,265,56,redraw)
	accept = ui.action(dialog,"Swap keys",310,250,265,56,confirm,ui.MINT)
	hide()

func open():
	ui.code_box.release_focus()
	var focus = get_viewport().gui_get_focus_owner()
	if focus:
		focus.release_focus()
	ui.preferences.hide()
	ui.heading.text = "Keybinds"
	ui.back_key.text = "‹ Settings"
	ui.roster_note.text = "Keyboard controls"
	ui.menu_note.text = "Changes save automatically on this device."
	page = 0
	show()
	redraw()

func close():
	state = ""
	hide()
	ui.preferences.show()
	ui.back_key.text = "‹ Menu"
	ui.heading.text = ui.TITLES[5]
	ui.g.refresh()

func turn(step):
	page = posmod(page+step,keys.PAGES.size())
	redraw()

func redraw(note = "Select a key to change it."):
	state = ""
	command = 0
	proposed = 0
	dialog.hide()
	list.show()
	var data = keys.PAGES[page]
	heading.text = "%s    %d / %d" % [data[0],page+1,keys.PAGES.size()]
	message.text = note
	for i in range(rows.size()):
		var row = rows[i]
		row[0].visible = i<data[2].size()
		if not row[0].visible:
			continue
		var entry = data[2][i]
		row[1].text = entry[1]
		row[2].text = keys.title(entry[0],data[1])
		row[2].tooltip_text = row[2].text
		row[2].add_theme_font_size_override("font_size",12 if row[2].text.length()>11 else 15)
		ui.paint(row[2],ui.SLATE if keys.mapping[data[1]][entry[0]]==entry[0] else ui.MINT)

func capture(index):
	var entry = keys.PAGES[page][2][index]
	command = entry[0]
	state = "listen"
	list.hide()
	dialog.show()
	accept.hide()
	question.text = "Press a key for "+entry[1]
	explanation.text = "Press one key, including Escape or a modifier. Tap Cancel to keep your current key."

func confirm_defaults():
	state = "defaults"
	list.hide()
	dialog.show()
	accept.show()
	accept.text = "Restore"
	question.text = "Restore all keybinds?"
	explanation.text = "This replaces custom shortcuts on every page. Your progress and other settings stay the same."

func confirm():
	var ok = false
	if state=="defaults":
		ok = keys.save_keys(keys.defaults())
	elif state=="swap" or state=="listen":
		ok = keys.assign(keys.PAGES[page][1],command,proposed)
	if ok:
		ui.refresh_shortcuts()
	redraw("Keybinds saved." if ok else "Could not save. Previous keys kept.")

func handle(code):
	if state=="listen":
		if code<=0 or code>=KEY_UNKNOWN:
			explanation.text = "Key not detected. Press another key or tap Cancel."
			return
		var context = keys.PAGES[page][1]
		var other = keys.resolve(context,code)
		if other==command:
			redraw("Key unchanged.")
			return
		proposed = code
		if other:
			state = "swap"
			question.text = "Swap these keys?"
			explanation.text = "%s   →   %s\n%s   →   %s" % [keys.labels[context][command],keys.key_text(code),keys.labels[context][other],keys.title(command,context)]
			accept.text = "Swap keys"
			accept.show()
		else:
			confirm()
		return
	var action = keys.resolve("menu",code)
	if action in [KEY_ESCAPE,KEY_C]:
		if state.is_empty():
			close()
		else:
			redraw()
	elif state.is_empty() and action in [KEY_LEFT,KEY_RIGHT]:
		turn(-1 if action==KEY_LEFT else 1)

