{ lib
, pkgs
, config
, outputs
, inputs
, ...
}: {
  nixpkgs = {
    overlays = builtins.attrValues outputs.overlays ++
      [
        inputs.nur.overlays.default
      ];

    config = {
      allowUnfree = true;
      allowUnfreePredicate = _: true;
      allowBroken = true;
      permittedInsecurePackages = [
        "electron-39.8.10"
      ];
    };
  };

  nix = {
    package = lib.mkDefault pkgs.nix;
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      warn-dirty = false;
    };
  };

  systemd.user.startServices = lib.mkIf pkgs.stdenv.hostPlatform.isLinux "sd-switch";

  programs = {
    home-manager.enable = true;
  };

  home = {
    username = lib.mkDefault "jdsee";
    homeDirectory = lib.mkDefault "${if pkgs.stdenv.hostPlatform.isDarwin then "/Users" else "/home"}/${config.home.username}";
    stateVersion = lib.mkDefault "24.05";
  };
}
