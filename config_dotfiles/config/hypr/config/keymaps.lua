---@diagnostic disable: undefined-global
local vars = require("config.variables")
local mod = "SUPER"

-- =========================================================================
-- window cycling gestures
local function layoutGesture(direction, action)
	hl.gesture({
		fingers = 3,
		direction = direction,
		action = function()
			hl.dispatch(hl.dsp.layout(action))
		end,
	})
end

layoutGesture("left", "cycleprev")
layoutGesture("right", "cyclenext")

-- =========================================================================
-- cycle workspaces on the current monitor
local function workspaceGesture(direction, offset)
	hl.gesture({
		fingers = 3,
		direction = direction,
		action = function()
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
					local index = ((i - 1 + offset) % #workspaces) + 1

					hl.dispatch(hl.dsp.focus({
						workspace = tostring(workspaces[index].id),
					}))
					return
				end
			end
		end,
	})
end

workspaceGesture("up", -1)
workspaceGesture("down", 1)

-- =========================================================================
-- move to numbered workspaces
for i = 1, 10 do
	local key = tostring(i % 10)
	local workspace = tostring(i)

	hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = workspace }))

	hl.bind(
		mod .. " + SHIFT + " .. key,
		hl.dsp.window.move({
			workspace = workspace,
			follow = false,
		})
	)
end

-- =========================================================================
-- lockscreen
hl.bind(mod .. " + SHIFT + X", hl.dsp.exec_cmd(vars.lockscreen))

-- =========================================================================
-- reload hyprland
hl.bind(mod .. " + SHIFT + R", function()
	os.execute("pkill -x waybar")
	hl.dispatch(hl.dsp.reload_config())
	hl.exec_cmd("waybar")
end)

-- =========================================================================
-- change master layout orientation
hl.bind(mod .. " + SHIFT + O", hl.dsp.layout("orientationcycle bottom left"))

-- swap with master
hl.bind(mod .. " + SHIFT + I", hl.dsp.layout("swapwithmaster ignoremaster"))

-- =========================================================================
-- close active window
hl.bind(mod .. " + SHIFT + Q", hl.dsp.window.close())

-- =========================================================================
-- fullscreen and maximize windows
local function toggleWindowMode(key, mode)
	hl.bind(
		mod .. " + " .. key,
		hl.dsp.window.fullscreen({
			mode = mode,
			action = "toggle",
		})
	)
end

toggleWindowMode("U", "fullscreen")
toggleWindowMode("M", "maximized")

-- =========================================================================
-- floating modifier: mouse
local function floatingWindowBind(button, action)
	hl.bind(mod .. " + mouse:" .. button, function()
		local win = hl.get_active_window()

		if win and win.floating then
			hl.dispatch(action())
		end
	end, { mouse = true })
end

floatingWindowBind(272, hl.dsp.window.drag)
floatingWindowBind(273, hl.dsp.window.resize)

-- =========================================================================
-- toggle floating and center the window
local function centerFloatingWindow()
	local monitor = hl.get_active_monitor()
	if not monitor then
		return
	end

	local width = math.floor(monitor.width / monitor.scale * 0.73)
	local height = math.floor(monitor.height / monitor.scale * 0.75)

	hl.dispatch(hl.dsp.window.resize({
		x = width,
		y = height,
		relative = false,
	}))

	hl.dispatch(hl.dsp.window.center())
end

-- Toggle floating window
hl.bind(mod .. " + SPACE", function()
	local window = hl.get_active_window()
	if not window then
		return
	end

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

	if window.floating then
		hl.dispatch(hl.dsp.window.float({ action = "unset" }))
		return
	end

	hl.dispatch(hl.dsp.window.float({ action = "set" }))
	centerFloatingWindow()
end)

-- Center floating window
hl.bind(mod .. " + SHIFT + SPACE", function()
	local window = hl.get_active_window()

	if not window or not window.floating then
		return
	end

	centerFloatingWindow()
end)

-- Center window
hl.bind(mod .. " + SHIFT + Y", hl.dsp.window.center())

-- =========================================================================
-- focus between active windows
local directions = {
	h = "left",
	j = "down",
	k = "up",
	l = "right",
}

