#Это устаревший файл! переписываю!
extends Node
@export var cam_settings := [0, 15, 0.15, null, null]
var maxWind := 0.2
var wind := maxWind

var lobby_parametrs := {}
@export var players_user := {}
@export var active_user := []
@export var list_you_figur := []
@export var list_figur: Dictionary[String, Array] = {
	"palyer" : ["figura"]
	}

@onready var TABLE: Node3D = $WORLD/TABLE

const figura_parametr: Dictionary[String, Array] = {
	"help" : ["speed", "attack", "price", "win_ball", "need_upgrade", "max_count"],
	"king" : [1, 0, 30, 90, "", 6],
	"peshk" : [2, 0, 12, 12, "", 48],
	"peshk_fan" : [2, 0, 12, 24, "peshk",48],
	"kon" : [3, 1, 18, 30, "peshk", 18],
	"kon_fan" : [3, 1, 18, 48, "kon", 18],
	"slon" : [2, 0, 24, 36, "peshk", 12],
	"slon_fan" : [2, 0, 24, 60, "slon", 12],
	"lada" : [1, 2, 30, 60, "kon", 6],
	"lada_fan" : [1, 2, 30, 90, "lada", 6],
	"lada_fan_ready" : [1, 2, 36, 90, "lada_fan", 6],
	"fan" : [0, 0, 0, 0, "", 15]
	}

const figura := {
	"flag_bear" : preload("res://lvl/game/flags/flag_bear.tscn"),
	"flag_bull" : preload("res://lvl/game/flags/flag_bull.tscn"),
	"flag_dragon" : preload("res://lvl/game/flags/flag_dragon.tscn"),
	"flag_eagle" : preload("res://lvl/game/flags/flag_eagle.tscn"),
	"flag_elephant" : preload("res://lvl/game/flags/flag_elephant.tscn"),
	"flag_lion" : preload("res://lvl/game/flags/flag_lion.tscn"),
	"flag_rat" : preload("res://lvl/game/flags/flag_rat.tscn"),
	
	"gex_eagle" : preload("res://mesh/gex_cube.res"),
	"gex_elephant" : preload("res://mesh/gex_krug.res"),
	"gex_dragon" : preload("res://mesh/gex_minus.res"),
	"gex_lion" : preload("res://mesh/gex_plus.res"),
	"gex_bear" : preload("res://mesh/gex_star.res"),
	"gex_bull" : preload("res://mesh/gex_trio.res"),
	
	"king" : preload("res://mesh_figura/king.tscn"),
	"peshk" : preload("res://mesh_figura/peshk.tscn"),
	"peshk_fan" : preload("res://mesh_figura/peshk_fan.tscn"),
	"kon" : preload("res://mesh_figura/kon.tscn"),
	"kon_fan" : preload("res://mesh_figura/kon_fan.tscn"),
	"slon" : preload("res://mesh_figura/slon.tscn"),
	"slon_fan" : preload("res://mesh_figura/slon_fan.tscn"),
	"lada" : preload("res://mesh_figura/lada.tscn"),
	"lada_fan" : preload("res://mesh_figura/lada_fan.tscn"),
	"lada_fan_ready" : preload("res://mesh_figura/lada_fan_ready.tscn"),
	}

var koloda = []

const material := {
	"walk_m" : preload("res://visual/material/game/walk.tres"),
	"attack_m" : preload("res://visual/material/game/attack.tres"),
	"buy_bad_m" : preload("res://visual/material/figura/buy_bad.tres"),
	"buy_good_m" : preload("res://visual/material/figura/buy_good.tres"),
	"M_BEAR" : preload("res://visual/material/king/mBear.tres"),
	"M_BULL" : preload("res://visual/material/king/mBull.tres"),
	"M_DRAGON" : preload("res://visual/material/king/mDragon.tres"),
	"M_EAGLE" : preload("res://visual/material/king/mEagle.tres"),
	"M_ELEPHANT" : preload("res://visual/material/king/mElephant.tres"),
	"M_LION" : preload("res://visual/material/king/mLion.tres"),
	}

const object := {
	"cute_cube" : preload("res://mesh_figura/cute_cube.tscn"),
	"fon_flat_1" : preload("res://visual/material/market/fon_flat.tres"),
	"fon_flat_2" : preload("res://visual/material/market/fon_flat_2.tres"),
	"walk_check" : preload("res://mesh_figura/walk_check.tscn"),
	"pipe_go" : preload("res://lvl/game/pipe_go.tscn"),
	"pipe_attack" : preload("res://lvl/game/pipe_attack.tscn"),
	}

const king_gerb := [
	null, 
	null, 
	preload("res://king/gerb/Bear.png"), 
	preload("res://king/gerb/Bull.png"), 
	preload("res://king/gerb/Dragon.png"), 
	preload("res://king/gerb/Eagle.png"), 
	preload("res://king/gerb/Elephant.png"), 
	preload("res://king/gerb/Lion.png")
	]

const kazna_ico := [
	preload("res://pictures/kazna/K_00.png"), 
	preload("res://pictures/kazna/K_00_Op.png"), 
	preload("res://pictures/kazna/K_1.png"), 
	preload("res://pictures/kazna/K_1_Op.png"), 
	preload("res://pictures/kazna/K_2.png"), 
	preload("res://pictures/kazna/K_2_Op.png"), 
	preload("res://pictures/kazna/K_3.png"), 
	preload("res://pictures/kazna/K_3_Op.png"), 
	preload("res://pictures/kazna/K_4.png"), 
	preload("res://pictures/kazna/K_4_Op.png")
	]

var kazna_ico_select := 0

@export var flag: Dictionary[String, bool] = {
	"hard_work" : false,
	"gex_check" : false,
	"first_turn" : false,
	"you_turn" : false,
	"king_alive" : false,
	"go" : false,
	"buy" : false,
	"rotate" : false,
	"rat_alive" : false,
	"buy_ok" : false,
	"chat_focus" : false,
	"chat_mouse" : false,
	"server_check" : false,
	"event" : false,
	"nuke" : false,
	}

const action_flag := ["hard_work", "go", "buy", "rotate", "chat_focus"]

var walk: Dictionary[String, Array] ={
	"go" : [],
	"attack" : []
	}

@export var last_turn_player = ""
@export var first_turn_name = ""
var action := false
var menu_open := false
@export var have_tusk := 0

@export var long_event = ""

@onready var gex := {
	"base_rotate" : 0.0,
	"forward" : null,
	"select" : null,
	"buy_ghost" : null,
	"effect_holder" : $WORLD/gex_effect_holder,
	"effect_select" : $WORLD/gex_effect_holder/gex_effect,
	"effect_rotate" : $WORLD/gex_effect_holder/rotate_system_v2,
	"effect_spawn" : $WORLD/gex_effect_holder/gex_effect2
	}




func _ready() -> void:
	return
	for lvl in ["A", "B"]:
		if TABLE.has_node(lvl):
			for g in TABLE.get_node(lvl).get_children():
				if g.name.begins_with("GEX"):
					g.add_to_group("baff_"+lvl)
	
	var koloda_path = "res://pictures/koloda/"
	var files = list_files_in_directory(koloda_path)
	for f in files:
		if f.ends_with(".png"):
			var karta = load(koloda_path.path_join(f))
			if karta:
				koloda.append(karta)
	
	if R.status == "CLIENT":
		lobby_parametrs = C.lobby_scene.lobby_parametrs.duplicate()
		players_user = C.lobby_scene.players_user.duplicate()
		UI_connect()
	elif R.status == "SERVER_GAME":
		lobby_parametrs = SG.lobby_parametrs.duplicate()
		players_user = SG.players_user.duplicate()
		flag["server_check"] = true
		randomize()
		await get_tree().create_timer(1).timeout
		koloda.shuffle()


