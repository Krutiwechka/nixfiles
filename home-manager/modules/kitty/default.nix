{config, ...}:

{
	imports = [
		./colors.nix
	];
	programs.kitty = {
		enable = true;
		font = {
		    name = "FiraCode Nerd Font Mono";
		    size = 13.0;
		};
		
		settings = {
		    bold_font = "auto";
		    italic_font = "auto";
		    bold_italic_font = "auto";
		    
		    force_ltr  = false;
		    disable_ligatures = "cursor";

		    cursor_shape = "block";
	        cursor_shape_unfocused = "hollow";
	        cursor_blink_interval = 0;
	        cursor_trail = 1;
			
			scrollback_lines = 5000;
	        scrollbar = "hovered";
	        scrollback_fill_enlarged_window = true;
			wheel_scroll_multiplier = "5.0";

			mouse_hide_wait = "-1.0";
			url_style = "curly";
			copy_on_select = true; 		

			notify_on_cmd_finish = ''unfocused 10.0 command notify-send "Kitty: command [%c] completed"'';

			enable_audio_bell = false;
			bell_on_tab = "!";
					
		    window_border_width = 0;
		    draw_minimal_borders = true;
		    single_window_margin_width = 0;
		    window_padding_width  = 0;
		    single_window_padding_width = 0;
		    hide_window_decorations = true;
		
		    window_logo_path  = toString ./pics/kafka_kitty.png;
		    window_logo_position = "bottom-right";
		    window_logo_alpha = "0.2";
		    window_logo_scale = 15;
		    confirm_os_window_close = 0;
	    
	        tab_bar_style = "powerline";
	        tab_bar_align = "left";
	        tab_bar_min_tabs = 2;
	        tab_powerline_style = "slanted";
	        tab_activity_symbol = "*";
	    
	    	kitty_mod = "ctrl+shift";
	        editor = "nvim";
		};	
			
		keybindings = {
		    "ctrl+c" = "copy_or_noop";
		    "kitty_mod+v" = "paste_from_clipboard";
		    "ctrl+v" = "paste_from_clipboard";
		    "kitty_mod+s" = "paste_from_selection";
		    "kitty_mod+o" = "pass_selection_to_program";

		    "kitty_mod+k" = "scroll_line_up";
		    "kitty_mod+page_up" = "scroll_page_up";
		    "kitty_mod+j" = "scroll_line_down";
		    "kitty_mod+home" = "scroll_home";
		    "kitty_mod+end" = "scroll_end";
		    "kitty_mod+z" = "scroll_to_prompt -1";
		    "kitty_mod+x" = "scroll_to_prompt 1";
		    # h / l switch tabs, so scrollback and layouts moved to alt+h / alt+l
		    "kitty_mod+alt+h" = "show_scrollback";
		    "kitty_mod+h" = "previous_tab";
		    "kitty_mod+l" = "next_tab";
		    "kitty_mod+alt+l" = "next_layout";
		    # the arrow keys no longer scroll or switch tabs
		    "kitty_mod+left" = "no_op";
		    "kitty_mod+down" = "no_op";
		    "kitty_mod+up" = "no_op";
		    "kitty_mod+right" = "no_op";
		    "kitty_mod+g" = "show_last_command_output";

			#"kitty_mod+n" = "launch --location=neighbor";
			"kitty_mod+f" = "launch --location=first";
		    "kitty_mod+enter" = "launch --cwd=current";
		    "kitty_mod+n" = "new_os_window_with_cwd";
		    "kitty_mod+w" = "close_window";
		};
	};
}