-- focus windows
for key, direction in pairs(directions) do
	hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = direction }))
end

-- move windows
for key, direction in pairs(directions) do
	hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = direction }))
end

-- =========================================================================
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

-- =========================================================================
-- cycle fullscreened / regular windows
hl.bind(mod .. " + SHIFT + N", hl.dsp.window.cycle_next({ next = true }))
hl.bind(mod .. " + SHIFT + P", hl.dsp.window.cycle_next({ next = false }))

-- =========================================================================
-- toggle between workspaces
local function switchWorkspace(key, offset)
	hl.bind(key, function()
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
				local index = ((i - 1 + offset) % #workspaces) + 1

				hl.dispatch(hl.dsp.focus({
					workspace = tostring(workspaces[index].id),
				}))
				return
			end
		end
	end)
end

switchWorkspace(mod .. " + TAB", 1)
switchWorkspace("ALT + TAB", -1)

-- =========================================================================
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
		{ repeating = true }
	)
end

-- =========================================================================
-- screenshots
hl.bind("PRINT", hl.dsp.exec_cmd(vars.full_screenshot))
hl.bind(mod .. " + PRINT", hl.dsp.exec_cmd(vars.edit_screenshot))

-- =========================================================================
-- submap: launch
hl.define_submap("launch", "reset", function()
	hl.bind(mod .. " + RETURN", hl.dsp.exec_cmd(vars.terminal))
	hl.bind(mod .. " + W", hl.dsp.exec_cmd(vars.browser))
	hl.bind(mod .. " + I", hl.dsp.exec_cmd(vars.incognito))
	hl.bind(mod .. " + N", hl.dsp.exec_cmd(vars.filemanager))
	hl.bind(mod .. " + O", hl.dsp.exec_cmd(vars.pdfreader))
	hl.bind(mod .. " + B", hl.dsp.exec_cmd(vars.blueman))
	hl.bind(mod .. " + P", hl.dsp.exec_cmd(vars.audio_settings))
	hl.bind(mod .. " + M", hl.dsp.exec_cmd(vars.musicplayer))
	hl.bind(mod .. " + U", hl.dsp.exec_cmd(vars.backgrounds))

	hl.bind("ESCAPE", hl.dsp.submap("reset"))
	hl.bind("SUPER_L", hl.dsp.submap("reset"))
	hl.bind("RETURN", hl.dsp.submap("reset"))
	hl.bind("SPACE", hl.dsp.submap("reset"))
end)

-- =========================================================================
-- submap: picker
hl.define_submap("picker", "reset", function()
	hl.bind(mod .. " + D", hl.dsp.exec_cmd(vars.app_menu))
	hl.bind(mod .. " + SHIFT + D", hl.dsp.exec_cmd(vars.command_menu_executables))
	hl.bind(mod .. " + W", hl.dsp.exec_cmd(vars.active_windows))
	hl.bind(mod .. " + E", hl.dsp.exec_cmd(vars.emoji_picker))
	hl.bind(mod .. " + SHIFT + E", hl.dsp.exec_cmd(vars.powermenu))

	hl.bind("ESCAPE", hl.dsp.submap("reset"))
	hl.bind("SUPER_L", hl.dsp.submap("reset"))
	hl.bind("RETURN", hl.dsp.submap("reset"))
	hl.bind("SPACE", hl.dsp.submap("reset"))
end)

-- =========================================================================
-- submap: bookmarks
hl.define_submap("bookmarks", "reset", function()
	hl.bind("M", hl.dsp.exec_cmd(vars.bookmarks))
	hl.bind("SHIFT + M", hl.dsp.exec_cmd(vars.bookmarks_private))
	hl.bind("N", hl.dsp.exec_cmd(vars.bookmarks_window))

	hl.bind("ESCAPE", hl.dsp.submap("reset"))
	hl.bind("SUPER_L", hl.dsp.submap("reset"))
	hl.bind("RETURN", hl.dsp.submap("reset"))
	hl.bind("SPACE", hl.dsp.submap("reset"))
end)

