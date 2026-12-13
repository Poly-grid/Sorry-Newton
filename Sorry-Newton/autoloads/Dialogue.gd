extends Node

# =========================================
# SIGNALS
# =========================================
signal request_text(
	text: String,
	color: Color,
	speaker: String,
	speaker_color: Color
)
signal dialogue_finished

# =========================================
# INTERNAL VARIABLES
# =========================================
var is_active: bool = false
var text_box: RichTextLabel

# =========================================
# DISPLAY DIALOGUE
# =========================================
func show_dialogue(
	text: String,
	color: Color = Color.WHITE,
	speaker: String = "",
	speaker_color: Color = Color.WHITE
) -> void:
	is_active = true
	request_text.emit(text, color, speaker, speaker_color)

# =========================================
# FINISH DIALOGUE
# =========================================
func notify_end() -> void:
	is_active = false
	dialogue_finished.emit()