func _process(delta: float) -> void:
	return#########################################################
	if R.status != "CLIENT":
		return
	
	if C.lobby_scene.visible == false and !flag["chat_focus"]:
		$USER/cam_piv_1/cam_piv_2.rotation_degrees.x += (cam_settings[0] - $USER/cam_piv_1/cam_piv_2.rotation_degrees.x)/12
		if Input.is_action_pressed("A"):
			$USER/cam_piv_1.rotation_degrees.y -= 0.55
		elif Input.is_action_pressed("D"):
			$USER/cam_piv_1.rotation_degrees.y += 0.55
	
	for f in action_flag:
		if flag[f]:
			action = true
			break
		else:
			action = false
	
	if have_tusk < 0:
		rpc("send_chat", "ОШИБКА! Количесвто ходов отрицательно!")
		have_tusk = 0
	
	if flag["nuke"]:
		$ENVIRONMENT/nuke_light.rotate_y(0.05)
	#if have_tusk == 0:
		#flag["you_turn"] = false


#region input
func _input(event):
	if R.status != "CLIENT" or menu_open or flag["hard_work"]:
		return
	
	if flag["chat_focus"]:
		if !event.is_action_pressed("esc") or !event.is_action_pressed("LMB"):
			return
		else:
			if flag["chat_mouse"]:
				return
			_chat_focus_cansel()
			return
	
	if event is InputEventKey:
		_input_key(event)
	elif event is InputEventMouseButton:
		_input_mouse(event)


func _input_key(event):
	if event.is_action_pressed("W"):
		cam_settings[0] = -40
		_cam_down()
	if event.is_action_released("W"):
		cam_settings[0] = 0
		_cam_up()
	if event.is_action("esc") and action:
		action_cansel()

func _input_mouse(event):
	if event.button_index != MOUSE_BUTTON_WHEEL_UP and event.button_index != MOUSE_BUTTON_WHEEL_DOWN:
		Audio._on_ui_click()
	
	if event.button_index == MOUSE_BUTTON_WHEEL_UP:
		_tween_rotate($USER/cam_piv_1.rotation_degrees.y + cam_settings[1])
	elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		_tween_rotate($USER/cam_piv_1.rotation_degrees.y - cam_settings[1])
	elif event.is_action_pressed("RMB"):
		cam_settings[0] = -40
		_cam_down()
	elif event.is_action_released("RMB"):
		cam_settings[0] = 0
		_cam_up()
	elif event.is_action_pressed("LMB"):
		if flag["chat_focus"]:
			return
		#elif flag["go"]:
			
		#elif flag["buy"]:


func _tween_rotate(target: float):
	if cam_settings[3]:
		cam_settings[3].kill()
	cam_settings[3] = create_tween()
	cam_settings[3].tween_property($USER/cam_piv_1, "rotation_degrees:y", target, cam_settings[2]).set_trans(Tween.TRANS_LINEAR)

func _cam_down():
	if cam_settings[4]:
		cam_settings[4].kill()
	cam_settings[4] = create_tween()
	cam_settings[4].tween_property($USER/cam_piv_1, "global_position:y", -0.3, 0.3)

func _cam_up():
	if cam_settings[4]:
		cam_settings[4].kill()
	cam_settings[4] = create_tween()
	cam_settings[4].tween_property($USER/cam_piv_1, "global_position:y", 0.0, 0.3)

func _chat_focus_cansel():
	$USER/UI/CHAT/VB/panel/Box/LineEdit.release_focus()



#endregion

#region rpc
@rpc("authority", "call_local", "reliable")
func spawn_start():
	if R.status == "CLIENT":
		for u in players_user:
			if players_user[u]["username"] == C.USERNAME:
				match players_user[u]["spawn"]:
					"2" : $USER/cam_piv_1.rotation_degrees.y = 180
					"3" : $USER/cam_piv_1.rotation_degrees.y = 120
					"4" : $USER/cam_piv_1.rotation_degrees.y = 60
					"5" : $USER/cam_piv_1.rotation_degrees.y = 0
					"6" : $USER/cam_piv_1.rotation_degrees.y = 300
					"7" : $USER/cam_piv_1.rotation_degrees.y = 240
					_ : $USER/cam_piv_1.rotation_degrees.y = 0
	
	for u in players_user:
		var spawn = players_user[u]["spawn"]
		var player_king = players_user[u]["king"]
		
		if !player_king in ["2", "3", "4", "5", "6", "7"]:
			player_king = ""
		
		match spawn:
			"2" : spawn = "A"
			"3" : spawn = "B"
			"4" : spawn = "C"
			"5" : spawn = "D"
			"6" : spawn = "E"
			"7" : spawn = "F"
			_ : spawn = ""
		
		if spawn == "":
			continue
		if player_king == "":
			continue
		
		active_user.append(u)
		if !list_figur.has(players_user[u]["username"]):
			list_figur[players_user[u]["username"]] = []
		monolit(u)
		
		var gex = "D_"+spawn
		await figura_spawn(players_user[u], "king", TABLE.get_node(gex+"/GEX").get_path())
		for n in range(2, 7):
			await figura_spawn(players_user[u], "peshk", TABLE.get_node(gex+"/GEX"+str(n)).get_path())
	
	if R.status == "SERVER_GAME":
		$WORLD/CloudSpawn.queue_free()
		$USER/UI/CHAT/VB/panel/Box/chat.append_text("\n SERVER_GAME")
		await get_tree().create_timer(1).timeout
		rpc("update_power")
		await get_tree().create_timer(1).timeout
		pick_first_turn()
		for pu in players_user.keys():
			kazna_dodep(pu, 67)
		rpc("kazna_update", players_user)
		rpc("send_turn", active_user, flag["first_turn"], "")

@rpc("authority", "call_local", "reliable")
func figura_spawn(player, fig_name, gex_path):
	if flag["hard_work"]:
		while flag["hard_work"]:
			await get_tree().process_frame
	flag["hard_work"] = true
	if R.status == "CLIENT" and player["username"] == C.USERNAME:
		list_you_figur.append(fig_name)
		if fig_name == "king":
			flag["king_alive"] = true
	if R.status == "SERVER_GAME":
		list_figur[player["username"]].append(fig_name)
		if fig_name == "king":
			player["king_status"] = true
	
	var gex = get_node(gex_path)
	var player_gex
	match player["king"]:
		"2" : player_gex = "bear"
		"3" : player_gex = "bull"
		"4" : player_gex = "dragon"
		"5" : player_gex = "eagle"
		"6" : player_gex = "elephant"
		"7" : player_gex = "lion"
		"rat" : player_gex = "rat"
		_ : return
	
	var instance = figura[fig_name].instantiate()
	var instance2 = MeshInstance3D.new()
	instance2.mesh = figura["gex_"+player_gex]
	instance2.name = "pad"
	
	gex.add_child(instance)
	
	if fig_name == "king":
		await get_tree().process_frame
		var instance3 = figura["flag_"+player_gex].instantiate()
		gex.get_node("king").add_child(instance3)
		for f in figura_parametr.keys():
			if gex.is_in_group(f) and f != "king":
				gex.get_node(f).queue_free()
				gex.remove_from_group(f)
	else:
		if gex.is_in_group(figura_parametr[fig_name][4]):
			gex.get_node(figura_parametr[fig_name][4]).queue_free()
			gex.remove_from_group(figura_parametr[fig_name][4])
	
	if !gex.has_node("pad"):
		gex.add_child(instance2)
	
	gex.add_to_group(player["username"])
	gex.add_to_group(fig_name)
	flag["hard_work"] = false



