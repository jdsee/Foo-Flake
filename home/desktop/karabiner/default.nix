{ lib, config, pkgs, ... }:
let
  builtIn = { type = "device_if"; identifiers = [{ is_built_in_keyboard = true; }]; };

  # Same as the kanata base layer on Linux (host/nixos/services/kanata.nix)
  escCtrl = key: {
    type = "basic";
    from = { key_code = key; modifiers.optional = [ "any" ]; };
    to = [{ key_code = "left_control"; lazy = true; }];
    to_if_alone = [{ key_code = "escape"; }];
    parameters."basic.to_if_alone_timeout_milliseconds" = 150;
    conditions = [ builtIn ];
  };
  mod = from: to: extra: {
    type = "basic";
    from = { key_code = from; modifiers.optional = [ "any" ]; };
    to = [{ key_code = to; }];
  } // extra;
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
  imports = [ ./linux.nix ./yabai.nix ];

  options.karabiner.rules = lib.mkOption {
    type = lib.types.listOf lib.types.attrs;
    default = [ ];
    description = "Extra Karabiner complex-modification rules.";
  };

  config = {
    karabiner.rules = lib.mkBefore [
      {
        # All boards send standard codes (ZMK: GUI on thumb, alt on left shift spot).
        # Built-in row becomes: option | cmd | wm | space
        description = "Left modifiers: cmd = wm layer, option -> cmd, built-in ctrl -> option";
        manipulators = [
          # held: yabai binds (yabai.nix); sends nothing to apps, like Super on Linux
          (mod "left_command" null {
            to = [{ set_variable = { name = "wm"; value = 1; }; }];
            to_after_key_up = [{ set_variable = { name = "wm"; value = 0; }; }];
          })
          (mod "left_option" "left_command" { })
          (mod "left_control" "left_option" { conditions = [ builtIn ]; })
        ];
      }
      {
        description = "Built-in keyboard: caps tap=esc hold=ctrl, df/jk = shift";
        manipulators = [
          (escCtrl "caps_lock")
          (shiftChord "d" "f" "left_shift")
          (shiftChord "j" "k" "right_shift")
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
