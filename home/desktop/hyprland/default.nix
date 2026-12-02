{ pkgs, lib, config, ... }:
let
  # Stays in Nix: not worth hot-reloading, and pins jq/ytmdesktop
  openOrLaunchYoutubeMusic = pkgs.writeShellApplication {
    name = "open-or-launch-youtube-music";
    runtimeInputs = [ pkgs.jq pkgs.ytmdesktop ];
    text = ''
      class="youtube-music-desktop-app"
      if hyprctl clients -j | grep -q "\"class\": \"$class\""; then
        hyprctl dispatch "hl.dsp.workspace.toggle_special('music')"
      else
        # Native Wayland ozone crashes the renderer: no Vulkan driver here.
        hyprctl dispatch "hl.dsp.exec_cmd('${lib.getExe pkgs.ytmdesktop} --ozone-platform=x11')"
        hyprctl dispatch "hl.dsp.workspace.toggle_special('music')"
        # App restores its saved bounds after map, overriding the size rule.
        for _ in $(seq 50); do
          hyprctl clients -j | grep -q "\"class\": \"$class\"" && break
          sleep 0.2
        done
        read -r w h < <(hyprctl monitors -j | jq -r '.[] | select(.focused) | "\(.width / .scale * 0.715 | floor) \(.height / .scale * 0.75 | floor)"')
        hyprctl dispatch "hl.dsp.window.resize({ x = $w, y = $h, window = 'class:$class' })"
        hyprctl dispatch "hl.dsp.window.center({ window = 'class:$class' })"
      fi
    '';
  };
in
{
  imports = [
    ./waybar.nix
    # ./ashell.nix
  ];

  # Hyprland
  # ══════════════════════════════════════════════════════════════
  # HM keeps package, systemd target and .luarc.json; the config itself is plain Lua.
  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    extraLuaFiles."monitors" = ''
      return {
        primary = "${config.monitors.primary}",
        secondary = "${config.monitors.secondary}",
      }
    '';
  };

  home.packages = [ openOrLaunchYoutubeMusic ];

  xdg.configFile."hypr/hyprland.lua" = lib.mkForce {
    source = config.lib.file.mkOutOfStoreSymlink
      "${config.home.homeDirectory}/foo-flake/home/desktop/hyprland/hyprland.lua";
  };

  # Autostart from tty-1
  # ══════════════════════════════════════════════════════════════
  programs.zsh.profileExtra = ''
    if [ -e $HOME/.nix-profile/etc/profile.d/nix.sh ]; then
      . $HOME/.nix-profile/etc/profile.d/nix.sh
    fi
    if [ -z "$WAYLAND_DISPLAY" ] && [ $(tty) = "/dev/tty1" ]; then
      exec start-hyprland
    fi
  '';

  # Desktop Portals / Extra Config
  # ══════════════════════════════════════════════════════════════
  xdg = {
    enable = true;

    portal = {
      enable = true;
      extraPortals = [
        pkgs.xdg-desktop-portal-gtk
        pkgs.xdg-desktop-portal-hyprland
        pkgs.xdg-desktop-portal-wlr
      ];
      configPackages = [
        pkgs.xdg-desktop-portal-gtk
        pkgs.xdg-desktop-portal-hyprland
        pkgs.xdg-desktop-portal-wlr
      ];
      config.common = {
        default = [ "hyprland" "gtk" "wlr" ];
      };
    };

    configFile = {
      "hypr/misc/nvim-input" = {
        source = ./misc/nvim-input.sh;
        executable = true;
      };
      "hypr/misc/nvim-edit" = {
        source = ./misc/nvim-edit.sh;
        executable = true;
      };
    };
  };
}