@rpc("any_peer", "call_local", "reliable")
func send_chat(text):
	$USER/UI/CHAT/VB/panel/Box/chat.append_text(text)

@rpc("authority", "call_local", "reliable")
func send_turn(active_user, first_turn, karta):
	if R.status == "SERVER_GAME":
		rpc("update_power")
		var text = "\n"+"[color=green]"+"ХОД ИГРОКА: "+str(players_user[active_user[0]]["username"])+"[/color]"
		rpc("send_chat", text)
	
	if flag["event"]:
		while flag["event"]:
			await get_tree().process_frame
	
	if flag["hard_work"]:
		while flag["hard_work"]:
			await get_tree().process_frame
	flag["hard_work"] = true
	
	
	if R.status == "CLIENT":
		flag["first_turn"] = first_turn
		if flag["first_turn"]:
			Audio.Action2_sound_play("first_turn")
		else:
			Audio.Action2_sound_play("turn")
		if str(C.USERNAME) == str(players_user[active_user[0]]["username"]):
			flag["you_turn"] = true
			$USER/UI/Turn_W.popup()
			have_tusk = 2
			$USER/UI/player_turn_go.text = "ЗАВЕРШИТЬ ХОД"
		else:
			flag["you_turn"] = false
			have_tusk = 0
			$USER/UI/player_turn_go.text = str(players_user[active_user[0]]["username"])+" - ходи уже"
		if karta != "":
			print("Установка карты... ", karta)
			for k in koloda:
				if k.resource_path.get_file().get_basename() == karta:
					$USER/UI/Karta/Texture.texture = k
					print("Карта попап ")
					$USER/UI/Karta.popup()
					break
	
	flag["hard_work"] = false

@rpc("any_peer", "call_local", "reliable")
func S_go(gex_signal_path, gex_select_path, player):
	var sender = multiplayer.get_remote_sender_id()
	var gex_signal = get_node(gex_signal_path)
	var gex_select = get_node(gex_select_path)
	if flag["hard_work"]:
		while flag["hard_work"]:
			await get_tree().process_frame
	flag["hard_work"] = true
	
	if !flag["server_check"]:
		for pu in players_user.keys():
			if players_user[pu]["username"] == players_user[player]["username"]:
				player = pu
		for f in figura_parametr.keys():
			if gex_select.is_in_group(f):
				gex_select.get_node(f).reparent(gex_signal, false)
				gex_select.get_node("pad").reparent(gex_signal, false)
				gex_select.remove_from_group(f)
				gex_select.remove_from_group(players_user[player]["username"])
				gex_signal.add_to_group(f)
				gex_signal.add_to_group(players_user[player]["username"])
		if R.status == "CLIENT" and players_user[player]["username"] == C.USERNAME:
			gex["select"] = gex_signal
			flag["rotate"] = true
			rotate()
		if R.status == "SERVER_GAME":
			flag["server_check"] = true
			await get_tree().create_timer(0.5).timeout
			rpc("update_power")
	
	else:
		for f in figura_parametr.keys():
			if gex_select.is_in_group(f):
				var area = gex_select.get_node(f).get_node("walk").get_overlapping_areas()
				for a in area:
					if gex_signal == a:
						flag["server_check"] = false
						flag["hard_work"] = false
						rpc("S_go", gex_signal_path, gex_select_path, sender)
						var text = "\n"+"[color=green]"+"Игрок: "+players_user[sender]["username"]+" сдвинул фигуру"+"[/color]"
						rpc("send_chat", text)
	flag["hard_work"] = false

@rpc("any_peer", "call_local", "reliable")
func S_attack(gex_signal_path, gex_select_path, player):
	var sender = multiplayer.get_remote_sender_id()
	var gex_signal = get_node(gex_signal_path)
	var gex_select = get_node(gex_select_path)
	if flag["hard_work"]:
		while flag["hard_work"]:
			await get_tree().process_frame
	flag["hard_work"] = true
	
	if !flag["server_check"]:
		for pu in players_user.keys():
			if players_user[pu]["username"] == players_user[player]["username"]:
				player = pu
		for f in figura_parametr.keys():
			if gex_select.is_in_group(f):
				pass
		
		
		if R.status == "SERVER_GAME":
			flag["server_check"] = true
			await get_tree().create_timer(0.5).timeout
			rpc("update_power")
				#gex_select.get_node(f).reparent(gex_signal, false)
				#gex_select.get_node("pad").reparent(gex_signal, false)
				#gex_select.remove_from_group(f)
				#gex_select.remove_from_group(players_user[player]["username"])
				#gex_signal.add_to_group(f)
				#gex_signal.add_to_group(players_user[player]["username"])
	
	else:
		for f in figura_parametr.keys():
			if gex_select.is_in_group(f):
				var area = gex_select.get_node(f).get_node("attack").get_overlapping_areas()
				for a in area:
					if gex_signal == a:
						flag["server_check"] = false
						flag["hard_work"] = false
						rpc("S_attack", gex_signal_path, gex_select_path, sender)
						for pu in players_user.keys():
							if gex_select.is_in_group(players_user[pu]["username"]):
								var oponent = players_user[pu]["username"]
								var text = "\n"+"[color=green]"+"Игрок: "+players_user[sender]["username"]+" атаковал фигуру игрока: "+oponent+"[/color]"
								rpc("send_chat", text)
								break
	flag["hard_work"] = false

@rpc("any_peer", "call_local", "reliable")
func S_buy(gex_signal_path, meta, player):
	var sender = multiplayer.get_remote_sender_id()
	var gex_signal = get_node(gex_signal_path)
	if flag["hard_work"]:
		while flag["hard_work"]:
			await get_tree().process_frame
	flag["hard_work"] = true
	
	if !flag["server_check"]:
		players_user[player]["kazna"] -= figura_parametr[meta][2]
		figura_spawn(players_user[player], meta, gex_signal_path)
		if R.status == "CLIENT" and players_user[player]["username"] == C.USERNAME and meta == "peshk":
			gex["select"] = gex_signal
			flag["rotate"] = true
			rotate()
		if R.status == "SERVER_GAME":
			flag["server_check"] = true
			await get_tree().create_timer(0.5).timeout
			rpc("update_power")
			rpc("kazna_update", players_user)
	
	else:
		print(players_user, sender, figura_parametr[meta][2])
		if players_user[sender]["kazna"] >= figura_parametr[meta][2]:
			if gex_signal.is_in_group(players_user[sender]["username"]) or gex_signal.is_in_group(players_user[sender]["username"]+"_power"):
				flag["server_check"] = false
				flag["hard_work"] = false
				rpc("S_buy", gex_signal_path, meta, sender)
				var text = "\n"+"[color=green]"+"Игрок: "+players_user[sender]["username"]+" купил фигуру"+"[/color]"
				rpc("send_chat", text)
	

	flag["hard_work"] = false

@rpc("any_peer", "call_local", "reliable")
func S_rotate(gex_select_path, rotate_set):
	var gex_select = get_node(gex_select_path)
	if flag["hard_work"]:
		while flag["hard_work"]:
			await get_tree().process_frame
	flag["hard_work"] = true
	
	gex_select.rotation_degrees.y = rotate_set
	if R.status == "CLIENT":
		gex["effect_spawn"].global_position = gex_select.global_position
		gex["effect_spawn"].anim()
		action_cansel()
	if R.status == "SERVER_GAME":
		await get_tree().create_timer(0.5).timeout
		rpc("update_power")
	flag["hard_work"] = false

