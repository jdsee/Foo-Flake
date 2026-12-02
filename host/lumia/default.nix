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

  homebrew = {
    enable = true;
    casks = [
      "karabiner-elements"
      "yt-music"
    ];
  };

  system.defaults.NSGlobalDomain = {
    NSAutomaticWindowAnimationsEnabled = false;
    # ctrl+cmd+drag moves a window from anywhere
    NSWindowShouldDragOnGesture = true;
  };

  system.stateVersion = 6;
}
