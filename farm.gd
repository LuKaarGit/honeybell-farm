extends Node2D

const WORLD = preload("res://meadow.png")
const SHEET = preload("res://sprites.png")
const INK = Color("512f36")
const PAPER = Color("fff1c4")
const GOLD = Color("ffc04a")
const CROPS = ["Radish","Carrot","Turnip"]
const DAYS = [2,3,4]
const COST = [4,6,9]
const VALUE = [9,15,24]
const NAMES = ["Mira","Pip","Otis"]
const HOME = Vector2(112,103)
const STORE = Vector2(358,103)
const FIELD = Vector2(65,152)
const GLYPHS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!?.,:-+/$>"
const FONT = [
	"699f99","e9e99e","788887","e9999e","f8e88f","f8e888","788b97","99f999","722227","311196",
	"9aca99","88888f","9ff999","9dDB99","699996","e99e88","6999b7","e99ea9","78611e","f22222",
	"999996","999966","999ff9","996699","996222","f1248f","699996","262227","69168f","e1611e",
	"99f111","f8e11e","68e996","f11244","696996","699716","222202","691202","000002","000024","020020","000f00","002720","112448","6a6516","842248"]
var day = 1
var money = 32
var seeds = [6,4,3]
var goods = [0,0,0]
var plants = {}
var selected = 0
var hero = Vector2(145,128)
var facing = Vector2.DOWN
var villagers = [Vector2(331,119),Vector2(255,120),Vector2(277,193)]
var elapsed = 0.0
var stride = 0.0
var moving = false
var panel = ""
var notice = "Harvest ripe crops with E or click"
var timer = 5.0
var mouse_mode = false
var splash = Vector2.ZERO
var splash_time = 0.0
var talk = 0

func _ready():
	for i in [0,1,2,3,7,8,9,10,14,15,16,17]:
		var kind = i % 7 % 3
		plants[i] = [kind, DAYS[kind] if i < 4 else (1 if i < 14 else 0), false]

func label(s:String,x:int,y:int,color=INK,center=false):
	s = s.to_upper()
	if center:
		x -= int(s.length()*2.5)
	for ch in s:
		var idx = GLYPHS.find(ch)
		if idx >= 0:
			for j in 6:
				var bits = FONT[idx][j].hex_to_int()
				for k in 4:
					if bits & (8 >> k):
						draw_rect(Rect2(x+k,y+j,1,1),color)
		x += 5

func box(x,y,w,h,c=PAPER):
	draw_rect(Rect2(x+1,y+2,w,h),Color("48213688"))
	draw_rect(Rect2(x,y+1,w,h-2),INK)
	draw_rect(Rect2(x+1,y,w-2,h),INK)
	draw_rect(Rect2(x+2,y+1,w-4,h-2),Color("ce8241"))
	draw_rect(Rect2(x+1,y+2,w-2,h-4),Color("ce8241"))
	draw_rect(Rect2(x+2,y+2,w-4,h-5),c)
	draw_rect(Rect2(x+3,y+2,w-6,1),Color("fff8dd"))

func icon(pos,kind,stage=2):
	if kind==3:
		draw_texture_rect_region(SHEET,Rect2(pos-Vector2(10,10),Vector2(20,20)),Rect2(99,60,20,20))
		return
	draw_texture_rect_region(SHEET,Rect2(pos-Vector2(10,10),Vector2(20,20)),Rect2(96+kind*20,stage*20,20,20))

func actor(pos,kind,frame):
	pos = pos.round()
	draw_ellipse_shadow(pos)
	var row = frame*24
	if kind==0:
		if facing.y < -0.5:
			row += 96
		elif abs(facing.x)>0.5:
			row += 192 if facing.x>0 else 288
	draw_texture_rect_region(SHEET,Rect2(pos-Vector2(12,22),Vector2(24,24)),Rect2(kind*24,row,24,24))

func draw_ellipse_shadow(pos):
	draw_rect(Rect2(pos.x-8,pos.y-2,17,4),Color("49333755"))
	draw_rect(Rect2(pos.x-5,pos.y-3,11,1),Color("49333755"))