@rpc("authority", "call_local", "reliable")
func S_kill(gex_path):
	var gex_kill = get_node(gex_path)
	var sender = multiplayer.get_remote_sender_id()
	if flag["hard_work"]:
		while flag["hard_work"]:
			await get_tree().process_frame
	flag["hard_work"] = true
	var fig
	var g_group = gex_kill.get_groups()
	if gex_kill.has_node("pad"):
		for f in figura_parametr.keys():
			for g in g_group:
				if f == g:
					if f == "king":
						for u in players_user.keys():
							for g2 in g_group:
								if players_user[u]["username"] == g2:
									if R.status == "SERVER_GAME":
										players_user[u]["king_status"] = false
									elif R.status == "CLIENT":
										if C.USERNAME == players_user[u]["username"]:
											flag["king_alive"] = false
											Audio.Action_sound_play("king_dead")
									break
					if R.status == "CLIENT":
						list_you_figur.erase(f)
					fig = f
					gex_kill.get_node(str(g)).queue_free()
					gex_kill.remove_from_group(g)
					break
			
		for u in players_user.keys():
			for g in g_group:
				if players_user[u]["username"] == g:
					gex_kill.remove_from_group(g)
					if R.status == "SERVER_GAME":
						list_figur[players_user[u]["username"]].erase(fig)
					break
			
		gex_kill.get_node("pad").queue_free()
	
	flag["hard_work"] = false
	if R.status == "SERVER_GAME":
		rpc("update_power")

@rpc("authority", "call_local", "reliable")
func kazna_update(pu):
	if flag["hard_work"]:
		while flag["hard_work"]:
			await get_tree().process_frame
	flag["hard_work"] = true
	if R.status == "SERVER_GAME":
		flag["hard_work"] = false
		return
	
	var you_kazna
	for u in players_user.keys():
		if players_user[u]["username"] == C.USERNAME:
			you_kazna = players_user[u]["kazna"]
			break
	
	for pu2 in pu.keys():
		var kazna_ico_select_2 := 0
		players_user[pu2]["kazna"] = pu[pu2]["kazna"]
		if players_user[pu2]["kazna"] == 0:
			kazna_ico_select_2 = 0
		elif players_user[pu2]["kazna"] > 0 and players_user[pu2]["kazna"] < 12:
			kazna_ico_select_2 = 2
		elif players_user[pu2]["kazna"] >= 12 and players_user[pu2]["kazna"] < 24:
			kazna_ico_select_2 = 4
		elif players_user[pu2]["kazna"] >= 24 and players_user[pu2]["kazna"] < 36:
			kazna_ico_select_2 = 6
		elif players_user[pu2]["kazna"] > 36:
			kazna_ico_select_2 = 8
		else:
			kazna_ico_select_2 = 0
		
		if players_user[pu2]["username"] == C.USERNAME:
			if you_kazna != players_user[pu2]["kazna"]:
				Audio.Action_sound_play("kazna")
			kazna_ico_select = kazna_ico_select_2
			$USER/UI/Kazna_b/Count_l.text =  str(players_user[pu2]["kazna"])
			$USER/UI/Kazna_b/Kazna.texture = kazna_ico[kazna_ico_select]
		
		$WORLD/monolit_players.get_node("monolit_"+players_user[pu2]["spawn"]).get_node("info/kazna").mesh.surface_get_material(0).albedo_texture = kazna_ico[kazna_ico_select_2]
	
	flag["hard_work"] = false

@rpc("authority", "call_local", "reliable")
func update_power():
	if flag["hard_work"]:
		while flag["hard_work"]:
			await get_tree().process_frame
	flag["hard_work"] = true
	for pu in players_user.keys():
		players_user[pu]["kazna_power"] = 0
	
	var allgex = TABLE.find_children("GEX*", "", true, false)
	for gedel in allgex:
		for chk_przrk in gedel.get_children():
				chk_przrk.visible = true
		var cube_del = gedel.find_children("cute_cube", "", true, false)
		if cube_del.size() > 0:
			for cube_del2 in cube_del:
				cube_del2.free()
		for gpdel in gedel.get_groups():
			if gpdel.ends_with("_power"):
				gedel.remove_from_group(gpdel)
	
	await get_tree().process_frame
	await get_tree().physics_frame
	
	for ge in allgex:
		for u in players_user.keys():
			if ge.is_in_group(players_user[u]["username"]):
				for f in figura_parametr.keys():
					if ge.is_in_group(f):
						for gpl in ge.get_node(f).get_node("attack").get_overlapping_areas():
							gpl.add_to_group(players_user[u]["username"]+"_power")
						continue
	
	await get_tree().process_frame
	await get_tree().physics_frame
	
	for ge2 in allgex:
		var power_groups = []
		for gp in ge2.get_groups():
			if gp.ends_with("_power"):
				power_groups.append(gp)
		if power_groups.size() == 1:
			var username = power_groups[0].split("_power")[0]
			for u in players_user.keys():
				if players_user[u]["username"] == username:
					var cute_cube = object["cute_cube"].instantiate()
					cute_cube.name = "cute_cube"
					if !multiplayer.is_server():
						var material_cube
						match players_user[u]["king"]:
							"2" : material_cube = material["M_BEAR"]
							"3" : material_cube = material["M_BULL"]
							"4" : material_cube = material["M_DRAGON"]
							"5" : material_cube = material["M_EAGLE"]
							"6" : material_cube = material["M_ELEPHANT"]
							"7" : material_cube = material["M_LION"]
							_ : return
						cute_cube.get_node("cube").set_surface_override_material(0, material_cube)
					if !ge2.has_node("cute_cube") and !ge2.has_node("pad"):
						ge2.add_child(cute_cube)
						players_user[u]["kazna_power"] += 1
					continue
	if R.status == "CLIENT":
		for pu in players_user.keys():
			if players_user[pu]["username"] == C.USERNAME:
				$USER/UI/Kazna_b/Count_l.text = str(players_user[pu]["kazna"])+" +"+str(players_user[pu]["kazna_power"])
	
	flag["hard_work"] = false

@rpc("any_peer", "call_local", "reliable")
func turn_update(info, info2):
	var sender = multiplayer.get_remote_sender_id()
	if R.status != "SERVER_GAME":
		return
	if flag["hard_work"]:
		while flag["hard_work"]:
			await get_tree().process_frame
	flag["hard_work"] = true
	if info == "turn_final":
		if flag["first_turn"]:
			flag["first_turn"] = false
			var spawns := {}
			for ap2 in active_user:
				spawns[ap2] = int(players_user[ap2]["spawn"])
			var sorted_ap = active_user.duplicate()
			sorted_ap.sort_custom(func(a, b): return spawns[a] < spawns[b])
			var first_player_index = sorted_ap.find(active_user[0])
			var len_s = sorted_ap.size()
			active_user.clear()
			if info2:
				for i in range(len_s):
					active_user.append(sorted_ap[(first_player_index+1+i) % len_s])
			else:
				for i in range(len_s):
					active_user.append(sorted_ap[(first_player_index-1-i+len_s) % len_s])
			rpc("send_turn", active_user, flag["first_turn"], "")
		else:
			var turn_name = active_user[0]
			active_user.erase(turn_name)
			active_user.append(turn_name)
			if !flag["first_turn"] and active_user[0] == first_turn_name:
				flag["hard_work"] = false
				print("Новый круг ")
				last_turn_player = sender
				pick_first_turn()
				var karta = await pick_koloda()
				
				await kazna_dodep_turn()
				await kazna_update(players_user)
				
				await event("rat", "")
				rpc("send_turn", active_user, flag["first_turn"], karta)
				return
			rpc("send_turn", active_user, flag["first_turn"], "")
	
	flag["hard_work"] = false

@rpc("authority", "call_local", "reliable")
func long_event_update(le):
	long_event = le
	print("long_event: ", long_event)
