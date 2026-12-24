---@diagnostic disable: undefined-global

-- curves
local function define_curve(name, p1, p2)
	hl.curve(name, {
		type = "bezier",
		points = { p1, p2 },
	})
end

define_curve("default", { 0.12, 0.92 }, { 0.08, 1.0 })
define_curve("wind", { 0.12, 0.92 }, { 0.08, 1.0 })
define_curve("overshot", { 0.18, 0.95 }, { 0.22, 1.03 })
define_curve("linear", { 1, 1 }, { 1, 1 })

-- animation settings
local function animate(leaf, speed, bezier, style, enabled)
	hl.animation({
		leaf = leaf,
		enabled = enabled ~= false,
		speed = speed,
		bezier = bezier,
		style = style,
	})
end

local animations = {
	{ "windows", 4, "wind", "popin 60%" },
	{ "windowsIn", 4, "overshot", "popin 60%" },
	{ "windowsOut", 2, "overshot", "popin 60%" },
	{ "windowsMove", 4, "overshot", "slide" },

	{ "layers", 4, "default", "popin" },

	{ "fadeIn", 4, "default" },
	{ "fadeOut", 4, "default" },
	{ "fadeSwitch", 4, "default" },
	{ "fadeShadow", 4, "default" },
	{ "fadeDim", 4, "default" },
	{ "fadeLayers", 4, "default" },

	{ "workspaces", 4, "overshot", "slide" },
	{ "specialWorkspace", 4, "overshot", "slidefadevert 100%" },

	{ "border", 1, "linear" },
	{ "borderangle", 24, "linear", "loop" },
}

for _, animation in ipairs(animations) do
	animate(table.unpack(animation))
end