func tile(i):
	return FIELD + Vector2(i%7,int(i/7))*20 + Vector2(10,10)

func target(pos):
	if Rect2(FIELD,Vector2(140,80)).has_point(pos):
		var cell = Vector2i((pos-FIELD)/20)
		return cell.x+7*cell.y
	return -1

func say(s):
	notice = s
	timer = 2.4

func act(i):
	if i < 0:
		return
	if not plants.has(i):
		if selected >= 3:
			say("Choose seeds with 1 2 or 3")
			return
		if seeds[selected] == 0:
			say("Out of seeds. Visit the market!")
			return
		seeds[selected] -= 1
		plants[i] = [selected,0,false]
		say("Planted! Water with 4 or E")
		return
	var crop = plants[i]
	var kind = crop[0]
	if crop[1] >= DAYS[kind]:
		goods[kind] += 1
		plants.erase(i)
		say("+1 "+CROPS[kind]+"! Sell at market")
	elif crop[2]:
		say("Watered. "+str(DAYS[kind]-crop[1])+" nights left")
	else:
		crop[2] = true
		splash = tile(i)
		splash_time = 0.45
		say("Watered! Sleep at the cottage")

func sleep_day():
	for crop in plants.values():
		if crop[2]:
			crop[1] += 1
			crop[2] = false
	day += 1
	hero = Vector2(112,117)
	panel = ""
	say("Good morning! Spring day "+str(day))

func price():
	var total = 0
	for i in 3:
		total += goods[i]*VALUE[i]
	return total

func trade(i):
	if i == 3:
		var total = price()
		if total == 0:
			say("No harvest to sell yet")
			return
		money += total
		goods.fill(0)
		say("Sold harvest for "+str(total)+"G")
	elif money >= COST[i]:
		money -= COST[i]
		seeds[i] += 1
		selected = i
		say("+1 "+CROPS[i]+" seed")
	else:
		say("Need more gold")

func nearby(pos,click=false):
	for i in 3:
		if pos.distance_to(villagers[i]-Vector2(0,10 if click else 0)) < (14 if click else 23):
			return i
	if (pos.distance_to(HOME)<24 or (click and Rect2(63,27,98,77).has_point(pos))):
		return 3
	if pos.distance_to(STORE)<25 or (click and (Rect2(308,25,100,78).has_point(pos) or Rect2(281,133,155,30).has_point(pos))):
		return 4
	return -1

func visit(id):
	timer = 0
	if id==3:
		panel = "Rest until tomorrow?"
	elif id==4 or id==0:
		panel = "Mira / Seed market"
	elif id>0:
		talk = id
		panel = NAMES[id]

func focus_tile():
	if mouse_mode:
		return target(get_local_mouse_position())
	var i = target(hero+facing*13)
	return i if i>=0 else target(hero)

func _input(event):
	if event is InputEventMouseMotion:
		mouse_mode = true
	var click = event is InputEventMouseButton and event.pressed and event.button_index==1
	var key = event.keycode if event is InputEventKey and event.pressed and not event.echo else 0
	if not click and not key:
		return
	var m = event.position if click else get_local_mouse_position()
	if panel:
		if key==KEY_ESCAPE or (click and (not Rect2(106,54,268,162).has_point(m) or Rect2(350,54,24,24).has_point(m))):
			panel = ""
			timer = 0
		elif panel.begins_with("Mira"):
			if key>=KEY_1 and key<=KEY_4:
				trade(key-KEY_1)
			elif click and Rect2(119,87,242,96).has_point(m):
				trade(int((m.y-87)/24))
			elif key==KEY_E:
				panel = ""
		elif panel.begins_with("Rest"):
			if key==KEY_ENTER or key==KEY_E or (click and Rect2(165,145,150,25).has_point(m)):
				sleep_day()
		else:
			panel = ""
		return
	if key>=KEY_1 and key<=KEY_4:
		selected = key-KEY_1
		say(CROPS[selected]+" seeds" if selected<3 else "Watering can")
	elif key==KEY_H or (click and Rect2(453,5,22,20).has_point(m)):
		panel = "Farm guide"
	elif click:
		mouse_mode = true
		if Rect2(174,238,132,32).has_point(m):
			selected = int((m.x-174)/33)
			say(CROPS[selected]+" seeds" if selected<3 else "Watering can")
		elif target(m)>=0:
			act(target(m))
		else:
			visit(nearby(m,true))
	elif key==KEY_E or key==KEY_SPACE:
		mouse_mode = false
		var id = nearby(hero)
		if focus_tile()>=0:
			act(focus_tile())
		elif id>=0:
			visit(id)
		else:
			say("Move closer or click. H for help")