#endregion

#region UI
func monolit(u):
	var king = int(players_user[u]["king"])
	match players_user[u]["spawn"]:
		"2" : 
			$WORLD/monolit_players/monolit_2.get_node("info").get_node("gerb").mesh.surface_get_material(0).albedo_texture = king_gerb[king]
			$WORLD/monolit_players/monolit_2.get_node("info").visible = true
			$WORLD/monolit_players/monolit_2.get_node("info").get_node("username_label").text = str(players_user[u]["username"])
		"3" : 
			$WORLD/monolit_players/monolit_3.get_node("info").get_node("gerb").mesh.surface_get_material(0).albedo_texture = king_gerb[king]
			$WORLD/monolit_players/monolit_3.get_node("info").visible = true
			$WORLD/monolit_players/monolit_3.get_node("info").get_node("username_label").text = str(players_user[u]["username"])
		"4" : 
			$WORLD/monolit_players/monolit_4.get_node("info").get_node("gerb").mesh.surface_get_material(0).albedo_texture = king_gerb[king]
			$WORLD/monolit_players/monolit_4.get_node("info").visible = true
			$WORLD/monolit_players/monolit_4.get_node("info").get_node("username_label").text = str(players_user[u]["username"])
		"5" : 
			$WORLD/monolit_players/monolit_5.get_node("info").get_node("gerb").mesh.surface_get_material(0).albedo_texture = king_gerb[king]
			$WORLD/monolit_players/monolit_5.get_node("info").visible = true
			$WORLD/monolit_players/monolit_5.get_node("info").get_node("username_label").text = str(players_user[u]["username"])
		"6" : 
			$WORLD/monolit_players/monolit_6.get_node("info").get_node("gerb").mesh.surface_get_material(0).albedo_texture = king_gerb[king]
			$WORLD/monolit_players/monolit_6.get_node("info").visible = true
			$WORLD/monolit_players/monolit_6.get_node("info").get_node("username_label").text = str(players_user[u]["username"])
		"7" : 
			$WORLD/monolit_players/monolit_7.get_node("info").get_node("gerb").mesh.surface_get_material(0).albedo_texture = king_gerb[king]
			$WORLD/monolit_players/monolit_7.get_node("info").visible = true
			$WORLD/monolit_players/monolit_7.get_node("info").get_node("username_label").text = str(players_user[u]["username"])

func ava_update(ava_name):
	if R.status != "CLIENT":
		return
	
	var avatar = AccData.avatar_from_base64(C.avatar_user[ava_name])
	if avatar == null:
		avatar = preload("res://import/ava_placehold.png")
	for u in players_user:
		if ava_name == players_user[u]["username"]:
			match players_user[u]["spawn"]:
				"2" : $WORLD/monolit_players/monolit_2.get_node("info").get_node("avatar").mesh.surface_get_material(0).albedo_texture = avatar
				"3" : $WORLD/monolit_players/monolit_3.get_node("info").get_node("avatar").mesh.surface_get_material(0).albedo_texture = avatar
				"4" : $WORLD/monolit_players/monolit_4.get_node("info").get_node("avatar").mesh.surface_get_material(0).albedo_texture = avatar
				"5" : $WORLD/monolit_players/monolit_5.get_node("info").get_node("avatar").mesh.surface_get_material(0).albedo_texture = avatar
				"6" : $WORLD/monolit_players/monolit_6.get_node("info").get_node("avatar").mesh.surface_get_material(0).albedo_texture = avatar
				"7" : $WORLD/monolit_players/monolit_7.get_node("info").get_node("avatar").mesh.surface_get_material(0).albedo_texture = avatar

func UI_connect():
	chat_connect()
	turn_button()
	kazna()
	rotate_buttons()

func chat_connect():
	$USER/UI/CHAT/VB/panel/Box/LineEdit.text_submitted.connect(chat)
	$USER/UI/CHAT/VB/panel/Box/LineEdit.focus_entered.connect(func(): flag["chat_focus"] = true)
	$USER/UI/CHAT/VB/panel/Box/LineEdit.focus_exited.connect(func(): flag["chat_focus"] = false)
	$USER/UI/CHAT/VB/panel/Box/LineEdit.mouse_entered.connect(func(): flag["chat_mouse"] = true)
	$USER/UI/CHAT/VB/panel/Box/LineEdit.mouse_exited.connect(func(): flag["chat_mouse"] = false)
	$USER/UI/CHAT/VB/HButton/Plus_chat.pressed.connect(func(): $USER/UI/CHAT.size += Vector2(25, 25))
	$USER/UI/CHAT/VB/HButton/Minus_chat.pressed.connect(func(): $USER/UI/CHAT.size -= Vector2(25, 25))

func chat(text):
	$USER/UI/CHAT/VB/panel/Box/LineEdit.clear()
	var messege = "\n"+"[color=#c9001e]"+str(C.USERNAME)+"[/color]: "+str(text)
	rpc("send_chat", messege)

func turn_button():
	$USER/UI/player_turn_go.pressed.connect(func(): 
		if flag["you_turn"]:
			if flag["first_turn"]:
				var you_sosed_A
				var you_sosed_B
				var you_spawn
				#for au in active_user:
					#if players_user[au]["username"] == C.USERNAME:
						#you_spawn = int(players_user[au]["spawn"])
						#match you_spawn:
							#2: 
								#you_sosed_A = 7
								#for au2 in active_user:
									#if int(players_user[au2]["spawn"]) != you_sosed_A:
										#you_sosed_A -= 1
								#you_sosed_B = you_spawn + 1
								#for au2 in active_user:
									#if int(players_user[au2]["spawn"]) != you_sosed_B:
										#you_sosed_B += 1
							#7: 
								#you_sosed_A = you_spawn - 1
								#for au2 in active_user:
									#if int(players_user[au2]["spawn"]) != you_sosed_A:
										#you_sosed_A -= 1
								#you_sosed_B = 2
								#for au2 in active_user:
									#if int(players_user[au2]["spawn"]) != you_sosed_B:
										#you_sosed_B += 1
							#_:
								#you_sosed_A = you_spawn - 1
								#for au2 in active_user:
									#if int(players_user[au2]["spawn"]) != you_sosed_A:
										#you_sosed_A -= 1
								#you_sosed_B = you_spawn + 1
								#for au2 in active_user:
									#if int(players_user[au2]["spawn"]) != you_sosed_B:
										#you_sosed_B -= 1
				#for au2 in active_user:
					#if int(players_user[au2]["spawn"]) == you_sosed_A:
						#$USER/UI/Turn_W_2/Box/Margin/Box/A_player.text = players_user[au2]["username"]
					#if int(players_user[au2]["spawn"]) == you_sosed_B:
						#$USER/UI/Turn_W_2/Box/Margin/Box/B_player.text = players_user[au2]["username"]
				$USER/UI/Turn_W_2.popup()
				return
			rpc_id(1, "turn_update", "turn_final", "")
		else:
			rpc_id(1, "turn_update", "turn_zaebal", "")
		)
	
	$USER/UI/Turn_W_2/Box/Margin/Box/A_player.pressed.connect(func():
		rpc_id(1, "turn_update", "turn_final", false)
		$USER/UI/Turn_W_2.hide()
		)
	$USER/UI/Turn_W_2/Box/Margin/Box/B_player.pressed.connect(func():
		rpc_id(1, "turn_update", "turn_final", true)
		$USER/UI/Turn_W_2.hide()
		)

