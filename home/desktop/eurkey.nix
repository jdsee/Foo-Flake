{ lib, pkgs, ... }:
let
  # EurKEY: US layout with umlauts on Option (ä ö ü ß = Opt+A/O/U/S, € = Opt+5).
  # Same layout the Hillside firmware targets on Linux (xkb "eu").
  eurkey = pkgs.fetchFromGitHub {
    owner = "jonasdiemer";
    repo = "EurKEY-Mac";
    rev = "c25a891b3b0acf268a7f507c6145e41659e70e40";
    hash = "sha256-mLahYVBALrfsepqBkEsiWj7xgsazrNtSRAH/96bjlKQ=";
  };
  dir = "$HOME/Library/Keyboard Layouts";
in
{
  # macOS ignores symlinked layouts, so copy the files in
  home.activation.eurkey = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    for f in EurKEY.keylayout EurKEY.icns; do
      if ! cmp -s "${eurkey}/$f" "${dir}/$f"; then
        run install -Dm644 "${eurkey}/$f" "${dir}/$f"
      fi
    done
  '';
}
