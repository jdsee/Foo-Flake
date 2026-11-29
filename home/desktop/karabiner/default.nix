{ lib, config, pkgs, ... }:
let
  builtIn = { type = "device_if"; identifiers = [{ is_built_in_keyboard = true; }]; };

  # Apps that keep real ctrl: terminals and vim-style editors
  keepCtrlApps = {
    type = "frontmost_application_unless";
    bundle_identifiers = [
      "^com\\.mitchellh\\.ghostty$"
      "^com\\.jetbrains\\."
      "^dev\\.zed\\.Zed"
    ];
  };

  # ctrl(+shift)+key -> cmd(+shift)+key
  ctrlToCmdKeys = [
    "a" "b" "c" "f" "i" "l" "n" "o" "p" "q" "r" "s" "t" "u" "v" "w" "x" "z"
    "equal_sign" "hyphen" "0"
  ];

  remap = from: fromMods: to: toMods: {
    type = "basic";
    from = { key_code = from; modifiers = { mandatory = fromMods; optional = [ "shift" ]; }; };
    to = [{ key_code = to; modifiers = toMods; }];
    conditions = [ keepCtrlApps ];
  };

  # Same as the kanata base layer on Linux (host/services/kanata.nix)
  escCtrl = key: {
    type = "basic";
    from = { key_code = key; modifiers.optional = [ "any" ]; };
    to = [{ key_code = "left_control"; lazy = true; }];
    to_if_alone = [{ key_code = "escape"; }];
    parameters."basic.to_if_alone_timeout_milliseconds" = 150;
    conditions = [ builtIn ];
  };
  shiftChord = a: b: shift: {
    type = "basic";
    from = {
      simultaneous = [{ key_code = a; } { key_code = b; }];
      simultaneous_options = { key_down_order = "insensitive"; key_up_when = "all"; };
      modifiers.optional = [ "any" ];
    };
    to = [{ key_code = shift; }];
    parameters."basic.simultaneous_threshold_milliseconds" = 40;
    conditions = [ builtIn ];
  };
in
{
  imports = [ ./yabai.nix ];

  options.karabiner.rules = lib.mkOption {
    type = lib.types.listOf lib.types.attrs;
    default = [ ];
    description = "Extra Karabiner complex-modification rules.";
  };

  config = {
    karabiner.rules = lib.mkBefore [
      {
        description = "Built-in keyboard: caps/ctrl tap=esc hold=ctrl, df/jk = shift";
        manipulators = [
          (escCtrl "caps_lock")
          (escCtrl "left_control")
          (shiftChord "d" "f" "left_shift")
          (shiftChord "j" "k" "right_shift")
        ];
      }
      {
        description = "Linux-style ctrl shortcuts (outside terminals/editors)";
        manipulators =
          map (k: remap k [ "control" ] k [ "command" ]) ctrlToCmdKeys
          ++ [
            (remap "y" [ "control" ] "z" [ "command" "shift" ]) # redo
            (remap "left_arrow" [ "control" ] "left_arrow" [ "option" ])
            (remap "right_arrow" [ "control" ] "right_arrow" [ "option" ])
            (remap "delete_or_backspace" [ "control" ] "delete_or_backspace" [ "option" ])
            (remap "delete_forward" [ "control" ] "delete_forward" [ "option" ])
            (remap "home" [ ] "left_arrow" [ "command" ])
            (remap "end" [ ] "right_arrow" [ "command" ])
          ];
      }
    ];

    # Karabiner refuses a read-only karabiner.json
    home.activation.karabiner = lib.hm.dag.entryAfter [ "writeBoundary" ] (
      let
        json = pkgs.writeText "karabiner.json" (builtins.toJSON {
          profiles = [{
            name = "Default";
            selected = true;
            virtual_hid_keyboard.keyboard_type_v2 = "ansi";
            complex_modifications.rules = config.karabiner.rules;
          }];
        });
        target = "${config.xdg.configHome}/karabiner/karabiner.json";
      in
      ''
        if ! cmp -s ${json} "${target}"; then
          run install -Dm644 ${json} "${target}"
          run /bin/launchctl kickstart -k gui/$(id -u)/org.pqrs.service.agent.Karabiner-Console-User-Server-v3 || true
        fi
      ''
    );
  };
}