func kazna():
	$USER/UI/Kazna_b.pressed.connect(kazna_nx.bind("open"))
	$USER/UI/Kazna_b.mouse_entered.connect(kazna_nx.bind("entered"))
	$USER/UI/Kazna_b.mouse_exited.connect(kazna_nx.bind("exited"))
	$USER/UI/Info_W.close_requested.connect(close_window.bind("info"))
	$USER/UI/Kazna_W.close_requested.connect(close_window.bind("kazna"))
	$USER/UI/Info_W.focus_exited.connect(close_window.bind("info"))
	$USER/UI/Kazna_W.focus_exited.connect(close_window.bind("kazna"))
	await get_tree().create_timer(1.0).timeout
	for option in $USER/UI/Kazna_W/Magaz/VBox/Options.get_children():
		option.get_node("Adept/Fon").add_theme_stylebox_override("panel", preload("res://visual/material/market/fon_flat.tres"))
		option.get_node("Fanat/Fon").add_theme_stylebox_override("panel", preload("res://visual/material/market/fon_flat.tres"))
		
		option.get_node("Adept/Button").pressed.connect(buy.bind(option.name))
		option.get_node("Fanat/Button").pressed.connect(buy.bind(option.name+"_fan"))
		option.get_node("Adept/Button").mouse_entered.connect(func(): option.get_node("Adept/Fon").add_theme_stylebox_override("panel", object["fon_flat_2"]))
		option.get_node("Fanat/Button").mouse_entered.connect(func(): option.get_node("Fanat/Fon").add_theme_stylebox_override("panel", object["fon_flat_2"]))
		option.get_node("Adept/Button").mouse_exited.connect(func(): option.get_node("Adept/Fon").add_theme_stylebox_override("panel", object["fon_flat_1"]))
		option.get_node("Fanat/Button").mouse_exited.connect(func(): option.get_node("Fanat/Fon").add_theme_stylebox_override("panel", object["fon_flat_1"]))
	$USER/UI/Kazna_W/Magaz/VBox/Info/Info_button.pressed.connect(func(): $USER/UI/Info_W.popup())

func kazna_nx(nx):
	if nx == "entered":
		kazna_ico_select += 1
		$USER/UI/Kazna_b/Kazna.texture = kazna_ico[kazna_ico_select]
	elif nx == "exited":
		kazna_ico_select -= 1
		$USER/UI/Kazna_b/Kazna.texture = kazna_ico[kazna_ico_select]
	elif nx == "open":
		action_cansel()
		$USER/UI/Kazna_W.popup()

func close_window(window):
	match window:
		"info" : $USER/UI/Info_W.hide()
		"kazna" : $USER/UI/Kazna_W.hide()

func rotate_buttons():
	$USER/UI/fig_panel/fig_options/rotate_activ.pressed.connect(
		func():
			if flag["you_turn"] and have_tusk > 0 :
				have_tusk -= 1
				rotate()
				flag["rotate"] = true
			)
	
	
	$USER/UI/fig_panel/rotate/rot_left.pressed.connect(func(): gex["select"].rotate_y(deg_to_rad(-60)))
	$USER/UI/fig_panel/rotate/rot_right.pressed.connect(func(): gex["select"].rotate_y(deg_to_rad(60)))
	$USER/UI/fig_panel/rotate/rot_aceppt.pressed.connect(
		func():
			$USER/UI/fig_panel/fig_options.visible = true
			$USER/UI/fig_panel/rotate.visible = false
			var rotate_set = gex["select"].rotation_degrees.y
			rpc("S_rotate", gex["select"].get_path(), rotate_set)
			)

func list_files_in_directory(path):
	var files = []
	var dir = DirAccess.open(path)
	if dir == null:
		print("Ошибка открытия папки: ", path)
		return files
	
	dir.list_dir_begin()  # начинаем перечисление
	while true:
		var file_name = dir.get_next()
		if file_name == "":
			break  # конец списка
		# Пропускаем системные папки "." и ".."
		if file_name == "." or file_name == "..":
			continue
		# Проверяем, является ли это файлом (не папкой)
		if not dir.current_is_dir():
			files.append(file_name)
	dir.list_dir_end()
	return files

#endregion

#region gex_func
func gex_entered(gex_signal):
	if flag["hard_work"] or flag["chat_focus"]:
		return
	if gex_signal.is_in_group(C.USERNAME):
		gex_signal.position.y = 0.05
	buy_gex(gex_signal, "entered")

func gex_exited(gex_signal):
	#if flag["hard_work"] or flag["chat_focus"]:
		#return
	if gex_signal.global_position != gex["effect_select"].global_position:
		gex_signal.position.y = 0.0
	buy_gex(gex_signal, "exited")

func gex_pressed(gex_signal):
	if flag["gex_check"]:
		print(gex_signal, " Группы: ", str(gex_signal.get_groups()))
	if flag["hard_work"] or flag["chat_focus"] or !flag["you_turn"] or have_tusk == 0 or flag["rotate"]:
		return
	
	if gex["select"]:
		gex["select"].position.y = 0.0
	
	if flag["go"]:
		if gex_signal.get_node_or_null("pipe_go") and have_tusk:
			if flag["king_alive"]:
				if check_lvl(gex_signal.get_parent().get_name()) - check_lvl(gex["select"].get_parent().get_name()) == 1:
					have_tusk -= 2
				else:
					have_tusk -= 1
			else:
				have_tusk -= 2
			rpc_id(1, "S_go", gex_signal.get_path(), gex["select"].get_path(), C.USERNAME)
			action_cansel()
			return
		if gex_signal.get_node_or_null("pipe_attack") and have_tusk == 2:
			have_tusk -= 2
			rpc_id(1, "S_attack", gex_signal.get_path(), gex["select"].get_path(), C.USERNAME)
			action_cansel()
			return
	
	elif flag["buy"]:
		if flag["buy_ok"] and have_tusk:
			if flag["king_alive"] and gex["buy_ghost"].get_meta("fig_buy_name") == "peshk":
				var lvl_spawn = 0
				for g_r in gex_signal.get_overlapping_areas():
					if g_r.name == "attack" and g_r.get_parent().get_parent().is_in_group(C.USERNAME):
						if check_lvl(g_r.get_parent().get_parent().get_parent().get_name()) > lvl_spawn:
							lvl_spawn = check_lvl(g_r.get_parent().get_parent().get_parent().get_name())
				if check_lvl(gex_signal.get_parent().get_name()) - lvl_spawn == 1:
					have_tusk -= 2
				else:
					have_tusk -= 1
			else:
				have_tusk -= 1
			rpc_id(1, "S_buy", gex_signal.get_path(), gex["buy_ghost"].get_meta("fig_buy_name"), C.USERNAME)
			action_cansel()
			return
	
	action_cansel()
	
	if gex_signal.is_in_group(C.USERNAME) and gex_signal != gex["select"]:
		gex["select"] = gex_signal
		gex["effect_select"].global_position = gex_signal.global_position
		go()


func buy_gex(gex_signal, enorex):
	if !flag["buy"] or gex["buy_ghost"] == null:
		return
	
	#flag["hard_work"] = true
	
	if enorex == "exited":
		for fnk in figura_parametr.keys():
			if gex_signal.is_in_group(fnk):
				gex_signal.get_node(fnk).visible = true
		return
	
	var meta_name = gex["buy_ghost"].get_meta("fig_buy_name")
	flag["buy_ok"] = false
	gex["buy_ghost"].global_position = gex_signal.global_position
	
	if meta_name == "peshk" :
		for g in gex_signal.get_groups():
			if g.ends_with("_power"):
				if g == str(C.USERNAME+"_power"):
					flag["buy_ok"] = true
				if g != str(C.USERNAME+"_power"):
					flag["buy_ok"] = false
					break
		for fp in figura_parametr.keys():
			for g in gex_signal.get_groups():
				if fp == g:
					flag["buy_ok"] = false
					break
	else:
		flag["buy_ok"] = true
		if !(gex_signal.is_in_group(figura_parametr[meta_name][4]) and gex_signal.is_in_group(C.USERNAME)):
			flag["buy_ok"] = false
	
	if flag["buy_ok"]:
		gex["buy_ghost"].get_node("mesh").material_override = material["buy_good_m"]
	else:
		gex["buy_ghost"].get_node("mesh").material_override = material["buy_bad_m"]
	
	for fnk in figura_parametr.keys():
		if gex_signal.is_in_group(fnk):
			gex_signal.get_node(fnk).visible = false
	
	flag["hard_work"] = false
