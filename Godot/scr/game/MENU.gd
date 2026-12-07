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
	"popupPanel" : $PopupPanel,
	
	"lobby_tree" : $UI_MENU/right/back/lobby_list/VBoxContainer/MarginContainer/List,
	"lobby_create_button" : $UI_MENU/right/back/lobby_list/VBoxContainer/MarginContainer2/Create/lobby_create_button,
	"lobby_create_name" : $UI_MENU/right/back/lobby_list/VBoxContainer/MarginContainer2/Create/lobby_name,
	"lobby_create_pass" : $UI_MENU/right/back/lobby_list/VBoxContainer/MarginContainer2/Create/lobby_pass,
	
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
var lobby_list

var pass_dialog: ConfirmationDialog
var pass_edit: LineEdit
var error_dialog: AcceptDialog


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
	}


var NET
var RUN
var CLIENT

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
	set_king_material()
	audio_settings()
	ded_connect()
	zanaves(3)



func _process(delta: float) -> void:
	pass

func send_ms(data: Array):
	if NET.has_node("net_main"):
		NET.get_node("net_main").to_server.rpc_id(1, data)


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
				var data = ["lobby_list_update"]
				send_ms(data)
			"profile" :
				NodeL["profile_w"].visible = true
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
	NodeL["settings_w"].get_node("HBoxContainer/VBoxContainer2/Audio_value/master").value = CLIENT.logpass.SETTINGS["S_Master"]
	NodeL["settings_w"].get_node("HBoxContainer/VBoxContainer2/Audio_value/music").value = CLIENT.logpass.SETTINGS["S_Background"]
	NodeL["settings_w"].get_node("HBoxContainer/VBoxContainer2/Audio_value/players").value = CLIENT.logpass.SETTINGS["S_Voice"]
	NodeL["settings_w"].get_node("HBoxContainer/VBoxContainer2/Audio_value/effect").value = CLIENT.logpass.SETTINGS["S_Action"]
	NodeL["settings_w"].get_node("HBoxContainer/VBoxContainer2/Audio_value/wind").value = CLIENT.logpass.SETTINGS["S_Veter"]
	
	NodeL["settings_w"].get_node("HBoxContainer/VBoxContainer2/Audio_value/master").value_changed.connect(Sound_edit.bind("Master"))
	NodeL["settings_w"].get_node("HBoxContainer/VBoxContainer2/Audio_value/music").value_changed.connect(Sound_edit.bind("music"))
	NodeL["settings_w"].get_node("HBoxContainer/VBoxContainer2/Audio_value/players").value_changed.connect(Sound_edit.bind("players"))
	NodeL["settings_w"].get_node("HBoxContainer/VBoxContainer2/Audio_value/effect").value_changed.connect(Sound_edit.bind("effect"))
	NodeL["settings_w"].get_node("HBoxContainer/VBoxContainer2/Audio_value/wind").value_changed.connect(Sound_edit.bind("wind"))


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
		tween.tween_property(NodeL["Zanaves"].get_node("zanaves/karniz2"), "position", Vector3(4.36, 3.71, 5.36), 2)
	elif n == 3:
		NodeL["right_p"].set_meta("PV", false)
		if tween:
			tween.kill()
		tween = create_tween()
		tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(NodeL["Zanaves"].get_node("zanaves/karniz2"), "position", Vector3(4.36, 3.71, 5.36), 5)
	else:
		NodeL["right_p"].set_meta("PV", false)
		if tween:
			tween.kill()
		tween = create_tween()
		tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(NodeL["Zanaves"].get_node("zanaves/karniz2"), "position", Vector3(4.36, 3.71, 8.46), 1.5)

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
		_join_lobby(pass_edit.text)
		pass_edit.text = ""
		)
	add_child(pass_dialog)
	error_dialog = AcceptDialog.new()
	error_dialog.title = "Ошибка"
	add_child(error_dialog)


func lobby_list_update(data):
	lobby_list = data[1]
	rebuild_lobby_tree()

func rebuild_lobby_tree():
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
		_join_lobby("")

func _join_lobby(password: String):
	send_ms(["lobby_join", lobby_param["port"], password])

func lobby_join_error(data):
	error_dialog.dialog_text = str(data[1])
	error_dialog.popup_centered()

func request_players_list() -> void:
	send_ms(["!users_list"])


func update_players_list() -> void:
	var players_tree = NodeL["profile_w"].get_node("Tab/players_list/MarginContainer/Tree")
	if players_tree == null:
		return
	players_tree.clear()
	var root = players_tree.create_item()
	for u in CLIENT.user:
		var item = players_tree.create_item(root)
		item.set_text(0, str(u.USERNAME))
		item.set_text(1, str(u.SCOPE))
		item.set_text(2, str(u.PART))
		item.set_metadata(0, str(u.USERNAME))
		for c in 3:
			item.set_text_alignment(c, HORIZONTAL_ALIGNMENT_CENTER)





























#
