{
    programs.hyprlock = {
        enable = true;
        settings = {
            general = {
                hide_cursor = true;
                ignore_empty_input = true;
                text_trim = true;
            };

            background = [
                {
                    monitor = "";
                    # hyprlock resolves relative paths from its working directory,
                    # not from the config, so the path is absolute like in hyprpaper
                    path = "~/.dotfiles/home-manager/modules/hypr/wallpapers/wallpaper2.jpeg";
                    blur_passes = 2;
                    blur_size = 4;
                }
            ];

            # default animations take 800 ms; the speed is in 100 ms units, 0 turns one off
            animations = {
                animation = [
                    "fadeIn, 1, 1, linear"
                    "fadeOut, 1, 1, linear"
                    "inputFieldColors, 1, 1, linear"
                    "inputFieldFade, 1, 1, linear"
                    "inputFieldWidth, 1, 1, linear"
                    "inputFieldDots, 0, 1, linear"
                ];
            };

            input-field = [
                {
                    monitor = "";
                    size = "15%, 4%";
                    halign = "center";
                    valign = "center";

                    font_family = "FiraCode Nerd Font Mono";
                    outline_thickness = 2;
                    rounding = 0;
                    # the placeholder is drawn at a quarter of the field height,
                    # so the icon only gets a normal size through an explicit one
                    placeholder_text = "<span size=\"25pt\">󰌾</span>";

                    # rofi: border, background, text
                    outer_color = "rgba(A64D82ff)";
                    inner_color = "rgba(1B1116cc)";
                    font_color = "rgb(EDECF7)";
                    # while the password is checked / after a wrong one: terminal yellow / red
                    check_color = "rgb(E8B4A5)";
                    fail_color = "rgb(A5D6E8)";
                    # caps lock / num lock is on: terminal yellow / blue
                    capslock_color = "rgb(E8B4A5)";
                    numlock_color = "rgb(5E9CAE)";
                }
            ];

            label = [
                {
                    monitor = "";
                    text = "$TIME";
                    text_align = "center";
                    font_family = "FiraCode Nerd Font Mono";
                    font_size = 120;
                    halign = "center";
                    valign = "center";
                    # y goes up from the center of the screen
                    position = "0, 200";

                    color = "rgb(EDECF7)";
                    # soft shadow: passes and size are its spread, boost is its darkness
                    shadow_passes = 1;
                    shadow_size = 3;
                    shadow_boost = 1.2;
                    shadow_color = "rgb(0D0726)";
                }
                {
                    monitor = "";
                    # weekday and day, in the language of the session locale
                    text = "cmd[update:60000] date +\"%A, %d %B\"";
                    text_align = "center";
                    font_family = "FiraCode Nerd Font Mono";
                    font_size = 28;
                    color = "rgb(6C7086)";
                    halign = "center";
                    valign = "center";
                    position = "0, 100";

                    # wider and darker than the clock's, so the grey text
                    # stays readable on the bright wallpaper
                    shadow_passes = 2;
                    shadow_size = 5;
                    shadow_boost = 1.5;
                    shadow_color = "rgb(0D0726)";
                }
            ];
        };
    };
}
