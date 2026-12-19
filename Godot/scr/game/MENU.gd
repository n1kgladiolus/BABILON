extends Node

@onready var NodeL: Dictionary[String, Node] = {
	"UI" : $UI_MENU,
	"Zanaves" : $Zanaves/SubViewport/World_dop,
	
	"left_p" : $UI_MENU/left,
	"right_p" : $UI_MENU/right,
	
	"lg_username" : $UI_MENU/left/cnt/lg_username,
	"lg_pass" : $UI_MENU/left/cnt/lg_pass,
	"lg_button" : $UI_MENU/left/cnt/lg_button,
	"log_in_errors" : $UI_MENU/left/cnt/log_in_errors,
	"lobby_in_b" : $UI_MENU/left/cnt/lobby_in,
	"lobby_list_b" : $UI_MENU/left/cnt/lobby_list,
	"profile_b" : $UI_MENU/left/cnt/profile,
	"settings_b" : $UI_MENU/left/cnt/settings,
	"autors_b" : $UI_MENU/left/cnt/autors,
	"rules_b" : $UI_MENU/left/cnt/rules,
	"exit_b" : $UI_MENU/left/cnt/exit,
	
	"lobby_in_w" : $UI_MENU/right/back/lobby_in,
	"lobby_list_w" : $UI_MENU/right/back/lobby_list,
	"profile_w" : $UI_MENU/right/back/profile,
	"settings_w" : $UI_MENU/right/back/settings,
	"autors_w" : $UI_MENU/right/back/autors,
	"rules_w" : $UI_MENU/right/back/rules,
	
	"world" : $World,
	"menu_cam" : $Menu_cam,
	"popup_panel" : $PopupPanel,
	"ava_dialog" : $AvaDialog,
	
	"lobby_tree" : $UI_MENU/right/back/lobby_list/VBoxContainer/MarginContainer/List,
	"lobby_create_button" : $UI_MENU/right/back/lobby_list/VBoxContainer/MarginContainer2/Create/lobby_create_button,
	"lobby_create_name" : $UI_MENU/right/back/lobby_list/VBoxContainer/MarginContainer2/Create/lobby_name,
	"lobby_create_pass" : $UI_MENU/right/back/lobby_list/VBoxContainer/MarginContainer2/Create/lobby_pass,
	
	"mic" : $UI_MENU/right/back/settings/HBoxContainer/VBoxContainer/mic,
	"devace" : $UI_MENU/right/back/settings/HBoxContainer/VBoxContainer/use_devace,
	"ptt" : $UI_MENU/right/back/settings/HBoxContainer/VBoxContainer/ptt,
	"vox" : $UI_MENU/right/back/settings/HBoxContainer/VBoxContainer/vox,
	"FeedbackDisplay" : $UI_MENU/right/back/settings/HBoxContainer/VBoxContainer/FeedbackDisplay,
	}


#@onready var Nlist: Array[Node] = [
	#$UI/mainbox/mainbox2/Menu/Menu/Container/username,
	#$UI/mainbox/mainbox2/Menu/Menu/Container/pass,
	#$UI/mainbox/mainbox2/Menu/Menu/Container/log_in,
	#$UI/mainbox/mainbox2/Menu/Menu/Container/log_in_errors,
	#$UI/mainbox/mainbox2/Menu/Menu/Container/lobby_list,
	#$UI/mainbox/mainbox2/Menu/Menu/Container/profile,
	#$UI/mainbox/mainbox2/Menu/Menu/Container/settings,
	#$UI/mainbox/mainbox2/Menu/Menu/Container/autors,
	#$UI/mainbox/mainbox2/Menu/Menu/Container/rules,
	#$UI/mainbox/mainbox2/Menu/Menu/Container/exit,
	#$UI/mainbox/mainbox2/Menu/Menu/Container/Timer,
	#$UI/mainbox/mainbox2/Window/Panel/Panel/lobby_list,
	#$UI/mainbox/mainbox2/Window/Panel/Panel/profile,
	#$UI/mainbox/mainbox2/Window/Panel/Panel/settings,
	#$UI/mainbox/mainbox2/Window/Panel/Panel/autors,
	#$UI/mainbox/mainbox2/Window/Panel/Panel/rules,
	#]

