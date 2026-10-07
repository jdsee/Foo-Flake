{ pkgs, lib, ... }:
let
  ghostty = lib.getExe pkgs.ghostty;
in
{
  # A Hyprland-native stand-in for Ghostty's macOS-only quick terminal:
  # a single dedicated window on a special workspace, toggled in and out
  # of view instead of being spawned/killed each time.
  home.packages = [
    (pkgs.writeShellScriptBin "quickterm" ''
      class="com.jdsee.quickterm"

      if hyprctl clients -j | grep -q "\"class\": \"$class\""; then
        hyprctl dispatch togglespecialworkspace quickterm
      else
        # Ghostty ignores the windowrule's own size/move hints on first map,
        # so size it itself via --window-width/--window-height (in cells);
        # "center on" in the windowrule is honored and does the positioning.
        hyprctl dispatch exec "${ghostty} --class=$class --title=quickterm --window-width=120 --window-height=30"
      fi
    '')
  ];
}
