extends VBoxContainer
class_name PlayerRow




signal volume_changed(value: float)

@onready var name_label: Label = $"1str/username"
@onready var VOIP_volume: HSlider = $"1str/VOIP_volume"

var peer_id: int = -1

var CLIENT

func _ready() -> void:
	CLIENT = get_node("/root/CLIENT")
	
	VOIP_volume.min_value = 0.0
	VOIP_volume.max_value = 5.0
	VOIP_volume.step = 0.01
	VOIP_volume.value = 2.0
	VOIP_volume.value_changed.connect(_on_slider_changed)
	
	$"2str/king_select".item_selected.connect(func(index):
		if !CLIENT.flag["lobby_leader"]:
			return
		if CLIENT.flag["lobby_update"]:
			return
		CLIENT.send_gs(["lobby_user_setup_update", str(self.name), "KING", index])
		)
	$"2str/spawn_select".item_selected.connect(func(index):
		if !CLIENT.flag["lobby_leader"]:
			return
		if CLIENT.flag["lobby_update"]:
			return
		CLIENT.send_gs(["lobby_user_setup_update", str(self.name),"SPAWN", index])
		)


func setup(id: int) -> void:
	peer_id = id
	name_label.text = str(id)


func _on_slider_changed(value: float) -> void:
	volume_changed.emit(value)
