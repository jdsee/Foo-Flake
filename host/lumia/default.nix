{ inputs, ... }:
{
  imports = [
    inputs.home-manager.darwinModules.home-manager
    ../common.nix
    ../darwin/yabai.nix
  ];

  nixpkgs.hostPlatform = "aarch64-darwin";

  # auto-optimise-store is known to corrupt the store on darwin
  nix.optimise.automatic = true;

  networking = {
    hostName = "lumia";
    localHostName = "lumia";
    computerName = "lumia";
  };

  system.primaryUser = "jdsee";
  users.users.jdsee.home = "/Users/jdsee";

  # nix-darwin's services.karabiner-elements targets pre-v15 daemons; use the cask
  homebrew = {
    enable = true;
    casks = [ "karabiner-elements" ];
  };

  system.defaults.NSGlobalDomain = {
    NSAutomaticWindowAnimationsEnabled = false;
    # ctrl+cmd+drag moves a window from anywhere
    NSWindowShouldDragOnGesture = true;
  };

  system.stateVersion = 6;
}
