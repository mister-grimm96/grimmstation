---@diagnostic disable: undefined-global
hl.config({
	general = {
		gaps_in = 2,
		gaps_out = 5,
		border_size = 3,

		col = {
			active_border = "rgb(d8a657)",
			inactive_border = "rgb(595959)",
		},
		resize_on_border = false,
		allow_tearing = false,
		layout = "master",
		no_focus_fallback = true,
	},

	layers = {
		allow_new_top_layers_over_existing_fullscreen = true,
	},

	decoration = {
		rounding = 0,
		active_opacity = 1.0,
		inactive_opacity = 1.0,
		shadow = {
			enabled = false,
		},
		blur = {
			enabled = false,
		},
	},

	gestures = {
		workspace_swipe_create_new = false,
	},

	master = {
		mfact = 0.5,
		new_on_top = true,
		new_on_active = "before",
		new_status = "slave",
	},

	xwayland = {
		enabled = true,
		force_zero_scaling = true,
	},

	animations = {
		enabled = true,
	},

	misc = {
		on_focus_under_fullscreen = 1,
		exit_window_retains_fullscreen = true,
		enable_anr_dialog = false,
		disable_splash_rendering = true,
		disable_hyprland_logo = true,
		disable_autoreload = true,
		background_color = "rgb(222222)",
	},

	ecosystem = {
		no_update_news = true,
	},
})
