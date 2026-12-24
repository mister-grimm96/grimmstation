---@diagnostic disable: undefined-global
local vars = require("config.variables")
local mod = "SUPER"

-- =========================================================================
-- helper functions

-- exicuter
local function exec(command)
	return hl.dsp.exec_cmd(command)
end

-- dispatcher
local function dispatch(command)
	hl.dispatch(exec(command))
end

-- reset to normal
local function reset_submap()
	return hl.dsp.submap("reset")
end

-- dispatch and reset
local function exec_and_reset(command)
	return function()
		dispatch(command)
		hl.dispatch(hl.dsp.submap("reset"))
	end
end

-- =========================================================================
-- gestures
hl.gesture({
	fingers = 3,
	direction = "right",
	action = function()
		hl.dispatch(hl.dsp.window.cycle_next({ next = true }))
	end,
})

hl.gesture({
	fingers = 3,
	direction = "left",
	action = function()
		hl.dispatch(hl.dsp.window.cycle_next({ next = false }))
	end,
})

-- =========================================================================
-- Cycle workspaces on the current monitor
local function cycle_workspace(direction)
	local active = hl.get_active_workspace()

	if not active then
		return
	end

	local workspaces = {}

	for _, workspace in ipairs(hl.get_workspaces()) do
		if not workspace.special and workspace.monitor.name == active.monitor.name then
			table.insert(workspaces, workspace)
		end
	end

	table.sort(workspaces, function(a, b)
		return a.id < b.id
	end)

	for i, workspace in ipairs(workspaces) do
		if workspace.id == active.id then
			local count = #workspaces
			local index = ((i - 1 + direction) % count) + 1

			hl.dispatch(hl.dsp.focus({
				workspace = tostring(workspaces[index].id),
			}))
			return
		end
	end
end

-- =========================================================
-- swipe gesture
hl.gesture({
	fingers = 3,
	direction = "up",
	action = function()
		cycle_workspace(-1)
	end,
})

hl.gesture({
	fingers = 3,
	direction = "down",
	action = function()
		cycle_workspace(1)
	end,
})

-- =========================================================
-- move to numbered workspaces
for i = 1, 10 do
	local key = tostring(i % 10)
	local workspace = tostring(i)

	-- Switch workspace
	hl.bind(
		mod .. " + " .. key,
		hl.dsp.focus({
			workspace = workspace,
		})
	)

	-- move focused window without following it
	hl.bind(
		mod .. " + SHIFT + " .. key,
		hl.dsp.window.move({
			workspace = workspace,
			follow = false,
		})
	)
end

-- =========================================================
-- Lockscreen
hl.bind(mod .. " + SHIFT + X", exec(vars.lockscreen))

-- =========================================================
-- reload hyprland
hl.bind(mod .. " + SHIFT + R", function()
	os.execute("pkill -x waybar")
	hl.dispatch(hl.dsp.reload_config())
	hl.exec_cmd("waybar")
end)

-- =========================================================
-- change master layout orientation
hl.bind(mod .. " + SHIFT + O", hl.dsp.layout("orientationcycle bottom left"))

-- swap with master
hl.bind(mod .. " + SHIFT + I", hl.dsp.layout("swapwithmaster ignoremaster"))

-- =========================================================
-- close active window
hl.bind(mod .. " + SHIFT + Q", hl.dsp.window.close())

-- =========================================================
-- fullscreen and maximize windows
hl.bind(
	mod .. " + U",
	hl.dsp.window.fullscreen({
		mode = "fullscreen",
		action = "toggle",
	})
)

hl.bind(
	mod .. " + M",
	hl.dsp.window.fullscreen({
		mode = "maximized",
		action = "toggle",
	})
)

-- =========================================================
-- floating modifier: mouse
hl.bind(mod .. " + mouse:272", function()
	local win = hl.get_active_window()

	if win and win.floating then
		hl.dispatch(hl.dsp.window.drag())
	end
end, { mouse = true })

hl.bind(mod .. " + mouse:273", function()
	local win = hl.get_active_window()

	if win and win.floating then
		hl.dispatch(hl.dsp.window.resize())
	end
end, { mouse = true })

-- =========================================================

-- toggle floating and center the window
hl.bind(mod .. " + SPACE", function()
	local window = hl.get_active_window()
	local monitor = hl.get_active_monitor()

	if not window or not monitor then
		return
	end

	-- Restore fullscreen/maximized state if necessary
	local state = window.fullscreen

	if state == 2 or state == 3 then
		hl.dispatch(hl.dsp.window.fullscreen({
			mode = "fullscreen",
			action = "unset",
		}))
	end

	if state == 1 or state == 3 then
		hl.dispatch(hl.dsp.window.fullscreen({
			mode = "maximized",
			action = "unset",
		}))
	end

	-- Toggle floating
	if window.floating then
		hl.dispatch(hl.dsp.window.float({
			action = "unset",
		}))
		return
	end

	hl.dispatch(hl.dsp.window.float({
		action = "set",
	}))

	-- Resize and center
	local width = math.floor(monitor.width / monitor.scale * 0.73)
	local height = math.floor(monitor.height / monitor.scale * 0.75)

	hl.dispatch(hl.dsp.window.resize({
		x = width,
		y = height,
		relative = false,
	}))

	hl.dispatch(hl.dsp.window.center())
end)

