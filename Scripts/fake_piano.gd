extends Node

var base_note = 52

func play_note(midi_pitch, velocity):
	
	if velocity > 0:
		$test_text.text = "pitch : " + str(midi_pitch) + "\nvelocity: " + str(velocity)
	
	var lowest_score = 0
	var lowest_child = -1
	
	var found_match = false
	
	var i = 0
	for child in $sound_players.get_children():
		
		#yet to have lowest score
		if lowest_child == -1:
			lowest_score = child.score
			lowest_child = i
		
		if lowest_score > child.score:
			lowest_score = child.score
			lowest_child = i
		
		#found direct match
		if midi_pitch == child.note:
			lowest_child = i
			found_match = true
			break
		
		i += 1;
	
	#don't need to play an silent note
	if velocity == 0 && not found_match:
		return
	
	if lowest_child == -1:
		return
	
	#print(lowest_child, "  ", found_match, "  ", lowest_score)
	
	var note = $sound_players.get_child(lowest_child)
	
	note.play_note(midi_pitch, velocity)
