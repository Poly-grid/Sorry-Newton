extends RichTextLabel

# =========================================
# TEXT SETTINGS
# =========================================

@export_group("Text Animation")

@export var speed_per_character: float = 0.05
@export var time_before_hide: float = 4.0

# =========================================
# SOUND SETTINGS
# =========================================

@export_group("Typing Sound")

@export var sound_every_x_characters: int = 3
@export var min_pitch: float = 0.9
@export var max_pitch: float = 1.15

# =========================================
# NODE REFERENCES
# =========================================

@onready var sound_player: AudioStreamPlayer = $"../../TextBlip"

# =========================================
# INTERNAL VARIABLES
# =========================================

var current_tween: Tween
var previous_shown_characters: int = 0
var sound_counter: int = 0

# =========================================
# INITIALIZATION
# =========================================

func _ready() -> void:

	bbcode_enabled = true
	text = ""
	visible = false

	Dialogue.text_box = self
	Dialogue.request_text.connect(write_text)

# =========================================
# DISPLAY AND ANIMATE TEXT
# =========================================

func write_text(
	new_text: String,
	color: Color = Color.WHITE,
	speaker: String = "",
	speaker_color: Color = Color.WHITE
) -> void:

	# Stop any previous text animation.
	if current_tween and current_tween.is_running():
		current_tween.kill()

	visible = true
	modulate = Color.WHITE

	var text_hex: String = color.to_html()

	# Format the text depending on whether a speaker is provided.
	if speaker != "":

		var speaker_hex: String = speaker_color.to_html()

		text = "[bgcolor=black][color=#%s][%s][/color] [color=#%s]%s[/color][/bgcolor]" % [
			speaker_hex,
			speaker,
			text_hex,
			new_text
		]

	else:

		text = "[bgcolor=black][color=#%s]%s[/color][/bgcolor]" % [
			text_hex,
			new_text
		]

	# Reset text animation and sound counters.
	visible_ratio = 0.0
	previous_shown_characters = 0
	sound_counter = 0

	await get_tree().process_frame

	var total_characters: int = get_total_character_count()

	if total_characters <= 0:
		return

	var total_duration: float = total_characters * speed_per_character

	# Animate the text reveal.
	current_tween = create_tween()

	current_tween.tween_property(
		self,
		"visible_ratio",
		1.0,
		total_duration
	)

	current_tween.tween_callback(_on_finished)


# =========================================
# TYPING SOUND UPDATE
# =========================================

func _process(_delta: float) -> void:

	if current_tween and current_tween.is_running():

		var current_characters: int = visible_characters

		if current_characters == -1:
			current_characters = get_total_character_count()

		if current_characters > previous_shown_characters:

			var plain_text: String = get_parsed_text()

			for i in range(previous_shown_characters, current_characters):

				if i >= 0 and i < plain_text.length():

					var current_char: String = plain_text[i]

					# Ignore whitespace when counting typing sounds.
					if current_char not in [" ", "\n", "\t"]:

						if sound_counter % maxi(1, sound_every_x_characters) == 0:
							play_character_sound()

						sound_counter += 1

			previous_shown_characters = current_characters

# =========================================
# PLAY TYPING SOUND
# =========================================

func play_character_sound() -> void:

	if sound_player and sound_player.stream:

		sound_player.pitch_scale = randf_range(
			min_pitch,
			max_pitch
		)

		sound_player.play()

# =========================================
# FINISH TEXT DISPLAY
# =========================================

func _on_finished() -> void:

	visible_ratio = 1.0

	if time_before_hide > 0.0:

		var current_text_ref: String = text

		await get_tree().create_timer(time_before_hide).timeout

		# Only hide the text if it has not been replaced.
		if text == current_text_ref and not (current_tween and current_tween.is_running()):

			visible = false
			text = ""

			Dialogue.notify_end()