-- Center floating window
hl.bind(mod .. " + SHIFT + SPACE", function()
	local window = hl.get_active_window()
	local monitor = hl.get_active_monitor()

	if not window or not monitor or not window.floating then
		return
	end

	local width = math.floor((monitor.width / monitor.scale) * 0.73)
	local height = math.floor((monitor.height / monitor.scale) * 0.75)

	hl.dispatch(hl.dsp.window.resize({
		x = width,
		y = height,
		relative = false,
	}))

	hl.dispatch(hl.dsp.window.center())
end)

hl.bind(mod .. " + SHIFT + Y", hl.dsp.window.center())

-- =========================================================
-- focus between active windows
local directions = {
	h = "left",
	j = "down",
	k = "up",
	l = "right",
}

for key, direction in pairs(directions) do
	hl.bind(
		mod .. " + " .. key,
		hl.dsp.focus({
			direction = direction,
		})
	)
end

hl.bind(mod .. " + SHIFT + T", function()
	hl.dispatch(hl.dsp.layout("mfact exact 0.5"))
end)

-- =========================================================
-- focus between floating and tiled windows

hl.bind(mod .. " + N", function()
	local active = hl.get_active_window()

	if not active then
		return
	end

	hl.dispatch(hl.dsp.window.cycle_next({
		floating = not active.floating,
		tiled = active.floating,
		next = true,
	}))
end)

-- Cycle fullscreened / regular windows
hl.bind(
	mod .. " + SHIFT + N",
	hl.dsp.window.cycle_next({
		next = true,
	})
)

hl.bind(
	mod .. " + SHIFT + P",
	hl.dsp.window.cycle_next({
		next = false,
	})
)

-- =========================================================
-- toggle between workspaces
hl.bind(mod .. " + TAB", function()
	cycle_workspace(1)
end)

hl.bind("ALT + TAB", function()
	cycle_workspace(-1)
end)

for key, direction in pairs(directions) do
	hl.bind(
		mod .. " + SHIFT + " .. key,
		hl.dsp.window.move({
			direction = direction,
		})
	)
end

-- =========================================================
-- window resize
local resize = {
	h = { x = -20, y = 0 },
	j = { x = 0, y = -20 },
	k = { x = 0, y = 20 },
	l = { x = 20, y = 0 },
}

for key, size in pairs(resize) do
	hl.bind(
		mod .. " + CTRL + " .. key,
		hl.dsp.window.resize({
			x = size.x,
			y = size.y,
			relative = true,
		}),
		{
			repeating = true,
		}
	)
end

-- =========================================================
-- screenshots
hl.bind("PRINT", exec(vars.full_screenshot))
hl.bind(mod .. " + PRINT", exec(vars.edit_screenshot))

-- =========================================================
-- submap: launch
hl.define_submap("launch", "reset", function()
	hl.bind(mod .. " + RETURN", exec(vars.terminal))
	hl.bind(mod .. " + W", exec(vars.browser))
	hl.bind(mod .. " + I", exec(vars.incognito))
	hl.bind(mod .. " + N", exec(vars.filemanager))
	hl.bind(mod .. " + O", exec(vars.pdfreader))
	hl.bind(mod .. " + B", exec(vars.blueman))
	hl.bind(mod .. " + P", exec(vars.audio_settings))
	hl.bind(mod .. " + M", exec(vars.musicplayer))
	hl.bind(mod .. " + U", exec(vars.backgrounds))

	hl.bind("ESCAPE", reset_submap())
	hl.bind("SUPER_L", reset_submap())
	hl.bind("RETURN", reset_submap())
	hl.bind("SPACE", reset_submap())
end)

-- =========================================================
-- submap: picker
hl.define_submap("picker", "reset", function()
	hl.bind(mod .. " + D", exec(vars.app_menu))
	hl.bind(mod .. " + SHIFT + D", exec(vars.command_menu_executables))
	hl.bind(mod .. " + W", exec(vars.active_windows))
	hl.bind(mod .. " + E", exec(vars.emoji_picker))
	hl.bind(mod .. " + SHIFT + E", exec(vars.powermenu))

	hl.bind("ESCAPE", reset_submap())
	hl.bind("SUPER_L", reset_submap())
	hl.bind("RETURN", reset_submap())
	hl.bind("SPACE", reset_submap())
end)

