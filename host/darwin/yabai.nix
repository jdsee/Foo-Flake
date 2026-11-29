{ config, lib, pkgs, ... }:
let
  yabai = "${config.services.yabai.package}/bin/yabai";

  settings = {
    layout = "bsp";
    window_placement = "second_child";
    window_gap = 10;
    top_padding = 10;
    bottom_padding = 10;
    left_padding = 10;
    right_padding = 10;
    mouse_follows_focus = "on";
    focus_follows_mouse = "autofocus";
    # cmd + left drag moves, cmd + right drag resizes (like super on hyprland)
    mouse_modifier = "cmd";
    mouse_action1 = "move";
    mouse_action2 = "resize";
  };

  # macOS can leave nothing focused
  refocus = pkgs.writeShellScript "yabai-refocus" ''
    ${yabai} -m query --windows --window &>/dev/null && exit 0
    ${yabai} -m window --focus mouse &>/dev/null && exit 0
    id=$(${yabai} -m query --windows --space \
      | ${lib.getExe pkgs.jq} 'map(select(."is-visible" and ."is-minimized" == false)) | .[0].id // empty')
    [ -n "$id" ] && ${yabai} -m window --focus "$id"
  '';

  yabairc = pkgs.writeScript "yabairc" (''
    ${lib.concatStringsSep "\n" (lib.mapAttrsToList (k: v: "yabai -m config ${k} ${toString v}") settings)}
    yabai -m rule --add app='^System Settings$' manage=off
    yabai -m rule --add app='^Karabiner' manage=off

    for e in window_destroyed window_minimized application_terminated application_hidden space_changed display_changed; do
      yabai -m signal --add label="refocus_$e" event=$e action=${refocus}
    done

    for i in $(seq 1 10); do yabai -m space "$i" --label "ws$i"; done
  '');

  # stable signed copy keeps the accessibility grant across updates
  signedYabai = pkgs.writeShellScript "yabai-signed" ''
    dst="$HOME/.local/bin/yabai"
    if [ "$(cat "$dst.src" 2>/dev/null)" != "${yabai}" ]; then
      mkdir -p "$(dirname "$dst")"
      install -m 755 ${yabai} "$dst"
      /usr/bin/codesign -fs yabai-cert "$dst" && echo "${yabai}" > "$dst.src"
    fi
    exec "$dst" -c ${yabairc}
  '';
in
{
  services.yabai.enable = true;

  # /nix is not mounted yet at login
  launchd.user.agents.yabai.serviceConfig = {
    ProgramArguments = lib.mkForce [ "/bin/sh" "-c" "/bin/wait4path /nix/store && exec ${signedYabai}" ];
    StandardErrorPath = "/tmp/yabai_jdsee.err.log";
  };

  system.defaults = {
    spaces.spans-displays = false;
    dock.mru-spaces = false;
  };
}
