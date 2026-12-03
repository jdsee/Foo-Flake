{ config, ... }:
{
  programs.hyprlock = {
    enable = true;
    settings = {
      general = {
        hide_cursor = true;
        no_fade_in = false;
        grace = 0;
        disable_loading_bar = false;
      };

      # Background is per-monitor: "" (= every monitor without a more
      # specific match) gets the primary wallpaper, the portrait secondary
      # monitor gets its own matching image.
      background = [
        {
          monitor = "";
          path = "${config.wallpaper.dark.primary}";
          blur_passes = 3;
          contrast = 0.8916;
          brightness = 0.8172;
          vibrancy = 0.1696;
          vibrancy_darkness = 0.0;
        }
        {
          monitor = "desc:${config.monitors.secondary}";
          path = "${config.wallpaper.dark.secondary}";
          blur_passes = 3;
          contrast = 0.8916;
          brightness = 0.8172;
          vibrancy = 0.1696;
          vibrancy_darkness = 0.0;
        }
      ];

      # label/shape/input-field all target every monitor ("") rather than
      # hardcoded output names, so they also render on the built-in screen
      # (whose output name isn't guaranteed to be "eDP-1"). Positions are
      # percentages (not fixed px) so the gaps between elements stay
      # proportional across monitors with different scales/resolutions —
      # fixed-px offsets combined with %-sized boxes collided on the
      # laptop panel's auto-picked 1.6 scale.
      label = [
        {
          monitor = "";
          text = "cmd[update:1000] echo -e \"$(date +\"%A, %B %d\")\"";
          color = "rgba(216, 222, 233, 0.70)";
          font_size = 20;
          font_family = "Geist Mono Nerd Font";
          position = "0, 12%";
          halign = "center";
          valign = "center";
        }
        {
          monitor = "";
          text = "cmd[update:1000] echo \"<span>$(date +\"%I:%M\")</span>\"";
          color = "rgba(216, 222, 233, 0.70)";
          font_size = 90;
          font_family = "Geist Mono Nerd Font";
          position = "0, 4.6%";
          halign = "center";
          valign = "center";
        }
        {
          monitor = "";
          text = "    $USER";
          color = "rgba(216, 222, 233, 0.80)";
          font_size = 16;
          font_family = "Geist Mono Nerd Font";
          position = "0, -8.3%";
          halign = "center";
          valign = "center";
        }
      ];

      shape = [
        {
          monitor = "";
          size = "18%, 6%";
          color = "rgba(255, 255, 255, .1)";
          rounding = -1;
          border_size = 0;
          position = "0, -8.3%";
          halign = "center";
          valign = "center";
        }
      ];

      input-field = [
        {
          monitor = "";
          size = "18%, 6%";
          outline_thickness = 2;
          dots_size = 0.2;
          dots_spacing = 0.2;
          dots_center = true;
          outer_color = "rgba(0, 0, 0, 0)";
          inner_color = "rgba(255, 255, 255, 0.1)";
          font_color = "rgb(200, 200, 200)";
          fade_on_empty = false;
          font_family = "Geist Mono Nerd Font";
          placeholder_text = "<i><span foreground=\"##ffffff99\">Enter Password</span></i>";
          hide_input = false;
          position = "0, -15.7%";
          halign = "center";
          valign = "center";
        }
      ];
    };
  };
}