-- =========================================================
-- submap: bookmarks
hl.define_submap("bookmarks", "reset", function()
	hl.bind("M", exec(vars.bookmarks))
	hl.bind("SHIFT + M", exec(vars.bookmarks_private))
	hl.bind("N", exec(vars.bookmarks_window))

	hl.bind("ESCAPE", reset_submap())
	hl.bind("SUPER_L", reset_submap())
	hl.bind("RETURN", reset_submap())
	hl.bind("SPACE", reset_submap())
end)

-- =========================================================
-- submap: bookmarks category
hl.define_submap("bookmarks_category", "reset", function()
	hl.bind("M", exec(vars.bookmarks_category))
	hl.bind("SHIFT + M", exec(vars.bookmarks_category_private))
	hl.bind("N", exec(vars.bookmarks_category_window))

	hl.bind("ESCAPE", reset_submap())
	hl.bind("SUPER_L", reset_submap())
	hl.bind("RETURN", reset_submap())
	hl.bind("SPACE", reset_submap())
end)

-- =========================================================
-- submap: notifications
-- restore does not exit the submap.
hl.define_submap("notify", function()
	hl.bind("M", exec("makoctl restore"))
	hl.bind("SHIFT + M", exec_and_reset("makoctl dismiss --all"))

	hl.bind("ESCAPE", reset_submap())
	hl.bind("SUPER_L", reset_submap())
	hl.bind("RETURN", reset_submap())
	hl.bind("SPACE", reset_submap())
end)

-- =========================================================
-- submap: scripts
hl.define_submap("script", "reset", function()
	hl.bind("B", exec(vars.waybarThemeSwitcher))
	hl.bind("T", exec(vars.wlsunset))
	hl.bind("W", exec(vars.chooseBackground))
	hl.bind("X", exec(vars.executables))
	hl.bind("N", exec(vars.connect_network))
	hl.bind("SHIFT + N", exec(vars.delete_network))

	hl.bind("ESCAPE", reset_submap())
	hl.bind("SUPER_L", reset_submap())
	hl.bind("RETURN", reset_submap())
	hl.bind("SPACE", reset_submap())
end)

-- =========================================================
-- submap triggers
hl.bind(mod .. " + D", hl.dsp.submap("picker"))
hl.bind(mod .. " + RETURN", hl.dsp.submap("launch"))
hl.bind(mod .. " + SHIFT + W", hl.dsp.submap("bookmarks"))
hl.bind(mod .. " + SHIFT + E", hl.dsp.submap("bookmarks_category"))
hl.bind(mod .. " + SHIFT + S", hl.dsp.submap("script"))
hl.bind(mod .. " + SHIFT + M", hl.dsp.submap("notify"))

-- =========================================================
-- brightness control
local brightness_up = "brightnessctl set +5%"
local brightness_down = "brightnessctl --min-value=1 set 5%-"

hl.bind("XF86MonBrightnessUp", exec(brightness_up), { repeating = true })
hl.bind("XF86MonBrightnessDown", exec(brightness_down), { repeating = true })
hl.bind(mod .. " + F4", exec(brightness_up), { repeating = true })
hl.bind(mod .. " + F3", exec(brightness_down), { repeating = true })

-- =========================================================
-- audio controls
local volume_up = "pactl set-sink-volume 0 +5%"
local volume_down = "pactl set-sink-volume 0 -5%"
local volume_mute = "pactl set-sink-mute 0 toggle"

hl.bind("XF86AudioRaiseVolume", exec(volume_up), { repeating = true, locked = true })
hl.bind("XF86AudioLowerVolume", exec(volume_down), { repeating = true, locked = true })
hl.bind("XF86AudioMute", exec(volume_mute), { locked = true })
hl.bind(mod .. " + F7", exec(volume_up), { repeating = true })
hl.bind(mod .. " + F6", exec(volume_down), { repeating = true })
hl.bind(mod .. " + F5", exec(volume_mute))

-- =========================================================
-- control mediea players
local player = {
	play = "playerctl play",
	pause = "playerctl pause",
	next = "playerctl next",
	previous = "playerctl previous",
}

hl.bind(mod .. " + SHIFT + UP", exec(player.play), { locked = true })
hl.bind(mod .. " + SHIFT + DOWN", exec(player.pause), { locked = true })
hl.bind(mod .. " + SHIFT + RIGHT", exec(player.next), { locked = true })
hl.bind(mod .. " + SHIFT + LEFT", exec(player.previous), { locked = true })
hl.bind("XF86AudioPlay", exec(player.play), { locked = true })
hl.bind("XF86AudioPause", exec(player.pause), { locked = true })
hl.bind("XF86AudioNext", exec(player.next), { locked = true })
hl.bind("XF86AudioPrev", exec(player.previous), { locked = true })