#endregion

#region turn
func go():
	if flag["hard_work"]:
		return
	flag["hard_work"] = true
	flag["go"] = true
	for w in walk.keys():
		walk[w] = []
	
	$USER/UI/fig_panel/fig_options.visible = true
	for f in figura_parametr.keys():
		if gex["select"].is_in_group(f):
			if f.ends_with("_fan"):
				$USER/UI/fig_panel/fig_options/Sep.visible = true
				match f:
					"kon_fan" : $USER/UI/fig_panel/fig_options/fanat_kon_bax.visible = true
					"slon_fan" : $USER/UI/fig_panel/fig_options/fanat_slon_krest.visible = true
					"lada_fan" : $USER/UI/fig_panel/fig_options/fanat_yaderka_buy.visible = true
					"lada_fan_ready" : $USER/UI/fig_panel/fig_options/fanat_yaderka_fire.visible = true
	
	
	var lvl_start = check_lvl(gex["select"].get_parent().get_name())
	var speed: int = check_speed()
	if long_event == "navod":
		speed = 1
	var ring := 0
	var walk_go_copy := []
	var walk_check = object["walk_check"].instantiate()
	walk_check.name = "walk_check"
	
	while speed > 0 :
		var check_walk_area
		
		if ring == 0:
			gex["select"].add_child(walk_check)
			await get_tree().process_frame
			await get_tree().physics_frame
			check_walk_area = gex["select"].get_node("walk_check").get_overlapping_areas()
			check_area(check_walk_area, lvl_start)
		else:
			if walk["go"].size() > 0:
				walk_go_copy = walk["go"].duplicate()
				for wgc in walk_go_copy:
					walk_check.global_position = wgc.global_position
					await get_tree().process_frame
					await get_tree().physics_frame
					check_walk_area = gex["select"].get_node("walk_check").get_overlapping_areas()
					check_area(check_walk_area, lvl_start)
		speed -= 1
		ring += 1
	
	await get_tree().process_frame
	await get_tree().physics_frame
	if gex["select"].has_node("walk_check"):
		gex["select"].get_node("walk_check").queue_free()
		await get_tree().process_frame
		await get_tree().physics_frame
	
	if walk["go"].size() > 0:
		for wg in walk["go"]:
			var pipe_go = object["pipe_go"].instantiate()
			pipe_go.name = "pipe_go"
			if !wg.has_node("pipe_go"):
				wg.add_child(pipe_go)
	
	if walk["attack"].size() > 0:
		for wa in walk["attack"]:
			var pipe_attack = object["pipe_attack"].instantiate()
			pipe_attack.name = "pipe_attack"
			if !wa.has_node("pipe_attack"):
				wa.add_child(pipe_attack)
	
	flag["hard_work"] = false

func buy(figura_buy_name):
	if !flag["you_turn"] or players_user[multiplayer.get_unique_id()]["kazna"] < figura_parametr[figura_buy_name][2] or have_tusk == 0:
		return
	if flag["hard_work"]:
		return
	if long_event == "war":
		if figura_buy_name != "peshk":
			if !figura_buy_name.ends_with("_fan"):
				return
	if long_event == "gomo":
		if figura_buy_name == "peshk":
			return
	flag["hard_work"] = true
	flag["buy"] = true
	
	$USER/UI/Kazna_W.hide()
	gex["buy_ghost"] = figura[figura_buy_name].instantiate()
	gex["buy_ghost"].name = "buy_ghost"
	add_child(gex["buy_ghost"])
	await get_tree().process_frame
	gex["buy_ghost"].set_meta("fig_buy_name", figura_buy_name)
	flag["hard_work"] = false

func rotate():
	gex["base_rotate"] = gex["select"].rotation_degrees.y
	gex["effect_select"].global_position = gex["select"].global_position
	gex["effect_rotate"].global_position = gex["select"].global_position
	$USER/UI/fig_panel/fig_options.visible = false
	$USER/UI/fig_panel/rotate.visible = true




func action_cansel():
	if flag["hard_work"]:
		while flag["hard_work"]:
			await get_tree().process_frame
	flag["hard_work"] = true
	
	gex["effect_select"].global_position = gex["effect_holder"].global_position
	gex["effect_rotate"].global_position = gex["effect_holder"].global_position
	gex["base_rotate"] = 0.0
	gex["select"] = null
	
	for f in action_flag:
		flag[f] = false
	
	for w in walk.keys():
		if walk[w].size() > 0:
			for w2 in walk[w]:
				var pipes = TABLE.find_children("pipe_"+w, "", true, false)
				for p in pipes:
					p.queue_free()
		walk[w] = []
	
	if gex["buy_ghost"]:
		gex["buy_ghost"].queue_free()
	flag["buy_ok"] = false
	
	$USER/UI/fig_panel/fig_options.visible = false
	$USER/UI/fig_panel/rotate.visible = false
	
	$USER/UI/fig_panel/fig_options/Sep.visible = false
	$USER/UI/fig_panel/fig_options/fanat_kon_bax.visible = false
	$USER/UI/fig_panel/fig_options/fanat_slon_krest.visible = false
	$USER/UI/fig_panel/fig_options/fanat_yaderka_buy.visible = false
	$USER/UI/fig_panel/fig_options/fanat_yaderka_fire.visible = false
	
	
	
	flag["hard_work"] = false

func check_lvl(lvl):
	match lvl:
		"A" : return(3)
		"B" : return(2)
		_ : return(1)

func check_speed():
	for fp in figura_parametr.keys():
		if gex["select"].is_in_group(fp):
			return figura_parametr[fp][0]

func check_area(check_walk_area, lvl_start):
	for ck in check_walk_area:
		var gex_clear := true
		for fp in figura_parametr.keys():
			if ck.is_in_group(fp):
				gex_clear = false
				for pu in players_user.keys():
					if ck.is_in_group(players_user[pu]["username"]) and !ck.is_in_group(C.USERNAME) and ck.is_in_group(C.USERNAME+"_power"):
						walk["attack"].append(ck)
						break
		
		if gex_clear:
			if !walk["go"].has(ck) and (check_lvl(ck.get_parent().get_name()) - lvl_start) < 2:
				if check_lvl(ck.get_parent().get_name()) - lvl_start == 1:
					if have_tusk == 2:
						walk["go"].append(ck)
				else:
					walk["go"].append(ck)

func pick_first_turn():
	flag["first_turn"] = true
	if active_user.size() == 0:
		var messege = "\n"+"[color=green]"+"НЕТ ИГРОКОВ"+"[/color]"
		rpc("send_chat", messege)
		return
	first_turn_name = active_user.pick_random()
	active_user.erase(first_turn_name)
	active_user.insert(0, first_turn_name)


