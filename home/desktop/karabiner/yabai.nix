{ pkgs, lib, osConfig, ... }:
let
  y = args: "${osConfig.services.yabai.package}/bin/yabai -m ${args}";

  # switch with yabai first; focusing a window on another space would trigger the native switch
  moveFollow = space: ''id=$(${y "query --windows --window"} | ${lib.getExe pkgs.jq} .id) && ${y "window --space ${space}"} && ${y "space --focus ${space}"} && ${y "window --focus \"$id\""}'';

  try = a: b: "${y a} || ${y b}";

  wsKeys = [ "q" "w" "e" "r" "t" "y" "u" "i" "o" "p"];
  wmBinds = lib.listToAttrs (lib.concatLists (lib.imap1
    (n: key: [
      (lib.nameValuePair key (y "space --focus ws${toString n}"))
      (lib.nameValuePair "shift-${key}" (moveFollow "ws${toString n}"))
    ])
    wsKeys)) // {
    x = y "window --close";
    g = y "window --toggle zoom-fullscreen";
    ctrl-f = y "window --toggle float";

    return_or_enter = "open -na Ghostty";
    b = "open -a Firefox";

    h = try "window --focus west" "display --focus west";
    j = try "window --focus south" "display --focus south";
    k = try "window --focus north" "display --focus north";
    l = try "window --focus east" "display --focus east";
    tab = try "window --focus next" "window --focus first";
    shift-tab = try "window --focus prev" "window --focus last";

    shift-h = try "window --swap west" "window --display west";
    shift-j = try "window --swap south" "window --display south";
    shift-k = try "window --swap north" "window --display north";
    shift-l = try "window --swap east" "window --display east";

    ctrl-h = try "window --resize right:-100:0" "window --resize left:100:0";
    ctrl-j = try "window --resize bottom:0:-100" "window --resize top:0:100";
    ctrl-k = try "window --resize bottom:0:100" "window --resize top:0:-100";
    ctrl-l = try "window --resize right:100:0" "window --resize left:-100:0";
    ctrl-e = y "space --balance";

    f = y "space --focus recent";

    n = try "display --focus next" "display --focus first";
    shift-n = try "window --display next" "window --display first";
    ctrl-n = try "space --display next" "space --display first";

    s = "screencapture -ic";
    ctrl-s = "screencapture -c";

    ctrl-t = ''osascript -e 'tell application "System Events" to tell appearance preferences to set dark mode to not dark mode' '';
  };

  karabinerMods = { ctrl = "control"; shift = "shift"; alt = "option"; };
  # wm layer variable is set by the left_command rule in default.nix
  wmHeld = { type = "variable_if"; name = "wm"; value = 1; };
  toManipulator = chord: to:
    let parts = lib.splitString "-" chord; in {
      type = "basic";
      from = {
        key_code = lib.last parts;
        modifiers.mandatory = map (m: karabinerMods.${m}) (lib.init parts);
      };
      inherit to;
      conditions = [ wmHeld ];
    };
in
{
  # before linux.nix, which would otherwise grab wm+ctrl+f/n/s/t
  karabiner.rules = lib.mkOrder 750 [{
    description = "yabai on wm layer";
    manipulators =
      lib.mapAttrsToList (chord: run: toManipulator chord [{ shell_command = run; }]) wmBinds
      # launcher, like mainMod+Space -> rofi on Linux
      ++ [ (toManipulator "spacebar" [{ key_code = "spacebar"; modifiers = [ "command" ]; }]) ];
  }];
}