func passable(p):
	if not Rect2(36,106,405,151).has_point(p):
		return false
	for r in [Rect2(279,141,159,23),Rect2(41,144,166,9),Rect2(40,228,168,9),Rect2(266,246,45,20)]:
		if r.has_point(p):
			return false
	if Rect2(273,207,65,36).has_point(p):
		return true
	return ((p-Vector2(410,253))*Vector2(0.67,1)).length()>76

func _process(delta):
	elapsed += delta
	timer -= delta
	splash_time -= delta
	moving = false
	if not panel:
		var dir = Vector2(int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),int(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-int(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))).normalized()
		if dir != Vector2.ZERO:
			mouse_mode = false
			facing = dir
			moving = true
			stride += delta*10
			for step in [Vector2(dir.x,0),Vector2(0,dir.y)]:
				var dest = hero+step*min(delta,0.05)*75
				if passable(dest):
					hero = dest
		if hero.distance_to(villagers[1])>26:
			villagers[1].x = 246+32*sin(elapsed*0.55)
		if hero.distance_to(villagers[2])>26:
			villagers[2].y = 196+17*sin(elapsed*0.7)
	queue_redraw()

func _draw():
	draw_texture(WORLD,Vector2.ZERO)
	label("MARKET",358,39,INK,true)
	for i in 4:
		var t = fmod(elapsed*0.42+i*0.25,1.0)
		draw_circle(Vector2(142+sin(t*6)*3,10-t*19).round(),2+t*3,Color(1,1,0.93,0.6-t*0.6))
	for i in 9:
		var x = 351+i*13
		draw_rect(Rect2(x,210+(i*23)%50+round(sin(elapsed*3+i)),5,1),Color("ceffea"))
	for i in plants:
		var a = plants[i]
		var pos = tile(i)
		if a[2]:
			draw_rect(Rect2(pos-Vector2(9,10),Vector2(18,18)),Color("562e4199"))
		draw_ellipse_shadow(pos+Vector2(0,5))
		var ripe = a[1]>=DAYS[a[0]]
		icon(pos,a[0],2 if ripe else min(1,a[1]))
		if ripe:
			var star = pos+Vector2(6,-7+round(sin(elapsed*4+i)))
			draw_rect(Rect2(star.x-2,star.y,5,1),PAPER)
			draw_rect(Rect2(star.x,star.y-2,1,5),PAPER)
	var focus = focus_tile()
	if not panel and focus>=0:
		draw_rect(Rect2(tile(focus)-Vector2(10,10),Vector2(20,20)),PAPER,false,2)
	for i in 3:
		actor(villagers[i],i+1,(int(elapsed*2+i)%2)*2 if i==0 else int(elapsed*5)%4)
	actor(hero,0,int(stride)%4 if moving else int(elapsed*2)%2*2)
	var arrow = hero.round()-Vector2(0,27+round(sin(elapsed*4)))
	for j in 4:
		draw_rect(Rect2(arrow.x-3+j,arrow.y+j,7-2*j,1),GOLD)
	if splash_time>0:
		for i in 7:
			var f = 1-splash_time/0.45
			draw_circle((splash+Vector2((i-3)*4*f,-sin(f*PI)*(8+i%3*4))).round(),1,Color("8cecff"))
	for i in 11:
		var t = elapsed+i*17
		var pos = Vector2(fmod(t*10,480),80+sin(t*0.75)*12+i*15).round()
		draw_rect(Rect2(pos,Vector2(2,1)),Color("ffd7aa"))
		if sin(t*3)>0:
			draw_rect(Rect2(pos+Vector2(1,-1),Vector2(2,1)),Color("ff9a98"))
	draw_hud()
	if panel:
		draw_panel()

