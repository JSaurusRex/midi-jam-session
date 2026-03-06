extends Node2D

var server = false
const PORT = 8303
const MAX_CLIENTS = 3

var users = {}

var prediction_margin = 0

func _ready():
	_on_refresh_midi_pressed()
	multiplayer.peer_connected.connect(_on_player_connected)
	multiplayer.peer_disconnected.connect(_on_player_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_ok)


func _input(input_event):
	if input_event is InputEventMIDI:
		var delay_margin = int($Control/margin.text)
		receive_midi_input.rpc(input_event.pitch, input_event.velocity, Time.get_ticks_msec() + prediction_margin + delay_margin, Time.get_ticks_msec())

var last_process = 0
func _process(delta: float) -> void:
	
	var current_process = Time.get_ticks_msec()
	
	for user in users:
		if not users[user].has("inputs"):
			continue
		
		for timestamp in users[user]["inputs"]:
			#print("timestamp ", timestamp, " current time ", current_process)
			if timestamp < current_process:
				$Control/fake_piano.play_note(users[user]["inputs"][timestamp]["pitch"], users[user]["inputs"][timestamp]["velocity"]);
				users[user]["inputs"].erase(timestamp)
	
	last_process = current_process

func _print_midi_info(midi_event):
	print(midi_event)
	print("Channel ", midi_event.channel)
	print("Message ", midi_event.message)
	print("Pitch ", midi_event.pitch)
	print("Velocity ", midi_event.velocity)
	print("Instrument ", midi_event.instrument)
	print("Pressure ", midi_event.pressure)
	print("Controller number: ", midi_event.controller_number)
	print("Controller value: ", midi_event.controller_value)


func _on_go_online_button_pressed() -> void:
	server = $Control/server_switch.button_pressed
	
	print("server : ", server)
	
	if server:
		# Create server.
		var peer = ENetMultiplayerPeer.new()
		peer.create_server(PORT, MAX_CLIENTS)
		multiplayer.multiplayer_peer = peer
	
	else:
		# Create client.
		var peer = ENetMultiplayerPeer.new()
		peer.create_client($Control/ip_address.text, PORT)
		multiplayer.multiplayer_peer = peer
	pass # Replace with function body.

func send_update_name():
	receive_update_name.rpc($Control/username.text)

func update_name_list():
	$Control/Players.text = ""
	
	for user in users:
		if users[user].has("name"):
			var str = ""
			str += users[user].name
			if users[user].has("ping"):
				str += " - " + str(users[user]["ping"]) + "ms"
			$Control/Players.text += str + "\n"

@rpc("any_peer", "call_local", "reliable")
func receive_update_name(new_name : String):
	var id = multiplayer.get_remote_sender_id()
	if not users.has(id):
		users[id] = {}
	users[id]["name"] = new_name
	update_name_list()

@rpc("any_peer", "call_local", "unreliable")
func receive_midi_input(pitch, velocity, timestamp, ping_timestamp):
	var id = multiplayer.get_remote_sender_id()
	
	if id != multiplayer.get_unique_id():
		receive_confirmation_midi_input.rpc_id(id, ping_timestamp)
		print("receive_midi_input " + str(timestamp) + " " + str(Time.get_ticks_msec() + prediction_margin))
		
		if server:
			receive_adjust_time.rpc_id(id, ping_timestamp - Time.get_ticks_msec())
	
	if not users.has(id):
		users[id] = {}
	
	if not users[id].has("inputs"):
		users[id]["inputs"] = {}
	
	for i in range(50):
		if users[id]["inputs"].has(timestamp):
			timestamp += 1
		else:
			break
	
	users[id]["inputs"][timestamp] = { "pitch" : pitch, "velocity": velocity}

@rpc("any_peer", "call_remote", "unreliable")
func receive_confirmation_midi_input(timestamp):
	var ping = Time.get_ticks_msec() - timestamp
	var id = multiplayer.get_remote_sender_id()
	if not users.has(id):
		users[id] = {}
	
	users[id]["ping"] = ping
	update_name_list()
	

@rpc("authority", "call_remote", "unreliable")
func receive_adjust_time(adjustment):
	prediction_margin = adjustment;
	
	if users[1].has("ping"):
		prediction_margin -= users[1]["ping"]/2

func _on_player_connected(id):
	print()
	users[id] = {}
	send_update_name()

func _on_player_disconnected(id):
	if users.has(id):
		users.erase(id)
	update_name_list()

func _on_connected_ok():
	send_update_name()

func _on_refresh_midi_pressed() -> void:
	OS.close_midi_inputs()
	OS.open_midi_inputs()
	$Control/midi_device.text = str(OS.get_connected_midi_inputs())
	print(OS.get_connected_midi_inputs())
	pass # Replace with function body.
