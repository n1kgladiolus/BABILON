extends Node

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
	"flag_bear" : preload("res://scn/game_scn/flag/flag_bear.tscn"),
	"flag_bull" : preload("res://scn/game_scn/flag/flag_bull.tscn"),
	"flag_dragon" : preload("res://scn/game_scn/flag/flag_dragon.tscn"),
	"flag_eagle" : preload("res://scn/game_scn/flag/flag_eagle.tscn"),
	"flag_elephant" : preload("res://scn/game_scn/flag/flag_elephant.tscn"),
	"flag_lion" : preload("res://scn/game_scn/flag/flag_lion.tscn"),
	"flag_rat" : preload("res://scn/game_scn/flag/flag_rat.tscn"),
	
	"gex_eagle" : preload("res://object/gex/gex_i_kube.res"),
	"gex_elephant" : preload("res://object/gex/gex_i_krug.res"),
	"gex_dragon" : preload("res://object/gex/gex_i_minus.res"),
	"gex_lion" : preload("res://object/gex/gex_i_plus.res"),
	"gex_bear" : preload("res://object/gex/gex_i_star.res"),
	"gex_bull" : preload("res://object/gex/gex_i_treug.res"),
	
	"king" : preload("res://object/ready/figura/king.tscn"),
	"peshk" : preload("res://object/ready/figura/peshk.tscn"),
	"peshk_fan" : preload("res://object/ready/figura/peshk_fan.tscn"),
	"kon" : preload("res://object/ready/figura/kon.tscn"),
	"kon_fan" : preload("res://object/ready/figura/kon_fan.tscn"),
	"slon" : preload("res://object/ready/figura/slon.tscn"),
	"slon_fan" : preload("res://object/ready/figura/slon_fan.tscn"),
	"lada" : preload("res://object/ready/figura/lada.tscn"),
	"lada_fan" : preload("res://object/ready/figura/lada_fan.tscn"),
	"lada_fan_ready" : preload("res://object/ready/figura/lada_fan_ready.tscn"),
	}

const material := {
	"walk_m" : preload("res://visual/material/other/walk.tres"),
	"attack_m" : preload("res://visual/material/other/attack.tres"),
	"buy_bad_m" : preload("res://visual/material/other/buy_bad.tres"),
	"buy_good_m" : preload("res://visual/material/other/buy_good.tres"),
	"M_BEAR" : preload("res://visual/material/establishment/mBear.tres"),
	"M_BULL" : preload("res://visual/material/establishment/mBull.tres"),
	"M_DRAGON" : preload("res://visual/material/establishment/mDragon.tres"),
	"M_EAGLE" : preload("res://visual/material/establishment/mEagle.tres"),
	"M_ELEPHANT" : preload("res://visual/material/establishment/mElephant.tres"),
	"M_LION" : preload("res://visual/material/establishment/mLion.tres"),
	}

const object := {
	"cute_cube" : preload("res://object/ready/cute_cube.tscn"),
	"walk_check" : preload("res://object/ready/walk_check.tscn"),
	"pipe_go" : preload("res://scn/game_scn/gex/pipe_go.tscn"),
	"pipe_attack" : preload("res://scn/game_scn/gex/pipe_attack.tscn"),
	}

const king_gerb := [
	preload("res://image/gerb/Bear.png"), 
	preload("res://image/gerb/Bull.png"), 
	preload("res://image/gerb/Dragon.png"), 
	preload("res://image/gerb/Eagle.png"), 
	preload("res://image/gerb/Elephant.png"), 
	preload("res://image/gerb/Lion.png")
	]

var command_list: Dictionary = {
	
	}

var koloda = []

var walk: Dictionary[String, Array] ={
	"go" : [],
	"attack" : []
	}

var NET
var RUN
var MENU
var cam


func _ready() -> void:
	NET = R.NET
	RUN = get_node("/root/RUN")
	MENU = get_node("/root/RUN/MENU")
	cam = self.get_node("Menu_cam/piv_1/piv_2/Camera3D")
	
	
	var koloda_path = "res://image/koloda/"
	var files = list_files_in_directory(koloda_path)
	for f in files:
		if f.ends_with(".png"):
			var karta = load(koloda_path.path_join(f))
			if karta:
				koloda.append(karta)
	
	

func _process(delta: float) -> void:
	pass


func start():
	for lvl in ["A", "B"]:
		if TABLE.has_node(lvl):
			for g in TABLE.get_node(lvl).get_children():
				if g.name.begins_with("GEX"):
					g.add_to_group("baff_"+lvl)
	koloda.shuffle()


func start_client():
	pass

































































#
