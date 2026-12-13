class_name PowerButton extends Button
## Node: a help's button at the bottom of the HUD (Romper, Cambiar): the core's MENU_BUTTON,
## power-button-w × hud-button, more than a finger, with its name and how many are left
## («Romper ×1») and, under the text, a thin bar (UiTheme.POWER_BAR, power-bar-h high) with how
## far the next charge is (set_progress(); hidden with PowerUps.NO_BAR). pulse() makes it glow
## PULSES times (brighter and a little bigger) when it earns a charge. It keeps working while the
## tree is paused (Romper's choosing pauses it); with toggle it stays pressed while its help is
## being used (the Hud sets it without a signal).

## A charge earned: PULSES times up to PULSE_GLOW (brighter) and PULSE_GROW (bigger) and
## back, PULSE_TIME each way.
const PULSES := 3
const PULSE_TIME := 0.2
const PULSE_GLOW := 2.5
## How much the button grows at the top of each pulse.
const PULSE_GROW := 1.08

var _bar: ProgressBar
var _pulse: Tween


func _init(toggle := false) -> void:
	theme_type_variation = UiTheme.MENU_BUTTON
	focus_mode = Control.FOCUS_NONE
	toggle_mode = toggle
	process_mode = Node.PROCESS_MODE_ALWAYS
	custom_minimum_size = Vector2(UiTokens.POWER_BUTTON_W, UiTokens.HUD_BUTTON)
	_bar = ProgressBar.new()
	_bar.theme_type_variation = UiTheme.POWER_BAR
	_bar.show_percentage = false
	_bar.max_value = 1.0
	_bar.step = 0.0
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.custom_minimum_size = Vector2(0.0, UiTokens.POWER_BAR_H)
	add_child(_bar)
	_bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE, Control.PRESET_MODE_MINSIZE,
		UiTokens.SPACE_2)


## How far the next charge is, 0..1; PowerUps.NO_BAR hides the bar.
func set_progress(progress: float) -> void:
	_bar.visible = progress >= 0.0
	_bar.value = maxf(progress, 0.0)


## Glows and pops PULSES times; the scale grows around the centre, so the layout stays.
func pulse() -> void:
	if _pulse:
		_pulse.kill()
	var glow := Color.WHITE * PULSE_GLOW
	glow.a = 1.0
	modulate = Color.WHITE
	scale = Vector2.ONE
	pivot_offset = size / 2.0
	_pulse = create_tween().set_loops(PULSES)
	_pulse.set_parallel(true)
	_pulse.tween_property(self, "modulate", glow, PULSE_TIME)
	_pulse.tween_property(self, "scale", Vector2.ONE * PULSE_GROW, PULSE_TIME)
	_pulse.chain()
	_pulse.tween_property(self, "modulate", Color.WHITE, PULSE_TIME)
	_pulse.tween_property(self, "scale", Vector2.ONE, PULSE_TIME)
