{ pkgs
, lib
, config
, inputs
, outputs
, self
, ...
}: {
  nix = {
    # Each flake input as a registry entry and legacy channel,
    # so nix3 and legacy commands resolve the same nixpkgs
    registry = lib.mapAttrs (_: value: { flake = value; }) inputs;
    nixPath = lib.mapAttrsToList (key: value: "${key}=${value.to.path}") config.nix.registry;

    settings = {
      experimental-features = [ "nix-command" "flakes" ];
      warn-dirty = false;
    };

    gc = {
      automatic = true;
      options = "--delete-older-than 7d";
    };
  };

  nixpkgs = {
    overlays = builtins.attrValues outputs.overlays;
    config = {
      allowUnfree = true;
      allowBroken = true;
    };
  };

  home-manager = {
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs outputs self; };
    backupFileExtension = "bak";
    users.jdsee = import (../home + "/${config.networking.hostName}.nix");
  };

  programs.zsh.enable = true;

  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    liberation_ttf
    fira-code
    fira-code-symbols
    mplus-outline-fonts.githubRelease
    dina-font
    proggyfonts
  ];
}
