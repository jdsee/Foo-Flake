{ pkgs, lib, config, ... }: {
  imports = [ ./noctalia.nix ];

  home.packages = [ pkgs.mango ];

  xdg.configFile."mango/config.toml".source = config.lib.file.mkOutOfStoreSymlink
    "${config.home.homeDirectory}/foo-flake/home/desktop/mango/config.toml";

  systemd.user.services.hyprpaper.Unit.ConditionEnvironment =
    lib.mkForce [ "WAYLAND_DISPLAY" "!XDG_CURRENT_DESKTOP=mango" ];
}