func pick_koloda():
	var karta = koloda[0].resource_path.get_file().get_basename()
	koloda.remove_at(0)
	print("КАРТА: ", karta)
	if flag["rat_alive"]:
		print("КРЫСА!")
		return("")
	match karta:
		"бубны-засуха" : 
			long_event = "zasuha"
		"бубны-землетрясение" : 
			for pu in players_user.keys():
				players_user[pu]["kazna"] = 0
			rpc("kazna_update", players_user)
		"бубны-наводнение" :
			long_event = "navod"
		"бубны-пожар" :
			players_user[last_turn_player]["kazna"] = 0
		"бубны-пожар-2" :
			players_user[last_turn_player]["kazna"] = 0
		"бубны-пожар-3" :
			players_user[last_turn_player]["kazna"] = 0
		"кр-пики-бык" :
			print("здох король, крыса привет")
			for lf in list_figur.keys():
				for f in list_figur[lf]:
					if f == "king":
						for up in players_user.keys():
							if lf == players_user[up]["username"] and players_user[up]["king"] == "3":
								await event("king_kill", players_user[up])
								event("rat_spawn", players_user[up])
								break
						
		"кр-пики-дракон" :
			print("здох король, крыса привет")
			for lf in list_figur.keys():
				for f in list_figur[lf]:
					if f == "king":
						for up in players_user.keys():
							if lf == players_user[up]["username"] and players_user[up]["king"] == "4":
								await event("king_kill", players_user[up])
								event("rat_spawn", players_user[up])
								break
						
		"кр-пики-лев" :
			print("здох король, крыса привет")
			for lf in list_figur.keys():
				for f in list_figur[lf]:
					if f == "king":
						for up in players_user.keys():
							if lf == players_user[up]["username"] and players_user[up]["king"] == "7":
								await event("king_kill", players_user[up])
								event("rat_spawn", players_user[up])
								break
						
		"кр-пики-медведь" :
			print("здох король, крыса привет")
			for lf in list_figur.keys():
				for f in list_figur[lf]:
					if f == "king":
						for up in players_user.keys():
							if lf == players_user[up]["username"] and players_user[up]["king"] == "2":
								await event("king_kill", players_user[up])
								event("rat_spawn", players_user[up])
								break
						
		"кр-пики-орёл" :
			print("здох король, крыса привет")
			for lf in list_figur.keys():
				for f in list_figur[lf]:
					if f == "king":
						for up in players_user.keys():
							if lf == players_user[up]["username"] and players_user[up]["king"] == "5":
								await event("king_kill", players_user[up])
								event("rat_spawn", players_user[up])
								break
						
		"кр-пики-слон" :
			print("здох король, крыса привет")
			for lf in list_figur.keys():
				for f in list_figur[lf]:
					if f == "king":
						for up in players_user.keys():
							if lf == players_user[up]["username"] and players_user[up]["king"] == "6":
								await event("king_kill", players_user[up])
								event("rat_spawn", players_user[up])
								break
						
		"кр-червы-бык" :
			pass
		"кр-червы-дракон" :
			pass
		"кр-червы-лев" :
			pass
		"кр-червы-медведь" : 
			pass
		"кр-червы-орёл" :
			pass
		"кр-червы-слон" :
			pass
		"трефы-алкоголь" :
			long_event = "alkogol"
		"трефы-вакцины" :
			long_event = "vaccine"
		"трефы-война" :
			long_event = "war"
		"трефы-враги" : 
			long_event = "enemy"
		"трефы-гомо" :
			long_event = "gomo"
		"трефы-религия" :
			long_event = "religion"
		"чер-пики-бык" :
			pass
		"чер-пики-дракон" :
			pass
		"чер-пики-лев" :
			pass
		"чер-пики-медведь" :
			pass
		"чер-пики-орёл" :
			pass
		"чер-пики-слон" :
			pass
		"чер-червы-бык" : 
			print("здох король")
			for lf in list_figur.keys():
				for f in list_figur[lf]:
					if f == "king":
						for up in players_user.keys():
							if lf == players_user[up]["username"] and players_user[up]["king"] == "3":
								await event("king_kill", players_user[up])
								break
		"чер-червы-дракон" : 
			print("здох король")
			for lf in list_figur.keys():
				for f in list_figur[lf]:
					if f == "king":
						for up in players_user.keys():
							if lf == players_user[up]["username"] and players_user[up]["king"] == "4":
								await event("king_kill", players_user[up])
								break
		"чер-червы-лев" : 
			print("здох король")
			for lf in list_figur.keys():
				for f in list_figur[lf]:
					if f == "king":
						for up in players_user.keys():
							if lf == players_user[up]["username"] and players_user[up]["king"] == "7":
								await event("king_kill", players_user[up])
								break
		"чер-червы-медведь" :
			print("здох король")
			for lf in list_figur.keys():
				for f in list_figur[lf]:
					if f == "king":
						for up in players_user.keys():
							if lf == players_user[up]["username"] and players_user[up]["king"] == "2":
								await event("king_kill", players_user[up])
								break
		"чер-червы-орёл" :
			print("здох король")
			for lf in list_figur.keys():
				for f in list_figur[lf]:
					if f == "king":
						for up in players_user.keys():
							if lf == players_user[up]["username"] and players_user[up]["king"] == "5":
								await event("king_kill", players_user[up])
								break
		"чер-червы-слон" :
			print("здох король, крыса привет")
			for lf in list_figur.keys():
				for f in list_figur[lf]:
					if f == "king":
						for up in players_user.keys():
							if lf == players_user[up]["username"] and players_user[up]["king"] == "6":
								await event("king_kill", players_user[up])
								break
		
		
		
		_: karta = ""
	
	
	
	print("Длинный евент: ", long_event)
	rpc("long_event_update", long_event)
	if karta != "":
		return(karta)
	else:
		return("")


func event(event_name, info):
	if flag["hard_work"]:
		while flag["hard_work"]:
			await get_tree().process_frame
	
	flag["event"] = true
	match event_name:
		"rat" :
			if !flag["rat_alive"]:
				return
			pass
		"rat_spawn" :
			flag["rat_alive"] = true
		"king_kill" :
			var allgex = TABLE.find_children("GEX*", "", true, false)
			for g in allgex:
				if g.is_in_group("king") and g.is_in_group(info["username"]):
					rpc("S_kill", g.get_path())
		"nuke_activate" :
			flag["nuke"] = true
			$ENVIRONMENT/nuke_light.visible = true
		
		_ : pass
	
	
	flag["event"] = false



func kazna_dodep(user, count):
	players_user[user]["kazna"] += count

func kazna_dodep_turn():
	var staray_kazna = players_user.duplicate(true)
	flag["hard_work"] = true
	if long_event != "zasuha":
		for pu in players_user.keys():
			if players_user[pu]["king_status"]:
				players_user[pu]["kazna"] += players_user[pu]["kazna_power"] 
				for lf in list_figur.keys():
					if players_user[pu]["username"] == lf:
						for f in list_figur[lf]:
							if f == "peshk_fan":
								players_user[pu]["kazna"] += 1
			else:
				players_user[pu]["kazna"] += list_figur[players_user[pu]["username"]].size()
	else:
		for pu in players_user.keys():
			players_user[pu]["kazna"] += list_figur[players_user[pu]["username"]].size()
	rpc("kazna_update", players_user)
	
	for pu in players_user.keys():
		for sk in staray_kazna.keys():
			if pu == sk:
				#print(str(players_user[pu]["kazna"]), " and ", str(staray_kazna[sk]["kazna"]))
				var dodep = int(players_user[pu]["kazna"]) - int(staray_kazna[sk]["kazna"])
				var text = "\n"+"[color=green]"+"Игрок: "+str(players_user[pu]["username"])+" получил "+str(dodep)+" монет"+"[/color]"
				rpc("send_chat", text)
	
	flag["hard_work"] = false




func nucklear_activate():
	pass





#endregion





















































































































































































#