@onready var king_material: Dictionary = {
	"M_BEAR" : preload("res://visual/material/establishment/mBear.tres"),
	"M_BULL" : preload("res://visual/material/establishment/mBull.tres"),
	"M_DRAGON" : preload("res://visual/material/establishment/mDragon.tres"),
	"M_EAGLE" : preload("res://visual/material/establishment/mEagle.tres"),
	"M_ELEPHANT" : preload("res://visual/material/establishment/mElephant.tres"),
	"M_LION" : preload("res://visual/material/establishment/mLion.tres")
	} 

var tween

var pass_dialog: ConfirmationDialog
var pass_edit: LineEdit
var error_dialog: AcceptDialog

var users

var lobby_param: Dictionary = {
	"name" : null,
	"pass" : null,
	"port" : null,
	}

var command_list: Dictionary = {
	"client_log_in" : client_log_in,
	"lobby_list_update" : lobby_list_update,
	"lobby_connect_error" : func(_d): NodeL["UI"].visible = true,
	"lobby_join_error" : lobby_join_error,
	"in_lobby_update" : in_lobby_update,
	"you_lobby_leader" : you_lobby_leader,
	"coop_error" : coop_error,
	"START" : START,
	}


var NET
var RUN
var CLIENT
var GAME
var AUDIO

func _ready() -> void:
	if R.debag_alloff:
		return
	NET = R.NET
	RUN = get_node("/root/RUN")
	CLIENT = get_node("/root/CLIENT")
	CLIENT.log_in_data["VERSION"] = ProjectSettings.get_setting("application/config/version", "1.0.0")
	log_in_save()
	#debug_buttons()
	NodeL["world"].get_node("environment").to_night(0)
	buttons()
	lobby_tree_setup()
	players_list_setup()
	set_king_material()
	audio_settings()
	ded_connect()
	zanaves(3)
	Lb_conn()
	voip_settings()

func _process(delta: float) -> void:
	pass

func send_ms(data: Array):
	if NET.has_node("net_main"):
		NET.get_node("net_main").to_server.rpc_id(1, data)

func send_gs(data: Array):
	if NET.has_node("net_game"):
		NET.get_node("net_game").to_server.rpc_id(1, data)

func debug_buttons():
	await get_tree().process_frame
	if RUN:
		RUN.get_node("full_black").queue_free()
	$debug/Container/log_in.pressed.connect(func():
		NET.get_node("net_game").setup("client", {"url": "ws://188.168.138.144:6769"})
		NET.get_node("net_voice").setup("client", {"url": "ws://188.168.138.144:6770"})
		)
	$debug/Container/log_out.pressed.connect(func():
		NET.get_node("net_game").disconnect_game()
		NET.get_node("net_voice").disconnect_voice()
		)
	$debug/Container/delete_world.pressed.connect(func():
		if has_node("World"):
			$World.queue_free()
		)
	$debug/Container/zan_test.toggled.connect(func(mod):
		if mod:
			zanaves(2)
		else:
			zanaves(1)
		)

