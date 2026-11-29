{ inputs, ... }: {
  imports = [
    inputs.home-manager.nixosModules.home-manager
    ./locale.nix
    ./nix-ld.nix
    ../../../secrets/nm-profiles.nix
  ];

  nix = {
    settings.auto-optimise-store = true;
    gc.dates = "weekly";
  };

  networking.networkmanager.enable = true;

  security.pam.services.hyprlock.text = "auth include login";

  environment = {
    enableAllTerminfo = true;
    sessionVariables = {
      XDG_CACHE_HOME = "$HOME/.cache";
      XDG_CONFIG_HOME = "$HOME/.config";
      XDG_DATA_HOME = "$HOME/.local/share";
      XDG_STATE_HOME = "$HOME/.local/state";
    };
  };

  programs.fuse.userAllowOther = true;
  hardware.enableRedistributableFirmware = true;
}
