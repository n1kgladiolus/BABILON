extends Node

var NET
var RUN
var GAME
var MENU

var Curent_Cam: Camera3D

var base_path = OS.get_executable_path().get_base_dir()
var SAVE_PATH = base_path.path_join("client_local_logpass.tres")
var logpass: client_local_logpass
var SETTINGS
var controls_data

var user: Array[AccData] = []
var avatar_user := {}


var log_in_data: Dictionary[String, String] = {
	"USERNAME" : "",
	"PASSWORD" : "",
	"VERSION" : ""
	}

@export var flag: Dictionary[String, bool] = {
	"debug_cam" : false,
	"in_menu" : false,
	"in_game" : false,
	"in_lobby" : false,
	"server_connect" : false,
	"lobby_update" : false,
	"lobby_leader" : false,
	"cam_game_block" : true,
	}

var command_list: Dictionary = {
	"lobby_connect" : lobby_connect,
	"user_list_update" : user_list_update,
	"update_avatar" : update_avatar,
	}


func _ready() -> void:
	NET = R.NET
	if has_node("/root/RUN"):
		RUN = get_node("/root/RUN")
		RUN.add_child(preload("res://scn/AUDIO.tscn").instantiate())
	if RUN:
		conn_signal()
	
	if ResourceLoader.exists(SAVE_PATH):
		logpass = ResourceLoader.load(SAVE_PATH) as client_local_logpass
		log_in_data["USERNAME"] = logpass.USERNAME
		log_in_data["PASSWORD"] = logpass.PASSWORD
		SETTINGS = logpass.SETTINGS
		controls_data = logpass.controls_data
		logpass.apply_to_input_map()
	else:
		logpass = client_local_logpass.new()
		save_client_local_logpass()
	
	
	if RUN and !RUN.has_node("MENU"):
		RUN.add_child(preload("res://scn/MENU.tscn").instantiate())
		await get_tree().process_frame
		if !RUN.has_node("MENU"):
			printerr("MENU НЕ НАЙДЕНО")
		MENU = RUN.get_node("MENU")
		await get_tree().process_frame
		Curent_Cam = MENU.get_node("Menu_cam")
	
	cht_start()


func _process(delta: float) -> void:
	pass

func _input(event):
	if event.is_action_pressed("debug_cam"):
		debug_cam()
	if event.is_action_pressed("ESC") and flag["in_game"]:
		if MENU.get_node("UI_MENU").visible == false:
			flag["cam_game_block"] = true
			MENU.get_node("UI_MENU").visible = true
		else:
			flag["cam_game_block"] = false
			MENU.get_node("UI_MENU").visible = false

func command(data: Array):
	if data.size() < 1:
		return
	if data[0] in command_list:
		command_list[data[0]].call(data)
	if RUN.has_node("MENU"):
		if data[0] in RUN.get_node("MENU").command_list:
			RUN.get_node("MENU").command_list[data[0]].call(data)
	if RUN.has_node("GAME"):
		if data[0] in RUN.get_node("GAME").command_list:
			RUN.get_node("GAME").command_list[data[0]].call(data)

func cht_start():
	var cmd_phase = func(phase: String):
		if MENU and MENU.has_node("World"):
			MENU.get_node("World/environment").phase_set(phase)
	LimboConsole.register_command(cmd_phase, "phase_set", "Меняет время суток: day, evening, night, morning")
	LimboConsole.add_argument_autocomplete_source("phase_set", 0, func()->Array:
		return ["day", "evening", "night", "morning"])
	
	
	LimboConsole.register_command(func(port):send_ms(["cht", "connect", port]), "connect", "Подключение к лобби")

func send_ms(data: Array):
	if NET.has_node("net_main"):
		NET.get_node("net_main").to_server.rpc_id(1, data)

func send_gs(data: Array):
	if NET.has_node("net_game"):
		NET.get_node("net_game").to_server.rpc_id(1, data)

