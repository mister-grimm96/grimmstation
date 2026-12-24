---@diagnostic disable: undefined-global
-- helpers
local function app_rule(class, effects, extra_match)
	local match = {
		class = class,
	}

	if extra_match then
		for key, value in pairs(extra_match) do
			match[key] = value
		end
	end

	local rule = {
		match = match,
	}

	for key, value in pairs(effects) do
		rule[key] = value
	end

	hl.window_rule(rule)
end

local function dialog_rule(class, title)
	app_rule(class, {
		float = true,
		center = true,
		size = {
			"monitor_w * 0.73",
			"monitor_h * 0.75",
		},
	}, {
		title = title,
	})
end

local function floating_app(class)
	app_rule(class, {
		float = true,
		center = true,
		size = {
			"monitor_w * 0.73",
			"monitor_h * 0.75",
		},
	})
end

-- -- blur foot
-- hl.window_rule({
-- 	match = {
-- 		class = "negative:^(foot|footclient)$",
-- 	},
-- 	no_blur = true,
-- })

-- Regex patterns
local regex = {
	gimp = "(?i).*gimp.*",
	satty = "(?i).*satty.*",
	blueman_pavu = "(?i).*(blueman-manager|pavucontrol).*",
	portal = "(?i).*xdg-desktop-portal-gtk.*",
	telegram = "(?i).*telegram.*",
	soffice = "(?i).*soffice.*",
	qbittorrent = "(?i).*qbittorrent.*",
	inkscape = "(?i).*inkscape.*",
	obs = ".*OBS.*",
	localsend = "(?i).*localsend.*",
}

-- Center already-floating windows, except GIMP
hl.window_rule({
	match = {
		class = "negative:" .. regex.gimp,
		float = true,
	},
	center = true,
})

-- Satty
hl.window_rule({
	match = {
		class = regex.satty,
		title = regex.satty,
	},
	tile = true,
})

hl.window_rule({
	match = {
		class = regex.satty,
		title = regex.satty,
	},
	fullscreen_state = "2 0",
})

-- Floating applications
floating_app(regex.blueman_pavu)

-- XDG desktop portal
app_rule(regex.portal, {
	float = true,
})

app_rule(regex.portal, {
	center = true,
	size = {
		"monitor_w * 0.73",
		"monitor_h * 0.75",
	},
}, {
	xwayland = false,
})

-- Telegram file chooser
dialog_rule(regex.telegram, "(?i).*choose file.*")

-- LibreOffice open dialog
dialog_rule(regex.soffice, "^Open$")

-- qBittorrent
app_rule(regex.qbittorrent, {
	float = true,
	center = true,
}, {
	initial_title = "negative:(?i).*qbittorrent v.*",
})

app_rule(regex.qbittorrent, {
	size = {
		"monitor_w * 0.73",
		"monitor_h * 0.75",
	},
}, {
	title = "(?i).*open torrent file.*",
})

-- GIMP
app_rule(regex.gimp, {
	float = true,
	center = true,
}, {
	initial_title = "negative:(?i).*gnu image manipulation program.*",
})

app_rule(regex.gimp, {
	size = {
		"monitor_w * 0.73",
		"monitor_h * 0.75",
	},
}, {
	title = "(?i).*open image.*",
})

-- Inkscape
app_rule(regex.inkscape, {
	float = true,
	center = true,
}, {
	initial_title = "negative:(?i).*new document.*",
})

app_rule(regex.inkscape, {
	size = {
		"monitor_w * 0.73",
		"monitor_h * 0.75",
	},
}, {
	title = "(?i).*select file to open.*",
})

-- OBS
app_rule(regex.obs, {
	float = true,
	center = true,
}, {
	initial_title = "negative:.*OBS.*",
})

-- LocalSend file chooser
dialog_rule(regex.localsend, "(?i).*open file.*")