func buttons():
	NodeL["lg_username"].text_changed.connect(func(text):
		CLIENT.log_in_data["USERNAME"] = str(text)
		)
	NodeL["lg_pass"].text_changed.connect(func(text):
		CLIENT.log_in_data["PASSWORD"] = str(text)
		)
	NodeL["lg_button"].pressed.connect(func():
		if CLIENT.log_in_data["USERNAME"].length() < 3:
			NodeL["log_in_errors"].text = "Слишком короткое имя"
			return
		elif CLIENT.log_in_data["USERNAME"].length() > 14:
			NodeL["log_in_errors"].text = "Слишком длинное имя"
			return
		elif CLIENT.log_in_data["PASSWORD"].length() == 0:
			NodeL["log_in_errors"].text = "Хотяб один символ пароля"
			return
		#elif Nlist[10].time_left != 0:
			#NodeL["log_in_errors"].text = "Не спамьте вход"
			#return
		else:
			#Nlist[10].start()
			NodeL["log_in_errors"].text = "Ожидаем ответ"
			NodeL["lg_username"].editable = false
			NodeL["lg_pass"].editable = false
			CLIENT.logpass.USERNAME = CLIENT.log_in_data["USERNAME"]
			CLIENT.logpass.PASSWORD = CLIENT.log_in_data["PASSWORD"]
			CLIENT.save_client_local_logpass()
			var data = ["client_log_in", CLIENT.log_in_data]
			send_ms(data)
		)
	NodeL["exit_b"].pressed.connect(func():
		get_tree().quit()
		)
	for b in NodeL["profile_b"].button_group.get_buttons():
		b.toggled.connect(func(mod):
			if NodeL["profile_b"].button_group.get_pressed_button() == null:
				await zanaves(1)
				NodeL["right_p"].visible = NodeL["right_p"].get_meta("PV")
			else:
				await zanaves(2)
				NodeL["right_p"].visible = NodeL["right_p"].get_meta("PV")
			)
	NodeL["profile_b"].button_group.pressed.connect(func(button):
		for w in NodeL["right_p"].get_node("back").get_children():
			if w.is_in_group("right_w") and w.name != button.name:
				w.visible = false
		match button.name:
			"lobby_in" : 
				NodeL["lobby_in_w"].visible = true
			"lobby_list":
				NodeL["lobby_list_w"].visible = true
				send_ms(["lobby_list_update"])
			"profile" :
				NodeL["profile_w"].visible = true
				send_ms(["users_list_update"])
			"settings" :
				NodeL["settings_w"].visible = true
			"autors" :
				NodeL["autors_w"].visible = true
			"rules" :
				NodeL["rules_w"].visible = true
			_ : pass
		)
	NodeL["lobby_create_button"].pressed.connect(func():
		var new_lobby_name = NodeL["lobby_create_name"].text
		var new_lobby_password = NodeL["lobby_create_pass"].text
		if new_lobby_name.length() < 1:
			return
		var data = ["lobby_new_create", str(new_lobby_name), str(new_lobby_password), CLIENT.log_in_data["USERNAME"]]
		send_ms(data)
		NodeL["UI"].visible = false
		await get_tree().create_timer(8.0).timeout
		if CLIENT.flag["in_lobby"] == false:
			NodeL["UI"].visible = true
		)
	NodeL["profile_w"].get_node("Tab/profile/main/avatar/ava_edit").pressed.connect(func():
		NodeL["ava_dialog"].popup()
		)
	NodeL["ava_dialog"].file_selected.connect(func(path: String):
		var ava_image = Image.load_from_file(path)
		if ava_image == null:
			print("Ошибка загрузки изображения")
			return
		ava_image.resize(128, 128, Image.INTERPOLATE_LANCZOS)
		var ava_texture = ImageTexture.create_from_image(ava_image)
		CLIENT.send_avatar_to_server(ava_texture)
		)
	NodeL["popup_panel"].get_node("Panel_d2/MarginContainer/VBoxContainer/Button").pressed.connect(func():NodeL["popup_panel"].hide())

func on_avatar_updated(username, avatar_b64):
	#print("TEEEEEEEST")
	if username == CLIENT.log_in_data["USERNAME"]:
		if avatar_b64 != null:
			NodeL["profile_w"].get_node("Tab/profile/main/avatar").texture = avatar_b64
		else:
			NodeL["profile_w"].get_node("Tab/profile/main/avatar").texture = preload("res://image/other/Icon.png")
	if (NodeL["profile_w"].get_node("Tab/players_list/MarginContainer/Tree").get_selected() != null) and (username == str(NodeL["profile_w"].get_node("Tab/players_list/MarginContainer/Tree").get_selected().get_metadata(0))):
		if avatar_b64 != null:
			NodeL["profile_w"].get_node("Tab/players_list/MarginContainer2/main/avatar").texture = avatar_b64
		else:
			NodeL["profile_w"].get_node("Tab/players_list/MarginContainer2/main/avatar").texture = preload("res://image/other/Icon.png")

func players_list_setup():
	var players_tree = NodeL["profile_w"].get_node("Tab/players_list/MarginContainer/Tree")
	players_tree.columns = 3
	players_tree.hide_root = true
	players_tree.select_mode = Tree.SELECT_ROW
	players_tree.set_column_titles_visible(true)
	players_tree.set_column_title(0, "Игрок")
	players_tree.set_column_title(1, "Рейтинг")
	players_tree.set_column_title(2, "Партий")
	players_tree.item_selected.connect(player_selected)

func players_list_update():
	var you_profile = NodeL["profile_w"].get_node("Tab/profile")
	var players_tree = NodeL["profile_w"].get_node("Tab/players_list/MarginContainer/Tree")
	players_tree.clear()
	var root = players_tree.create_item()
	
	var sorted_users = CLIENT.user.duplicate()
	sorted_users.sort_custom(func(a, b): return int(a.SCOPE) > int(b.SCOPE))
	
	for u in sorted_users:
		if CLIENT.log_in_data["USERNAME"] == str(u.USERNAME):
			you_profile.get_node("main/username").text = str(u.USERNAME)
			you_profile.get_node("main/clan").text = "Клан:\n%s" % (u.CLAN if u else "")
			you_profile.get_node("dop/stats/HBoxContainer/scope").text = str(u.SCOPE)
			you_profile.get_node("dop/stats/HBoxContainer2/part_play").text = str(u.PART)
			you_profile.get_node("dop/stats/HBoxContainer3/wins").text = str(u.WINS)
			
		var item = players_tree.create_item(root)
		item.set_text(0, str(u.USERNAME))
		item.set_text(1, str(u.SCOPE))
		item.set_text(2, str(u.PART))
		item.set_metadata(0, str(u.USERNAME))
		for c in 3:
			item.set_text_alignment(c, HORIZONTAL_ALIGNMENT_CENTER)

