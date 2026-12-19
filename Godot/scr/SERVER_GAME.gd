extends Node

var NET
var RUN
var GAME
var MENU

var lobby_leader
var lobby_leader_id

var count_user := 0

var status := ""

var users: Dictionary = {}
var lobby_param: Dictionary = {
	"mode_game" : 0,
	"mode_players" : 0,
	"map" : 0,
	"koloda" : 6,
	"bots" : 0,
	}

var command_list: Dictionary = {
	"Hi" : join_hi,
	"lobby_param_update" : lobby_param_update,
	"lobby_user_setup_update" : lobby_user_setup_update,
	"START" : START,
	}

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var port
	for a in args:
		if a.begins_with("--port="):
			port = a.get_slice("=", 1).to_int()
		if a.begins_with("--lobby_leader="):
			lobby_leader = a.get_slice("=", 1)
	NET = R.NET
	if has_node("/root/RUN"):
		RUN = get_node("/root/RUN")
	else:
		get_tree().quit()
	var dead_timer = Timer.new()
	dead_timer.name = "dead_timer"
	dead_timer.wait_time = 60
	dead_timer.one_shot = false
	dead_timer.autostart = true
	dead_timer.timeout.connect(func():
		if count_user == 0:
			print("игроков нет, пiздец")
			send_main_server(["lobby_update", "goodbay", ""])
			get_tree().quit()
		)
	await get_tree().process_frame
	RUN.add_child(dead_timer)
	
	NET.get_node("net_game").peer_connected.connect(func(id):
		count_user += 1
		send_main_server(["lobby_update", "count_user", count_user])
		)
	NET.get_node("net_game").peer_disconnected.connect(func(id):
		count_user -= 1
		users.erase(id)
		in_lobby_update()
		send_main_server(["lobby_update", "count_user", count_user])
		)
	
	var main = NET.get_node("net_main")
	if not main.is_connected_to_main():
		await main.main_connected
	var data = ["lobby_start_ok", port]
	send_main_server(data)

func _process(delta: float) -> void:
	pass

func send_main_server(data: Array):
	if R.NET.has_node("net_main"):
		R.NET.get_node("net_main").to_server.rpc_id(1, data)

func send_all(data: Array):
	if R.NET.has_node("net_game"):
		R.NET.get_node("net_game").from_server.rpc(data)

func send_id(id, data: Array):
	if R.NET.has_node("net_game"):
		R.NET.get_node("net_game").from_server.rpc_id(id, data)

func command(sender_id: int, data: Array):
	if data.size() < 1:
		print("пакет мал")
		return
	if data[0] in command_list:
		command_list[data[0]].call(sender_id, data)
	if RUN.has_node("GAME"):
		if data[0] in RUN.get_node("GAME").command_list:
			RUN.get_node("GAME").command_list[data[0]].call(data)
	else:
		print("Нет такой команды")


func join_hi(sender_id, data):
	if data.size() < 2:
		return
	if !users.has(sender_id):
		users[sender_id] = {}
	users[sender_id]["USERNAME"] = data[1]
	users[sender_id]["KING"] = 0
	users[sender_id]["SPAWN"] = 0
	if data[1] == lobby_leader:
		lobby_leader_id = sender_id
		send_id(sender_id, ["you_lobby_leader", true])
	
	in_lobby_update()
	

func in_lobby_update():
	send_all(["in_lobby_update", users, lobby_param])


func lobby_param_update(sender_id, data):
	if data.size() < 2:
		return
	lobby_param[data[1]] = data[2]
	if data[1] == "mode_game" and data[2] == 0:
		lobby_param["map"] = 0
		lobby_param["koloda"] = 6
		lobby_param["bots"] = 0
	if data[1] == "mode_players":
		match data[2]:
			0 :
				for u in users:
					users[u]["KING"] = 7
					users[u]["SPAWN"] = 7
			3 :
				for u in users:
					users[u]["KING"] = 7
			4 :
				for u in users:
					users[u]["SPAWN"] = 7
	in_lobby_update()

func lobby_user_setup_update(sender_id, data):
	if data.size() < 3:
		return
	if data[1] == "ME":
		data[1] = sender_id
	if int(data[1]) == 0:
		return
	users[int(data[1])][data[2]] = data[3]
	in_lobby_update()



func START(sender_id, data):
	rand_king()
	rand_spawn()
	in_lobby_update()
	if check_coop():
		send_id(lobby_leader_id, ["coop_error"])
		return
	status = "START"
	send_main_server(["lobby_update", "START", [users, lobby_param]])
	RUN.add_child(preload("res://scn/GAME.tscn").instantiate())
	await get_tree().process_frame
	if !RUN.has_node("GAME"):
		print("Ошибка загрузки мира")
		return
	GAME = RUN.get_node("GAME")
	match lobby_param["map"]:
		0 : GAME.add_child(preload("res://scn/world_lvl/classic/World.tscn").instantiate())
		1 : GAME.add_child(preload("res://scn/world_lvl/duel/World.tscn").instantiate())
	await get_tree().process_frame
	GAME.start()


func rand_king():
	var king_use = []
	var king_no_use = []
	var user_rand = []
	for u in users:
		if users[u]["KING"] == 7:
			user_rand.append(u)
		elif users[u]["KING"] == 0:
				pass
		else:
			if king_use.has(users[u]["KING"]):
				users[u]["KING"] = 0
			king_use.append(users[u]["KING"])
	
	for i in range(2, 8):
		if not i in king_use:
			king_no_use.append(i)
	king_no_use.shuffle()
	
	for u in user_rand:
		if king_no_use.is_empty():
			users[u]["KING"] = 0
			continue
		users[u]["KING"] = king_no_use.pop_back()

func rand_spawn():
	var spawn_use = []
	var spawn_no_use = []
	var user_rand = []
	for u in users:
		if users[u]["SPAWN"] == 7:
			user_rand.append(u)
		elif users[u]["SPAWN"] == 0:
				pass
		else:
			if spawn_use.has(users[u]["SPAWN"]):
				users[u]["SPAWN"] = 0
			spawn_use.append(users[u]["SPAWN"])
	
	for i in range(2, 8):
		if not i in spawn_use:
			spawn_no_use.append(i)
	spawn_no_use.shuffle()
	
	for u in user_rand:
		if spawn_no_use.is_empty():
			users[u]["SPAWN"] = 0
			continue
		users[u]["SPAWN"] = spawn_no_use.pop_back()

func check_coop():
	var spawn = []
	var king = []
	
	for u in users:
		if users[u]["spawn"] != 0:
			spawn.append(users[u]["spawn"])
		if users[u]["king"] != 0:
			king.append(users[u]["king"])
	
	if has_duplicates(spawn):
		return true
	if has_duplicates(king):
		return true

func has_duplicates(arr) -> bool:
	var count = {}
	for item in arr:
		if count.has(item):
			return true
		else:
			count[item] = 1
	return false

func sync_game():
	pass














































#