-- =========================================================================
-- submap: bookmarks category
hl.define_submap("bookmarks_category", "reset", function()
	hl.bind("M", hl.dsp.exec_cmd(vars.bookmarks_category))
	hl.bind("SHIFT + M", hl.dsp.exec_cmd(vars.bookmarks_category_private))
	hl.bind("N", hl.dsp.exec_cmd(vars.bookmarks_category_window))

	hl.bind("ESCAPE", hl.dsp.submap("reset"))
	hl.bind("SUPER_L", hl.dsp.submap("reset"))
	hl.bind("RETURN", hl.dsp.submap("reset"))
	hl.bind("SPACE", hl.dsp.submap("reset"))
end)

-- =========================================================================
-- submap: notifications
hl.define_submap("notify", function()
	hl.bind("M", hl.dsp.exec_cmd("makoctl restore"))
	hl.bind("SHIFT + M", function()
		hl.dispatch(hl.dsp.exec_cmd("makoctl dismiss --all"))
		hl.dispatch(hl.dsp.submap("reset"))
	end)

	hl.bind("ESCAPE", hl.dsp.submap("reset"))
	hl.bind("SUPER_L", hl.dsp.submap("reset"))
	hl.bind("RETURN", hl.dsp.submap("reset"))
	hl.bind("SPACE", hl.dsp.submap("reset"))
end)

-- =========================================================================
-- submap: scripts
hl.define_submap("script", "reset", function()
	hl.bind("B", hl.dsp.exec_cmd(vars.waybarThemeSwitcher))
	hl.bind("T", hl.dsp.exec_cmd(vars.wlsunset))
	hl.bind("W", hl.dsp.exec_cmd(vars.chooseBackground))
	hl.bind("X", hl.dsp.exec_cmd(vars.executables))
	hl.bind("N", hl.dsp.exec_cmd(vars.connect_network))
	hl.bind("SHIFT + N", hl.dsp.exec_cmd(vars.delete_network))

	hl.bind("ESCAPE", hl.dsp.submap("reset"))
	hl.bind("SUPER_L", hl.dsp.submap("reset"))
	hl.bind("RETURN", hl.dsp.submap("reset"))
	hl.bind("SPACE", hl.dsp.submap("reset"))
end)

-- =========================================================================
-- submap triggers
hl.bind(mod .. " + D", hl.dsp.submap("picker"))
hl.bind(mod .. " + RETURN", hl.dsp.submap("launch"))
hl.bind(mod .. " + SHIFT + W", hl.dsp.submap("bookmarks"))
hl.bind(mod .. " + SHIFT + E", hl.dsp.submap("bookmarks_category"))
hl.bind(mod .. " + SHIFT + S", hl.dsp.submap("script"))
hl.bind(mod .. " + SHIFT + M", hl.dsp.submap("notify"))

-- =========================================================================
-- brightness control
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set +5%"), { repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl --min-value=1 set 5%-"), { repeating = true })
hl.bind(mod .. " + F4", hl.dsp.exec_cmd("brightnessctl set +5%"), { repeating = true })
hl.bind(mod .. " + F3", hl.dsp.exec_cmd("brightnessctl --min-value=1 set 5%-"), { repeating = true })

-- =========================================================================
-- audio controls
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("pactl set-sink-volume 0 +5%"), { repeating = true, locked = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("pactl set-sink-volume 0 -5%"), { repeating = true, locked = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("pactl set-sink-mute 0 toggle"), { locked = true })
hl.bind(mod .. " + F7", hl.dsp.exec_cmd("pactl set-sink-volume 0 +5%"), { repeating = true })
hl.bind(mod .. " + F6", hl.dsp.exec_cmd("pactl set-sink-volume 0 -5%"), { repeating = true })
hl.bind(mod .. " + F5", hl.dsp.exec_cmd("pactl set-sink-mute 0 toggle"))

-- =========================================================================
-- control media players
hl.bind(mod .. " + SHIFT + UP", hl.dsp.exec_cmd("playerctl play"), { locked = true })
hl.bind(mod .. " + SHIFT + DOWN", hl.dsp.exec_cmd("playerctl pause"), { locked = true })
hl.bind(mod .. " + SHIFT + RIGHT", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind(mod .. " + SHIFT + LEFT", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl pause"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
