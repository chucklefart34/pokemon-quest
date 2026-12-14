extends Control

const Portrait = preload("res://toy_sprite.gd")
const OPEN = 0.55
const LAND = 1.32
const CENTER = Vector2(576,309)
var ui
var model
var headline
var species
var details
var prompt
var last_press = -1000
var elapsed = 0.0
var rare = false
var sounded = false
var accent: Color

func mount(owner_ui):
	ui = owner_ui
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_force_pass_scroll_events = false
	headline = ui.label(self,"",60,62,1032,60,29,ui.MINT,true)
	species = ui.label(self,"",64,463,1024,69,43,ui.CREAM,true)
	details = ui.label(self,"",64,539,1024,42,20,ui.MUTED,true)
	prompt = ui.label(self,"",70,611,1012,49,17,ui.MINT,true)
	hide()
	set_process(false)

func present(entry,first,charm):
	var data = ui.g.dex.get_species(entry.id)
	rare = entry.shiny
	accent = ui.GOLD if rare else ui.MINT
	headline.text = "Shiny visitor!" if rare else ("New discovery!" if first else "A new teammate!")
	headline.add_theme_color_override("font_color",accent)
	species.text = str(data.name)
	details.text = "Lv.%d    •    %s    •    %d%% potential" % [entry.level," / ".join(data.get("types",[])).capitalize(),entry.potential]
	prompt.text = "Shiny Charm earned!   •   Continue" if charm else "Tap anywhere or press Enter to continue"
	model = ui.put(self,Portrait.new(),421,154,310,310)
	model.show_toy(ui.g,entry.id,rare)
	model.viewport_3d.size = Vector2i(448,448)
	model.viewport_3d.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	model.pivot_offset = model.size*0.5
	sounded = false
	elapsed = 0.0
	show()
	set_process(true)
	_process(0.0)

func advance():
	if elapsed<LAND:
		elapsed = LAND
		_process(0.0)
		return
	hide()
	set_process(false)
	model.viewport_3d.render_target_update_mode = SubViewport.UPDATE_DISABLED
	model.queue_free()
	model = null

func pointer_press():
	accept_event()
	var now = Time.get_ticks_msec()
	if now-last_press>140:
		last_press = now
		advance()

func _gui_input(event):
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		pointer_press()
	elif event is InputEventScreenTouch and event.index==0 and event.pressed:
		pointer_press()

func _process(delta):
	elapsed += delta
	var t = clampf((elapsed-OPEN)/(LAND-OPEN),0,1)
	if elapsed>=OPEN and not sounded:
		sounded = true
		ui.g.play_sound("shiny" if rare else "cook")
	var lift = 1.0-pow(1.0-t,3)
	model.position.y = 154+132*(1.0-lift)-39*sin(PI*t)
	model.scale = Vector2.ONE*(0.12+0.88*lift+0.07*sin(PI*t))
	model.toy.rotation.y = PI-0.39-0.32*(1.0-lift)+0.17*sin(PI*t)
	model.modulate.a = smoothstep(0.0,0.18,t)
	headline.modulate.a = smoothstep(0.0,0.32,t)
	species.modulate.a = smoothstep(0.3,0.72,t)
	details.modulate.a = smoothstep(0.52,0.84,t)
	prompt.modulate.a = smoothstep(0.74,1.0,t)
	if t>=1.0:
		model.viewport_3d.render_target_update_mode = SubViewport.UPDATE_ONCE
	if elapsed>=2.0:
		set_process(false)
	queue_redraw()

func sparkle(point,r,tint):
	var points = PackedVector2Array()
	for k in range(8):
		points.append(point+Vector2.UP.rotated(k*PI/4)*r*(0.28 if k%2 else 1.0))
	draw_colored_polygon(points,tint)

func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),Color("03242ef5"))
	var t = clampf((elapsed-OPEN)/(LAND-OPEN),0,1)
	var hue = accent if elapsed>=OPEN else ui.MINT
	for i in range(16):
		var angle = TAU*i/16+0.12*elapsed
		var a = Vector2.RIGHT.rotated(angle-0.072)
		var b = Vector2.RIGHT.rotated(angle+0.072)
		var length = 164+125*sin(PI*t)
		draw_colored_polygon(PackedVector2Array([CENTER,CENTER+a*length,CENTER+b*length]),Color(hue,0.08))
	for i in range(6):
		draw_circle(CENTER,167-i*18,Color(hue,0.065))
	draw_arc(CENTER,166,0,TAU,96,Color(hue,0.42),3,true)
	if t<0.45:
		var alpha = 1.0-smoothstep(0.0,0.45,t)
		var wobble = sin(elapsed*40)*4
		var pot = CENTER+Vector2(wobble,34+t*180)
		for side in [-1,1]:
			draw_circle(pot+Vector2(81*side,-26),22,Color(ui.GOLD,alpha))
		draw_circle(pot,81,Color(ui.NAVY,alpha))
		draw_rect(Rect2(pot-Vector2(83,42),Vector2(166,56)),Color(ui.SLATE,alpha))
		draw_rect(Rect2(pot-Vector2(94,49),Vector2(188,15)),Color(ui.GOLD,alpha))
		sparkle(pot+Vector2(0,8),24,Color(ui.MINT,alpha))
		var lid = CENTER+Vector2(wobble,-26-340*t+4*sin(elapsed*36))
		draw_rect(Rect2(lid-Vector2(91,11),Vector2(182,19)),Color(ui.MINT,alpha))
		draw_circle(lid-Vector2(0,21),14,Color(ui.GOLD,alpha))
		for i in range(7):
			var f = fmod(elapsed*1.6+i/7.0,1.0)
			draw_circle(lid+Vector2(46*sin(4*i+f),-42-78*f),5+9*f,Color(ui.CREAM,(1-f)*alpha*0.68))
	if t>0:
		var count = 22 if rare else 12
		for i in range(count):
			var a = TAU*(i+0.5)/count
			var reach = (174+i%3*22)*smoothstep(0.0,0.58,t)
			var pos = CENTER+Vector2(cos(a)*1.24,sin(a)*0.86)*reach
			sparkle(pos,(8+5*sin(i+elapsed*7))*(1.35 if rare else 1.0),Color(ui.CREAM if i%3==0 else hue,0.92))