func player_selected():
	var players_tree = NodeL["profile_w"].get_node("Tab/players_list/MarginContainer/Tree")
	var main = NodeL["profile_w"].get_node("Tab/players_list/MarginContainer2/main")
	var item = players_tree.get_selected()
	if item == null:
		return
	var uname = str(item.get_metadata(0))
	var u = _find_user(uname)
	#print("Выбран юзер ", uname)
	send_ms(["request_avatar", uname])
	main.get_node("username").text = uname
	main.get_node("rang").text = "Рейтинг: %s" % (u.SCOPE if u else 0)
	main.get_node("part_play").text = "Партий: %s" % (u.PART if u else 0)
	main.get_node("clan").text = "Клан:\n%s" % (u.CLAN if u else "")

func _find_user(player_name: String) -> AccData:
	for u in CLIENT.user:
		if u.USERNAME == player_name:
			return u
	return null

func ded_connect():
	NodeL["settings_w"].get_node("HBoxContainer/VBoxContainer2/Dop/ded_settings")
	NodeL["settings_w"].get_node("HBoxContainer/VBoxContainer2/Dop/ded_settings").pressed.connect(func():
		NodeL["settings_w"].get_node("DED_DIALOG").popup()
		)
	NodeL["settings_w"].get_node("DED_DIALOG").confirmed.connect(_ded_mode_set_ok)
	NodeL["settings_w"].get_node("DED_DIALOG/buttons/Dragon").color_changed.connect(_ded_mode_set_color.bind("Dragon"))
	NodeL["settings_w"].get_node("DED_DIALOG/buttons/Bear").color_changed.connect(_ded_mode_set_color.bind("Bear"))
	NodeL["settings_w"].get_node("DED_DIALOG/buttons/Bull").color_changed.connect(_ded_mode_set_color.bind("Bull"))
	NodeL["settings_w"].get_node("DED_DIALOG/buttons/Elephant").color_changed.connect(_ded_mode_set_color.bind("Elephant"))
	NodeL["settings_w"].get_node("DED_DIALOG/buttons/Lion").color_changed.connect(_ded_mode_set_color.bind("Lion"))
	NodeL["settings_w"].get_node("DED_DIALOG/buttons/Eagle").color_changed.connect(_ded_mode_set_color.bind("Eagle"))

func set_king_material():
	king_material["M_BEAR"].albedo_color = CLIENT.logpass.SETTINGS["COLOR_DED"]["mBear"]
	king_material["M_BULL"].albedo_color = CLIENT.logpass.SETTINGS["COLOR_DED"]["mBull"]
	king_material["M_DRAGON"].albedo_color = CLIENT.logpass.SETTINGS["COLOR_DED"]["mDragon"]
	king_material["M_EAGLE"].albedo_color = CLIENT.logpass.SETTINGS["COLOR_DED"]["mEagle"]
	king_material["M_ELEPHANT"].albedo_color = CLIENT.logpass.SETTINGS["COLOR_DED"]["mElephant"]
	king_material["M_LION"].albedo_color = CLIENT.logpass.SETTINGS["COLOR_DED"]["mLion"]

func _ded_mode_set_color(color, king):
	match king:
		"Bear" : king_material["M_BEAR"].albedo_color = color
		"Bull" : king_material["M_BULL"].albedo_color = color
		"Dragon" : king_material["M_DRAGON"].albedo_color = color
		"Eagle" : king_material["M_EAGLE"].albedo_color = color
		"Elephant" : king_material["M_ELEPHANT"].albedo_color = color
		"Lion" : king_material["M_LION"].albedo_color = color
		_ : pass