func draw_hud():
	box(5,5,90,20)
	draw_circle(Vector2(16,14),6,Color("e49034"))
	draw_circle(Vector2(16,14),4,GOLD)
	label("Spring / "+str(day),28,11)
	box(397,5,53,20)
	draw_circle(Vector2(408,14),5,Color("ac5828"))
	draw_circle(Vector2(408,14),4,GOLD)
	label(str(money)+"G",429,11,INK,true)
	box(453,5,21,20)
	label("?",461,11)
	for i in 4:
		var x = 174+33*i
		box(x,238,32,29,GOLD if i==selected else PAPER)
		label(str(i+1),x+4,242)
		icon(Vector2(x+15,251),i)
		if i<3:
			label(str(seeds[i]),x+25,256,INK,true)
	box(335,244,138,20)
	for i in 3:
		icon(Vector2(348+34*i,254),i)
		label(str(goods[i]),358+34*i,251)
	label(str(price())+"G",452,251,INK,true)
	box(6,245,106,19)
	label("WASD  E use  H help",12,251)
	if panel:
		return
	var hint = ""
	var id = nearby(get_local_mouse_position(),true) if mouse_mode else nearby(hero)
	if timer>0:
		hint = notice
	elif focus_tile()>=0:
		var a = plants.get(focus_tile())
		if a:
			hint = CROPS[a[0]]+" / "+("Harvest" if a[1]>=DAYS[a[0]] else ("Watered" if a[2] else "Water"))
		else:
			hint = "Plant "+CROPS[selected] if selected<3 else "Select seeds"
	elif id>=0:
		hint = ["Mira / Trade","Pip / Talk","Otis / Talk","Sleep","Seed market"][id]
	if hint:
		var width = hint.length()*5+16
		box(240-int(width/2),5,width,19)
		label(hint,240,11,INK,true)

func draw_panel():
	draw_rect(Rect2(0,0,480,270),Color("301c3266"))
	box(106,54,268,162)
	label(panel,240,68,INK,true)
	label("X",358,64)
	if panel.begins_with("Mira"):
		for i in 4:
			var y = 87+i*24
			box(119,y,242,23,GOLD if i==3 else Color("ffdb91"))
			label(str(i+1),126,y+8)
			if i<3:
				icon(Vector2(144,y+11),i)
				label(CROPS[i]+" seed  "+str(COST[i])+"G   "+str(DAYS[i])+" nights   Sells "+str(VALUE[i])+"G",159,y+8)
			else:
				label("Sell all produce / "+str(price())+"G",145,y+8)
		label(notice if timer>0 else "Choose a row / Esc to leave",240,195,INK,true)
	elif panel.begins_with("Rest"):
		label("Only watered crops will grow.",240,103,INK,true)
		label("Dry plants can wait another day.",240,118,INK,true)
		box(165,145,150,25,GOLD)
		label("E / Sleep",240,154,INK,true)
		label("Esc to cancel",240,192,INK,true)
	elif panel=="Farm guide":
		var lines = ["Walk with WASD or arrows. E uses the", "tile ahead. Or click anywhere to interact.", "1 Radish   2 Carrot   3 Turnip   4 Water", "Use empty soil to plant. Use again to water.", "Sleep at the red cottage to grow crops.", "Harvest sparkling crops. Mira buys them", "at the market and sells fresh seeds."]
		for i in lines.size():
			label(lines[i],123,88+i*14)
		label("Press any key to close",240,195,INK,true)
	else:
		actor(Vector2(240,111),talk+1,0)
		var lines = [["I saved the sunny rows for you!", "Sparkles mean it is time to harvest."],["The pond is full of tadpoles today.", "Water each sprout before you turn in."],["I like carrots best. Three nights", "and you have the makings of a stew."],["My turnips took four nights to grow.", "Mira paid me 24G for each one!"]]
		var words = lines[(talk-1)*2+(day-1)%2]
		label(words[0],240,131,INK,true)
		label(words[1],240,146,INK,true)
		label("Press any key to close",240,192,INK,true)

