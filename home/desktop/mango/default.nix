{ pkgs, lib, config, ... }: {
  home.packages = [ pkgs.mango ];

  # Live link to the repo, so edits apply via auto_reload_config without a rebuild
  xdg.configFile."mango/config.toml".source = config.lib.file.mkOutOfStoreSymlink
    "${config.home.homeDirectory}/foo-flake/home/desktop/mango/config.toml";

  # hyprpaper crashes under mango, so mango gets swaybg
  systemd.user.services.hyprpaper.Unit.ConditionEnvironment =
    lib.mkForce [ "WAYLAND_DISPLAY" "!XDG_CURRENT_DESKTOP=mango" ];

  systemd.user.services.swaybg = {
    Unit = {
      Description = "Wallpaper for mango";
      PartOf = [ "mango-session.target" ];
      After = [ "mango-session.target" ];
    };
    Service = {
      # Not in the repo: the photo is only kept locally
      ExecStart = "${lib.getExe pkgs.swaybg} -m fill -i ${config.xdg.configHome}/wallpaper/ninhbinh_wter.JPG";
      Restart = "on-failure";
      RestartSec = 10;
    };
    Install.WantedBy = [ "mango-session.target" ];
  };
}