func _ded_mode_set_ok():
	CLIENT.logpass.SETTINGS["COLOR_DED"]["mBear"] = Color(king_material["M_BEAR"].albedo_color)
	CLIENT.logpass.SETTINGS["COLOR_DED"]["mBull"] = Color(king_material["M_BULL"].albedo_color)
	CLIENT.logpass.SETTINGS["COLOR_DED"]["mDragon"] = Color(king_material["M_DRAGON"].albedo_color)
	CLIENT.logpass.SETTINGS["COLOR_DED"]["mEagle"] = Color(king_material["M_EAGLE"].albedo_color)
	CLIENT.logpass.SETTINGS["COLOR_DED"]["mElephant"] = Color(king_material["M_ELEPHANT"].albedo_color)
	CLIENT.logpass.SETTINGS["COLOR_DED"]["mLion"] = Color(king_material["M_LION"].albedo_color)
	CLIENT.save_client_local_logpass()

func log_in_save():
	NodeL["lg_username"].text = CLIENT.log_in_data["USERNAME"]
	NodeL["lg_pass"].text = CLIENT.log_in_data["PASSWORD"]

func client_log_in(data):
	NodeL["log_in_errors"].text = data[1]
	if data[1] == "OK":
		NodeL["lg_username"].visible = false
		NodeL["lg_pass"].visible = false
		NodeL["lg_button"].visible = false
		NodeL["log_in_errors"].visible = false
		
		NodeL["log_in_errors"].visible = false
		NodeL["lobby_list_b"].visible = true
		NodeL["profile_b"].visible = true
		NodeL["settings_b"].visible = true
		NodeL["autors_b"].visible = true
		NodeL["rules_b"].visible = true
	else:
		NodeL["lg_username"].editable = true
		NodeL["lg_pass"].editable = true

func audio_settings():
	NodeL["settings_w"].get_node("HBoxContainer/VBoxContainer2/Audio_value/master").value_changed.connect(Sound_edit.bind("Master"))
	NodeL["settings_w"].get_node("HBoxContainer/VBoxContainer2/Audio_value/music").value_changed.connect(Sound_edit.bind("music"))
	NodeL["settings_w"].get_node("HBoxContainer/VBoxContainer2/Audio_value/players").value_changed.connect(Sound_edit.bind("players"))
	NodeL["settings_w"].get_node("HBoxContainer/VBoxContainer2/Audio_value/effect").value_changed.connect(Sound_edit.bind("effect"))
	NodeL["settings_w"].get_node("HBoxContainer/VBoxContainer2/Audio_value/wind").value_changed.connect(Sound_edit.bind("wind"))
	
	NodeL["settings_w"].get_node("HBoxContainer/VBoxContainer2/Audio_value/master").value = CLIENT.logpass.SETTINGS["S_Master"]
	NodeL["settings_w"].get_node("HBoxContainer/VBoxContainer2/Audio_value/music").value = CLIENT.logpass.SETTINGS["S_Background"]
	NodeL["settings_w"].get_node("HBoxContainer/VBoxContainer2/Audio_value/players").value = CLIENT.logpass.SETTINGS["S_Voice"]
	NodeL["settings_w"].get_node("HBoxContainer/VBoxContainer2/Audio_value/effect").value = CLIENT.logpass.SETTINGS["S_Effect"]
	NodeL["settings_w"].get_node("HBoxContainer/VBoxContainer2/Audio_value/wind").value = CLIENT.logpass.SETTINGS["S_Veter"]

func voip_settings():
	await get_tree().create_timer(5.0).timeout
	AUDIO = get_node("/root/RUN/AUDIO")
	if AUDIO:
		AUDIO.add_child(preload("res://scn/voip/VoiceManager.tscn").instantiate())
	else:
		print("попытка войса")
		voip_settings()

func Sound_edit(value, bus):
	var bus_index = AudioServer.get_bus_index(bus)
	if value < -28:
		AudioServer.set_bus_mute(bus_index, true)
	else:
		AudioServer.set_bus_mute(bus_index, false)
		AudioServer.set_bus_volume_db(bus_index, value)
	match bus:
		"Master" : CLIENT.logpass.SETTINGS["S_Master"] = NodeL["settings_w"].get_node("HBoxContainer/VBoxContainer2/Audio_value/master").value
		"music" : CLIENT.logpass.SETTINGS["S_Background"] = NodeL["settings_w"].get_node("HBoxContainer/VBoxContainer2/Audio_value/music").value
		"players" : CLIENT.logpass.SETTINGS["S_Voice"] = NodeL["settings_w"].get_node("HBoxContainer/VBoxContainer2/Audio_value/players").value
		"effect" : CLIENT.logpass.SETTINGS["S_Action"] = NodeL["settings_w"].get_node("HBoxContainer/VBoxContainer2/Audio_value/effect").value
		"wind" : CLIENT.logpass.SETTINGS["S_Veter"] = NodeL["settings_w"].get_node("HBoxContainer/VBoxContainer2/Audio_value/wind").value
	
	CLIENT.save_client_local_logpass()

