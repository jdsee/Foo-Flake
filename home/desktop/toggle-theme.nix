{ pkgs, config, ... }:
let
  toggle-theme = pkgs.writeShellScriptBin "toggle-theme" ''
    data_home="''${XDG_DATA_HOME:-$HOME/.local/share}"
    state_file="$data_home/theme-mode"
    mkdir -p "$(dirname "$state_file")" "$data_home/waybar"

    # Seed the state file once from gsettings, since that's the only place
    # the previously-chosen theme is recorded before we start tracking it.
    if [[ ! -f "$state_file" ]]; then
      case "$(gsettings get org.gnome.desktop.interface color-scheme 2>/dev/null)" in
        *prefer-light*) echo light > "$state_file" ;;
        *) echo dark > "$state_file" ;;
      esac
    fi

    if [[ "$(cat "$state_file")" == light ]]; then
      echo "Switching to dark mode..."
      gsettings set org.gnome.desktop.interface color-scheme prefer-dark
      gsettings set org.gnome.desktop.interface gtk-theme WhiteSur-Dark
      gsettings set org.gnome.desktop.interface icon-theme WhiteSur-Dark
      dconf write /org/gnome/desktop/interface/color-scheme "'prefer-dark'"

      hyprctl hyprpaper wallpaper ",${config.wallpaper.dark.primary}" || true
      hyprctl hyprpaper wallpaper "desc:${config.monitors.secondary},${config.wallpaper.dark.secondary}" || true

      makoctl mode -r light || true
      ln -sfn "$XDG_CONFIG_HOME/waybar/theme-dark.css" "$data_home/waybar/theme.css"
      pkill -SIGUSR2 waybar || true

      echo dark > "$state_file"
    else
      echo "Switching to light mode..."
      gsettings set org.gnome.desktop.interface color-scheme prefer-light
      gsettings set org.gnome.desktop.interface gtk-theme WhiteSur-Light
      gsettings set org.gnome.desktop.interface icon-theme WhiteSur
      dconf write /org/gnome/desktop/interface/color-scheme "'prefer-light'"

      hyprctl hyprpaper wallpaper ",${config.wallpaper.light.primary}" || true
      hyprctl hyprpaper wallpaper "desc:${config.monitors.secondary},${config.wallpaper.light.secondary}" || true

      makoctl mode -a light || true
      ln -sfn "$XDG_CONFIG_HOME/waybar/theme-light.css" "$data_home/waybar/theme.css"
      pkill -SIGUSR2 waybar || true

      echo light > "$state_file"
    fi
  '';
  reset-theme = pkgs.writeShellScriptBin "reset-theme" "toggle-theme && toggle-theme";
in
{
  home.packages = with pkgs;
    [
      glib # provides gsettings
      toggle-theme
      reset-theme
    ];
}
