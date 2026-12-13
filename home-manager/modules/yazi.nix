{ ... }:

{
	programs.yazi = {
		enable = true;
		enableZshIntegration = true;

		# xdg-open itself doesn't wait for the GUI app it forks, so yazi
		# closes the pipe and the app exits; orphan = true redirects
		# stdout/stderr to /dev/null (the same fix as upstream PR #3581)
		settings.opener.open = [
			{
				run = "xdg-open %s1";
				desc = "Open";
				orphan = true;
				for = "unix";
			}
		];

		# default sort by modification time (newest first)
		# press 'os' in yazi to toggle: mtime → alphabetical → extension → size → ...
		settings.mgr.sort_by = "mtime";
		settings.mgr.reverse = true;
		settings.mgr.dir_first = true;

		keymap.mgr.prepend_keymap = [
			# quick access
			{ on = [ "g" "d" ]; run = "cd ~/Downloads"; desc = "Go ~/Downloads"; }
			{ on = [ "g" "l" ]; run = "cd ~/labs"; desc = "Go ~/labs"; }
			{ on = [ "g" "D" ]; run = "cd ~/Documents"; desc = "Go ~/Documents"; }
			# search
			{ on = "F"; run = "search --via=fd"; desc = "Search file names (fd)"; }
			{ on = "S"; run = "search --via=rg"; desc = "Search file contents (ripgrep)"; }
			# toggle sort mode: mtime (date) → natural (human) → alphabetical (name)
			{ on = [ "o" "s" ]; run = "sort mtime natural alphabetical"; desc = "Toggle sort: date ↔ natural ↔ name"; }
		];
	};

	# "open containing folder" from GUI apps → yazi in kitty instead of thunar
	xdg.desktopEntries.yazi-picker = {
		name = "Yazi";
		exec = "kitty --class yazi-picker yazi %f";
		icon = "yazi";
		categories = [ "System" "FileManager" ];
		mimeType = [ "inode/directory" ];
	};

	xdg.mimeApps.defaultApplications."inode/directory" = [ "yazi-picker.desktop" ];
}