func zanaves(n):
	if n == 2:
		NodeL["right_p"].set_meta("PV", true)
		if tween:
			tween.kill()
		tween = create_tween()
		tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(NodeL["Zanaves"].get_node("zanaves/karniz2"), "position", Vector3(4.36, 3.71, 2.0), 1.5)
		await tween.finished
	elif n == 1:
		NodeL["right_p"].set_meta("PV", false)
		if tween:
			tween.kill()
		tween = create_tween()
		tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(NodeL["Zanaves"].get_node("zanaves/karniz2"), "position", Vector3(4.36, 3.71, 7.4), 1.5)
	elif n == 3:
		NodeL["right_p"].set_meta("PV", false)
		if tween:
			tween.kill()
		tween = create_tween()
		tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(NodeL["Zanaves"].get_node("zanaves/karniz2"), "position", Vector3(4.36, 3.71, 7.4), 3)
	else:
		NodeL["right_p"].set_meta("PV", false)
		if tween:
			tween.kill()
		tween = create_tween()
		tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(NodeL["Zanaves"].get_node("zanaves/karniz2"), "position", Vector3(4.36, 3.71, 15.0), 1.5)

func lobby_tree_setup():
	NodeL["lobby_tree"].columns = 3
	NodeL["lobby_tree"].hide_root = true
	NodeL["lobby_tree"].select_mode = Tree.SELECT_ROW
	NodeL["lobby_tree"].set_column_titles_visible(true)
	NodeL["lobby_tree"].set_column_title(0, "Имя стола")
	NodeL["lobby_tree"].set_column_title(1, "Игроков")
	NodeL["lobby_tree"].set_column_title(2, "Статус")
	NodeL["lobby_tree"].item_activated.connect(lobby_select)
	pass_edit = LineEdit.new()
	pass_edit.secret = true
	pass_edit.placeholder_text = "Пароль лобби"
	pass_dialog = ConfirmationDialog.new()
	pass_dialog.title = "Вход в лобби"
	pass_dialog.add_child(pass_edit)
	pass_dialog.confirmed.connect(func():
		join_lobby(pass_edit.text)
		pass_edit.text = ""
		)
	add_child(pass_dialog)
	error_dialog = AcceptDialog.new()
	error_dialog.title = "Ошибка"
	add_child(error_dialog)

func lobby_list_update(data):
	var lobby_list = data[1]
	NodeL["lobby_tree"].clear()
	var root = NodeL["lobby_tree"].create_item()
	for l in lobby_list:
		var locked: bool = l.get("has_pass", false)
		var item = NodeL["lobby_tree"].create_item(root)
		item.set_text(0, str(l["name"]) + (" [пароль]" if locked else ""))
		item.set_text(1, str(l["players_count"]))
		item.set_text(2, str(l["status"]))
		item.set_metadata(0, {
			"port": l["port"],
			"name": l["name"],
			"status": l["status"],
			"has_pass": locked,
		})
		for c in 3:
			item.set_text_alignment(c, HORIZONTAL_ALIGNMENT_CENTER)

func lobby_select():
	var item = NodeL["lobby_tree"].get_selected()
	if item == null:
		return
	var info: Dictionary = item.get_metadata(0)
	if info["status"] == "in_game":
		lobby_join_error(["lobby_join_error", "Игра уже идёт"])
		return
	lobby_param["port"] = info["port"]
	lobby_param["name"] = info["name"]
	if info["has_pass"]:
		pass_dialog.popup_centered(Vector2i(300, 100))
		pass_edit.grab_focus()
	else:
		join_lobby("")

func join_lobby(password: String):
	send_ms(["lobby_join", lobby_param["port"], password])


func lobby_join_error(data):
	error_dialog.dialog_text = str(data[1])
	error_dialog.popup_centered()




