{ ... }:
let
  # Apps that keep real ctrl: terminals and vim-style editors
  keepCtrlApps = {
    type = "frontmost_application_unless";
    bundle_identifiers = [
      "^com\\.mitchellh\\.ghostty$"
      "^com\\.superlogical\\.rex$"
      "^com\\.jetbrains\\."
      "^dev\\.zed\\.Zed"
    ];
  };

  # ctrl(+shift)+key -> cmd(+shift)+key
  ctrlToCmdKeys = [
    "a" "b" "c" "f" "i" "l" "n" "o" "p" "q" "r" "s" "t" "u" "v" "w" "x" "0"
  ];

  remap = from: fromMods: to: toMods: {
    type = "basic";
    from = { key_code = from; modifiers = { mandatory = fromMods; optional = [ "shift" ]; }; };
    to = [{ key_code = to; modifiers = toMods; }];
    conditions = [ keepCtrlApps ];
  };

  # Key codes that produce these characters differ between ABC and German
  us = { undo = "z"; redo = "y"; plus = "equal_sign"; minus = "hyphen"; };
  de = { undo = "y"; redo = "z"; plus = "close_bracket"; minus = "slash"; };
  layoutRemaps = type: k: map (m: m // { conditions = m.conditions ++ [{ inherit type; input_sources = [{ language = "^de$"; }]; }]; }) [
    (remap k.undo [ "control" ] k.undo [ "command" ])
    (remap k.redo [ "control" ] k.undo [ "command" "shift" ]) # redo
    (remap k.plus [ "control" ] k.plus [ "command" ])
    (remap k.minus [ "control" ] k.minus [ "command" ])
  ];
in
{
  karabiner.rules = [{
    description = "Linux-style ctrl shortcuts (outside terminals/editors)";
    manipulators =
      map (k: remap k [ "control" ] k [ "command" ]) ctrlToCmdKeys
      ++ layoutRemaps "input_source_unless" us
      ++ layoutRemaps "input_source_if" de
      ++ [
        (remap "left_arrow" [ "control" ] "left_arrow" [ "option" ])
        (remap "right_arrow" [ "control" ] "right_arrow" [ "option" ])
        (remap "delete_or_backspace" [ "control" ] "delete_or_backspace" [ "option" ])
        (remap "delete_forward" [ "control" ] "delete_forward" [ "option" ])
        (remap "home" [ ] "left_arrow" [ "command" ])
        (remap "end" [ ] "right_arrow" [ "command" ])
      ];
  }];
}
