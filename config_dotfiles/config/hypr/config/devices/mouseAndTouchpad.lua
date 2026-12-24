---@diagnostic disable: undefined-global
hl.config({
	input = {
		follow_mouse = 2,
		float_switch_override_focus = 0,
		sensitivity = 0,
		touchpad = {
			natural_scroll = false,
			disable_while_typing = true,
		},
	},

	cursor = {
		inactive_timeout = 3,
	},
})

hl.device({
	name = "epic-mouse-v1",
	sensitivity = -0.5,
})