#----------- ЛОББИ ПАРАМЕТРЫ -----------
@onready var LbNd: Dictionary[String, Node] = {
	"you_panel" : $UI_MENU/right/back/lobby_in/Box/left/VBoxContainer/you_panel/you,
	"players_list" : $UI_MENU/right/back/lobby_in/Box/left/VBoxContainer/players/Scroll/Box,
	"param_w" : $UI_MENU/right/back/lobby_in/Box/right/Box/param_w,
	"mode_game" : $UI_MENU/right/back/lobby_in/Box/right/Box/param_w/Box/mode_game/OptionButton,
	"mode_players" : $UI_MENU/right/back/lobby_in/Box/right/Box/param_w/Box/mode_players/OptionButton,
	"map" : $UI_MENU/right/back/lobby_in/Box/right/Box/param_w/Box/map/OptionButton,
	"koloda" : $UI_MENU/right/back/lobby_in/Box/right/Box/param_w/Box/koloda/SpinBox,
	"bots" : $UI_MENU/right/back/lobby_in/Box/right/Box/param_w/Box/bots/OptionButton,
	"start" : $UI_MENU/right/back/lobby_in/Box/right/Box/start_w/START,
	"out" : $UI_MENU/right/back/lobby_in/Box/left/VBoxContainer/out/lobby_out_b,
	"you_king" : $"UI_MENU/right/back/lobby_in/Box/left/VBoxContainer/you_panel/you/2str/king_select",
	"you_spawn" : $"UI_MENU/right/back/lobby_in/Box/left/VBoxContainer/you_panel/you/2str/spawn_select",
	}

func Lb_conn():
	LbNd["start"].pressed.connect(func():
		LbNd["start"].disabled = true
		send_gs(["START"])
		)
	LbNd["out"].pressed.connect(func(): 
		R.NET.get_node("net_game").disconnect_game()
		R.NET.get_node("net_voice").disconnect_voice())
	LbNd["mode_game"].item_selected.connect(func(index):
		if CLIENT.flag["lobby_update"]:
			return
		send_gs(["lobby_param_update", "mode_game", index]))
	LbNd["mode_players"].item_selected.connect(func(index):
		if CLIENT.flag["lobby_update"]:
			return
		send_gs(["lobby_param_update", "mode_players", index]))
	LbNd["map"].item_selected.connect(func(index):
		if CLIENT.flag["lobby_update"]:
			return
		send_gs(["lobby_param_update", "map", index]))
	LbNd["koloda"].value_changed.connect(func(value):
		if CLIENT.flag["lobby_update"]:
			return
		send_gs(["lobby_param_update", "koloda", value]))
	LbNd["bots"].item_selected.connect(func(index):
		if CLIENT.flag["lobby_update"]:
			return
		send_gs(["lobby_param_update", "bots", index]))
	LbNd["you_king"].item_selected.connect(func(index):
		if CLIENT.flag["lobby_update"]:
			return
		send_gs(["lobby_user_setup_update", "ME", "KING", index])
		)
	LbNd["you_spawn"].item_selected.connect(func(index):
		if CLIENT.flag["lobby_update"]:
			return
		send_gs(["lobby_user_setup_update", "ME", "SPAWN", index])
		)

func lobby_in(data):
	LbNd["you_panel"].get_node("1str/username").text = CLIENT.log_in_data["USERNAME"]
	var lobby_name = data[2]
	NodeL["UI"].visible = true
	for w in NodeL["right_p"].get_node("back").get_children():
			if w.is_in_group("right_w"):
				w.visible = false
	NodeL["lobby_in_w"].visible = true
	NodeL["lobby_in_b"].visible = true
	NodeL["lobby_in_b"].button_pressed = true


func lobby_out():
	for w in NodeL["right_p"].get_node("back").get_children():
			if w.is_in_group("right_w"):
				w.visible = false
	NodeL["lobby_in_b"].visible = false
	NodeL["lobby_in_b"].button_pressed = false
	for c in LbNd["players_list"].get_children():
		c.queue_free()
	if RUN and RUN.has_node("GAME"):
		RUN.get_node("GAME").queue_free()
	if NodeL["world"] == null:
		self.add_child(preload("res://scn/world_lvl/classic/World.tscn").instantiate())
		await get_tree().process_frame
		NodeL["world"] = self.get_node("World")
		NodeL["world"].get_node("environment").phase_set("night")
		NodeL["world"].rotation_degrees.y = -22
	you_lobby_leader(["", false])
	NodeL["menu_cam"].current = true

