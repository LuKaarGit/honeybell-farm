extends SceneTree

var game
var failures = 0
var checks = 0

func _initialize():
	call_deferred("run")

func check(ok,description):
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ",description)

func press(key):
	var event = InputEventKey.new()
	event.keycode = key
	event.pressed = true
	game._input(event)

func click(x,y):
	var event = InputEventMouseButton.new()
	event.position = Vector2(x,y)
	event.button_index = 1
	event.pressed = true
	game._input(event)

func run():
	game = load("res://farm.tscn").instantiate()
	root.add_child(game)
	await process_frame
	for i in 28:
		check(game.target(game.tile(i))==i,"field target")
	game.hero = Vector2(75,176)
	game.facing = Vector2.UP
	press(KEY_E)
	check(game.goods[0]==1 and not game.plants.has(0),"harvest")
	press(KEY_E)
	check(game.seeds[0]==5 and game.plants[0][1]==0,"sow")
	game.hero = Vector2(112,114)
	press(KEY_E)
	await process_frame
	press(KEY_ENTER)
	check(game.day==2 and game.plants[0][1]==0,"dry soil")
	for i in 3:
		game.selected = i
		game.act(21+i)
	for night in 4:
		for i in 3:
			if night < game.DAYS[i]:
				game.act(21+i)
				game.act(21+i)
				check(game.plants[21+i][1]==night,"water once per night")
		game.sleep_day()
		for i in 3:
			if night+1==game.DAYS[i]:
				game.act(21+i)
				check(not game.plants.has(21+i),"ripe harvest")
	check(game.price()==57,"harvest value")
	game.hero = Vector2(358,112)
	press(KEY_E)
	await process_frame
	press(KEY_4)
	check(game.price()==0 and game.money==89,"sell once")
	press(KEY_4)
	check(game.money==89,"no duplicate sales")
	press(KEY_3)
	check(game.money==80 and game.seeds[2]==3,"seed purchase")
	game.money = 0
	press(KEY_2)
	check(game.money==0 and game.seeds[1]==3,"insufficient funds")
	press(KEY_ESCAPE)
	press(KEY_H)
	await process_frame
	check(game.panel=="Farm guide","help")
	press(KEY_ESCAPE)
	for i in [1,2]:
		game.visit(i)
		await process_frame
		check(game.panel==game.NAMES[i],"chat")
		press(KEY_E)
	check(not game.passable(Vector2(384,233)) and game.passable(Vector2(325,222)),"pond and dock")
	click(290,250)
	check(game.selected==3,"select can")
	click(75,162)
	check(game.plants[0][2],"click water")
	click(112,65)
	click(240,157)
	check(game.day==7 and game.plants[0][1]==1,"click cottage")
	click(358,80)
	check(game.panel.begins_with("Mira"),"click market")
	click(359,65)
	check(game.panel=="","close market")
	print(checks," checks, ",failures," failures")
	quit(failures)
