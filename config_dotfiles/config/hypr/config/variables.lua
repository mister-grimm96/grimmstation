local vars = {
	-- system apps
	terminal = "footclient",
	browser = "firefox-developer-edition --new-tab",
	incognito = "firefox-developer-edition --new-tab --private-window",
	filemanager = "pcmanfm",
	pdfreader = "zathura",
	blueman = "~/.config/custom_scripts/launch_tui.sh bluetui",
	audio_settings = "pavucontrol",
	lockscreen = "swaylock -i ~/.config/walls/lock.png",
	backgrounds = '~/.config/custom_scripts/launch_tui.sh lf "$HOME/Pictures/backgrounds"',

	-- launcher
	app_menu = "rofi -show drun -disable-history -show-icons",
	command_menu_executables = "rofi -show run -disable-history",
	emoji_picker = 'rofimoji --prompt "Emoji" --max-recent 0 --selector rofi --action clipboard',
	active_windows = "~/.config/custom_scripts/hyprland_window_switcher.sh",

	-- custom scripts
	executables = "~/.config/custom_scripts/executeScripts.sh",
	powermenu = "~/.config/custom_scripts/power.sh",
	wlsunset = "~/.config/custom_scripts/wlsunset.sh",
	musicplayer = "~/.config/custom_scripts/launch_tui.sh cmus",
	chooseBackground = "~/.config/custom_scripts/chooseBackgroundImage.sh",
	waybarThemeSwitcher = "~/.config/custom_scripts/waybarThemeSwitcher.sh",

	-- custom scripts: bookmarks
	bookmarks = "~/.config/custom_scripts/bookmarks.sh tab all",
	bookmarks_window = "~/.config/custom_scripts/bookmarks.sh window all",
	bookmarks_private = "~/.config/custom_scripts/bookmarks.sh private all",

	bookmarks_category = "~/.config/custom_scripts/bookmarks.sh tab category",
	bookmarks_category_window = "~/.config/custom_scripts/bookmarks.sh window category",
	bookmarks_category_private = "~/.config/custom_scripts/bookmarks.sh private category",

	-- custom scripts: nmcli
	connect_network = "~/.config/custom_scripts/nmcli_connect_network.sh",
	delete_network = "~/.config/custom_scripts/nmcli_delete_network.sh",

	-- screenshot
	full_screenshot = [[grim ~/Pictures/screenshots/$(date +'%Y-%m-%d_%H-%M-%S.png') && notify-send -e "Screenshot taken"]],
	edit_screenshot = [[grim - | satty --no-window-decoration --filename - --output-filename ~/Pictures/screenshots/$(date '+%Y-%m-%d_%H-%M-%S.png')]],
}

return vars
