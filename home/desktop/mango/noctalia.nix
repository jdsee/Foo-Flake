{ config, ... }:
{
  programs.noctalia = {
    enable = true;
    settings = {
      mode = "dark";

      wallpaper.default.path = config.wallpaper.dark.primary;
      notification.enable_daemon = false;

      bar.default = {
        radius = 0;
        margin_ends = 0;
        margin_edge = 0;
        start = [ "workspaces" ];
        center = [ "clock" ];
        end = [ "cpu" "ram" "temp" "brightness" "battery" "volume" "tray" "control-center" ];
      };

      widget.clock.format = "{:%H:%M:%S}";
    };
  };
}
