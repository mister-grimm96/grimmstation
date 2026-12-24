---@diagnostic disable: undefined-global
hl.on("hyprland.start", function()
	hl.exec_cmd("waybar")
	hl.exec_cmd("foot --server")
	hl.exec_cmd("/usr/lib/mate-polkit/polkit-mate-authentication-agent-1")
	hl.exec_cmd("$HOME/.config/custom_scripts/auto_start.sh")
end)