func save_client_local_logpass():
	ResourceSaver.save(logpass, SAVE_PATH)

func debug_cam():
	if !flag["debug_cam"]:
		print("debug_cam active")
		flag["debug_cam"] = true
		get_tree().root.add_child((preload("res://addons/free_cam/super_cam_2.tscn")).instantiate())
		await get_tree().create_timer(1).timeout
		if get_tree().root.has_node("debug_cam"):
			get_tree().root.get_node("debug_cam").current = true
	else:
		get_tree().root.get_node("debug_cam").queue_free()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		flag["debug_cam"] = false
		if Curent_Cam:
			Curent_Cam.current = true

func conn_signal():
	NET.get_node("net_main").main_connected.connect(func():
		pass
		)
	NET.get_node("net_main").main_disconnected.connect(func():
		pass
		)
	
	NET.get_node("net_game").game_connected.connect(func():
		flag["in_lobby"] = true
		#flag["in_game"] = false
		NET.get_node("net_voice").set_my_peer_id(NET.get_node("net_game").get_my_id())
		#if !RUN.has_node("LOBBY"):
			#RUN.add_child(preload("res://scn/LOBBY.tscn").instantiate())
		)
	NET.get_node("net_game").game_disconnected.connect(func():
		flag["in_lobby"] = false
		flag["in_game"] = false
		lobby_disconnect()
		)
	
	NET.get_node("net_voice").voice_connected.connect(func():
		NET.get_node("net_voice").set_my_peer_id(NET.get_node("net_game").get_my_id())
		)
	NET.get_node("net_voice").voice_disconnected.connect(func():
		pass
		)



func user_list_update(data):
	if data.size() < 2:
		return
	var serialized = data[1]
	user.clear()
	for d in serialized:
		user.append(AccData.from_dict(d))
	RUN.get_node("MENU").players_list_update()
	print("Получено пользователей: ", user.size())


func update_avatar(data):
	if data.size() < 3:
		#print("ava data < 3")
		return
	var username = data[1]
	var avatar_b64 = data[2]
	for u in user:
		if avatar_b64 == null:
			RUN.get_node("MENU").on_avatar_updated(username, null)
		if u.USERNAME == username:
			u.avatar = AccData.avatar_from_base64(avatar_b64)
			RUN.get_node("MENU").on_avatar_updated(username, u.avatar)
			break



func send_avatar_to_server(avatar_texture):
	if !avatar_texture:
		return
	var img = avatar_texture.get_image()
	var png_buffer = img.save_png_to_buffer()
	var b64 = Marshalls.raw_to_base64(png_buffer)
	var data = ["set_avatar", log_in_data["USERNAME"], b64]
	send_ms(data)


func lobby_connect(data):
	if data.size()<2:
		return
	var port = data[1]
	if R.debag_local:
		NET.get_node("net_game").setup("client", {"url": "ws://127.0.0.1:"+str(port)})
		voice_reconnect({"url": "ws://127.0.0.1:"+str(port+1)})
		#NET.get_node("net_voice").setup("client", {"url": "ws://127.0.0.1:"+str(port+1)})
	else:
		NET.get_node("net_game").setup("client", {"url": "ws://188.168.138.144:"+str(port)})
		voice_reconnect({"url": "ws://188.168.138.144:"+str(port+1)})
		#NET.get_node("net_voice").setup("client", {"url": "ws://188.168.138.144:"+str(port+1)})
	
	RUN.get_node("MENU").lobby_in(data)
	await get_tree().create_timer(1).timeout 
	send_gs(["Hi", log_in_data["USERNAME"]])

func voice_reconnect(adress):
	print("Voice reconnect...")
	NET.get_node("net_voice").setup("client", adress)

func lobby_disconnect():
	print("Пипец, чет вылетело из лобби")
	RUN.get_node("MENU").lobby_out()
























#