func in_lobby_update(data):
	if !CLIENT.flag["in_lobby"]:
		return
	if data.size() < 3:
		return
	CLIENT.flag["lobby_update"] = true
	users = data[1]
	lobby_param = data[2]
	for u in users.keys():
		if users[u]["USERNAME"] == CLIENT.log_in_data["USERNAME"]:
			LbNd["you_king"].selected = users[u]["KING"]
			LbNd["you_spawn"].selected = users[u]["SPAWN"]
			continue
		for n in LbNd["players_list"].get_children():
			if n.name == str(u):
				n.get_node("1str/username").text = str(users[u]["USERNAME"])
				n.get_node("2str/king_select").selected = users[u]["KING"]
				n.get_node("2str/spawn_select").selected = users[u]["SPAWN"]
	
	LbNd["mode_game"].selected = lobby_param["mode_game"]
	LbNd["mode_players"].selected = lobby_param["mode_players"]
	LbNd["map"].selected = lobby_param["map"]
	LbNd["koloda"].value = lobby_param["koloda"]
	LbNd["bots"].selected = lobby_param["bots"]
	set_lobby_param()
	CLIENT.flag["lobby_update"] = false

func you_lobby_leader(data):
	if data[1]:
		CLIENT.flag["lobby_leader"] = true
		LbNd["mode_game"].disabled = false
		LbNd["mode_players"].disabled = false
		LbNd["map"].disabled = false
		LbNd["koloda"].editable = true
		LbNd["bots"].disabled = false
		LbNd["start"].disabled = false
	else:
		CLIENT.flag["lobby_leader"] = false
		LbNd["mode_game"].disabled = true
		LbNd["mode_players"].disabled = true
		LbNd["map"].disabled = true
		LbNd["koloda"].editable = false
		LbNd["bots"].disabled = true
		LbNd["start"].disabled = true

func set_lobby_param():
	match lobby_param["mode_game"]:
		0 : 
			LbNd["map"].disabled = true
			LbNd["koloda"].editable = false
			LbNd["bots"].disabled = true
		_ : 
			if CLIENT.flag["lobby_leader"]:
				LbNd["map"].disabled = false
				LbNd["koloda"].editable = true
				LbNd["bots"].disabled = false
	
	match lobby_param["mode_players"]:
		0 :
			LbNd["you_king"].disabled = true
			LbNd["you_spawn"].disabled = true
			for u in LbNd["players_list"].get_children():
				u.get_node("2str/king_select").disabled = true
				u.get_node("2str/spawn_select").disabled = true
		1 :
			LbNd["you_king"].disabled = true
			LbNd["you_spawn"].disabled = true
			if CLIENT.flag["lobby_leader"]:
				LbNd["you_king"].disabled = false
				LbNd["you_spawn"].disabled = false
				for u in LbNd["players_list"].get_children():
					u.get_node("2str/king_select").disabled = false
					u.get_node("2str/spawn_select").disabled = false
		2 :
			LbNd["you_king"].disabled = false
			LbNd["you_spawn"].disabled = false
			for u in LbNd["players_list"].get_children():
				u.get_node("2str/king_select").disabled = true
				u.get_node("2str/spawn_select").disabled = true
		3 :
			LbNd["you_king"].disabled = true
			LbNd["you_spawn"].disabled = false
			for u in LbNd["players_list"].get_children():
				u.get_node("2str/king_select").disabled = true
				u.get_node("2str/spawn_select").disabled = true
		4 :
			LbNd["you_king"].disabled = false
			LbNd["you_spawn"].disabled = true
			for u in LbNd["players_list"].get_children():
				u.get_node("2str/king_select").disabled = true
				u.get_node("2str/spawn_select").disabled = true

func coop_error(data):
	LbNd["start"].disabled = false
	NodeL["popup_panel"].get_node("Panel_d2/MarginContainer/VBoxContainer/MarginContainer/popup_Label").text = "Кооп режим не доступен"
	NodeL["popup_panel"].popup()

func START(data):
	CLIENT.flag["in_game"] = true
	zanaves(2)
	NodeL["UI"].visible = false
	NodeL["right_p"].visible = false
	RUN.add_child(preload("res://scn/GAME.tscn").instantiate())
	await get_tree().process_frame
	if !RUN.has_node("GAME"):
		print("Ошибка загрузки мира")
		return
	GAME = RUN.get_node("GAME")
	NodeL["world"].queue_free()
	match lobby_param["map"]:
		0 : GAME.add_child(preload("res://scn/world_lvl/classic/World.tscn").instantiate())
		1 : GAME.add_child(preload("res://scn/world_lvl/duel/World.tscn").instantiate())
	await get_tree().process_frame
	GAME.get_node("CAMERA/piv_1/piv_2/Camera3D").curent = true
	CLIENT.flag["cam_game_block"] = false
	
	
	await get_tree().create_timer(5.0).timeout
	zanaves(4)






























#
